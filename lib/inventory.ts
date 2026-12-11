// Structured inventory: items (bottles / jars / bags), a per-user location tree,
// and reorder tracking per (herb, preparation). Tables: user_inventory_items,
// user_locations, user_inventory_usage (migration 500).

import { supabase } from '@/lib/supabase';

// ─── Preparations, cuts, units ───────────────────────────────────────────────

export const PREPARATIONS = [
  'tincture', 'glycerite', 'vinegar', 'oxymel', 'honey', 'syrup', 'cordial',
  'oil', 'salve', 'essential-oil', 'essence', 'spray', 'dried', 'capsule', 'other',
] as const;
export type Preparation = (typeof PREPARATIONS)[number];

export const PREPARATION_LABELS: Record<Preparation, string> = {
  tincture: 'Tincture',
  glycerite: 'Glycerite',
  vinegar: 'Vinegar',
  oxymel: 'Oxymel',
  honey: 'Honey',
  syrup: 'Syrup',
  cordial: 'Cordial',
  oil: 'Infused oil',
  salve: 'Salve',
  'essential-oil': 'Essential oil',
  essence: 'Flower essence',
  spray: 'Spray',
  dried: 'Dried herb',
  capsule: 'Capsules',
  other: 'Other',
};

/** Default days of lead time before running out: making it (maceration) or ordering it. Overridable per tracker. */
export const DEFAULT_LEAD_DAYS: Record<Preparation, number> = {
  tincture: 35,
  glycerite: 35,
  vinegar: 35,
  oxymel: 28,
  honey: 28,
  syrup: 7,
  cordial: 28,
  oil: 42,
  salve: 42,
  'essential-oil': 10,
  essence: 14,
  spray: 7,
  dried: 10,
  capsule: 10,
  other: 14,
};

export const CUTS = ['whole', 'cut', 'powder', 'root', 'leaf', 'resin'] as const;
export type Cut = (typeof CUTS)[number];

export const ITEM_UNITS = ['ml', 'L', 'fl oz', 'tsp', 'tbsp', 'cup', 'g', 'kg', 'oz', 'lb', 'count'] as const;
export type ItemUnit = (typeof ITEM_UNITS)[number];
export const DOSE_UNITS = ['ml', 'dropperful', 'tsp', 'tbsp', 'fl oz', 'cup', 'L', 'g', 'kg', 'oz', 'lb', 'count'] as const;
export type DoseUnit = (typeof DOSE_UNITS)[number];

const LIQUID_PREPS = new Set<Preparation>(['tincture', 'glycerite', 'vinegar', 'oxymel', 'honey', 'syrup', 'cordial', 'oil', 'essential-oil', 'essence', 'spray']);

/** A sensible starting unit for a new item of this preparation. */
export function defaultUnitFor(prep: Preparation): ItemUnit {
  if (LIQUID_PREPS.has(prep)) return 'fl oz';
  if (prep === 'capsule') return 'count';
  if (prep === 'dried') return 'cup';
  return 'oz';
}

/** A sensible starting dose unit for a usage tracker. */
export function defaultDoseUnitFor(prep: Preparation): DoseUnit {
  if (LIQUID_PREPS.has(prep)) return 'ml';
  if (prep === 'capsule') return 'count';
  if (prep === 'dried') return 'tsp';
  return 'g';
}

// Each unit belongs to one family; amounts only convert within a family.
type Family = 'volume' | 'weight' | 'count';
const UNIT_BASE: Record<string, { family: Family; factor: number }> = {
  ml: { family: 'volume', factor: 1 },
  dropperful: { family: 'volume', factor: 1 }, // about 1 ml
  tsp: { family: 'volume', factor: 4.92892 },
  tbsp: { family: 'volume', factor: 14.7868 },
  'fl oz': { family: 'volume', factor: 29.5735 },
  cup: { family: 'volume', factor: 236.588 },
  L: { family: 'volume', factor: 1000 },
  g: { family: 'weight', factor: 1 },
  oz: { family: 'weight', factor: 28.3495 },
  lb: { family: 'weight', factor: 453.592 },
  kg: { family: 'weight', factor: 1000 },
  count: { family: 'count', factor: 1 },
};

export function unitFamily(unit: string | null | undefined): Family | null {
  return unit ? UNIT_BASE[unit]?.family ?? null : null;
}

/** Convert an amount between units of the same family; null when they don't convert. */
export function convert(amount: number, from: string, to: string): number | null {
  const a = UNIT_BASE[from];
  const b = UNIT_BASE[to];
  if (!a || !b || a.family !== b.family) return null;
  return (amount * a.factor) / b.factor;
}

/** Amount in the family's base unit (ml / g / count), for sorting. */
export function toBase(amount: number, unit: string): { family: Family; value: number } | null {
  const u = UNIT_BASE[unit];
  return u ? { family: u.family, value: amount * u.factor } : null;
}

export function formatAmount(n: number): string {
  if (Number.isInteger(n)) return String(n);
  return n.toFixed(2).replace(/0+$/, '').replace(/\.$/, '');
}

// ─── Rows ────────────────────────────────────────────────────────────────────

export interface LocationRow {
  id: number;
  parent_id: number | null;
  name: string;
}

export interface ItemRow {
  id: number;
  herb_id: number;
  preparation: Preparation;
  cut: Cut | null;
  quantity: number | null;
  unit: ItemUnit | null;
  location_id: number | null;
  notes: string;
}

export interface UsageRow {
  id: number;
  herb_id: number;
  preparation: Preparation;
  dose_amount: number;
  dose_unit: DoseUnit;
  doses_per: number;
  period: 'day' | 'week';
  lead_time_days: number | null;
  counted_at: string; // YYYY-MM-DD
}

export const ITEM_COLUMNS = 'id, herb_id, preparation, cut, quantity, unit, location_id, notes';
export const USAGE_COLUMNS = 'id, herb_id, preparation, dose_amount, dose_unit, doses_per, period, lead_time_days, counted_at';

/** Postgres numeric comes back as a string; normalize. */
export function normalizeItem(r: ItemRow): ItemRow {
  return { ...r, quantity: r.quantity === null ? null : Number(r.quantity), notes: r.notes ?? '' };
}
export function normalizeUsage(r: UsageRow): UsageRow {
  return { ...r, dose_amount: Number(r.dose_amount), doses_per: Number(r.doses_per) };
}

// ─── Locations ───────────────────────────────────────────────────────────────

/** id -> full path ("kitchen/cube-shelf/basket/b") */
export function buildLocationPaths(locations: LocationRow[]): Map<number, string> {
  const byId = new Map(locations.map((l) => [l.id, l]));
  const cache = new Map<number, string>();
  const pathOf = (id: number, depth = 0): string => {
    const hit = cache.get(id);
    if (hit !== undefined) return hit;
    const l = byId.get(id);
    if (!l) return '';
    const p = l.parent_id !== null && depth < 20 ? `${pathOf(l.parent_id, depth + 1)}/${l.name}` : l.name;
    cache.set(id, p);
    return p;
  };
  for (const l of locations) pathOf(l.id);
  return cache;
}

/** All location ids at or below the given one. */
export function descendantIds(locations: LocationRow[], rootId: number): Set<number> {
  const out = new Set<number>([rootId]);
  let grew = true;
  while (grew) {
    grew = false;
    for (const l of locations) {
      if (l.parent_id !== null && out.has(l.parent_id) && !out.has(l.id)) { out.add(l.id); grew = true; }
    }
  }
  return out;
}

// ─── Display ─────────────────────────────────────────────────────────────────

export function itemLabel(item: ItemRow): string {
  const prep = PREPARATION_LABELS[item.preparation] ?? item.preparation;
  return item.cut ? `${prep} (${item.cut})` : prep;
}

export function itemAmount(item: ItemRow): string {
  if (item.quantity === null) return '';
  return `${formatAmount(item.quantity)}${item.unit ? ` ${item.unit}` : ''}`;
}

/** One line per item, for tooltips and the herb page's My Stock section. */
export function summarizeItems(items: ItemRow[], paths: Map<number, string>): string {
  return items
    .map((i) => {
      const parts = [itemAmount(i), itemLabel(i).toLowerCase()].filter(Boolean).join(' ');
      const loc = i.location_id !== null ? paths.get(i.location_id) : undefined;
      return loc ? `${parts} - ${loc}` : parts;
    })
    .join('\n');
}

export function isItemInStock(item: ItemRow): boolean {
  return item.quantity === null || item.quantity > 0;
}

// ─── Reorder math ────────────────────────────────────────────────────────────

export type ReorderStatus = 'overdue' | 'soon' | 'ok' | 'unknown';
export const SOON_WINDOW_DAYS = 7;

export interface ReorderInfo {
  status: ReorderStatus;
  leadDays: number;
  /** Total supply on counted_at, in the dose unit */
  supplyAtCount: number;
  /** Estimated amount left today, in the dose unit */
  remaining: number;
  /** Use per day, in the dose unit */
  perDay: number;
  daysLeft: number;
  runOutDate: Date;
  startByDate: Date;
  /** Days from today until the start-by date (negative = late) */
  daysUntilStart: number;
  /** Items whose units can't convert to the dose unit (left out of the total) */
  skippedItems: number;
}

const DAY_MS = 86_400_000;

function startOfToday(): Date {
  const d = new Date();
  d.setHours(0, 0, 0, 0);
  return d;
}

export function parseDateOnly(s: string): Date {
  const [y, m, d] = s.split('-').map(Number);
  return new Date(y, m - 1, d);
}

export function todayDateString(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

export function leadDaysFor(usage: UsageRow): number {
  return usage.lead_time_days ?? DEFAULT_LEAD_DAYS[usage.preparation] ?? 14;
}

/**
 * Supply = all of this herb's items with the tracker's preparation, converted to
 * the dose unit, as counted on counted_at. Remaining today = supply minus
 * use since then. Start-by = run-out date minus lead time.
 */
export function computeReorder(usage: UsageRow, items: ItemRow[]): ReorderInfo {
  const leadDays = leadDaysFor(usage);
  const perDay = (usage.dose_amount * usage.doses_per) / (usage.period === 'week' ? 7 : 1);
  let supplyAtCount = 0;
  let skippedItems = 0;
  for (const i of items) {
    if (i.herb_id !== usage.herb_id || i.preparation !== usage.preparation) continue;
    if (i.quantity === null || !i.unit) { skippedItems++; continue; }
    const c = convert(i.quantity, i.unit, usage.dose_unit);
    if (c === null) skippedItems++;
    else supplyAtCount += c;
  }

  const today = startOfToday();
  const counted = parseDateOnly(usage.counted_at);
  const elapsed = Math.max(0, Math.round((today.getTime() - counted.getTime()) / DAY_MS));
  const remaining = Math.max(0, supplyAtCount - perDay * elapsed);
  const daysLeft = perDay > 0 ? remaining / perDay : Infinity;
  const runOutDate = new Date(today.getTime() + Math.floor(daysLeft) * DAY_MS);
  const startByDate = new Date(runOutDate.getTime() - leadDays * DAY_MS);
  const daysUntilStart = Math.floor(daysLeft) - leadDays;

  let status: ReorderStatus;
  if (perDay <= 0 || (supplyAtCount === 0 && skippedItems > 0)) status = 'unknown';
  else if (daysUntilStart <= 0) status = 'overdue';
  else if (daysUntilStart <= SOON_WINDOW_DAYS) status = 'soon';
  else status = 'ok';

  return { status, leadDays, supplyAtCount, remaining, perDay, daysLeft, runOutDate, startByDate, daysUntilStart, skippedItems };
}

export function formatShortDate(d: Date): string {
  return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: d.getFullYear() === new Date().getFullYear() ? undefined : 'numeric' });
}

// ─── App-wide inventory map (in-stock flag + item summary) ───────────────────

export interface InventoryEntry {
  in_stock: boolean;
  notes: string;
}
export type InventoryMap = Map<number, InventoryEntry>;

/** Herb id -> in-stock flag and a text summary (items first, then free-text notes). */
export function buildInventoryMap(
  base: { herb_id: number; in_stock: boolean; notes: string | null }[],
  items: ItemRow[],
  locations: LocationRow[],
): InventoryMap {
  const paths = buildLocationPaths(locations);
  const itemsByHerb = new Map<number, ItemRow[]>();
  for (const i of items) {
    const list = itemsByHerb.get(i.herb_id) ?? [];
    list.push(i);
    itemsByHerb.set(i.herb_id, list);
  }
  const m: InventoryMap = new Map();
  for (const row of base) {
    const summary = summarizeItems(itemsByHerb.get(row.herb_id) ?? [], paths);
    const notes = (row.notes ?? '').trim();
    m.set(row.herb_id, { in_stock: row.in_stock, notes: [summary, notes].filter(Boolean).join('\n\n') });
  }
  return m;
}

/** Fetch every row of a per-user table, paging past Supabase's 1000-row cap. */
export async function fetchAllRows<T>(table: string, columns: string): Promise<T[]> {
  const pageSize = 1000;
  const out: T[] = [];
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await supabase.from(table).select(columns).order('id').range(from, from + pageSize - 1);
    if (error) throw new Error(error.message);
    out.push(...((data ?? []) as T[]));
    if (!data || data.length < pageSize) break;
  }
  return out;
}

export async function loadInventoryMap(): Promise<InventoryMap> {
  const [base, items, locations] = await Promise.all([
    fetchAllRows<{ herb_id: number; in_stock: boolean; notes: string | null }>('user_inventory', 'herb_id, in_stock, notes'),
    fetchAllRows<ItemRow>('user_inventory_items', ITEM_COLUMNS),
    fetchAllRows<LocationRow>('user_locations', 'id, parent_id, name'),
  ]);
  return buildInventoryMap(base, items.map(normalizeItem), locations);
}
