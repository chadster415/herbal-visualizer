'use client';

import { useState, useEffect, useCallback, useMemo } from 'react';
import { supabase } from '@/lib/supabase';
import { HERB_ALIAS_COLUMNS, searchHerbs } from '@/lib/herb-search';
import {
  PREPARATIONS, PREPARATION_LABELS, CUTS, ITEM_UNITS, DOSE_UNITS, DEFAULT_LEAD_DAYS,
  ITEM_COLUMNS, USAGE_COLUMNS,
  type Preparation, type Cut, type ItemUnit, type DoseUnit,
  type ItemRow, type LocationRow, type UsageRow, type InventoryMap, type ReorderInfo,
  buildLocationPaths, descendantIds, buildInventoryMap, computeReorder, defaultUnitFor, defaultDoseUnitFor,
  itemLabel, itemAmount, isItemInStock, toBase, formatAmount, formatShortDate, todayDateString,
  normalizeItem, normalizeUsage, SOON_WINDOW_DAYS,
} from '@/lib/inventory';
import { fetchAllRows } from '@/lib/fetch-all-rows';
import type { ReactNode } from 'react';
import { PrepIcon, HerbThumb } from '@/components/PrepIcon';

const HERB_IMAGES_BASE_URL = process.env.NEXT_PUBLIC_HERB_IMAGES_BASE_URL ?? '';

interface HerbRow {
  id: number;
  common_name: string;
  latin_name: string;
  plant_part: string | null;
  pinyin_name?: string | null;
  synonyms?: string[] | null;
  matchedAlias?: string;
}

interface BaseEntry { in_stock: boolean; notes: string }

interface InventoryViewProps {
  onInventoryChange?: (inventory: InventoryMap) => void;
  /** Prefill the herb search (from Search Everything); `n` makes repeat requests fire again. */
  searchRequest?: { term: string; n: number } | null;
}

type ViewKind = 'herbs' | 'items';
type SortKind = 'name' | 'qty-desc' | 'qty-asc';
type GroupKind = 'none' | 'location' | 'area' | 'preparation';

const inputCls = 'px-2 py-1 text-xs rounded border border-gray-300 bg-white focus:outline-none focus:ring-1 focus:ring-green-400';
const selectCls = 'px-2 py-1.5 text-sm rounded-lg border border-gray-300 bg-white focus:outline-none focus:ring-2 focus:ring-green-400';
const btnPrimary = 'px-2.5 py-1 text-xs rounded bg-green-600 text-white hover:bg-green-700 disabled:opacity-50';
const btnGhost = 'px-2.5 py-1 text-xs rounded border border-gray-300 text-gray-600 hover:bg-gray-100';
const btnDanger = 'px-2.5 py-1 text-xs rounded text-red-600 hover:bg-red-50';

// ─── Status chip ─────────────────────────────────────────────────────────────

function statusText(r: ReorderInfo): string {
  if (r.status === 'unknown') return 'Check units';
  if (r.status === 'overdue') return r.daysUntilStart === 0 ? 'Make more today' : `Make more now (${-r.daysUntilStart}d late)`;
  if (r.status === 'soon') return `Make more in ${r.daysUntilStart}d`;
  return `Start by ${formatShortDate(r.startByDate)}`;
}

function StatusChip({ info }: { info: ReorderInfo }) {
  const cls = {
    overdue: 'bg-red-100 text-red-700 border-red-200',
    soon: 'bg-amber-100 text-amber-800 border-amber-200',
    ok: 'bg-green-100 text-green-700 border-green-200',
    unknown: 'bg-gray-100 text-gray-600 border-gray-200',
  }[info.status];
  return <span className={`inline-block whitespace-nowrap text-[11px] px-1.5 py-0.5 rounded border ${cls}`}>{statusText(info)}</span>;
}

// ─── Item editor ─────────────────────────────────────────────────────────────

interface ItemDraft {
  preparation: Preparation;
  cut: Cut | null;
  quantity: string;
  unit: ItemUnit | '';
  location_id: number | null;
  notes: string;
}

function ItemEditor({
  initial, locationOptions, onSave, onCancel, onDelete, onCreateLocation,
}: {
  initial: ItemDraft;
  locationOptions: { id: number; path: string }[];
  onSave: (d: ItemDraft) => Promise<void>;
  onCancel: () => void;
  onDelete?: () => Promise<void>;
  onCreateLocation: (path: string) => Promise<number | null>;
}) {
  const [d, setD] = useState<ItemDraft>(initial);
  const [busy, setBusy] = useState(false);
  const [newLoc, setNewLoc] = useState<string | null>(null);

  const set = (patch: Partial<ItemDraft>) => setD((prev) => ({ ...prev, ...patch }));

  return (
    <div className="rounded-md border border-green-200 bg-white p-2 space-y-2" onClick={(e) => e.stopPropagation()}>
      <div className="flex flex-wrap gap-1.5 items-center">
        <select
          value={d.preparation}
          onChange={(e) => {
            const prep = e.target.value as Preparation;
            set({ preparation: prep, cut: prep === 'dried' ? d.cut : null, unit: d.unit || defaultUnitFor(prep) });
          }}
          className={inputCls}
        >
          {PREPARATIONS.map((p) => <option key={p} value={p}>{PREPARATION_LABELS[p]}</option>)}
        </select>
        {d.preparation === 'dried' && (
          <select value={d.cut ?? ''} onChange={(e) => set({ cut: (e.target.value || null) as Cut | null })} className={inputCls}>
            <option value="">cut / part...</option>
            {CUTS.map((c) => <option key={c} value={c}>{c}</option>)}
          </select>
        )}
        <input
          type="number" min={0} step="any" inputMode="decimal" placeholder="Qty"
          value={d.quantity} onChange={(e) => set({ quantity: e.target.value })}
          className={`${inputCls} w-20`}
        />
        <select value={d.unit} onChange={(e) => set({ unit: e.target.value as ItemUnit | '' })} className={inputCls}>
          <option value="">unit</option>
          {ITEM_UNITS.map((u) => <option key={u} value={u}>{u}</option>)}
        </select>
      </div>
      <div className="flex flex-wrap gap-1.5 items-center">
        {newLoc === null ? (
          <>
            <select
              value={d.location_id ?? ''}
              onChange={(e) => set({ location_id: e.target.value ? Number(e.target.value) : null })}
              className={`${inputCls} max-w-[16rem]`}
            >
              <option value="">No location</option>
              {locationOptions.map((l) => <option key={l.id} value={l.id}>{l.path}</option>)}
            </select>
            <button type="button" className="text-xs text-green-700 hover:underline" onClick={() => setNewLoc('')}>+ new location</button>
          </>
        ) : (
          <>
            <input
              autoFocus placeholder="kitchen/shelf/basket-a"
              value={newLoc} onChange={(e) => setNewLoc(e.target.value)}
              className={`${inputCls} w-56`}
            />
            <button
              type="button" className={btnPrimary} disabled={!newLoc.trim() || busy}
              onClick={async () => {
                setBusy(true);
                const id = await onCreateLocation(newLoc);
                setBusy(false);
                if (id !== null) { set({ location_id: id }); setNewLoc(null); }
              }}
            >Add</button>
            <button type="button" className={btnGhost} onClick={() => setNewLoc(null)}>Cancel</button>
          </>
        )}
      </div>
      <input
        placeholder="Item note (batch date, menstruum...)"
        value={d.notes} onChange={(e) => set({ notes: e.target.value })}
        className={`${inputCls} w-full`}
      />
      <div className="flex items-center gap-1.5">
        <button
          type="button" className={btnPrimary} disabled={busy}
          onClick={async () => { setBusy(true); await onSave(d); setBusy(false); }}
        >Save</button>
        <button type="button" className={btnGhost} onClick={onCancel}>Cancel</button>
        {onDelete && (
          <button
            type="button" className={`${btnDanger} ml-auto`} disabled={busy}
            onClick={async () => { if (confirm('Delete this item?')) { setBusy(true); await onDelete(); setBusy(false); } }}
          >Delete</button>
        )}
      </div>
    </div>
  );
}

// ─── Usage (reorder) editor ──────────────────────────────────────────────────

interface UsageDraft {
  dose_amount: string;
  dose_unit: DoseUnit;
  doses_per: string;
  period: 'day' | 'week';
  lead_time_days: string;
  counted_at: string;
}

function UsageEditor({
  herbId, preparation, existing, items, onSave, onCancel, onDelete,
}: {
  herbId: number;
  preparation: Preparation;
  existing?: UsageRow;
  items: ItemRow[];
  onSave: (d: UsageDraft) => Promise<void>;
  onCancel: () => void;
  onDelete?: () => Promise<void>;
}) {
  const [d, setD] = useState<UsageDraft>(() => existing
    ? {
        dose_amount: String(existing.dose_amount), dose_unit: existing.dose_unit, doses_per: String(existing.doses_per),
        period: existing.period, lead_time_days: existing.lead_time_days === null ? '' : String(existing.lead_time_days),
        counted_at: existing.counted_at,
      }
    : { dose_amount: '', dose_unit: defaultDoseUnitFor(preparation), doses_per: '1', period: 'day', lead_time_days: '', counted_at: todayDateString() });
  const [busy, setBusy] = useState(false);
  const set = (patch: Partial<UsageDraft>) => setD((prev) => ({ ...prev, ...patch }));

  const preview = useMemo(() => {
    const amt = Number(d.dose_amount);
    const per = Number(d.doses_per);
    if (!(amt > 0) || !(per > 0) || !d.counted_at) return null;
    return computeReorder({
      id: 0, herb_id: herbId, preparation, dose_amount: amt, dose_unit: d.dose_unit, doses_per: per, period: d.period,
      lead_time_days: d.lead_time_days === '' ? null : Number(d.lead_time_days), counted_at: d.counted_at,
    }, items);
  }, [d, herbId, preparation, items]);

  const valid = preview !== null;

  return (
    <div className="rounded-md border border-sky-200 bg-sky-50/50 p-2 space-y-2 text-xs" onClick={(e) => e.stopPropagation()}>
      <div className="font-medium text-sky-900">Usage of {PREPARATION_LABELS[preparation].toLowerCase()}</div>
      <div className="flex flex-wrap gap-1.5 items-center">
        <input type="number" min={0} step="any" placeholder="Dose" value={d.dose_amount}
          onChange={(e) => set({ dose_amount: e.target.value })} className={`${inputCls} w-16`} />
        <select value={d.dose_unit} onChange={(e) => set({ dose_unit: e.target.value as DoseUnit })} className={inputCls}>
          {DOSE_UNITS.map((u) => <option key={u} value={u}>{u}</option>)}
        </select>
        <span className="text-gray-500">x</span>
        <input type="number" min={0} step="any" value={d.doses_per}
          onChange={(e) => set({ doses_per: e.target.value })} className={`${inputCls} w-14`} />
        <span className="text-gray-500">per</span>
        <select value={d.period} onChange={(e) => set({ period: e.target.value as 'day' | 'week' })} className={inputCls}>
          <option value="day">day</option>
          <option value="week">week</option>
        </select>
      </div>
      <div className="flex flex-wrap gap-1.5 items-center">
        <label className="text-gray-600">Lead time</label>
        <input type="number" min={0} step={1} placeholder={String(DEFAULT_LEAD_DAYS[preparation])} value={d.lead_time_days}
          onChange={(e) => set({ lead_time_days: e.target.value })} className={`${inputCls} w-16`} />
        <span className="text-gray-500">days</span>
        <label className="text-gray-600 ml-2">Amounts counted on</label>
        <input type="date" value={d.counted_at} onChange={(e) => set({ counted_at: e.target.value })} className={inputCls} />
      </div>
      {preview && (
        <div className="text-gray-700">
          {preview.status === 'unknown'
            ? 'None of the items have an amount in a unit that converts to the dose unit.'
            : <>About {formatAmount(Math.round(preview.remaining * 10) / 10)} {d.dose_unit} left, runs out around {formatShortDate(preview.runOutDate)}. </>}
          {preview.status !== 'unknown' && <StatusChip info={preview} />}
          {preview.skippedItems > 0 && preview.status !== 'unknown' && (
            <span className="block text-gray-500 mt-0.5">{preview.skippedItems} item{preview.skippedItems === 1 ? '' : 's'} left out (no amount, or a unit that does not convert)</span>
          )}
        </div>
      )}
      <div className="flex items-center gap-1.5">
        <button type="button" className={btnPrimary} disabled={!valid || busy}
          onClick={async () => { setBusy(true); await onSave(d); setBusy(false); }}>Save</button>
        <button type="button" className={btnGhost} onClick={onCancel}>Cancel</button>
        {onDelete && (
          <button type="button" className={`${btnDanger} ml-auto`} disabled={busy}
            onClick={async () => { if (confirm('Stop tracking usage for this?')) { setBusy(true); await onDelete(); setBusy(false); } }}>
            Stop tracking
          </button>
        )}
      </div>
    </div>
  );
}

// ─── Location manager ────────────────────────────────────────────────────────

function LocationManager({
  locations, items, onClose, onAdd, onRename, onDelete,
}: {
  locations: LocationRow[];
  items: ItemRow[];
  onClose: () => void;
  onAdd: (name: string, parentId: number | null) => Promise<void>;
  onRename: (id: number, name: string) => Promise<void>;
  onDelete: (id: number) => Promise<void>;
}) {
  const [editing, setEditing] = useState<{ id: number; name: string } | null>(null);
  const [adding, setAdding] = useState<{ parentId: number | null; name: string } | null>(null);

  const children = useMemo(() => {
    const m = new Map<number | null, LocationRow[]>();
    for (const l of locations) {
      const list = m.get(l.parent_id) ?? [];
      list.push(l);
      m.set(l.parent_id, list);
    }
    for (const list of m.values()) list.sort((a, b) => a.name.localeCompare(b.name));
    return m;
  }, [locations]);

  const itemCount = useMemo(() => {
    const m = new Map<number, number>();
    for (const i of items) if (i.location_id !== null) m.set(i.location_id, (m.get(i.location_id) ?? 0) + 1);
    return m;
  }, [items]);

  const addRow = (parentId: number | null, depth: number) => adding && adding.parentId === parentId && (
    <div className="flex gap-1.5 items-center py-1" style={{ paddingLeft: depth * 18 }}>
      <input autoFocus value={adding.name} placeholder="Name" onChange={(e) => setAdding({ ...adding, name: e.target.value })}
        onKeyDown={async (e) => { if (e.key === 'Enter' && adding.name.trim()) { await onAdd(adding.name, parentId); setAdding(null); } }}
        className={`${inputCls} w-48`} />
      <button className={btnPrimary} disabled={!adding.name.trim()} onClick={async () => { await onAdd(adding.name, parentId); setAdding(null); }}>Add</button>
      <button className={btnGhost} onClick={() => setAdding(null)}>Cancel</button>
    </div>
  );

  const renderNode = (l: LocationRow, depth: number): ReactNode => {
    const kids = children.get(l.id) ?? [];
    const count = itemCount.get(l.id) ?? 0;
    return (
      <div key={l.id}>
        <div className="group flex items-center gap-2 py-1 border-b border-gray-50 text-sm" style={{ paddingLeft: depth * 18 }}>
          {editing?.id === l.id ? (
            <>
              <input autoFocus value={editing.name} onChange={(e) => setEditing({ ...editing, name: e.target.value })}
                onKeyDown={async (e) => { if (e.key === 'Enter' && editing.name.trim()) { await onRename(l.id, editing.name); setEditing(null); } }}
                className={`${inputCls} w-48`} />
              <button className={btnPrimary} disabled={!editing.name.trim()} onClick={async () => { await onRename(l.id, editing.name); setEditing(null); }}>Save</button>
              <button className={btnGhost} onClick={() => setEditing(null)}>Cancel</button>
            </>
          ) : (
            <>
              <span className="text-gray-800">{l.name}</span>
              {count > 0 && <span className="text-xs text-gray-400">{count} item{count === 1 ? '' : 's'}</span>}
              <span className="ml-auto flex gap-1 opacity-60 group-hover:opacity-100">
                <button className="text-xs text-green-700 hover:underline" onClick={() => setAdding({ parentId: l.id, name: '' })}>+ inside</button>
                <button className="text-xs text-gray-600 hover:underline" onClick={() => setEditing({ id: l.id, name: l.name })}>rename</button>
                <button
                  className="text-xs text-red-600 hover:underline disabled:text-gray-300 disabled:no-underline"
                  disabled={kids.length > 0}
                  title={kids.length > 0 ? 'Delete or move what is inside first' : undefined}
                  onClick={async () => {
                    if (confirm(count > 0 ? `Delete "${l.name}"? Its ${count} item${count === 1 ? '' : 's'} will have no location.` : `Delete "${l.name}"?`)) await onDelete(l.id);
                  }}
                >delete</button>
              </span>
            </>
          )}
        </div>
        {kids.map((k) => renderNode(k, depth + 1))}
        {addRow(l.id, depth + 1)}
      </div>
    );
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/30 flex items-start justify-center p-4 overflow-y-auto" onClick={onClose}>
      <div className="bg-white rounded-xl shadow-xl w-full max-w-lg mt-12 p-5" onClick={(e) => e.stopPropagation()}>
        <div className="flex items-center justify-between mb-3">
          <h3 className="text-lg font-semibold text-green-800">Locations</h3>
          <button className={btnGhost} onClick={onClose}>Done</button>
        </div>
        <p className="text-xs text-gray-500 mb-3">Locations can sit inside each other, for example kitchen, then cube-shelf, then basket-a.</p>
        <div className="max-h-[60vh] overflow-y-auto">
          {(children.get(null) ?? []).map((l) => renderNode(l, 0))}
          {addRow(null, 0)}
          {locations.length === 0 && !adding && <p className="text-sm text-gray-400 py-4 text-center">No locations yet.</p>}
        </div>
        {!adding && (
          <button className="mt-3 text-sm text-green-700 hover:underline" onClick={() => setAdding({ parentId: null, name: '' })}>+ Add top-level location</button>
        )}
      </div>
    </div>
  );
}

// ─── Main view ───────────────────────────────────────────────────────────────

type EditTarget =
  | { kind: 'item'; id: number }
  | { kind: 'new-item'; herbId: number }
  | { kind: 'usage'; herbId: number; preparation: Preparation };

export function InventoryView({ onInventoryChange, searchRequest }: InventoryViewProps) {
  const [herbs, setHerbs] = useState<HerbRow[]>([]);
  const [base, setBase] = useState<Map<number, BaseEntry>>(new Map());
  const [items, setItems] = useState<ItemRow[]>([]);
  const [locations, setLocations] = useState<LocationRow[]>([]);
  const [usage, setUsage] = useState<UsageRow[]>([]);
  const [thumbs, setThumbs] = useState<Map<number, string>>(new Map());
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [savingHerbs, setSavingHerbs] = useState<Set<number>>(new Set());
  const [savedHerbs, setSavedHerbs] = useState<Set<number>>(new Set());
  const [userId, setUserId] = useState<string | null>(null);

  const [searchTerm, setSearchTerm] = useState(searchRequest?.term ?? '');
  useEffect(() => { if (searchRequest) setSearchTerm(searchRequest.term); }, [searchRequest]);
  const [view, setView] = useState<ViewKind>('herbs');
  const [inStockOnly, setInStockOnly] = useState(false);
  const [prepFilter, setPrepFilter] = useState<Preparation | ''>('');
  const [locationFilter, setLocationFilter] = useState<number | ''>('');
  const [sort, setSort] = useState<SortKind>('name');
  const [group, setGroup] = useState<GroupKind>('location');
  const [editing, setEditing] = useState<EditTarget | null>(null);
  const [showLocations, setShowLocations] = useState(false);
  const [showAllTracked, setShowAllTracked] = useState(false);
  const [focusHerbId, setFocusHerbId] = useState<number | null>(null);

  // After jumping to a herb's card: scroll it into view, then fade the highlight
  useEffect(() => {
    if (focusHerbId === null || view !== 'herbs') return;
    const raf = requestAnimationFrame(() => {
      document.getElementById(`inv-herb-${focusHerbId}`)?.scrollIntoView({ behavior: 'smooth', block: 'center' });
    });
    const t = setTimeout(() => setFocusHerbId(null), 2500);
    return () => { cancelAnimationFrame(raf); clearTimeout(t); };
  }, [focusHerbId, view]);

  useEffect(() => {
    async function load() {
      try {
        const [{ data: { session } }, { data: herbData }, invData, itemData, locData, usageData] = await Promise.all([
          supabase.auth.getSession(),
          supabase.from('herbs').select(`id, common_name, latin_name, plant_part, ${HERB_ALIAS_COLUMNS}`).order('common_name'),
          fetchAllRows<{ herb_id: number; in_stock: boolean; notes: string | null }>('user_inventory', 'herb_id, in_stock, notes'),
          fetchAllRows<ItemRow>('user_inventory_items', ITEM_COLUMNS),
          fetchAllRows<LocationRow>('user_locations', 'id, parent_id, name'),
          fetchAllRows<UsageRow>('user_inventory_usage', USAGE_COLUMNS),
        ]);
        setUserId(session?.user.id ?? null);
        if (herbData) setHerbs(herbData);
        setBase(new Map(invData.map((r) => [r.herb_id, { in_stock: r.in_stock, notes: r.notes ?? '' }])));
        setItems(itemData.map(normalizeItem));
        setLocations(locData);
        setUsage(usageData.map(normalizeUsage));
      } catch (e) {
        setError(e instanceof Error ? e.message : String(e));
      }
      setLoading(false);
    }
    load();

    // First uploaded image per herb, for card thumbnails (not needed to render the page)
    supabase.from('herb_images').select('herb_id, image_key, thumbnail_key').order('created_at', { ascending: true })
      .then(({ data }) => {
        const m = new Map<number, string>();
        for (const r of (data ?? []) as { herb_id: number; image_key: string; thumbnail_key: string | null }[]) {
          if (!m.has(r.herb_id)) m.set(r.herb_id, `${HERB_IMAGES_BASE_URL}/${r.thumbnail_key ?? r.image_key}`);
        }
        setThumbs(m);
      });
  }, []);

  // Keep the rest of the app (tooltips, My Stock) in sync
  useEffect(() => {
    if (loading) return;
    onInventoryChange?.(buildInventoryMap(
      [...base].map(([herb_id, b]) => ({ herb_id, ...b })), items, locations,
    ));
  }, [base, items, locations, loading, onInventoryChange]);

  const paths = useMemo(() => buildLocationPaths(locations), [locations]);
  const locationOptions = useMemo(
    () => [...paths].map(([id, path]) => ({ id, path })).sort((a, b) => a.path.localeCompare(b.path)),
    [paths],
  );
  const herbById = useMemo(() => new Map(herbs.map((h) => [h.id, h])), [herbs]);
  const itemsByHerb = useMemo(() => {
    const m = new Map<number, ItemRow[]>();
    for (const i of items) {
      const list = m.get(i.herb_id) ?? [];
      list.push(i);
      m.set(i.herb_id, list);
    }
    for (const list of m.values()) list.sort((a, b) => a.preparation.localeCompare(b.preparation) || (b.quantity ?? 0) - (a.quantity ?? 0));
    return m;
  }, [items]);
  const usageByKey = useMemo(() => new Map(usage.map((u) => [`${u.herb_id}:${u.preparation}`, u])), [usage]);
  const reorderByKey = useMemo(() => {
    const m = new Map<string, ReorderInfo>();
    for (const u of usage) m.set(`${u.herb_id}:${u.preparation}`, computeReorder(u, itemsByHerb.get(u.herb_id) ?? []));
    return m;
  }, [usage, itemsByHerb]);

  const fail = (msg: string) => { setError(msg); return null; };

  // ── Herb-level flag + notes
  const upsertBase = useCallback(async (herbId: number, patch: Partial<BaseEntry>) => {
    if (!userId) return;
    const current = base.get(herbId) ?? { in_stock: false, notes: '' };
    const next = { ...current, ...patch };
    setBase((prev) => new Map(prev).set(herbId, next));
    setSavingHerbs((prev) => new Set(prev).add(herbId));
    const { error: err } = await supabase.from('user_inventory').upsert(
      { user_id: userId, herb_id: herbId, in_stock: next.in_stock, notes: next.notes, updated_at: new Date().toISOString() },
      { onConflict: 'user_id,herb_id' },
    );
    if (err) setError(err.message);
    setSavingHerbs((prev) => { const s = new Set(prev); s.delete(herbId); return s; });
    setSavedHerbs((prev) => new Set(prev).add(herbId));
    setTimeout(() => setSavedHerbs((prev) => { const s = new Set(prev); s.delete(herbId); return s; }), 1500);
  }, [userId, base]);

  // ── Locations
  const createLocationPath = useCallback(async (path: string): Promise<number | null> => {
    if (!userId) return null;
    const segs = path.split('/').map((s) => s.trim()).filter(Boolean);
    if (segs.length === 0) return null;
    let parent: number | null = null;
    const added: LocationRow[] = [];
    const all = [...locations];
    for (const seg of segs) {
      const found = all.find((l) => l.parent_id === parent && l.name === seg);
      if (found) { parent = found.id; continue; }
      const res: { data: LocationRow | null; error: { message: string } | null } = await supabase.from('user_locations')
        .insert({ user_id: userId, parent_id: parent, name: seg }).select('id, parent_id, name').single();
      if (res.error || !res.data) return fail(res.error?.message ?? 'Could not add location');
      added.push(res.data);
      all.push(res.data);
      parent = res.data.id;
    }
    if (added.length) setLocations((prev) => [...prev, ...added]);
    return parent;
  }, [userId, locations]);

  const addLocation = async (name: string, parentId: number | null) => {
    if (!userId) return;
    const { data, error: err } = await supabase.from('user_locations')
      .insert({ user_id: userId, parent_id: parentId, name: name.trim().replace(/\//g, '-') }).select('id, parent_id, name').single();
    if (err || !data) { setError(err?.message ?? 'Could not add location'); return; }
    setLocations((prev) => [...prev, data as LocationRow]);
  };
  const renameLocation = async (id: number, name: string) => {
    const clean = name.trim().replace(/\//g, '-');
    const { error: err } = await supabase.from('user_locations').update({ name: clean }).eq('id', id);
    if (err) { setError(err.message); return; }
    setLocations((prev) => prev.map((l) => (l.id === id ? { ...l, name: clean } : l)));
  };
  const deleteLocation = async (id: number) => {
    const { error: err } = await supabase.from('user_locations').delete().eq('id', id);
    if (err) { setError(err.message); return; }
    setLocations((prev) => prev.filter((l) => l.id !== id));
    setItems((prev) => prev.map((i) => (i.location_id === id ? { ...i, location_id: null } : i)));
    if (locationFilter === id) setLocationFilter('');
  };

  // ── Items
  const saveItem = async (herbId: number, d: ItemDraft, existing?: ItemRow) => {
    if (!userId) return;
    const qty = d.quantity.trim() === '' ? null : Number(d.quantity);
    if (qty !== null && (!Number.isFinite(qty) || qty < 0)) { setError('Quantity must be a positive number.'); return; }
    const payload = {
      user_id: userId, herb_id: herbId, preparation: d.preparation,
      cut: d.preparation === 'dried' ? d.cut : null, quantity: qty, unit: d.unit || null,
      location_id: d.location_id, notes: d.notes.trim(), updated_at: new Date().toISOString(),
    };
    const q = existing
      ? supabase.from('user_inventory_items').update(payload).eq('id', existing.id).select(ITEM_COLUMNS).single()
      : supabase.from('user_inventory_items').insert(payload).select(ITEM_COLUMNS).single();
    const { data, error: err } = await q;
    if (err || !data) { setError(err?.message ?? 'Could not save item'); return; }
    const row = normalizeItem(data as unknown as ItemRow);
    setItems((prev) => existing ? prev.map((i) => (i.id === row.id ? row : i)) : [...prev, row]);
    setEditing(null);

    // A new item means the herb is in stock
    if (!existing && !base.get(herbId)?.in_stock) await upsertBase(herbId, { in_stock: true });

    // Editing an amount counts as a recount for that herb + preparation's usage tracker
    const amountChanged = !existing || existing.quantity !== row.quantity || existing.unit !== row.unit;
    const tracker = usageByKey.get(`${herbId}:${row.preparation}`);
    if (amountChanged && tracker && tracker.counted_at !== todayDateString()) {
      const today = todayDateString();
      const { error: uerr } = await supabase.from('user_inventory_usage').update({ counted_at: today, updated_at: new Date().toISOString() }).eq('id', tracker.id);
      if (!uerr) setUsage((prev) => prev.map((u) => (u.id === tracker.id ? { ...u, counted_at: today } : u)));
    }
  };

  const deleteItem = async (id: number) => {
    const { error: err } = await supabase.from('user_inventory_items').delete().eq('id', id);
    if (err) { setError(err.message); return; }
    setItems((prev) => prev.filter((i) => i.id !== id));
    setEditing(null);
  };

  // ── Usage trackers
  const saveUsage = async (herbId: number, preparation: Preparation, d: UsageDraft) => {
    if (!userId) return;
    const payload = {
      user_id: userId, herb_id: herbId, preparation,
      dose_amount: Number(d.dose_amount), dose_unit: d.dose_unit, doses_per: Number(d.doses_per), period: d.period,
      lead_time_days: d.lead_time_days === '' ? null : Math.max(0, Math.round(Number(d.lead_time_days))),
      counted_at: d.counted_at, updated_at: new Date().toISOString(),
    };
    const { data, error: err } = await supabase.from('user_inventory_usage')
      .upsert(payload, { onConflict: 'user_id,herb_id,preparation' }).select(USAGE_COLUMNS).single();
    if (err || !data) { setError(err?.message ?? 'Could not save usage'); return; }
    const row = normalizeUsage(data as unknown as UsageRow);
    setUsage((prev) => [...prev.filter((u) => u.id !== row.id), row]);
    setEditing(null);
  };
  const deleteUsage = async (id: number) => {
    const { error: err } = await supabase.from('user_inventory_usage').delete().eq('id', id);
    if (err) { setError(err.message); return; }
    setUsage((prev) => prev.filter((u) => u.id !== id));
    setEditing(null);
  };

  // ── Filtering
  const locationFilterSet = useMemo(
    () => (locationFilter === '' ? null : descendantIds(locations, locationFilter)),
    [locationFilter, locations],
  );
  const itemPasses = useCallback((i: ItemRow) => {
    if (inStockOnly && !isItemInStock(i)) return false;
    if (prepFilter && i.preparation !== prepFilter) return false;
    if (locationFilterSet && (i.location_id === null || !locationFilterSet.has(i.location_id))) return false;
    return true;
  }, [inStockOnly, prepFilter, locationFilterSet]);
  const itemFilterActive = !!prepFilter || !!locationFilterSet;

  const searched = useMemo(() => searchHerbs(herbs, searchTerm), [herbs, searchTerm]);

  const visibleHerbs = useMemo(() => searched.filter((h) => {
    const its = (itemsByHerb.get(h.id) ?? []).filter(itemPasses);
    if (itemFilterActive && its.length === 0) return false;
    if (inStockOnly && !(base.get(h.id)?.in_stock || its.length > 0)) return false;
    return true;
  }), [searched, itemsByHerb, itemPasses, itemFilterActive, inStockOnly, base]);

  const visibleItems = useMemo(() => {
    const allowed = new Set(searched.map((h) => h.id));
    const list = items.filter((i) => allowed.has(i.herb_id) && itemPasses(i));
    const name = (i: ItemRow) => herbById.get(i.herb_id)?.common_name ?? '';
    const familyRank = { volume: 0, weight: 1, count: 2 } as const;
    list.sort((a, b) => {
      if (sort !== 'name') {
        const ba = a.quantity !== null && a.unit ? toBase(a.quantity, a.unit) : null;
        const bb = b.quantity !== null && b.unit ? toBase(b.quantity, b.unit) : null;
        if (ba && !bb) return -1;
        if (!ba && bb) return 1;
        if (ba && bb) {
          if (ba.family !== bb.family) return familyRank[ba.family] - familyRank[bb.family];
          if (ba.value !== bb.value) return sort === 'qty-desc' ? bb.value - ba.value : ba.value - bb.value;
        }
      }
      return name(a).localeCompare(name(b)) || a.preparation.localeCompare(b.preparation);
    });
    return list;
  }, [items, searched, itemPasses, herbById, sort]);

  const groupedItems = useMemo(() => {
    if (group === 'none') return [{ key: 'all', label: '', items: visibleItems }];
    const groups = new Map<string, ItemRow[]>();
    for (const i of visibleItems) {
      let key: string;
      if (group === 'preparation') key = PREPARATION_LABELS[i.preparation];
      else if (i.location_id === null) key = '';
      else {
        const p = paths.get(i.location_id) ?? '';
        key = group === 'area' ? p.split('/')[0] : p;
      }
      const list = groups.get(key) ?? [];
      list.push(i);
      groups.set(key, list);
    }
    return [...groups].sort(([a], [b]) => (a === '' ? 1 : b === '' ? -1 : a.localeCompare(b)))
      .map(([key, its]) => ({ key: key || '__none', label: key || 'No location', items: its }));
  }, [visibleItems, group, paths]);

  const trackedRows = useMemo(() => usage
    .map((u) => ({ u, info: reorderByKey.get(`${u.herb_id}:${u.preparation}`)!, herb: herbById.get(u.herb_id) }))
    .filter((r) => r.info && r.herb)
    .sort((a, b) => {
      const rank = { overdue: 0, soon: 1, unknown: 2, ok: 3 } as const;
      return rank[a.info.status] - rank[b.info.status] || a.info.daysUntilStart - b.info.daysUntilStart;
    }), [usage, reorderByKey, herbById]);
  const dueRows = trackedRows.filter((r) => r.info.status === 'overdue' || r.info.status === 'soon' || r.info.status === 'unknown');

  /** Switch to the herb cards and scroll to this one, clearing filters only if they would hide it */
  const goToCard = (herbId: number) => {
    if (!visibleHerbs.some((h) => h.id === herbId)) {
      setSearchTerm('');
      setPrepFilter('');
      setLocationFilter('');
      setInStockOnly(false);
    }
    setView('herbs');
    setFocusHerbId(herbId);
  };

  const inStockCount = useMemo(() => {
    const ids = new Set<number>();
    for (const [id, b] of base) if (b.in_stock) ids.add(id);
    for (const i of items) if (isItemInStock(i)) ids.add(i.herb_id);
    return ids.size;
  }, [base, items]);

  // ── Render helpers
  const draftFrom = (i: ItemRow): ItemDraft => ({
    preparation: i.preparation, cut: i.cut, quantity: i.quantity === null ? '' : String(i.quantity),
    unit: i.unit ?? '', location_id: i.location_id, notes: i.notes,
  });

  const renderItemEditor = (herbId: number, item?: ItemRow) => (
    <ItemEditor
      initial={item ? draftFrom(item) : {
        preparation: prepFilter || 'tincture', cut: null, quantity: '', unit: defaultUnitFor(prepFilter || 'tincture'),
        location_id: locationFilter === '' ? null : locationFilter, notes: '',
      }}
      locationOptions={locationOptions}
      onSave={(d) => saveItem(herbId, d, item)}
      onCancel={() => setEditing(null)}
      onDelete={item ? () => deleteItem(item.id) : undefined}
      onCreateLocation={createLocationPath}
    />
  );

  const renderUsageEditor = (herbId: number, preparation: Preparation) => {
    const existing = usageByKey.get(`${herbId}:${preparation}`);
    return (
      <UsageEditor
        herbId={herbId} preparation={preparation} existing={existing} items={itemsByHerb.get(herbId) ?? []}
        onSave={(d) => saveUsage(herbId, preparation, d)}
        onCancel={() => setEditing(null)}
        onDelete={existing ? () => deleteUsage(existing.id) : undefined}
      />
    );
  };

  const isEditingItem = (id: number) => editing?.kind === 'item' && editing.id === id;
  const isEditingUsage = (herbId: number, prep: Preparation) => editing?.kind === 'usage' && editing.herbId === herbId && editing.preparation === prep;

  if (loading) {
    return (
      <div className="bg-white rounded-2xl shadow-sm border border-green-100 p-6 pb-12 max-w-7xl mx-auto flex flex-col items-center justify-center py-24 gap-4">
        <style>{`@keyframes inv-spin { to { transform: rotate(360deg); } }`}</style>
        <div style={{ width: 36, height: 36, borderRadius: '50%', border: '4px solid #d1fae5', borderTopColor: '#10b981', animation: 'inv-spin 0.8s linear infinite' }} />
        <span className="text-gray-400 text-sm">Loading herbs…</span>
      </div>
    );
  }

  const reorderList = showAllTracked ? trackedRows : dueRows;

  return (
    <div className="bg-white rounded-2xl shadow-sm border border-green-100 p-6 pb-12 max-w-7xl mx-auto">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-5 pt-2">
        <div>
          <h2 className="text-2xl font-bold text-green-800">My Herb Inventory</h2>
          <p className="text-sm text-gray-500 mt-0.5">
            {inStockCount} of {herbs.length} herbs in stock · {items.length} items · {locations.length} locations
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button onClick={() => setShowLocations(true)} className="px-3 py-1.5 text-sm rounded-lg border border-green-300 text-green-800 hover:bg-green-50">
            Manage locations
          </button>
          <p className="text-xs text-gray-400 italic">✓ Changes save automatically</p>
        </div>
      </div>

      {error && (
        <div className="mb-4 rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700 flex justify-between gap-3">
          <span>{error}</span>
          <button className="text-red-500 hover:text-red-700" onClick={() => setError(null)}>dismiss</button>
        </div>
      )}

      {/* Make more */}
      {trackedRows.length > 0 && (
        <div className="mb-5 rounded-xl border border-amber-200 bg-amber-50/50 p-4">
          <div className="flex items-center justify-between gap-3 mb-2">
            <h3 className="font-semibold text-amber-900">
              Make more {dueRows.length > 0 ? `(${dueRows.filter((r) => r.info.status !== 'unknown').length} due)` : ''}
            </h3>
            <button className="text-xs text-amber-800 hover:underline" onClick={() => setShowAllTracked((v) => !v)}>
              {showAllTracked ? 'Show only due' : `Show all ${trackedRows.length} tracked`}
            </button>
          </div>
          {reorderList.length === 0 ? (
            <p className="text-sm text-gray-500">Nothing due within {SOON_WINDOW_DAYS} days. Everything tracked is on schedule.</p>
          ) : (
            <ul className="divide-y divide-amber-100">
              {reorderList.map(({ u, info, herb }) => (
                <li key={u.id} className="py-1.5">
                  <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
                    <button
                      className="font-medium text-gray-900 hover:text-green-700 hover:underline"
                      onClick={() => goToCard(u.herb_id)}
                    >
                      {herb!.common_name} <span className="font-normal text-gray-500">{PREPARATION_LABELS[u.preparation].toLowerCase()}</span>
                    </button>
                    <StatusChip info={info} />
                    {info.status !== 'unknown' && (
                      <span className="text-xs text-gray-600">
                        ~{formatAmount(Math.round(info.remaining * 10) / 10)} {u.dose_unit} left at {formatAmount(Math.round(info.perDay * 100) / 100)} {u.dose_unit}/day
                        {' · '}runs out {formatShortDate(info.runOutDate)} · {info.leadDays}d lead time
                      </span>
                    )}
                    <button className="text-xs text-sky-700 hover:underline ml-auto" onClick={() => setEditing({ kind: 'usage', herbId: u.herb_id, preparation: u.preparation })}>
                      edit
                    </button>
                  </div>
                  {isEditingUsage(u.herb_id, u.preparation) && <div className="mt-2">{renderUsageEditor(u.herb_id, u.preparation)}</div>}
                </li>
              ))}
            </ul>
          )}
        </div>
      )}

      {/* Toolbar */}
      <div className="flex flex-wrap items-center gap-2 mb-5">
        <input
          type="text" placeholder="Search herbs…" value={searchTerm} onChange={(e) => setSearchTerm(e.target.value)}
          className="w-full sm:w-60 px-3 py-1.5 rounded-lg border border-gray-300 text-sm focus:outline-none focus:ring-2 focus:ring-green-400"
        />
        <div className="inline-flex rounded-lg border border-gray-300 overflow-hidden text-sm">
          {(['herbs', 'items'] as const).map((v) => (
            <button key={v} onClick={() => setView(v)}
              className={`px-3 py-1.5 ${view === v ? 'bg-green-600 text-white' : 'bg-white text-gray-700 hover:bg-gray-50'}`}>
              {v === 'herbs' ? 'By herb' : 'By item'}
            </button>
          ))}
        </div>
        <label className="flex items-center gap-1.5 text-sm text-gray-700 cursor-pointer select-none px-1">
          <input type="checkbox" checked={inStockOnly} onChange={(e) => setInStockOnly(e.target.checked)} className="h-4 w-4 rounded border-gray-300 text-green-600" />
          In stock only
        </label>
        <select value={prepFilter} onChange={(e) => setPrepFilter(e.target.value as Preparation | '')} className={selectCls}>
          <option value="">All preparations</option>
          {PREPARATIONS.map((p) => <option key={p} value={p}>{PREPARATION_LABELS[p]}</option>)}
        </select>
        <select value={locationFilter} onChange={(e) => setLocationFilter(e.target.value ? Number(e.target.value) : '')} className={`${selectCls} max-w-[15rem]`}>
          <option value="">All locations</option>
          {locationOptions.map((l) => <option key={l.id} value={l.id}>{l.path}</option>)}
        </select>
        {view === 'items' && (
          <>
            <select value={sort} onChange={(e) => setSort(e.target.value as SortKind)} className={selectCls}>
              <option value="name">Sort: name</option>
              <option value="qty-desc">Sort: most first</option>
              <option value="qty-asc">Sort: least first</option>
            </select>
            <select value={group} onChange={(e) => setGroup(e.target.value as GroupKind)} className={selectCls}>
              <option value="none">No grouping</option>
              <option value="location">Group: location</option>
              <option value="area">Group: area (top level)</option>
              <option value="preparation">Group: preparation</option>
            </select>
          </>
        )}
      </div>

      {view === 'herbs' ? (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-3 items-start">
            {visibleHerbs.map((herb) => {
              const entry = base.get(herb.id);
              const herbItems = (itemsByHerb.get(herb.id) ?? []).filter(itemPasses);
              const inStock = !!entry?.in_stock || herbItems.some(isItemInStock);
              const isSaving = savingHerbs.has(herb.id);
              const isSaved = !isSaving && savedHerbs.has(herb.id);
              const preps = [...new Set((itemsByHerb.get(herb.id) ?? []).map((i) => i.preparation))];
              const trackers = usage.filter((u) => u.herb_id === herb.id);
              const untrackedPreps = preps.filter((p) => !usageByKey.has(`${herb.id}:${p}`));

              return (
                <div
                  key={herb.id}
                  id={`inv-herb-${herb.id}`}
                  className={`rounded-lg border p-3 transition-all duration-500 scroll-mt-24 ${inStock ? 'bg-green-50 border-green-300' : 'bg-gray-50 border-gray-200'} ${focusHerbId === herb.id ? 'ring-4 ring-amber-300' : ''}`}
                >
                  <div className="flex items-start gap-2">
                    <input
                      type="checkbox" checked={!!entry?.in_stock}
                      onChange={(e) => upsertBase(herb.id, { in_stock: e.target.checked })}
                      className="mt-1 h-4 w-4 rounded border-gray-300 text-green-600 focus:ring-green-500 cursor-pointer shrink-0"
                    />
                    <HerbThumb url={thumbs.get(herb.id)} />
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2">
                        <div className="min-w-0">
                          <span className="font-semibold text-gray-900 text-sm">
                            {herb.common_name}
                            {herb.plant_part && <span className="font-normal text-gray-500"> ({herb.plant_part})</span>}
                          </span>
                          <span className="block text-xs italic text-gray-500 truncate">{herb.latin_name}</span>
                          {herb.matchedAlias && <span className="block text-xs text-amber-600 truncate">aka {herb.matchedAlias}</span>}
                        </div>
                        {isSaving && <span className="text-[10px] text-gray-400 italic shrink-0 mt-0.5">saving…</span>}
                        {isSaved && <span className="text-[10px] text-green-600 shrink-0 mt-0.5">saved ✓</span>}
                      </div>
                    </div>
                  </div>

                  {/* Items */}
                  <div className="mt-2 ml-6 space-y-1">
                    {herbItems.map((i) => isEditingItem(i.id) ? (
                      <div key={i.id}>{renderItemEditor(herb.id, i)}</div>
                    ) : (
                      <button
                        key={i.id}
                        onClick={() => setEditing({ kind: 'item', id: i.id })}
                        className={`w-full text-left flex items-center gap-2 text-xs rounded px-1.5 py-0.5 hover:bg-white ${isItemInStock(i) ? 'text-gray-800' : 'text-gray-400 line-through opacity-60'}`}
                        title="Click to edit"
                      >
                        <span className="tabular-nums font-medium w-14 shrink-0 text-right">{itemAmount(i) || '?'}</span>
                        <span className="shrink-0 inline-flex items-center gap-1"><PrepIcon preparation={i.preparation} />{itemLabel(i).toLowerCase()}</span>
                        <span className="text-gray-400 truncate">{i.location_id !== null ? paths.get(i.location_id) : ''}</span>
                      </button>
                    ))}
                    {editing?.kind === 'new-item' && editing.herbId === herb.id ? (
                      renderItemEditor(herb.id)
                    ) : (
                      <button onClick={() => setEditing({ kind: 'new-item', herbId: herb.id })} className="text-xs text-green-700 hover:underline px-1.5">
                        + Add item
                      </button>
                    )}
                  </div>

                  {/* Usage tracking */}
                  {(trackers.length > 0 || untrackedPreps.length > 0) && (
                    <div className="mt-2 ml-6 space-y-1">
                      {trackers.map((u) => {
                        const info = reorderByKey.get(`${herb.id}:${u.preparation}`)!;
                        return isEditingUsage(herb.id, u.preparation) ? (
                          <div key={u.id}>{renderUsageEditor(herb.id, u.preparation)}</div>
                        ) : (
                          <button key={u.id} onClick={() => setEditing({ kind: 'usage', herbId: herb.id, preparation: u.preparation })}
                            className="w-full text-left flex flex-wrap items-center gap-1.5 text-xs px-1.5 py-0.5 rounded hover:bg-white">
                            <span className="text-sky-800">
                              {PREPARATION_LABELS[u.preparation]}: {formatAmount(u.dose_amount)} {u.dose_unit} x{formatAmount(u.doses_per)}/{u.period}
                            </span>
                            {info.status !== 'unknown' && (
                              <span className="text-gray-500">~{formatAmount(Math.round(info.remaining * 10) / 10)} {u.dose_unit} left</span>
                            )}
                            <StatusChip info={info} />
                          </button>
                        );
                      })}
                      {editing?.kind === 'usage' && editing.herbId === herb.id && !usageByKey.has(`${herb.id}:${editing.preparation}`)
                        ? renderUsageEditor(herb.id, editing.preparation)
                        : untrackedPreps.length > 0 && (
                          <div className="flex flex-wrap gap-x-2 px-1.5 text-xs text-gray-500">
                            <span>Track usage:</span>
                            {untrackedPreps.map((p) => (
                              <button key={p} className="text-sky-700 hover:underline" onClick={() => setEditing({ kind: 'usage', herbId: herb.id, preparation: p })}>
                                {PREPARATION_LABELS[p].toLowerCase()}
                              </button>
                            ))}
                          </div>
                        )}
                    </div>
                  )}

                  {/* Free-text notes */}
                  <div className="mt-2 ml-6">
                    <textarea
                      key={`${herb.id}:${entry?.notes ?? ''}`}
                      defaultValue={entry?.notes ?? ''}
                      placeholder="Notes…"
                      rows={1}
                      onBlur={(e) => { if ((entry?.notes ?? '') !== e.target.value) upsertBase(herb.id, { notes: e.target.value }); }}
                      className="w-full px-2 py-1 text-xs rounded border border-gray-200 focus:outline-none focus:ring-1 focus:ring-green-400 bg-white resize-y min-h-[28px] placeholder:text-gray-300"
                    />
                  </div>
                </div>
              );
            })}
          </div>
          {visibleHerbs.length === 0 && <p className="text-center text-gray-400 text-sm py-12">No herbs match.</p>}
        </>
      ) : (
        <>
          {groupedItems.map((g) => (
            <div key={g.key} className="mb-5">
              {g.label && (
                <h3 className="text-sm font-semibold text-green-800 border-b border-green-100 pb-1 mb-1 flex justify-between">
                  <span>{g.label}</span>
                  <span className="font-normal text-gray-400">{g.items.length}</span>
                </h3>
              )}
              <div className="divide-y divide-gray-100">
                {g.items.map((i) => {
                  const herb = herbById.get(i.herb_id);
                  const info = reorderByKey.get(`${i.herb_id}:${i.preparation}`);
                  return (
                    <div key={i.id}>
                      <div
                        role="button"
                        tabIndex={0}
                        title="Click to edit"
                        onClick={() => setEditing(isEditingItem(i.id) ? null : { kind: 'item', id: i.id })}
                        onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); setEditing(isEditingItem(i.id) ? null : { kind: 'item', id: i.id }); } }}
                        className={`cursor-pointer w-full text-left grid grid-cols-[5.5rem_1fr] sm:grid-cols-[5.5rem_12rem_10rem_1fr_auto] gap-x-3 items-baseline text-sm py-1.5 px-1 hover:bg-green-50 ${isItemInStock(i) ? '' : 'text-gray-400 line-through'}`}
                      >
                        <span className="tabular-nums font-medium text-right">{itemAmount(i) || '?'}</span>
                        <span className="truncate">
                          <button
                            type="button"
                            title="Go to this herb's card"
                            onClick={(e) => { e.stopPropagation(); goToCard(i.herb_id); }}
                            className="font-medium text-gray-900 hover:text-green-700 hover:underline text-left"
                          >
                            {herb?.common_name ?? `herb #${i.herb_id}`}
                          </button>
                        </span>
                        <span className="text-gray-600 truncate col-start-2 sm:col-start-auto inline-flex items-center gap-1.5 self-center"><PrepIcon preparation={i.preparation} />{itemLabel(i).toLowerCase()}</span>
                        <span className="text-gray-400 truncate text-xs col-start-2 sm:col-start-auto">
                          {group !== 'location' && i.location_id !== null ? paths.get(i.location_id) : group === 'location' ? '' : 'no location'}
                          {i.notes && <span className="italic"> {i.notes}</span>}
                        </span>
                        <span className="col-start-2 sm:col-start-auto">{info && <StatusChip info={info} />}</span>
                      </div>
                      {isEditingItem(i.id) && <div className="py-2 pl-2 sm:pl-24">{renderItemEditor(i.herb_id, i)}</div>}
                    </div>
                  );
                })}
              </div>
            </div>
          ))}
          {visibleItems.length === 0 && <p className="text-center text-gray-400 text-sm py-12">No items match.</p>}
        </>
      )}

      {showLocations && (
        <LocationManager
          locations={locations} items={items} onClose={() => setShowLocations(false)}
          onAdd={addLocation} onRename={renameLocation} onDelete={deleteLocation}
        />
      )}
    </div>
  );
}
