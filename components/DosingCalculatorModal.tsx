'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { TrashIcon, XMarkIcon } from '@heroicons/react/24/outline';
import { MM_MATERIA_MEDICA } from '@/lib/mm-materia-medica';
import { DH_MATERIA_MEDICA } from '@/lib/dh-materia-medica';
import { TE_MATERIA_MEDICA } from '@/lib/te-materia-medica';
import { HOTE_MATERIA_MEDICA } from '@/lib/hote-materia-medica';
import { HR_MATERIA_MEDICA, HR_TINCTURE_NOTES } from '@/lib/hr-materia-medica';
import { HR_TEA_DOSES } from '@/lib/hr-tea-doses';
import { MM_TEA_DOSES, MM_TEA_NOTES } from '@/lib/mm-tea-doses';
import { DH_TEA_DOSES } from '@/lib/dh-tea-doses';
import { TE_TEA_DOSES } from '@/lib/te-tea-doses';
import { HOTE_TEA_DOSES, HOTE_TEA_NOTES } from '@/lib/hote-tea-doses';
import {
  G_PER_TSP,
  ML_PER_CUP,
  PREP_INFO,
  describeConversion,
  fmt,
  preferredMethod,
  sourceGramsRange,
  type HerbDensity,
  type TeaDose,
  type TeaMethod,
  type TeaPrep,
} from '@/lib/tea-dosing';
import { supabase } from '@/lib/supabase';
import { HERB_ALIAS_COLUMNS, searchHerbs } from '@/lib/herb-search';
import { EnergeticEmojis } from './EnergeticEmojis';
import type { HerbMenstruum } from '@/types/database';

type CalcMode = 'tincture' | 'tea';

const TEA_SOURCES = [
  { key: 'MM', author: 'Michael Moore', data: MM_TEA_DOSES, color: 'bg-teal-100 text-teal-700 dark:bg-teal-900/40 dark:text-teal-300' },
  { key: 'DH', author: 'David Hoffmann', data: DH_TEA_DOSES, color: 'bg-violet-100 text-violet-700 dark:bg-violet-900/40 dark:text-violet-300' },
  { key: 'TE', author: 'Thomas Easley', data: TE_TEA_DOSES, color: 'bg-amber-100 text-amber-700 dark:bg-amber-900/40 dark:text-amber-300' },
  { key: 'ST', author: 'Sharol Tilgner', data: HOTE_TEA_DOSES, color: 'bg-rose-100 text-rose-700 dark:bg-rose-900/40 dark:text-rose-300' },
  { key: 'HR', author: 'Herbal Reality', data: HR_TEA_DOSES, color: 'bg-sky-100 text-sky-700 dark:bg-sky-900/40 dark:text-sky-300' },
] as const;

interface TeaSourceInfo {
  key: string;
  author: string;
  color: string;
  doses: TeaDose[];
  range: { min: number; max: number } | null;
}

function getTeaInfo(herbId: number) {
  const sources: TeaSourceInfo[] = TEA_SOURCES.flatMap((s) => {
    const doses = s.data[herbId];
    if (!doses?.length) return [];
    return [{ key: s.key, author: s.author, color: s.color, doses, range: sourceGramsRange(doses) }];
  });
  const notes = [MM_TEA_NOTES[herbId], HOTE_TEA_NOTES[herbId]].filter((n): n is string => !!n);
  const ranged = sources.filter((s) => s.range);
  const min = ranged.length ? Math.min(...ranged.map((s) => s.range!.min)) : null;
  const max = ranged.length ? Math.max(...ranged.map((s) => s.range!.max)) : null;
  const allDoses = sources.flatMap((s) => s.doses);
  const method = preferredMethod(allDoses);
  // Density for the grams -> teaspoons hint: most common stated density, else by method
  const densCounts: Partial<Record<HerbDensity, number>> = {};
  for (const d of allDoses) if (d.density) densCounts[d.density] = (densCounts[d.density] ?? 0) + 1;
  const topDens = (Object.entries(densCounts) as [HerbDensity, number][]).sort((a, b) => b[1] - a[1])[0]?.[0];
  const density: HerbDensity = topDens ?? (method === 'decoction' ? 'dense' : 'light');
  return { sources, notes, min, max, method, density };
}

const roundDownHalf = (n: number) => Math.max(0.5, Math.floor(n * 2) / 2);
const roundUpHalf = (n: number) => Math.ceil(n * 2) / 2;

const TEA_PREP_ORDER: TeaPrep[] = [
  'weak_infusion',
  'standard_infusion',
  'strong_infusion',
  'cold_infusion',
  'weak_decoction',
  'standard_decoction',
  'strong_decoction',
  'southern_decoction',
];

const METHOD_LABEL: Record<TeaMethod, string> = {
  infusion: 'Infuse',
  cold_infusion: 'Cold infuse',
  decoction: 'Decoct',
};

const CUP_PRESETS = [1, 2, 3, 4, 5, 6];
const DAY_PRESETS = [1, 3, 5, 7, 10, 14, 21, 30];

function cupsLabel(cups: number): string {
  const n = cups < 10 ? cups.toFixed(1).replace(/\.0$/, '') : String(Math.round(cups));
  return `${n} ${Math.abs(cups - 1) < 0.05 ? 'cup' : 'cups'}`;
}

function gramsLabel(g: number): string {
  return g < 10 ? g.toFixed(1) : String(Math.round(g));
}

interface HerbOption {
  id: number;
  common_name: string;
  latin_name: string;
  plant_part: string | null;
  temperature?: string | null;
  moisture?: string | null;
  tone?: string | null;
  taste?: string | null;
  temperature_inferred?: boolean | null;
  moisture_inferred?: boolean | null;
  tone_inferred?: boolean | null;
  taste_inferred?: boolean | null;
  pinyin_name?: string | null;
  synonyms?: string[] | null;
}

interface HerbAction {
  actionName: string;
  systemName: string;
}

interface HerbEntry {
  key: string;
  herbId: number;
  herbName: string;
  latinName: string;
  plantPart: string | null;
  mmMin: number | null;
  mmMax: number | null;
  dhMin: number | null;
  dhMax: number | null;
  teMin: number | null;
  teMax: number | null;
  hoteMin: number | null;
  hoteMax: number | null;
  hrMin: number | null;
  hrMax: number | null;
  customMin: number;
  customMax: number;
  selectedDrops: number;
  hasSourceData: boolean;
  temperature: string | null;
  moisture: string | null;
  tone: string | null;
  taste: string | null;
  temperatureInferred: boolean;
  moistureInferred: boolean;
  toneInferred: boolean;
  tasteInferred: boolean;
  actions: HerbAction[] | null; // null = loading
  menstruum: HerbMenstruum | null | undefined; // undefined = loading
  // ── Tea / decoction (grams of dried herb per day) ──
  teaSources: TeaSourceInfo[];
  teaNotes: string[];
  teaHasSourceData: boolean;
  teaCustomMin: number;
  teaCustomMax: number;
  selectedGrams: number;
  teaMethod: TeaMethod | null;
  teaDensity: HerbDensity;
}

interface Props {
  isOpen: boolean;
  onClose: () => void;
  initialHerbs?: HerbOption[];
}

function parseMmDropRange(text: string): { min: number; max: number } | null {
  const ranges: Array<{ min: number; max: number }> = [];
  for (const m of text.matchAll(/(\d+)\s*[-–]\s*(\d+)\s*drops?/gi)) {
    ranges.push({ min: parseInt(m[1]), max: parseInt(m[2]) });
  }
  for (const m of text.matchAll(/(\d+)\s+to\s+(\d+)\s+drops?/gi)) {
    ranges.push({ min: parseInt(m[1]), max: parseInt(m[2]) });
  }
  if (ranges.length > 0) {
    return {
      min: Math.min(...ranges.map((r) => r.min)),
      max: Math.max(...ranges.map((r) => r.max)),
    };
  }
  const single = text.match(/(\d+)\s*drops?/i);
  if (single) {
    const v = parseInt(single[1]);
    return { min: v, max: v };
  }
  return null;
}

function menstruumBadges(m: HerbMenstruum): { label: string; color: string }[] {
  const badges: { label: string; color: string }[] = [];
  if (m.alcohol_pct_min != null || m.alcohol_pct_max != null) {
    const range = m.alcohol_pct_min === m.alcohol_pct_max
      ? `${m.alcohol_pct_min}%`
      : `${m.alcohol_pct_min ?? '?'}–${m.alcohol_pct_max ?? '?'}%`;
    badges.push({ label: `Alcohol ${range}`, color: 'bg-purple-100 text-purple-800 border-purple-200' });
  }
  if (m.glycerin_pct != null)
    badges.push({ label: `Glycerin ${m.glycerin_pct}%`, color: 'bg-pink-100 text-pink-800 border-pink-200' });
  if (m.vinegar_pct != null)
    badges.push({ label: `Vinegar ${m.vinegar_pct}%`, color: 'bg-yellow-100 text-yellow-800 border-yellow-200' });
  if (m.water_effective)
    badges.push({ label: 'Water effective', color: 'bg-blue-100 text-blue-800 border-blue-200' });
  if (m.powder_effective)
    badges.push({ label: 'Powder effective', color: 'bg-yellow-100 text-yellow-900 border-yellow-300' });
  if (m.oil_effective)
    badges.push({ label: 'Oil effective', color: 'bg-orange-100 text-orange-900 border-orange-200' });
  return badges;
}

function gcd(a: number, b: number): number {
  return b === 0 ? a : gcd(b, a % b);
}

function computePartsArray(drops: number[]): number[] {
  if (drops.length === 0) return [];
  const g = drops.reduce((acc, v) => gcd(acc, v));
  return drops.map((d) => Math.round(d / g));
}

const BOTTLE_SIZES = [30, 60, 120, 240];

export function DosingCalculatorModal({ isOpen, onClose, initialHerbs }: Props) {
  const [allHerbs, setAllHerbs] = useState<HerbOption[]>([]);
  const [herbEntries, setHerbEntries] = useState<HerbEntry[]>([]);
  const [search, setSearch] = useState('');
  const [showDropdown, setShowDropdown] = useState(false);
  const [highlightedIndex, setHighlightedIndex] = useState(-1);
  const [bottleVolumeMl, setBottleVolumeMl] = useState(60);
  const [customVolume, setCustomVolume] = useState('');
  const [mode, setMode] = useState<CalcMode>('tincture');
  const [teaPrepOverride, setTeaPrepOverride] = useState<TeaPrep | null>(null);
  const [teaCupsPerDay, setTeaCupsPerDay] = useState(3);
  const [teaCustomCups, setTeaCustomCups] = useState('');
  const [teaDispenseDays, setTeaDispenseDays] = useState(7);
  const [teaCustomDays, setTeaCustomDays] = useState('');
  const searchRef = useRef<HTMLInputElement>(null);
  const dropdownRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    document.body.style.overflow = isOpen ? 'hidden' : '';
    return () => { document.body.style.overflow = ''; };
  }, [isOpen]);

  useEffect(() => {
    if (!isOpen) return;
    supabase
      .from('herbs')
      .select('id, common_name, latin_name, plant_part, temperature, moisture, tone, taste, temperature_inferred, moisture_inferred, tone_inferred, taste_inferred, pinyin_name, synonyms')
      .order('common_name')
      .then(({ data }) => setAllHerbs((data ?? []) as HerbOption[]));
  }, [isOpen]);

  useEffect(() => {
    if (!isOpen || !initialHerbs?.length) return;
    setHerbEntries([]);
    initialHerbs.forEach((herb) => addHerb(herb));
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isOpen, initialHerbs]);

  // Matches common/Latin name first, then synonyms and pinyin. matchedAlias is shown
  // in the dropdown when the hit came from a synonym (e.g. "goji" -> Wolfberry Fruit).
  const filteredHerbs = useMemo(() => {
    const term = search.trim().toLowerCase();
    if (!term) return [];
    return searchHerbs(allHerbs, term).slice(0, 10);
  }, [allHerbs, search]);

  useEffect(() => { setHighlightedIndex(-1); }, [filteredHerbs]);

  useEffect(() => {
    if (highlightedIndex < 0 || !dropdownRef.current) return;
    const el = dropdownRef.current.children[highlightedIndex] as HTMLElement;
    el?.scrollIntoView({ block: 'nearest' });
  }, [highlightedIndex]);

  const addHerb = async (herb: HerbOption) => {
    const mmText = MM_MATERIA_MEDICA[herb.id];
    const mmRange = mmText ? parseMmDropRange(mmText) : null;
    const dhEntry = DH_MATERIA_MEDICA[herb.id] ?? null;
    const teEntry = TE_MATERIA_MEDICA[herb.id] ?? null;
    const hoteEntry = HOTE_MATERIA_MEDICA[herb.id] ?? null;
    const hrEntry = HR_MATERIA_MEDICA[herb.id] ?? null;
    const entryKey = `${herb.id}-${Date.now()}`;

    // Combined range across all sources
    const allMins = [mmRange?.min, dhEntry?.min, teEntry?.min, hoteEntry?.min, hrEntry?.min].filter((v): v is number => v != null);
    const allMaxs = [mmRange?.max, dhEntry?.max, teEntry?.max, hoteEntry?.max, hrEntry?.max].filter((v): v is number => v != null);
    const hasSourceData = allMins.length > 0;
    const combinedMin = hasSourceData ? Math.min(...allMins) : 5;
    const combinedMax = hasSourceData ? Math.max(...allMaxs) : 60;

    const tea = getTeaInfo(herb.id);
    const teaHasSourceData = tea.min != null && tea.max != null;
    const teaMin = teaHasSourceData ? roundDownHalf(tea.min!) : 2;
    const teaMax = teaHasSourceData ? Math.max(roundUpHalf(tea.max!), teaMin) : 10;

    const entry: HerbEntry = {
      key: entryKey,
      herbId: herb.id,
      herbName: herb.common_name,
      latinName: herb.latin_name,
      plantPart: herb.plant_part,
      mmMin: mmRange?.min ?? null,
      mmMax: mmRange?.max ?? null,
      dhMin: dhEntry?.min ?? null,
      dhMax: dhEntry?.max ?? null,
      teMin: teEntry?.min ?? null,
      teMax: teEntry?.max ?? null,
      hoteMin: hoteEntry?.min ?? null,
      hoteMax: hoteEntry?.max ?? null,
      hrMin: hrEntry?.min ?? null,
      hrMax: hrEntry?.max ?? null,
      customMin: combinedMin,
      customMax: combinedMax,
      selectedDrops: Math.round((combinedMin + combinedMax) / 2),
      hasSourceData,
      temperature: herb.temperature ?? null,
      moisture: herb.moisture ?? null,
      tone: herb.tone ?? null,
      taste: herb.taste ?? null,
      temperatureInferred: !!herb.temperature_inferred,
      moistureInferred: !!herb.moisture_inferred,
      toneInferred: !!herb.tone_inferred,
      tasteInferred: !!herb.taste_inferred,
      actions: null,
      menstruum: undefined,
      teaSources: tea.sources,
      teaNotes: tea.notes,
      teaHasSourceData,
      teaCustomMin: teaMin,
      teaCustomMax: teaMax,
      selectedGrams: roundDownHalf((teaMin + teaMax) / 2),
      teaMethod: tea.method,
      teaDensity: tea.density,
    };

    setHerbEntries((prev) => [...prev, entry]);
    setSearch('');
    setShowDropdown(false);

    const [{ data: actionsData }, { data: menstruumData }] = await Promise.all([
      supabase
        .from('herb_primary_actions')
        .select('primary_actions(name), body_systems(name)')
        .eq('herb_id', herb.id),
      supabase
        .from('herb_menstruum')
        .select('*')
        .eq('herb_id', herb.id)
        .maybeSingle(),
    ]);

    const actions: HerbAction[] = (actionsData ?? [])
      .map((row: any) => ({
        actionName: row.primary_actions?.name ?? '',
        systemName: row.body_systems?.name ?? 'General',
      }))
      .filter((a: HerbAction) => a.actionName);

    actions.sort(
      (a, b) =>
        a.systemName.localeCompare(b.systemName) ||
        a.actionName.localeCompare(b.actionName),
    );

    setHerbEntries((prev) =>
      prev.map((e) =>
        e.key === entryKey
          ? { ...e, actions, menstruum: (menstruumData as HerbMenstruum | null) ?? null }
          : e,
      ),
    );
  };

  const removeHerb = (key: string) => {
    setHerbEntries((prev) => prev.filter((e) => e.key !== key));
  };

  const updateDrops = (key: string, drops: number) => {
    setHerbEntries((prev) =>
      prev.map((e) => (e.key === key ? { ...e, selectedDrops: drops } : e)),
    );
  };

  const updateCustomBound = (
    key: string,
    field: 'customMin' | 'customMax',
    value: number,
  ) => {
    setHerbEntries((prev) =>
      prev.map((e) => {
        if (e.key !== key) return e;
        const updated = { ...e, [field]: value };
        const lo = field === 'customMin' ? value : e.customMin;
        const hi = field === 'customMax' ? value : e.customMax;
        updated.selectedDrops = Math.min(Math.max(updated.selectedDrops, lo), hi);
        return updated;
      }),
    );
  };

  const updateGrams = (key: string, grams: number) => {
    setHerbEntries((prev) =>
      prev.map((e) => (e.key === key ? { ...e, selectedGrams: grams } : e)),
    );
  };

  const updateTeaCustomBound = (
    key: string,
    field: 'teaCustomMin' | 'teaCustomMax',
    value: number,
  ) => {
    setHerbEntries((prev) =>
      prev.map((e) => {
        if (e.key !== key) return e;
        const updated = { ...e, [field]: value };
        const lo = field === 'teaCustomMin' ? value : e.teaCustomMin;
        const hi = field === 'teaCustomMax' ? value : e.teaCustomMax;
        updated.selectedGrams = Math.min(Math.max(updated.selectedGrams, lo), hi);
        return updated;
      }),
    );
  };

  // ── Tea calculations ──────────────────────────────────────────
  // Auto-pick: decoction if any herb is usually decocted; cold infusion only if every herb with data prefers it
  const herbMethods = herbEntries.map((e) => e.teaMethod).filter((m): m is TeaMethod => m != null);
  const autoPrep: TeaPrep = herbMethods.includes('decoction')
    ? 'standard_decoction'
    : herbMethods.length > 0 && herbMethods.every((m) => m === 'cold_infusion')
      ? 'cold_infusion'
      : 'standard_infusion';
  const teaPrep = teaPrepOverride ?? autoPrep;
  const prepInfo = PREP_INFO[teaPrep];
  const totalGramsPerDay = herbEntries.reduce((s, e) => s + e.selectedGrams, 0);
  // Clinic dispensing: the client drinks N 8-oz cups per day; we dispense dried herb for
  // D days. Each day's tea holds the full daily gram dose. Strength (g/L) is the result,
  // compared against Easley's reference ratio for the chosen preparation.
  const dailyTeaMl = teaCupsPerDay * ML_PER_CUP;
  const dispenseGramsTotal = totalGramsPerDay * teaDispenseDays;
  const dailyWaterCups = teaCupsPerDay * prepInfo.waterMultiplier;
  const strengthGPerL = dailyTeaMl > 0 ? totalGramsPerDay / (dailyTeaMl / 1000) : 0;
  const easleyCupsPerDay = (totalGramsPerDay / prepInfo.gPerL) * 1000 / ML_PER_CUP;
  const strengthRatio = prepInfo.gPerL > 0 ? strengthGPerL / prepInfo.gPerL : 1;
  const herbGramsInBatch = (e: HerbEntry) => e.selectedGrams * teaDispenseDays;
  const decoctHerbs = herbEntries.filter((e) => e.teaMethod === 'decoction');
  const infuseHerbs = herbEntries.filter((e) => e.teaMethod !== 'decoction');
  const coldHerbs = herbEntries.filter((e) => e.teaMethod === 'cold_infusion');

  // ── Calculations ──────────────────────────────────────────────
  const totalDrops = herbEntries.reduce((s, e) => s + e.selectedDrops, 0);
  const droppersPerDose = totalDrops > 0 ? totalDrops / 30 : 0;
  const mlPerDose = droppersPerDose;
  const dosesInBottle = mlPerDose > 0 ? bottleVolumeMl / mlPerDose : 0;
  const parts = computePartsArray(herbEntries.map((e) => e.selectedDrops));
  const totalParts = parts.reduce((s, p) => s + p, 0);
  const mlPerPart = totalParts > 0 ? bottleVolumeMl / totalParts : 0;

  if (!isOpen) return null;

  const hasEntries = herbEntries.length > 0;

  // ── Summary panel (reused in mobile + desktop right column) ──
  const tinctureSummary = hasEntries ? (
    <div className="space-y-4">
      {/* Bottle volume */}
      <div>
        <div className="text-sm font-semibold text-green-800 dark:text-green-300 mb-2">
          Bottle Volume
        </div>
        <div className="flex flex-wrap gap-2 items-center">
          {BOTTLE_SIZES.map((size) => (
            <button
              key={size}
              onClick={() => { setBottleVolumeMl(size); setCustomVolume(''); }}
              className={`px-3 py-1.5 rounded-lg text-sm font-medium border transition-all ${
                bottleVolumeMl === size && customVolume === ''
                  ? 'bg-green-600 text-white border-green-600'
                  : 'bg-white dark:bg-gray-700 text-green-800 dark:text-green-200 border-green-300 dark:border-gray-600 hover:border-green-500'
              }`}
            >
              {size} mL
            </button>
          ))}
          <div className="flex items-center gap-1.5">
            <input
              type="number"
              min={1}
              placeholder="Custom"
              value={customVolume}
              onChange={(e) => {
                setCustomVolume(e.target.value);
                const v = parseInt(e.target.value);
                if (!isNaN(v) && v > 0) setBottleVolumeMl(v);
              }}
              className="w-20 border border-green-300 dark:border-gray-600 rounded-lg px-2 py-1.5 text-sm focus:outline-none focus:ring-2 focus:ring-green-400 dark:bg-gray-700 dark:text-white"
            />
            <span className="text-sm text-green-600 dark:text-green-400">mL</span>
          </div>
        </div>
      </div>

      {/* Stat boxes */}
      <div className="grid grid-cols-3 gap-2 text-center">
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-2xl font-bold text-green-800 dark:text-green-200">{totalDrops}</div>
          <div className="text-xs text-green-500 mt-0.5">drops / dose</div>
        </div>
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-2xl font-bold text-green-800 dark:text-green-200">{droppersPerDose.toFixed(1)}</div>
          <div className="text-xs text-green-500 mt-0.5">droppers / dose</div>
        </div>
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-2xl font-bold text-green-800 dark:text-green-200">{Math.round(dosesInBottle)}</div>
          <div className="text-xs text-green-500 mt-0.5">doses in bottle</div>
        </div>
      </div>

      {/* Formula breakdown */}
      <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-4">
        <div className="flex items-baseline justify-between mb-3">
          <span className="text-sm font-semibold text-green-800 dark:text-green-200">
            Formula breakdown
          </span>
          <span className="text-xs text-green-500">
            {totalParts} parts · {mlPerPart.toFixed(1)} mL/part
          </span>
        </div>
        <div className="space-y-2">
          {herbEntries.map((entry, idx) => {
            const entryParts = parts[idx];
            const mlInBottle = entryParts * mlPerPart;
            return (
              <div key={entry.key} className="flex items-center justify-between text-sm">
                <span className="text-green-700 dark:text-green-300 font-medium truncate mr-2">
                  {entry.herbName}
                </span>
                <div className="flex items-center gap-3 shrink-0">
                  <span className="text-green-400 text-xs">{entry.selectedDrops} drops</span>
                  <span className="font-semibold text-green-800 dark:text-green-200 w-10 text-right">
                    {entryParts}<span className="font-normal text-green-400 text-xs ml-0.5">pt</span>
                  </span>
                  <span className="font-semibold text-green-800 dark:text-green-200 w-14 text-right">
                    {mlInBottle.toFixed(1)}<span className="font-normal text-green-400 text-xs ml-0.5">mL</span>
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      <p className="text-xs text-green-400 dark:text-green-600 text-center leading-relaxed">
        1 dropper = 30 drops ≈ 1 mL
        <br />
        {droppersPerDose.toFixed(1)} droppers = {mlPerDose.toFixed(1)} mL per dose
      </p>
    </div>
  ) : null;

  const pillBtn = (active: boolean) =>
    `px-3 py-1.5 rounded-lg text-sm font-medium border transition-all ${
      active
        ? 'bg-green-600 text-white border-green-600'
        : 'bg-white dark:bg-gray-700 text-green-800 dark:text-green-200 border-green-300 dark:border-gray-600 hover:border-green-500'
    }`;

  const tsp = (e: HerbEntry, grams: number) => grams / G_PER_TSP[e.teaDensity];
  const sumTsp = (list: HerbEntry[]) => list.reduce((s, e) => s + tsp(e, e.selectedGrams), 0);
  const sumGrams = (list: HerbEntry[]) => list.reduce((s, e) => s + e.selectedGrams, 0);

  // Mixed formula: dispense roots/barks (decoct) and leaves/flowers (steep off the heat) in separate bags
  const splitDecoction = prepInfo.method === 'decoction' && decoctHerbs.length > 0 && infuseHerbs.length > 0;
  const bags = splitDecoction
    ? [
        { label: 'Bag A (decoct)', herbs: decoctHerbs },
        { label: 'Bag B (steep)', herbs: infuseHerbs },
      ]
    : [{ label: 'Blend', herbs: herbEntries }];

  const numberInput = (value: string, onChange: (v: string) => void, step: number) => (
    <input
      type="number"
      min={step}
      step={step}
      placeholder="Custom"
      value={value}
      onChange={(e) => onChange(e.target.value)}
      className="w-20 border border-green-300 dark:border-gray-600 rounded-lg px-2 py-1.5 text-sm focus:outline-none focus:ring-2 focus:ring-green-400 dark:bg-gray-700 dark:text-white"
    />
  );

  const teaSummary = hasEntries ? (
    <div className="space-y-4">
      {/* Preparation method */}
      <div>
        <div className="flex items-baseline justify-between mb-2">
          <span className="text-sm font-semibold text-green-800 dark:text-green-300">Preparation</span>
          {teaPrepOverride ? (
            <button onClick={() => setTeaPrepOverride(null)} className="text-xs text-green-500 hover:text-green-700 underline">
              use suggested ({PREP_INFO[autoPrep].label})
            </button>
          ) : (
            <span className="text-xs text-green-500">suggested from herbs</span>
          )}
        </div>
        <div className="grid grid-cols-2 gap-1.5">
          {TEA_PREP_ORDER.map((p) => (
            <button
              key={p}
              onClick={() => setTeaPrepOverride(p)}
              className={`${pillBtn(teaPrep === p)} text-xs px-2`}
              title={`${PREP_INFO[p].gPerL} g herb per liter of finished tea`}
            >
              {PREP_INFO[p].label}
            </button>
          ))}
        </div>
      </div>

      {/* Cups per day */}
      <div>
        <div className="flex items-baseline justify-between mb-2">
          <span className="text-sm font-semibold text-green-800 dark:text-green-300">Cups per Day</span>
          <span className="text-xs text-green-500">8 oz cups</span>
        </div>
        <div className="flex flex-wrap gap-1.5 items-center">
          {CUP_PRESETS.map((n) => (
            <button
              key={n}
              onClick={() => { setTeaCupsPerDay(n); setTeaCustomCups(''); }}
              className={`${pillBtn(teaCustomCups === '' && teaCupsPerDay === n)} w-9 px-0`}
            >
              {n}
            </button>
          ))}
          {numberInput(teaCustomCups, (v) => {
            setTeaCustomCups(v);
            const n = parseFloat(v);
            if (!isNaN(n) && n > 0) setTeaCupsPerDay(n);
          }, 0.5)}
        </div>
      </div>

      {/* Days to dispense */}
      <div>
        <div className="text-sm font-semibold text-green-800 dark:text-green-300 mb-2">Days to Dispense</div>
        <div className="flex flex-wrap gap-1.5 items-center">
          {DAY_PRESETS.map((n) => (
            <button
              key={n}
              onClick={() => { setTeaDispenseDays(n); setTeaCustomDays(''); }}
              className={`${pillBtn(teaCustomDays === '' && teaDispenseDays === n)} w-9 px-0`}
            >
              {n}
            </button>
          ))}
          {numberInput(teaCustomDays, (v) => {
            setTeaCustomDays(v);
            const n = parseInt(v);
            if (!isNaN(n) && n > 0) setTeaDispenseDays(n);
          }, 1)}
        </div>
      </div>

      {/* Stat boxes */}
      <div className="grid grid-cols-3 gap-2 text-center">
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-xl font-bold text-green-800 dark:text-green-200">{fmt(totalGramsPerDay)} g</div>
          <div className="text-xs text-green-500 mt-0.5">herb / day</div>
        </div>
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-xl font-bold text-green-800 dark:text-green-200">{fmt(dispenseGramsTotal)} g</div>
          <div className="text-xs text-green-500 mt-0.5">to dispense</div>
        </div>
        <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-3">
          <div className="text-xl font-bold text-green-800 dark:text-green-200">{Math.round(strengthGPerL)}</div>
          <div className="text-xs text-green-500 mt-0.5">g / L strength</div>
        </div>
      </div>

      {totalGramsPerDay > 0 && strengthRatio > 1.25 ? (
        <p className="text-xs text-amber-700 dark:text-amber-300 bg-amber-50 dark:bg-amber-900/20 border border-amber-200 dark:border-amber-800 rounded-lg px-3 py-2">
          This brew is {Math.round(strengthGPerL)} g/L, {strengthRatio.toFixed(1)}x stronger than Easley&apos;s general{' '}
          {prepInfo.label.toLowerCase()} recipe ({prepInfo.gPerL} g/L for any herb). At that recipe strength,{' '}
          {fmt(totalGramsPerDay)} g/day would make {cupsLabel(easleyCupsPerDay)} of tea per day. A very concentrated
          brew may extract incompletely; consider more cups or fewer grams.
        </p>
      ) : totalGramsPerDay > 0 ? (
        <p className="text-xs text-green-600 dark:text-green-400 text-center leading-relaxed">
          This brew is {Math.round(strengthGPerL)} g/L
          {strengthRatio < 0.75
            ? `, lighter than Easley's general ${prepInfo.label.toLowerCase()} recipe (${prepInfo.gPerL} g/L for any herb). Fine when the dose calls for it.`
            : `, close to Easley's general ${prepInfo.label.toLowerCase()} recipe (${prepInfo.gPerL} g/L for any herb).`}
        </p>
      ) : null}

      {/* Dispensing: grams to weigh out */}
      <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-4 space-y-3">
        <div className="flex items-baseline justify-between">
          <span className="text-sm font-semibold text-green-800 dark:text-green-200">
            Weigh out for {teaDispenseDays} {teaDispenseDays === 1 ? 'day' : 'days'}
          </span>
          <span className="text-xs text-green-500">{gramsLabel(dispenseGramsTotal)} g total</span>
        </div>
        {bags.map((bag) => (
          <div key={bag.label}>
            {bags.length > 1 && (
              <div className="flex items-baseline justify-between text-xs font-semibold text-green-700 dark:text-green-300 mb-1">
                <span>{bag.label}</span>
                <span className="font-normal text-green-500">{gramsLabel(sumGrams(bag.herbs) * teaDispenseDays)} g</span>
              </div>
            )}
            <div className="space-y-1.5">
              {bag.herbs.map((entry) => {
                const g = herbGramsInBatch(entry);
                return (
                  <div key={entry.key} className="flex items-center justify-between text-sm">
                    <span className="text-green-700 dark:text-green-300 font-medium truncate mr-2">{entry.herbName}</span>
                    <div className="flex items-center gap-3 shrink-0">
                      <span className="text-green-400 text-xs">{fmt(entry.selectedGrams)} g/day</span>
                      <span className="font-semibold text-green-800 dark:text-green-200 w-14 text-right">
                        {gramsLabel(g)}<span className="font-normal text-green-400 text-xs ml-0.5">g</span>
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        ))}
      </div>

      {/* Client instructions */}
      <div className="bg-white dark:bg-gray-800 rounded-xl border border-green-100 dark:border-gray-700 p-4 space-y-2">
        <div className="text-sm font-semibold text-green-800 dark:text-green-200">Client instructions: {prepInfo.label}</div>
        <p className="text-xs text-green-700 dark:text-green-300 leading-relaxed">
          Each day, use{' '}
          {bags.map((bag, i) => (
            <span key={bag.label}>
              {i > 0 && ' and '}
              <span className="font-semibold">
                {gramsLabel(sumGrams(bag.herbs))} g (≈ {fmt(sumTsp(bag.herbs))} tsp)
              </span>
              {bags.length > 1 && <> of {bag.label.split(' ')[0]} {bag.label.split(' ')[1]}</>}
            </span>
          ))}{' '}
          with <span className="font-semibold">{cupsLabel(dailyWaterCups)}</span> of water
          {prepInfo.waterMultiplier > 1 && <>, reduced to {cupsLabel(teaCupsPerDay)}</>}.
          Drink <span className="font-semibold">1 cup {teaCupsPerDay === 1 ? 'once' : `${fmt(teaCupsPerDay)} times`} a day</span>.
        </p>
        {splitDecoction ? (
          <ol className="text-xs text-green-700 dark:text-green-300 space-y-1.5 list-decimal list-inside">
            <li>
              <span className="font-semibold">Bag A:</span> {prepInfo.instructions.split('.')[0]}.
            </li>
            <li>
              <span className="font-semibold">Bag B:</span> turn off the heat, add Bag B, cover, and steep 30-60 minutes.
            </li>
            <li>Strain well, pressing the herbs. Keeps up to 3 days refrigerated, so 2-3 days can be brewed at once.</li>
          </ol>
        ) : (
          <p className="text-xs text-green-700 dark:text-green-300 leading-relaxed">
            {prepInfo.instructions}
            {prepInfo.method === 'decoction' && ' 2-3 days can be brewed at once.'}
          </p>
        )}
        <p className="text-[11px] text-green-500">Teaspoon amounts are estimates (~1 g/tsp leaf/flower, ~2.5 seed/berry, ~3 root/bark); weighing is more accurate.</p>
        {prepInfo.method !== 'decoction' && decoctHerbs.length > 0 && (
          <p className="text-xs text-amber-700 dark:text-amber-300">
            {decoctHerbs.map((e) => e.herbName).join(', ')} {decoctHerbs.length === 1 ? 'is' : 'are'} usually decocted. Consider a decoction, or simmer {decoctHerbs.length === 1 ? 'it' : 'them'} first.
          </p>
        )}
        {prepInfo.method !== 'cold_infusion' && coldHerbs.length > 0 && (
          <p className="text-xs text-amber-700 dark:text-amber-300">
            {coldHerbs.map((e) => e.herbName).join(', ')}: sources prefer a cold infusion (mucilage or heat-sensitive constituents).
          </p>
        )}
      </div>

      <p className="text-xs text-green-400 dark:text-green-600 text-center leading-relaxed">
        Easley&apos;s general recipe (not an herb-specific dose): {prepInfo.label} = {prepInfo.gPerL} g dried herb per liter
        <br />
        Source doses normalized to grams of dried herb per day
      </p>
    </div>
  ) : null;

  const summaryPanel = mode === 'tea' ? teaSummary : tinctureSummary;

  return (
    <div className="fixed inset-0 z-50 flex items-start justify-center p-2 sm:p-6 overflow-y-auto">
      <div className="absolute inset-0 bg-black/50" onClick={onClose} aria-hidden="true" />

      {/* Modal: fixed height on desktop for independent column scrolling */}
      <div className="relative bg-white dark:bg-gray-900 rounded-2xl shadow-2xl w-full max-w-4xl my-4 flex flex-col md:max-h-[88vh]">

        {/* Header */}
        <div className="shrink-0 flex items-center justify-between px-6 py-4 border-b border-green-100 dark:border-gray-700 bg-gradient-to-r from-green-50 to-emerald-50 dark:from-gray-800 dark:to-gray-800 rounded-t-2xl">
          <div>
            <h2 className="text-xl font-bold text-green-900 dark:text-green-300">Dosing Calculator</h2>
            <p className="text-xs text-green-600 dark:text-green-400 mt-0.5">
              {mode === 'tea'
                ? 'Build a tea or decoction from effective daily gram doses of dried herb'
                : 'Build a tincture formula from effective drop doses per herb'}
            </p>
          </div>
          <div className="flex items-center gap-3">
            <div className="flex rounded-lg border border-green-300 dark:border-gray-600 overflow-hidden text-sm">
              {(['tincture', 'tea'] as CalcMode[]).map((m) => (
                <button
                  key={m}
                  onClick={() => setMode(m)}
                  className={`px-3 py-1.5 font-medium transition-colors ${
                    mode === m
                      ? 'bg-green-600 text-white'
                      : 'bg-white dark:bg-gray-700 text-green-700 dark:text-green-200 hover:bg-green-50 dark:hover:bg-gray-600'
                  }`}
                >
                  {m === 'tincture' ? 'Tincture' : 'Tea / Decoction'}
                </button>
              ))}
            </div>
            <button onClick={onClose} className="text-green-400 hover:text-green-700 transition-colors p-1">
              <XMarkIcon className="w-6 h-6" />
            </button>
          </div>
        </div>

        {/* Body: two columns on desktop, single column on mobile */}
        <div className="flex-1 md:min-h-0 md:overflow-hidden md:flex md:flex-row">

          {/* Left column: herb search + entries */}
          <div className="flex-1 md:overflow-y-auto p-6 space-y-5 min-w-0">

            {/* Add herb search */}
            <div>
              <label className="block text-sm font-semibold text-green-800 dark:text-green-300 mb-2">
                Add Herb
              </label>
              <div className="relative">
                <input
                  ref={searchRef}
                  type="text"
                  value={search}
                  onChange={(e) => { setSearch(e.target.value); setShowDropdown(true); }}
                  onFocus={() => setShowDropdown(true)}
                  onBlur={() => setTimeout(() => setShowDropdown(false), 180)}
                  onKeyDown={(e) => {
                    if (!showDropdown || filteredHerbs.length === 0) return;
                    if (e.key === 'ArrowDown') {
                      e.preventDefault();
                      setHighlightedIndex((i) => Math.min(i + 1, filteredHerbs.length - 1));
                    } else if (e.key === 'ArrowUp') {
                      e.preventDefault();
                      setHighlightedIndex((i) => Math.max(i - 1, 0));
                    } else if (e.key === 'Enter' && highlightedIndex >= 0) {
                      e.preventDefault();
                      addHerb(filteredHerbs[highlightedIndex]);
                    } else if (e.key === 'Escape') {
                      setShowDropdown(false);
                    }
                  }}
                  placeholder="Search by common or Latin name…"
                  className="w-full border border-green-300 rounded-lg px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-green-400 dark:bg-gray-800 dark:border-gray-600 dark:text-white"
                />
                {showDropdown && filteredHerbs.length > 0 && (
                  <div ref={dropdownRef} className="absolute top-full mt-1 left-0 right-0 bg-white dark:bg-gray-800 border border-green-200 dark:border-gray-600 rounded-lg shadow-lg z-20 max-h-52 overflow-y-auto">
                    {filteredHerbs.map((h, idx) => {
                      const mmRange = MM_MATERIA_MEDICA[h.id] ? parseMmDropRange(MM_MATERIA_MEDICA[h.id]) : null;
                      const dhEntry = DH_MATERIA_MEDICA[h.id] ?? null;
                      const teEntry = TE_MATERIA_MEDICA[h.id] ?? null;
                      const hoteEntry = HOTE_MATERIA_MEDICA[h.id] ?? null;
                      const hrEntry = HR_MATERIA_MEDICA[h.id] ?? null;
                      const allMins = [mmRange?.min, dhEntry?.min, teEntry?.min, hoteEntry?.min, hrEntry?.min].filter((v): v is number => v != null);
                      const allMaxs = [mmRange?.max, dhEntry?.max, teEntry?.max, hoteEntry?.max, hrEntry?.max].filter((v): v is number => v != null);
                      const hasAny = allMins.length > 0;
                      const teaHint = mode === 'tea' ? getTeaInfo(h.id) : null;
                      return (
                        <button
                          key={h.id}
                          onMouseDown={() => addHerb(h)}
                          onMouseEnter={() => setHighlightedIndex(idx)}
                          className={`w-full text-left px-4 py-2.5 transition-all flex items-center justify-between gap-2 ${idx === highlightedIndex ? 'bg-green-50 dark:bg-gray-700' : 'hover:bg-green-50 dark:hover:bg-gray-700'}`}
                        >
                          <span>
                            <span className="font-medium text-green-900 dark:text-green-200">
                              {h.common_name}
                            </span>
                            {h.plant_part && (
                              <span className="text-xs text-green-600 dark:text-green-400 ml-1">
                                ({h.plant_part})
                              </span>
                            )}
                            <span className="text-xs text-green-500 ml-2 italic">{h.latin_name}</span>
                            {h.matchedAlias && (
                              <span className="text-xs text-amber-600 dark:text-amber-400 ml-2">aka {h.matchedAlias}</span>
                            )}
                          </span>
                          {teaHint ? (
                            teaHint.min != null ? (
                              <span className="text-xs text-teal-600 dark:text-teal-400 font-medium shrink-0">
                                {fmt(teaHint.min)}–{fmt(teaHint.max!)} g/day
                              </span>
                            ) : (
                              <span className="text-xs text-gray-400 shrink-0">no tea data</span>
                            )
                          ) : hasAny ? (
                            <span className="text-xs text-teal-600 dark:text-teal-400 font-medium shrink-0">
                              {Math.min(...allMins)}–{Math.max(...allMaxs)} drops
                            </span>
                          ) : (
                            <span className="text-xs text-gray-400 shrink-0">no data</span>
                          )}
                        </button>
                      );
                    })}
                  </div>
                )}
              </div>
            </div>

            {/* Herb entries */}
            {!hasEntries ? (
              <div className="text-center py-10 text-green-300 border-2 border-dashed border-green-100 rounded-xl">
                <p className="text-sm">Search for an herb above to begin</p>
              </div>
            ) : (
              <div className="space-y-3">
                <div className="flex items-center justify-between">
                  <span className="text-sm font-semibold text-green-800 dark:text-green-300">
                    {herbEntries.length} {herbEntries.length === 1 ? 'herb' : 'herbs'}
                  </span>
                  <button
                    onClick={() => setHerbEntries([])}
                    className="text-xs text-red-400 hover:text-red-600 dark:hover:text-red-400 transition-colors font-medium"
                  >
                    Clear all
                  </button>
                </div>
                {herbEntries.map((entry, idx) => {
                  const lo = entry.customMin;
                  const hi = entry.customMax;
                  const entryParts = parts[idx];
                  const mlInBottle = entryParts * mlPerPart;

                  // Group actions by body system
                  const actionsBySystem = (entry.actions ?? []).reduce(
                    (acc, { actionName, systemName }) => {
                      if (!acc[systemName]) acc[systemName] = [];
                      acc[systemName].push(actionName);
                      return acc;
                    },
                    {} as Record<string, string[]>,
                  );

                  const energeticsJSX = (
                    <EnergeticEmojis
                      temperature={entry.temperature}
                      moisture={entry.moisture}
                      tone={entry.tone}
                      taste={entry.taste}
                      temperatureInferred={entry.temperatureInferred}
                      moistureInferred={entry.moistureInferred}
                      toneInferred={entry.toneInferred}
                      tasteInferred={entry.tasteInferred}
                      className="text-base leading-none"
                    />
                  );

                  // Menstruum badges
                  const menstruumJSX = entry.menstruum
                    ? (() => {
                        const badges = menstruumBadges(entry.menstruum);
                        if (badges.length === 0) return null;
                        return (
                          <div className="flex flex-wrap gap-1 mt-1">
                            {badges.map((b) => (
                              <span key={b.label} className={`text-[10px] px-1.5 py-0.5 rounded-full border font-medium ${b.color}`}>
                                {b.label}
                              </span>
                            ))}
                          </div>
                        );
                      })()
                    : null;

                  // Actions JSX — placed right (desktop) or inline (mobile)
                  const actionsJSX =
                    entry.actions === null ? (
                      <p className="text-xs text-green-300 italic">Loading actions…</p>
                    ) : Object.keys(actionsBySystem).length > 0 ? (
                      <div className="space-y-0.5">
                        {Object.entries(actionsBySystem).map(([system, systemActions]) => (
                          <div key={system} className="text-xs leading-snug">
                            <span className="font-semibold text-green-700 dark:text-green-400">
                              {system}:
                            </span>{' '}
                            <span className="text-green-500">{systemActions.join(', ')}</span>
                          </div>
                        ))}
                      </div>
                    ) : null;

                  return (
                    <div
                      key={entry.key}
                      className="border border-green-100 dark:border-gray-700 rounded-xl p-4 bg-green-50/30 dark:bg-gray-800/30"
                    >
                      {/* Card: left controls + right actions on desktop */}
                      <div className="md:flex md:gap-4 md:items-start">

                        {/* Left: name, slider, results */}
                        <div className="md:flex-1 min-w-0">

                          {/* Title row */}
                          <div className="flex items-start justify-between mb-1 gap-2">
                            <div className="min-w-0">
                              <div className="font-semibold text-green-900 dark:text-green-200 leading-snug">
                                {entry.herbName}
                                {entry.plantPart && (
                                  <span className="font-normal text-green-500 dark:text-green-400 ml-1 text-sm">
                                    ({entry.plantPart})
                                  </span>
                                )}
                              </div>
                              <div className="text-xs text-green-500 italic mb-1.5">{entry.latinName}</div>
                              <div className="flex items-center flex-wrap gap-1.5">
                                {mode === 'tea' ? (
                                  <>
                                    {entry.teaSources.map((s) => (
                                      <span key={s.key} className={`group relative text-xs ${s.color} px-2 py-0.5 rounded-full font-medium cursor-default`}>
                                        {s.key}
                                        <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block w-80 rounded bg-gray-800 px-2.5 py-2 text-xs text-white shadow-lg z-50 space-y-1.5">
                                          <span className="block font-semibold">
                                            {s.author}
                                            {s.range && <>: {fmt(s.range.min)}–{fmt(s.range.max)} g/day</>}
                                          </span>
                                          {s.doses.map((d, i) => (
                                            <span key={i} className="block">
                                              <span className="block italic text-gray-300">{d.text}</span>
                                              <span className="block text-gray-400">{describeConversion(d)}</span>
                                            </span>
                                          ))}
                                        </span>
                                      </span>
                                    ))}
                                    {entry.teaNotes.length > 0 && (
                                      <span className="group relative text-xs bg-gray-100 text-gray-600 dark:bg-gray-700 dark:text-gray-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                        notes
                                        <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block w-80 rounded bg-gray-800 px-2.5 py-2 text-xs text-white shadow-lg z-50 space-y-1">
                                          {entry.teaNotes.map((n, i) => (
                                            <span key={i} className="block italic text-gray-300">{n}</span>
                                          ))}
                                          <span className="block text-gray-400">No dried-herb amount to convert</span>
                                        </span>
                                      </span>
                                    )}
                                    {entry.teaMethod && (
                                      <span className="text-xs bg-green-100 text-green-700 dark:bg-green-900/40 dark:text-green-300 px-2 py-0.5 rounded-full font-medium">
                                        {METHOD_LABEL[entry.teaMethod]}
                                      </span>
                                    )}
                                    {!entry.teaHasSourceData && (
                                      <span className="text-xs bg-amber-100 text-amber-700 dark:bg-amber-900/40 dark:text-amber-300 px-2 py-0.5 rounded-full font-medium">
                                        custom range
                                      </span>
                                    )}
                                  </>
                                ) : (
                                <>
                                {entry.mmMin != null && (
                                  <span className="group relative text-xs bg-teal-100 text-teal-700 dark:bg-teal-900/40 dark:text-teal-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                    MM
                                    <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block whitespace-nowrap rounded bg-gray-800 px-2 py-1 text-xs text-white shadow-lg z-50">
                                      {entry.mmMin}–{entry.mmMax} drops (Michael Moore)
                                    </span>
                                  </span>
                                )}
                                {entry.dhMin != null && (
                                  <span className="group relative text-xs bg-violet-100 text-violet-700 dark:bg-violet-900/40 dark:text-violet-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                    DH
                                    <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block whitespace-nowrap rounded bg-gray-800 px-2 py-1 text-xs text-white shadow-lg z-50">
                                      {entry.dhMin}–{entry.dhMax} drops (David Hoffmann)
                                    </span>
                                  </span>
                                )}
                                {entry.teMin != null && (
                                  <span className="group relative text-xs bg-amber-100 text-amber-700 dark:bg-amber-900/40 dark:text-amber-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                    TE
                                    <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block whitespace-nowrap rounded bg-gray-800 px-2 py-1 text-xs text-white shadow-lg z-50">
                                      {entry.teMin}–{entry.teMax} drops (Thomas Easley)
                                    </span>
                                  </span>
                                )}
                                {entry.hoteMin != null && (
                                  <span className="group relative text-xs bg-rose-100 text-rose-700 dark:bg-rose-900/40 dark:text-rose-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                    ST
                                    <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block whitespace-nowrap rounded bg-gray-800 px-2 py-1 text-xs text-white shadow-lg z-50">
                                      {entry.hoteMin}–{entry.hoteMax} drops (Sharol Tilgner)
                                    </span>
                                  </span>
                                )}
                                {entry.hrMin != null && (
                                  <span className="group relative text-xs bg-sky-100 text-sky-700 dark:bg-sky-900/40 dark:text-sky-300 px-2 py-0.5 rounded-full font-medium cursor-default">
                                    HR
                                    <span className="pointer-events-none absolute bottom-full left-0 mb-1.5 hidden group-hover:block w-80 rounded bg-gray-800 px-2.5 py-2 text-xs text-white shadow-lg z-50 space-y-1">
                                      <span className="block font-semibold">{entry.hrMin}–{entry.hrMax} drops (Herbal Reality)</span>
                                      {(HR_TINCTURE_NOTES[entry.herbId] ?? []).map((n, i) => (
                                        <span key={i} className="block italic text-gray-300">{n}</span>
                                      ))}
                                    </span>
                                  </span>
                                )}
                                {!entry.hasSourceData && (
                                  <span className="text-xs bg-amber-100 text-amber-700 dark:bg-amber-900/40 dark:text-amber-300 px-2 py-0.5 rounded-full font-medium">
                                    custom range
                                  </span>
                                )}
                                </>
                                )}
                              </div>
                            </div>
                            <button
                              onClick={() => removeHerb(entry.key)}
                              className="text-red-300 hover:text-red-500 transition-colors shrink-0 mt-0.5"
                            >
                              <TrashIcon className="w-4 h-4" />
                            </button>
                          </div>

                          {/* Mobile-only: energetics + actions + menstruum inline below title */}
                          {(energeticsJSX || actionsJSX || menstruumJSX) && (
                            <div className="md:hidden mb-3 space-y-1">
                              {energeticsJSX}
                              {actionsJSX}
                              {menstruumJSX}
                            </div>
                          )}

                          {mode === 'tea' ? (
                            <>
                              {!entry.teaHasSourceData && (
                                <div className="flex gap-3 mb-3">
                                  <label className="flex-1">
                                    <span className="text-xs text-green-700 dark:text-green-400 font-medium">Min g/day</span>
                                    <input
                                      type="number"
                                      min={0.5}
                                      step={0.5}
                                      value={entry.teaCustomMin}
                                      onChange={(e) =>
                                        updateTeaCustomBound(entry.key, 'teaCustomMin', Math.max(0.5, parseFloat(e.target.value) || 0.5))
                                      }
                                      className="w-full mt-1 border border-green-200 dark:border-gray-600 rounded px-2 py-1 text-sm dark:bg-gray-700 dark:text-white"
                                    />
                                  </label>
                                  <label className="flex-1">
                                    <span className="text-xs text-green-700 dark:text-green-400 font-medium">Max g/day</span>
                                    <input
                                      type="number"
                                      min={entry.teaCustomMin + 0.5}
                                      step={0.5}
                                      value={entry.teaCustomMax}
                                      onChange={(e) =>
                                        updateTeaCustomBound(
                                          entry.key,
                                          'teaCustomMax',
                                          Math.max(entry.teaCustomMin + 0.5, parseFloat(e.target.value) || entry.teaCustomMin + 0.5),
                                        )
                                      }
                                      className="w-full mt-1 border border-green-200 dark:border-gray-600 rounded px-2 py-1 text-sm dark:bg-gray-700 dark:text-white"
                                    />
                                  </label>
                                </div>
                              )}
                              <div className="space-y-1">
                                <div className="flex justify-between items-center text-xs">
                                  <span className="text-green-400">{fmt(entry.teaCustomMin)} g</span>
                                  <span className="font-bold text-green-800 dark:text-green-200 text-sm">
                                    {fmt(entry.selectedGrams)} g / day
                                  </span>
                                  <span className="text-green-400">{fmt(entry.teaCustomMax)} g</span>
                                </div>
                                <input
                                  type="range"
                                  min={entry.teaCustomMin}
                                  max={entry.teaCustomMax}
                                  step={0.5}
                                  value={entry.selectedGrams}
                                  onChange={(e) => updateGrams(entry.key, parseFloat(e.target.value))}
                                  className="w-full accent-green-600"
                                />
                              </div>
                              {totalGramsPerDay > 0 && (
                                <div className="mt-2 flex flex-wrap gap-x-3 gap-y-1 text-xs text-green-600 dark:text-green-400">
                                  <span>
                                    <span className="font-semibold text-green-900 dark:text-green-200">
                                      {herbGramsInBatch(entry).toFixed(1)} g
                                    </span>{' '}
                                    to dispense
                                  </span>
                                  <span className="text-green-300">·</span>
                                  <span>≈ {fmt(tsp(entry, herbGramsInBatch(entry)))} tsp</span>
                                  <span className="text-green-300">·</span>
                                  <span>{((entry.selectedGrams / totalGramsPerDay) * 100).toFixed(0)}% of formula</span>
                                </div>
                              )}
                            </>
                          ) : (
                          <>
                          {/* Custom range inputs (no source data) */}
                          {!entry.hasSourceData && (
                            <div className="flex gap-3 mb-3">
                              <label className="flex-1">
                                <span className="text-xs text-green-700 dark:text-green-400 font-medium">Min drops</span>
                                <input
                                  type="number"
                                  min={1}
                                  value={entry.customMin}
                                  onChange={(e) =>
                                    updateCustomBound(
                                      entry.key,
                                      'customMin',
                                      Math.max(1, parseInt(e.target.value) || 1),
                                    )
                                  }
                                  className="w-full mt-1 border border-green-200 dark:border-gray-600 rounded px-2 py-1 text-sm dark:bg-gray-700 dark:text-white"
                                />
                              </label>
                              <label className="flex-1">
                                <span className="text-xs text-green-700 dark:text-green-400 font-medium">Max drops</span>
                                <input
                                  type="number"
                                  min={entry.customMin + 1}
                                  value={entry.customMax}
                                  onChange={(e) =>
                                    updateCustomBound(
                                      entry.key,
                                      'customMax',
                                      Math.max(
                                        entry.customMin + 1,
                                        parseInt(e.target.value) || entry.customMin + 1,
                                      ),
                                    )
                                  }
                                  className="w-full mt-1 border border-green-200 dark:border-gray-600 rounded px-2 py-1 text-sm dark:bg-gray-700 dark:text-white"
                                />
                              </label>
                            </div>
                          )}

                          {/* Slider */}
                          <div className="space-y-1">
                            <div className="flex justify-between items-center text-xs">
                              <span className="text-green-400">{lo}</span>
                              <span className="font-bold text-green-800 dark:text-green-200 text-sm">
                                {entry.selectedDrops} drops
                              </span>
                              <span className="text-green-400">{hi}</span>
                            </div>
                            <input
                              type="range"
                              min={lo}
                              max={hi}
                              value={entry.selectedDrops}
                              onChange={(e) => updateDrops(entry.key, parseInt(e.target.value))}
                              className="w-full accent-green-600"
                            />
                          </div>

                          {/* Per-herb inline result */}
                          {totalDrops > 0 && (
                            <div className="mt-2 flex gap-3 text-xs text-green-600 dark:text-green-400">
                              <span>
                                <span className="font-semibold text-green-900 dark:text-green-200">
                                  {entryParts}
                                </span>{' '}
                                {entryParts === 1 ? 'part' : 'parts'}
                              </span>
                              <span className="text-green-300">·</span>
                              <span>
                                <span className="font-semibold text-green-900 dark:text-green-200">
                                  {mlInBottle.toFixed(1)} mL
                                </span>{' '}
                                in bottle
                              </span>
                              <span className="text-green-300">·</span>
                              <span>
                                {((entry.selectedDrops / totalDrops) * 100).toFixed(0)}% of formula
                              </span>
                            </div>
                          )}
                          </>
                          )}
                        </div>{/* end left column */}

                        {/* Right column: energetics + actions + menstruum (desktop only) */}
                        {(energeticsJSX || actionsJSX || menstruumJSX) && (
                          <div className="hidden md:flex md:flex-col md:gap-1.5 w-44 xl:w-52 shrink-0 border-l border-green-100 dark:border-gray-700 pl-4 pt-0.5">
                            {energeticsJSX}
                            {actionsJSX}
                            {menstruumJSX}
                          </div>
                        )}

                      </div>{/* end md:flex */}
                    </div>
                  );
                })}
              </div>
            )}

            {/* Mobile-only: summary below herbs */}
            {hasEntries && (
              <div className="md:hidden border-t border-green-100 dark:border-gray-700 pt-5">
                {summaryPanel}
              </div>
            )}
          </div>{/* end left column */}

          {/* Right column: summary (desktop only) */}
          {hasEntries && (
            <div className="hidden md:flex flex-col w-80 xl:w-96 shrink-0 border-l border-green-100 dark:border-gray-700 md:overflow-y-auto p-6 bg-green-50/20 dark:bg-gray-800/20 space-y-4 rounded-br-2xl">
              {summaryPanel}
            </div>
          )}
        </div>{/* end body */}
      </div>
    </div>
  );
}
