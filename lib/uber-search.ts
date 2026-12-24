// Search everything: one query across herbs, actions, body systems, disorders,
// flowcharts, recipes, class notes, inventory, and more. Names and short fields
// are loaded once into an in-memory index; long note text is searched on the server.

import { supabase } from '@/lib/supabase';
import { fetchAllRows } from '@/lib/fetch-all-rows';
import { HERB_ALIAS_COLUMNS, searchHerbs } from '@/lib/herb-search';
import { herbDisplayName } from '@/lib/flowcharts';
import { bestRank, matchRank, snippetAround, stripMarkup } from '@/lib/text';
import type { FeatureKey } from '@/lib/features';
import type { InventoryMap } from '@/lib/inventory';

// ─── Results ─────────────────────────────────────────────────────────────────

/** Where a result leads. The page maps each kind to its existing navigation handler. */
export type SearchTarget =
  | { kind: 'herb'; herbId: number }
  | { kind: 'action'; actionId: number }
  | { kind: 'system'; systemId: number }
  | { kind: 'disorder'; disorderId: number; systemId: number }
  | { kind: 'recipe'; recipeId: number; systemId: number }
  | { kind: 'supplement'; supplementId: number }
  | { kind: 'essence'; essenceId: number }
  | { kind: 'soulCondition'; category: string }
  | { kind: 'flowchart'; slug: string; nodeKey: string }
  | { kind: 'classNotes'; keyword: string }
  | { kind: 'inventory'; herbName: string };

/** Label for the section a result opens in. */
export const TARGET_SECTION: Record<SearchTarget['kind'], string> = {
  herb: 'Herb',
  action: 'Action',
  system: 'Body System',
  disorder: 'Disorder',
  recipe: 'Recipe',
  supplement: 'Supplement',
  essence: 'Flower Essence',
  soulCondition: 'Soul Condition',
  flowchart: 'Flowchart',
  classNotes: 'Class Notes',
  inventory: 'Inventory',
};

/** Result groups in display order. `feature` hides the group when that feature is hidden. */
export const SEARCH_GROUPS = [
  { id: 'herbs', label: 'Herbs' },
  { id: 'actions', label: 'Herbal Actions', feature: 'actionBrowser' },
  { id: 'systems', label: 'Body Systems', feature: 'bodySystemBrowser' },
  { id: 'disorders', label: 'Disorders', feature: 'bodySystemBrowser' },
  { id: 'indications', label: 'Herbs by Indication' },
  { id: 'flowcharts', label: 'Flowcharts', feature: 'herbFlowcharts' },
  { id: 'recipes', label: 'Recipes', feature: 'bodySystemBrowser' },
  { id: 'classTopics', label: 'Class Notes Topics', feature: 'classNotes' },
  { id: 'inventory', label: 'My Inventory', feature: 'inventory' },
  { id: 'interactions', label: 'Herb-Drug Interactions' },
  { id: 'constituents', label: 'Constituents' },
  { id: 'supplements', label: 'Supplements' },
  { id: 'essences', label: 'Flower Essences', feature: 'soulConditionBrowser' },
  { id: 'soulConditions', label: 'Soul Conditions', feature: 'soulConditionBrowser' },
  { id: 'classNoteMentions', label: 'Mentioned in Class Notes', feature: 'classNotes' },
  { id: 'referenceMentions', label: 'Mentioned in Clinical References' },
  { id: 'disorderNoteMentions', label: 'Mentioned in Disorder Notes', feature: 'bodySystemBrowser' },
  { id: 'systemNoteMentions', label: 'Mentioned in Body System Notes', feature: 'bodySystemBrowser' },
] as const satisfies readonly { id: string; label: string; feature?: FeatureKey }[];

export type SearchGroupId = (typeof SEARCH_GROUPS)[number]['id'];

export interface HerbChip { herbId: number; name: string }

export interface SearchHit {
  key: string;
  group: SearchGroupId;
  title: string;
  subtitle?: string;
  snippet?: string;
  target: SearchTarget | null;
  /** Herbs linked to this result (indications, constituents). */
  herbs?: HerbChip[];
  /** Lower sorts first within the group (see matchRank). */
  rank: number;
}

/** Shortest query searched in the index / in note text. */
export const MIN_QUERY = 2;
export const MIN_NOTES_QUERY = 3;
const NOTE_LIMIT = 50;
/** Rank for a hit found only in a long description field. */
const TEXT_RANK = 5;

// ─── Index ───────────────────────────────────────────────────────────────────

interface IndexHerb {
  id: number;
  common_name: string;
  latin_name: string | null;
  plant_part: string | null;
  pinyin_name: string | null;
  synonyms: string[] | null;
}

export interface SearchIndex {
  herbs: IndexHerb[];
  herbById: Map<number, IndexHerb>;
  actions: { id: number; name: string; description: string | null }[];
  systems: { id: number; name: string }[];
  disorders: { id: number; name: string; body_system_id: number; search_keywords: string[] | null; is_case_study: boolean | null }[];
  indications: { keyword: string; categories: string[]; herbIds: number[] }[];
  flowcharts: { id: number; slug: string; title: string; root_node_key: string }[];
  flowchartNodes: { id: number; flowchart_id: number; node_key: string; kind: string; title: string; body: string | null }[];
  recipes: { id: number; name: string; description: string | null; preparation_label: string | null; recipe_body_systems: { body_system_id: number }[] }[];
  classTopics: { ailment_keyword: string; synonyms: string[] | null }[];
  supplements: { id: number; name: string; category: string | null; subcategory: string | null }[];
  essences: { id: number; name: string; latin_name: string | null; positive_qualities: string | null; patterns_of_imbalance: string | null }[];
  soulConditions: { category: string; search_keywords: string[] | null }[];
  constituents: { name: string; category: string | null; herbIds: number[] }[];
  interactions: { id: number; herb_id: number; drug_or_class: string; severity: string | null; interaction_text: string | null }[];
  sources: Map<number, string>;
}

async function selectAll<T>(table: string, columns: string): Promise<T[]> {
  const { data, error } = await supabase.from(table).select(columns);
  if (error) throw new Error(error.message);
  return (data ?? []) as T[];
}

function groupIds<K>(rows: { key: K; herbId: number }[]): Map<K, Set<number>> {
  const m = new Map<K, Set<number>>();
  for (const { key, herbId } of rows) {
    const s = m.get(key) ?? new Set<number>();
    s.add(herbId);
    m.set(key, s);
  }
  return m;
}

async function buildIndex(): Promise<SearchIndex> {
  const [
    herbs, actions, systems, disorders, keywords, flowcharts, flowchartNodes, recipes,
    classTopics, supplements, essences, soulConditions, constituents, herbConstituents, interactions, sources,
  ] = await Promise.all([
    fetchAllRows<IndexHerb>('herbs', `id, common_name, latin_name, plant_part, ${HERB_ALIAS_COLUMNS}`),
    fetchAllRows<SearchIndex['actions'][number]>('primary_actions', 'id, name, description'),
    fetchAllRows<SearchIndex['systems'][number]>('body_systems', 'id, name'),
    fetchAllRows<SearchIndex['disorders'][number]>('disorders', 'id, name, body_system_id, search_keywords, is_case_study'),
    fetchAllRows<{ herb_id: number | null; keyword: string; category: string }>('herb_keywords', 'id, herb_id, keyword, category'),
    fetchAllRows<SearchIndex['flowcharts'][number]>('flowcharts', 'id, slug, title, root_node_key'),
    fetchAllRows<SearchIndex['flowchartNodes'][number]>('flowchart_nodes', 'id, flowchart_id, node_key, kind, title, body'),
    fetchAllRows<SearchIndex['recipes'][number]>('recipes', 'id, name, description, preparation_label, recipe_body_systems(body_system_id)'),
    selectAll<SearchIndex['classTopics'][number]>('ailment_search_terms', 'ailment_keyword, synonyms'),
    fetchAllRows<SearchIndex['supplements'][number]>('supplements', 'id, name, category, subcategory'),
    fetchAllRows<SearchIndex['essences'][number]>('flower_essence_plants', 'id, name, latin_name, positive_qualities, patterns_of_imbalance'),
    selectAll<SearchIndex['soulConditions'][number]>('flower_essence_categories', 'category, search_keywords'),
    fetchAllRows<{ id: number; name: string; category: string | null }>('constituents', 'id, name, category'),
    fetchAllRows<{ herb_id: number; constituent_id: number }>('herb_constituents', 'id, herb_id, constituent_id'),
    fetchAllRows<SearchIndex['interactions'][number]>('herb_drug_interactions', 'id, herb_id, drug_or_class, severity, interaction_text'),
    fetchAllRows<{ id: number; display_name: string | null; short_name: string | null }>('sources', 'id, display_name, short_name'),
  ]);

  // One indication per keyword (case-insensitive), with every herb tagged with it.
  const kwHerbs = groupIds(keywords.filter((k) => k.herb_id != null).map((k) => ({ key: k.keyword.toLowerCase(), herbId: k.herb_id! })));
  const kwMeta = new Map<string, { keyword: string; categories: Set<string> }>();
  for (const k of keywords) {
    const key = k.keyword.toLowerCase();
    const meta = kwMeta.get(key) ?? { keyword: k.keyword, categories: new Set<string>() };
    meta.categories.add(k.category);
    kwMeta.set(key, meta);
  }
  const constituentHerbs = groupIds(herbConstituents.map((hc) => ({ key: hc.constituent_id, herbId: hc.herb_id })));

  return {
    herbs,
    herbById: new Map(herbs.map((h) => [h.id, h])),
    actions,
    systems,
    disorders,
    indications: [...kwHerbs].map(([key, ids]) => ({
      keyword: kwMeta.get(key)!.keyword,
      categories: [...kwMeta.get(key)!.categories],
      herbIds: [...ids],
    })),
    flowcharts,
    flowchartNodes,
    recipes,
    classTopics,
    supplements,
    essences,
    soulConditions,
    constituents: constituents.map((c) => ({ name: c.name, category: c.category, herbIds: [...(constituentHerbs.get(c.id) ?? [])] })),
    interactions,
    sources: new Map(sources.map((s) => [s.id, s.display_name ?? s.short_name ?? ''])),
  };
}

let indexPromise: Promise<SearchIndex> | null = null;

/** Load the search index once per page load; a failed load is retried next call. */
export function loadSearchIndex(): Promise<SearchIndex> {
  indexPromise ??= buildIndex().catch((e) => { indexPromise = null; throw e; });
  return indexPromise;
}

// ─── Searching ───────────────────────────────────────────────────────────────

const normalize = (q: string) => q.trim().toLowerCase();

function herbName(index: SearchIndex, herbId: number): string {
  const h = index.herbById.get(herbId);
  return h ? herbDisplayName(h.common_name, h.plant_part) : `Herb #${herbId}`;
}

function herbChips(index: SearchIndex, ids: number[]): HerbChip[] {
  return ids
    .map((herbId) => ({ herbId, name: herbName(index, herbId) }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

/** Rank on the name fields, falling back to a description field with a snippet. */
function rankWithText(nameFields: (string | null | undefined)[], textFields: (string | null | undefined)[], q: string): { rank: number; snippet?: string } {
  const rank = bestRank(nameFields, q);
  if (rank >= 0) return { rank };
  const text = textFields.find((t) => t && t.toLowerCase().includes(q));
  return text ? { rank: TEXT_RANK, snippet: snippetAround(text, q) } : { rank: -1 };
}

const groupOrder = new Map<SearchGroupId, number>(SEARCH_GROUPS.map((g, i) => [g.id, i]));

/** Group order, then rank, then title. */
export function sortHits(hits: SearchHit[]): SearchHit[] {
  return hits.sort((a, b) =>
    groupOrder.get(a.group)! - groupOrder.get(b.group)! || a.rank - b.rank || a.title.localeCompare(b.title));
}

/** Search the in-memory index. `inventory` adds the user's inventory when given. */
export function searchIndex(index: SearchIndex, rawQuery: string, inventory?: InventoryMap): SearchHit[] {
  const q = normalize(rawQuery);
  if (q.length < MIN_QUERY) return [];
  const hits: SearchHit[] = [];

  const matchedHerbIds = new Map<number, number>(); // herb id -> rank
  for (const h of searchHerbs(index.herbs, q)) {
    const rank = h.matchedAlias ? 4 : bestRank([h.common_name, h.latin_name], q);
    matchedHerbIds.set(h.id, rank);
    hits.push({
      key: `herb-${h.id}`, group: 'herbs', rank,
      title: herbDisplayName(h.common_name, h.plant_part),
      subtitle: [h.latin_name, h.matchedAlias && `aka ${h.matchedAlias}`].filter(Boolean).join(' · '),
      target: { kind: 'herb', herbId: h.id },
    });
  }

  for (const [herbId, entry] of inventory ?? []) {
    const herb = index.herbById.get(herbId);
    if (!herb) continue;
    const nameRank = matchedHerbIds.get(herbId);
    const notesHit = entry.notes.toLowerCase().includes(q);
    if (nameRank == null && !notesHit) continue;
    hits.push({
      key: `inv-${herbId}`, group: 'inventory', rank: nameRank ?? TEXT_RANK,
      title: herbName(index, herbId),
      subtitle: entry.in_stock ? 'In stock' : 'Not in stock',
      snippet: entry.notes ? snippetAround(entry.notes, notesHit ? q : '') : undefined,
      target: { kind: 'inventory', herbName: herb.common_name },
    });
  }

  for (const a of index.actions) {
    const { rank, snippet } = rankWithText([a.name], [a.description], q);
    if (rank >= 0) hits.push({ key: `action-${a.id}`, group: 'actions', rank, title: a.name, snippet, target: { kind: 'action', actionId: a.id } });
  }

  const systemName = new Map(index.systems.map((s) => [s.id, s.name]));
  for (const s of index.systems) {
    const rank = matchRank(s.name, q);
    if (rank >= 0 && s.name !== 'All') hits.push({ key: `system-${s.id}`, group: 'systems', rank, title: s.name, target: { kind: 'system', systemId: s.id } });
  }

  for (const d of index.disorders) {
    const rank = bestRank([d.name, ...(d.search_keywords ?? [])], q);
    if (rank < 0) continue;
    const keyword = matchRank(d.name, q) < 0 ? d.search_keywords?.find((k) => k.toLowerCase().includes(q)) : undefined;
    hits.push({
      key: `disorder-${d.id}`, group: 'disorders', rank, title: d.name,
      subtitle: [systemName.get(d.body_system_id), d.is_case_study && 'Case study', keyword && `matches "${keyword}"`].filter(Boolean).join(' · '),
      target: { kind: 'disorder', disorderId: d.id, systemId: d.body_system_id },
    });
  }

  for (const k of index.indications) {
    const rank = matchRank(k.keyword, q);
    if (rank >= 0) hits.push({
      key: `kw-${k.keyword.toLowerCase()}`, group: 'indications', rank, title: k.keyword,
      subtitle: `${k.herbIds.length} herb${k.herbIds.length === 1 ? '' : 's'} · ${k.categories.join(', ')}`,
      target: null, herbs: herbChips(index, k.herbIds),
    });
  }

  const chartById = new Map(index.flowcharts.map((f) => [f.id, f]));
  for (const f of index.flowcharts) {
    const rank = matchRank(f.title, q);
    if (rank >= 0) hits.push({ key: `fc-${f.id}`, group: 'flowcharts', rank, title: f.title, subtitle: 'Flowchart', target: { kind: 'flowchart', slug: f.slug, nodeKey: f.root_node_key } });
  }
  for (const n of index.flowchartNodes) {
    const chart = chartById.get(n.flowchart_id);
    if (!chart) continue;
    const { rank, snippet } = rankWithText([n.title], [n.body], q);
    if (rank >= 0) hits.push({
      key: `fcn-${n.id}`, group: 'flowcharts', rank: rank + 1, title: n.title, snippet,
      subtitle: `${chart.title} · ${n.kind}`,
      target: { kind: 'flowchart', slug: chart.slug, nodeKey: n.node_key },
    });
  }

  for (const r of index.recipes) {
    const { rank, snippet } = rankWithText([r.name], [r.description], q);
    const systemId = r.recipe_body_systems?.[0]?.body_system_id;
    if (rank >= 0) hits.push({
      key: `recipe-${r.id}`, group: 'recipes', rank, title: r.name, snippet,
      subtitle: [r.preparation_label, systemId != null && systemName.get(systemId)].filter(Boolean).join(' · '),
      target: systemId != null ? { kind: 'recipe', recipeId: r.id, systemId } : null,
    });
  }

  for (const t of index.classTopics) {
    const rank = bestRank([t.ailment_keyword, ...(t.synonyms ?? [])], q);
    if (rank >= 0) hits.push({
      key: `topic-${t.ailment_keyword}`, group: 'classTopics', rank, title: t.ailment_keyword,
      subtitle: t.synonyms?.length ? `Also: ${t.synonyms.join(', ')}` : undefined,
      target: { kind: 'classNotes', keyword: t.ailment_keyword },
    });
  }

  for (const i of index.interactions) {
    const rank = bestRank([i.drug_or_class, index.herbById.get(i.herb_id)?.common_name], q);
    if (rank >= 0) hits.push({
      key: `hdi-${i.id}`, group: 'interactions', rank,
      title: `${herbName(index, i.herb_id)} + ${i.drug_or_class}`,
      subtitle: i.severity ?? undefined,
      snippet: i.interaction_text ? snippetAround(i.interaction_text, '', 120) : undefined,
      target: { kind: 'herb', herbId: i.herb_id },
    });
  }

  for (const c of index.constituents) {
    const rank = matchRank(c.name, q);
    if (rank >= 0 && c.herbIds.length) hits.push({
      key: `const-${c.name}`, group: 'constituents', rank, title: c.name,
      subtitle: [c.category, `${c.herbIds.length} herb${c.herbIds.length === 1 ? '' : 's'}`].filter(Boolean).join(' · '),
      target: null, herbs: herbChips(index, c.herbIds),
    });
  }

  for (const s of index.supplements) {
    const rank = bestRank([s.name, s.category, s.subcategory], q);
    if (rank >= 0) hits.push({
      key: `supp-${s.id}`, group: 'supplements', rank, title: s.name,
      subtitle: [s.category, s.subcategory].filter(Boolean).join(' · '),
      target: { kind: 'supplement', supplementId: s.id },
    });
  }

  for (const e of index.essences) {
    const { rank, snippet } = rankWithText([e.name, e.latin_name], [e.positive_qualities, e.patterns_of_imbalance], q);
    if (rank >= 0) hits.push({ key: `fe-${e.id}`, group: 'essences', rank, title: e.name, subtitle: e.latin_name ?? undefined, snippet, target: { kind: 'essence', essenceId: e.id } });
  }

  for (const s of index.soulConditions) {
    const rank = bestRank([s.category, ...(s.search_keywords ?? [])], q);
    if (rank >= 0) hits.push({ key: `soul-${s.category}`, group: 'soulConditions', rank, title: s.category, target: { kind: 'soulCondition', category: s.category } });
  }

  return sortHits(hits);
}

/** Escape LIKE wildcards so the query matches literally. */
const likePattern = (q: string) => `%${q.replace(/[\\%_]/g, '\\$&')}%`;

/** Search long note text on the server (class notes, clinical references, disorder and body system notes). */
export async function searchNotes(index: SearchIndex, rawQuery: string): Promise<SearchHit[]> {
  const q = rawQuery.trim();
  if (q.length < MIN_NOTES_QUERY) return [];
  const pattern = likePattern(q);
  const disorderById = new Map(index.disorders.map((d) => [d.id, d]));
  const systemName = new Map(index.systems.map((s) => [s.id, s.name]));
  const supplementName = new Map(index.supplements.map((s) => [s.id, s.name]));

  const [classNotes, refs, disorderNotes, systemNotes] = await Promise.all([
    supabase.from('class_note_snippets').select('id, herb_id, supplement_id, snippet_text, class_name')
      .ilike('snippet_text', pattern).limit(NOTE_LIMIT),
    supabase.from('herb_source_notes').select('id, herb_id, source_id, section_type, content')
      .ilike('content', pattern).limit(NOTE_LIMIT),
    supabase.from('disorder_notes').select('id, disorder_id, heading, note_text')
      .ilike('note_text', pattern).limit(NOTE_LIMIT),
    supabase.from('body_system_notes').select('id, body_system_id, heading, note_text')
      .ilike('note_text', pattern).limit(NOTE_LIMIT),
  ]);
  const err = classNotes.error ?? refs.error ?? disorderNotes.error ?? systemNotes.error;
  if (err) throw new Error(err.message);

  const hits: SearchHit[] = [];
  for (const n of classNotes.data ?? []) {
    const target: SearchTarget | null = n.herb_id != null ? { kind: 'herb', herbId: n.herb_id }
      : n.supplement_id != null ? { kind: 'supplement', supplementId: n.supplement_id } : null;
    hits.push({
      key: `cn-${n.id}`, group: 'classNoteMentions', rank: 3,
      title: n.herb_id != null ? herbName(index, n.herb_id) : supplementName.get(n.supplement_id) ?? 'General',
      subtitle: n.class_name ?? undefined, snippet: snippetAround(n.snippet_text, q), target,
    });
  }
  for (const n of refs.data ?? []) {
    hits.push({
      key: `ref-${n.id}`, group: 'referenceMentions', rank: 3, title: herbName(index, n.herb_id),
      subtitle: [index.sources.get(n.source_id), n.section_type].filter(Boolean).join(' · '),
      snippet: snippetAround(n.content, q), target: { kind: 'herb', herbId: n.herb_id },
    });
  }
  for (const n of disorderNotes.data ?? []) {
    const d = disorderById.get(n.disorder_id);
    if (!d) continue;
    hits.push({
      key: `dn-${n.id}`, group: 'disorderNoteMentions', rank: 3, title: d.name,
      subtitle: [systemName.get(d.body_system_id), n.heading && stripMarkup(n.heading)].filter(Boolean).join(' · '),
      snippet: snippetAround(n.note_text, q), target: { kind: 'disorder', disorderId: d.id, systemId: d.body_system_id },
    });
  }
  for (const n of systemNotes.data ?? []) {
    hits.push({
      key: `sn-${n.id}`, group: 'systemNoteMentions', rank: 3, title: systemName.get(n.body_system_id) ?? 'Body system',
      subtitle: n.heading ? stripMarkup(n.heading) : undefined,
      snippet: snippetAround(n.note_text, q), target: { kind: 'system', systemId: n.body_system_id },
    });
  }
  return sortHits(hits);
}
