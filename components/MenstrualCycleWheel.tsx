'use client';

import { useEffect, useMemo, useState } from 'react';
import { supabase } from '@/lib/supabase';
import {
  CYCLE_PHASES,
  CYCLE_WHEEL_GOALS,
  ENERGETIC_EMOJI,
  ENERGETIC_GUIDE,
  ROLE_PARTS,
  WHEEL_DOSING,
  cycleWheelRecipeName,
  goalHerbs,
  type WheelEnergetic,
  type WheelGoal,
  type WheelHerb,
  type WheelRole,
} from '@/lib/cycle-wheel';

interface InventoryEntry { in_stock: boolean; notes: string; }

interface DbHerb { id: number; common_name: string; plant_part: string | null; }

interface Props {
  selected?: number;
  onSelect?: (goalIndex: number) => void;
  onHerbClick?: (herbId: number) => void;
  onViewRecipe?: (recipeId: number) => void;
  onOpenInTeaBuilder?: (recipeId: number) => void;
  userInventory?: Map<number, InventoryEntry>;
}

// ── Wheel geometry ──────────────────────────────────────────────────────────
const SIZE = 420;
const C = SIZE / 2;
const R_CENTER = 62;
const R_PHASE_OUT = 108;
const R_GOAL_OUT = 200;
const SLICE = 360 / CYCLE_WHEEL_GOALS.length;

function polar(r: number, deg: number): [number, number] {
  const rad = ((deg - 90) * Math.PI) / 180;
  return [C + r * Math.cos(rad), C + r * Math.sin(rad)];
}

function sector(r0: number, r1: number, a0: number, a1: number): string {
  const [x0, y0] = polar(r1, a0);
  const [x1, y1] = polar(r1, a1);
  const [x2, y2] = polar(r0, a1);
  const [x3, y3] = polar(r0, a0);
  const large = a1 - a0 > 180 ? 1 : 0;
  return `M${x0} ${y0} A${r1} ${r1} 0 ${large} 1 ${x1} ${y1} L${x2} ${y2} A${r0} ${r0} 0 ${large} 0 ${x3} ${y3} Z`;
}

function goalLines(goal: string): string[] {
  const words = goal.split(' ');
  const lines: string[] = [];
  for (const w of words) {
    if (w === '&' && lines.length) lines[lines.length - 1] += ' &';
    else lines.push(w);
  }
  return lines;
}

const phaseOf = (g: WheelGoal) => CYCLE_PHASES.find((p) => p.key === g.phase)!;

const ROLE_LABEL: Record<WheelRole, string> = { base: 'Base', balance: 'Balance', boost: 'Boost' };

function WheelIcons({ energetics }: { energetics: WheelEnergetic[] }) {
  if (energetics.length === 0) return <span className="text-[10px] text-gray-400 italic">no icon</span>;
  return (
    <span className="inline-flex gap-0.5 text-sm leading-none">
      {energetics.map((e) => (
        <span key={e} title={`${e[0].toUpperCase()}${e.slice(1)}: ${ENERGETIC_GUIDE[e]}`}>{ENERGETIC_EMOJI[e]}</span>
      ))}
    </span>
  );
}

export function MenstrualCycleWheel({ selected: selectedProp, onSelect, onHerbClick, onViewRecipe, onOpenInTeaBuilder, userInventory }: Props) {
  const [selectedLocal, setSelectedLocal] = useState(selectedProp ?? 0);
  const selected = selectedProp ?? selectedLocal;
  const setSelected = (i: number) => { setSelectedLocal(i); onSelect?.(i); };
  const [hoverGoal, setHoverGoal] = useState<number | null>(null);
  const [hoverHerbKey, setHoverHerbKey] = useState<string | null>(null);
  const [recipeIds, setRecipeIds] = useState<Map<string, number>>(new Map());
  // goal index -> six DB herbs in recipe sort order
  const [dbHerbs, setDbHerbs] = useState<Map<number, (DbHerb | null)[]>>(new Map());

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const { data: recipes } = await supabase
        .from('recipes')
        .select('id, name')
        .like('name', 'Cycle Wheel:%');
      if (!recipes || cancelled) return;
      const byName = new Map(recipes.map((r: { id: number; name: string }) => [r.name, r.id]));
      const { data: rh } = await supabase
        .from('recipe_herbs')
        .select('recipe_id, sort_order, herbs(id, common_name, plant_part)')
        .in('recipe_id', recipes.map((r: { id: number }) => r.id))
        .order('sort_order');
      if (cancelled) return;
      const byRecipe = new Map<number, (DbHerb | null)[]>();
      (rh ?? []).forEach((row: { recipe_id: number; herbs: DbHerb | DbHerb[] | null }) => {
        const herb = Array.isArray(row.herbs) ? row.herbs[0] ?? null : row.herbs;
        if (!byRecipe.has(row.recipe_id)) byRecipe.set(row.recipe_id, []);
        byRecipe.get(row.recipe_id)!.push(herb);
      });
      const herbsByGoal = new Map<number, (DbHerb | null)[]>();
      CYCLE_WHEEL_GOALS.forEach((g, i) => {
        const id = byName.get(cycleWheelRecipeName(g));
        if (id != null) herbsByGoal.set(i, byRecipe.get(id) ?? []);
      });
      setRecipeIds(byName);
      setDbHerbs(herbsByGoal);
    })();
    return () => { cancelled = true; };
  }, []);

  // Each herb slot: a stable key (DB id when known, else wheel label) for cross-goal matching.
  const slots = useMemo(
    () =>
      CYCLE_WHEEL_GOALS.map((g, gi) =>
        goalHerbs(g).map(({ role, herb }, hi) => {
          const db = dbHerbs.get(gi)?.[hi] ?? null;
          return { role, herb, db, key: db ? `id:${db.id}` : `label:${herb.label.toLowerCase()}` };
        })
      ),
    [dbHerbs]
  );

  // Herb index: unique herbs across the wheel, most-used first.
  const herbRows = useMemo(() => {
    const rows = new Map<string, { key: string; label: string; db: DbHerb | null; cells: Map<number, WheelRole> }>();
    slots.forEach((goalSlots, gi) =>
      goalSlots.forEach((s) => {
        if (!rows.has(s.key)) rows.set(s.key, { key: s.key, label: s.herb.label, db: s.db, cells: new Map() });
        rows.get(s.key)!.cells.set(gi, s.role);
      })
    );
    return Array.from(rows.values()).sort(
      (a, b) => b.cells.size - a.cells.size || a.label.localeCompare(b.label)
    );
  }, [slots]);

  const goalsWithHoverHerb = useMemo(() => {
    if (!hoverHerbKey) return null;
    const set = new Set<number>();
    slots.forEach((goalSlots, gi) => {
      if (goalSlots.some((s) => s.key === hoverHerbKey)) set.add(gi);
    });
    return set;
  }, [hoverHerbKey, slots]);

  const goal = CYCLE_WHEEL_GOALS[selected];
  const phase = phaseOf(goal);
  const recipeId = recipeIds.get(cycleWheelRecipeName(goal));

  // Phase arcs (goals are listed contiguously by phase)
  const phaseArcs = CYCLE_PHASES.map((p) => {
    const idx = CYCLE_WHEEL_GOALS.map((g, i) => (g.phase === p.key ? i : -1)).filter((i) => i >= 0);
    return { phase: p, a0: idx[0] * SLICE, a1: (idx[idx.length - 1] + 1) * SLICE };
  });

  const herbButton = (s: (typeof slots)[number][number]) => {
    const inStock = s.db ? userInventory?.get(s.db.id)?.in_stock : false;
    const dbName = s.db ? `${s.db.common_name}${s.db.plant_part ? ` (${s.db.plant_part})` : ''}` : null;
    return (
      <button
        key={s.key + s.role}
        type="button"
        disabled={!s.db || !onHerbClick}
        onClick={() => s.db && onHerbClick?.(s.db.id)}
        onMouseEnter={() => setHoverHerbKey(s.key)}
        onMouseLeave={() => setHoverHerbKey(null)}
        className="flex-1 min-w-0 text-left rounded-lg border border-gray-200 bg-white px-3 py-2 hover:border-gray-400 hover:shadow-sm transition disabled:cursor-default"
      >
        <div className="flex items-center justify-between gap-2">
          <span className="font-medium text-gray-800 truncate">{s.herb.label}</span>
          <span className="flex items-center gap-1 shrink-0">
            <WheelIcons energetics={s.herb.energetics} />
            {inStock && <span title="In my inventory" className="text-sm leading-none">📦</span>}
          </span>
        </div>
        {dbName && dbName.toLowerCase() !== s.herb.label.toLowerCase() && (
          <div className="text-xs text-gray-500 truncate">{dbName}</div>
        )}
      </button>
    );
  };

  return (
    <div className="space-y-8">
      <div>
        <h3 className="text-2xl font-bold text-green-800">Menstrual Cycle Formula Wheel</h3>
        <p className="text-sm text-gray-600 mt-1">
          Herbal Academy. Pick a goal for the current phase, then blend 3 parts of one base herb, 2 parts of one
          balance herb, and 1 part of one boost herb. Hover a herb to see every goal it appears in.
        </p>
      </div>

      <div className="grid grid-cols-1 xl:grid-cols-[minmax(0,440px)_1fr] gap-8 items-start">
        {/* ── Wheel ── */}
        <svg viewBox={`0 0 ${SIZE} ${SIZE}`} className="w-full max-w-[440px] mx-auto select-none" role="img" aria-label="Menstrual cycle formula wheel">
          {CYCLE_WHEEL_GOALS.map((g, i) => {
            const p = phaseOf(g);
            const a0 = i * SLICE;
            const a1 = a0 + SLICE;
            const isSel = i === selected;
            const isHover = i === hoverGoal;
            const dimmed = goalsWithHoverHerb != null && !goalsWithHoverHerb.has(i);
            const lit = goalsWithHoverHerb?.has(i);
            const [lx, ly] = polar((R_PHASE_OUT + R_GOAL_OUT) / 2 + 4, a0 + SLICE / 2);
            const lines = goalLines(g.goal);
            return (
              <g
                key={i}
                onClick={() => setSelected(i)}
                onMouseEnter={() => setHoverGoal(i)}
                onMouseLeave={() => setHoverGoal(null)}
                className="cursor-pointer"
                style={{ opacity: dimmed ? 0.3 : 1, transition: 'opacity 150ms' }}
              >
                <path
                  d={sector(R_PHASE_OUT + 2, R_GOAL_OUT, a0 + 0.6, a1 - 0.6)}
                  fill={isSel || lit ? p.color : isHover ? p.mid : p.tint}
                  stroke="white"
                  strokeWidth={2}
                />
                <text
                  x={lx}
                  y={ly - ((lines.length - 1) * 13) / 2}
                  textAnchor="middle"
                  dominantBaseline="middle"
                  fontSize={12}
                  fontWeight={600}
                  fill={isSel || lit ? 'white' : p.color}
                  style={{ pointerEvents: 'none' }}
                >
                  {lines.map((line, li) => (
                    <tspan key={li} x={lx} dy={li === 0 ? 0 : 13}>{line}</tspan>
                  ))}
                </text>
              </g>
            );
          })}

          {phaseArcs.map(({ phase: p, a0, a1 }) => {
            const [lx, ly] = polar((R_CENTER + R_PHASE_OUT) / 2, (a0 + a1) / 2);
            return (
              <g key={p.key} style={{ pointerEvents: 'none' }}>
                <path d={sector(R_CENTER, R_PHASE_OUT, a0 + 0.6, a1 - 0.6)} fill={p.color} stroke="white" strokeWidth={2} />
                <text x={lx} y={ly - 5} textAnchor="middle" dominantBaseline="middle" fontSize={10.5} fontWeight={700} fill="white">
                  {p.name}
                </text>
                <text x={lx} y={ly + 8} textAnchor="middle" dominantBaseline="middle" fontSize={9} fill="white" opacity={0.9}>
                  {p.days}
                </text>
              </g>
            );
          })}

          <circle cx={C} cy={C} r={R_CENTER - 2} fill="#f0fdf4" stroke="#bbf7d0" />
          <text x={C} y={C - 14} textAnchor="middle" fontSize={20} fontWeight={700} fill="#166534">3 : 2 : 1</text>
          <text x={C} y={C + 6} textAnchor="middle" fontSize={9.5} fill="#166534">base : balance</text>
          <text x={C} y={C + 19} textAnchor="middle" fontSize={9.5} fill="#166534">: boost</text>
        </svg>

        {/* ── Selected goal ── */}
        <div className="rounded-xl border-2 p-5" style={{ borderColor: phase.color, background: `${phase.tint}66` }}>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="px-2 py-0.5 rounded-full text-xs font-semibold text-white" style={{ background: phase.color }}>
              {phase.name}
            </span>
            <span className="text-xs text-gray-600">{phase.days}</span>
            {goal.timing && <span className="text-xs text-gray-600">· {goal.timing}</span>}
          </div>
          <h4 className="text-2xl font-bold mt-2" style={{ color: phase.color }}>{goal.goal}</h4>
          <p className="text-gray-700 mt-1">{goal.purpose}</p>

          <div className="mt-4 space-y-3">
            {(['base', 'balance', 'boost'] as const).map((role) => {
              const roleSlots = slots[selected].filter((s) => s.role === role);
              return (
                <div key={role}>
                  <div className="flex items-baseline gap-2 mb-1">
                    <span className="text-xs font-semibold uppercase tracking-widest text-gray-600">{ROLE_LABEL[role]}</span>
                    <span className="text-xs text-gray-500">{ROLE_PARTS[role]} part{ROLE_PARTS[role] > 1 ? 's' : ''}, choose one</span>
                  </div>
                  <div className="flex items-center gap-2">
                    {herbButton(roleSlots[0])}
                    <span className="text-xs text-gray-400 shrink-0">or</span>
                    {herbButton(roleSlots[1])}
                  </div>
                </div>
              );
            })}
          </div>

          <div className="mt-4 text-sm text-gray-700">
            <span className="font-semibold">Best prep:</span> {goal.bestPrep}
          </div>

          {recipeId != null && (onViewRecipe || onOpenInTeaBuilder) && (
            <div className="mt-4 flex gap-2 flex-wrap">
              {onViewRecipe && (
                <button
                  type="button"
                  onClick={() => onViewRecipe(recipeId)}
                  className="px-3 py-1.5 rounded-lg text-sm font-medium bg-white border border-gray-300 text-gray-700 hover:bg-gray-50"
                >
                  View recipe
                </button>
              )}
              {onOpenInTeaBuilder && (
                <button
                  type="button"
                  onClick={() => onOpenInTeaBuilder(recipeId)}
                  className="px-3 py-1.5 rounded-lg text-sm font-medium text-white hover:opacity-90"
                  style={{ background: phase.color }}
                >
                  Open in Tea Builder
                </button>
              )}
            </div>
          )}
        </div>
      </div>

      {/* ── Herbs across the cycle ── */}
      <div>
        <h4 className="text-lg font-semibold text-gray-800">Herbs across the cycle</h4>
        <p className="text-xs text-gray-500 mt-0.5 mb-3">
          Each number is the herb&apos;s parts in that goal&apos;s formula (3 base, 2 balance, 1 boost). Click a number to open that goal; click a herb to open its page.
        </p>
        <div className="overflow-x-auto">
          <table className="text-sm border-separate border-spacing-0">
            <thead>
              <tr>
                <th />
                {phaseArcs.map(({ phase: p, a0, a1 }) => (
                  <th
                    key={p.key}
                    colSpan={Math.round((a1 - a0) / SLICE)}
                    className="text-[11px] font-semibold text-white px-1 py-1 border-l-2 border-white"
                    style={{ background: p.color }}
                  >
                    {p.name}
                  </th>
                ))}
              </tr>
              <tr>
                <th />
                {CYCLE_WHEEL_GOALS.map((g, i) => (
                  <th
                    key={i}
                    className={`align-bottom px-1 pt-1 pb-2 cursor-pointer ${i === selected ? 'bg-gray-100' : ''}`}
                    onClick={() => setSelected(i)}
                  >
                    <div
                      className="text-[11px] font-medium whitespace-nowrap [writing-mode:vertical-rl] rotate-180 mx-auto"
                      style={{ color: phaseOf(g).color }}
                    >
                      {g.goal}
                    </div>
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {herbRows.map((row) => {
                const isHover = hoverHerbKey === row.key;
                const sample: WheelHerb | undefined = slots.flat().find((s) => s.key === row.key)?.herb;
                return (
                  <tr
                    key={row.key}
                    onMouseEnter={() => setHoverHerbKey(row.key)}
                    onMouseLeave={() => setHoverHerbKey(null)}
                    className={isHover ? 'bg-yellow-50' : ''}
                  >
                    <td className="pr-3 py-0.5 whitespace-nowrap">
                      <button
                        type="button"
                        disabled={!row.db || !onHerbClick}
                        onClick={() => row.db && onHerbClick?.(row.db.id)}
                        className="text-gray-800 hover:text-green-700 hover:underline disabled:hover:no-underline disabled:hover:text-gray-800 text-left"
                      >
                        {row.label}
                      </button>
                      {sample && <span className="ml-1.5 text-xs"><WheelIcons energetics={sample.energetics} /></span>}
                      {row.db && userInventory?.get(row.db.id)?.in_stock && <span className="ml-1 text-xs" title="In my inventory">📦</span>}
                    </td>
                    {CYCLE_WHEEL_GOALS.map((g, gi) => {
                      const role = row.cells.get(gi);
                      const p = phaseOf(g);
                      const opacity = role === 'base' ? 1 : role === 'balance' ? 0.7 : 0.45;
                      return (
                        <td key={gi} className={`text-center px-1 py-0.5 ${gi === selected ? 'bg-gray-100' : ''}`}>
                          {role && (
                            <button
                              type="button"
                              onClick={() => setSelected(gi)}
                              title={`${g.goal}: ${ROLE_LABEL[role]}`}
                              className="w-6 h-6 rounded-full text-[11px] font-bold text-white inline-flex items-center justify-center hover:ring-2 hover:ring-offset-1"
                              style={{ background: p.color, opacity }}
                            >
                              {ROLE_PARTS[role]}
                            </button>
                          )}
                        </td>
                      );
                    })}
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>

      {/* ── Key ── */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-xs text-gray-600">
        <div className="rounded-lg bg-gray-50 p-3 space-y-1">
          <div className="font-semibold text-gray-700 uppercase tracking-widest text-[10px] mb-1">Energetics (wheel icons)</div>
          {(Object.keys(ENERGETIC_GUIDE) as WheelEnergetic[]).map((e) => (
            <div key={e}>
              {ENERGETIC_EMOJI[e]} <span className="font-medium capitalize">{e}</span> {ENERGETIC_GUIDE[e]}
            </div>
          ))}
        </div>
        <div className="rounded-lg bg-gray-50 p-3">
          <div className="font-semibold text-gray-700 uppercase tracking-widest text-[10px] mb-1">Using your formula</div>
          {WHEEL_DOSING}
        </div>
      </div>
    </div>
  );
}
