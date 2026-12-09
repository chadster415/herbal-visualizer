// Herb selection flowcharts: types, loading, and graph helpers.
// Schema: supabase/migrations/484_flowcharts_schema.sql

import { supabase } from '@/lib/supabase';

export type FlowchartNodeKind = 'start' | 'question' | 'pattern' | 'info' | 'referral';
export type FlowchartFamily = 'neutral' | 'heat' | 'empty_heat' | 'cold' | 'stuck' | 'damp' | 'rhythm' | 'stop';
export type CalloutKind = 'tip' | 'note' | 'warning' | 'danger';

export interface FlowchartSummary {
  id: number;
  slug: string;
  title: string;
  source: string | null;
}

export interface FlowchartNodeHerb {
  herbId: number;
  name: string;
  note: string | null;
}

export interface FlowchartNode {
  key: string;
  kind: FlowchartNodeKind;
  section: string | null;
  family: FlowchartFamily;
  title: string;
  sources: string | null;
  body: string | null;
  herbs: FlowchartNodeHerb[];
}

export interface FlowchartEdge {
  id: number;
  from: string;
  to: string;
  label: string | null;
  signs: string | null;
  tongue: string | null;
  pulse: string | null;
  style: 'solid' | 'dashed';
}

export interface FlowchartCallout {
  section: string;
  kind: CalloutKind;
  title: string;
  body: string;
}

export interface FlowchartTableRow {
  cells: string[];
  node_keys?: string[];
}

export interface FlowchartSection {
  slug: string;
  title: string;
  groupName: string;
  intro: string | null;
  body: string | null;
  table: { columns: string[]; rows: FlowchartTableRow[] } | null;
  footer: string | null;
}

export interface FlowchartHerbTerm {
  term: string;
  herbId: number;
}

export interface FlowchartData {
  id: number;
  slug: string;
  title: string;
  source: string | null;
  intro: string | null;
  howToUse: string | null;
  rootKey: string;
  sectionLabels: { key: string; label: string }[];
  // Per-flowchart names for the color families (falls back to FAMILY_STYLES labels).
  familyLabels: Partial<Record<FlowchartFamily, string>>;
  nodes: Map<string, FlowchartNode>;
  edges: FlowchartEdge[];
  outgoing: Map<string, FlowchartEdge[]>;
  incoming: Map<string, FlowchartEdge[]>;
  callouts: FlowchartCallout[];
  sections: FlowchartSection[];
  herbTerms: FlowchartHerbTerm[];
}

export function herbDisplayName(commonName: string, plantPart: string | null): string {
  return plantPart ? `${commonName} (${plantPart})` : commonName;
}

export async function fetchFlowchartList(): Promise<FlowchartSummary[]> {
  const { data, error } = await supabase
    .from('flowcharts')
    .select('id, slug, title, source')
    .order('sort_order')
    .order('title');
  if (error) throw error;
  return data ?? [];
}

interface NodeRow {
  id: number;
  node_key: string;
  kind: FlowchartNodeKind;
  section: string | null;
  family: FlowchartFamily;
  title: string;
  sources: string | null;
  body: string | null;
  sort_order: number;
  flowchart_node_herbs: {
    herb_id: number;
    note: string | null;
    sort_order: number;
    herbs: { common_name: string; plant_part: string | null } | null;
  }[];
}

export async function fetchFlowchart(slug: string): Promise<FlowchartData> {
  const { data: fc, error: fcErr } = await supabase
    .from('flowcharts')
    .select('id, slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels')
    .eq('slug', slug)
    .single();
  if (fcErr) throw fcErr;

  const [nodesRes, edgesRes, calloutsRes, sectionsRes, termsRes] = await Promise.all([
    supabase
      .from('flowchart_nodes')
      .select('id, node_key, kind, section, family, title, sources, body, sort_order, flowchart_node_herbs(herb_id, note, sort_order, herbs(common_name, plant_part))')
      .eq('flowchart_id', fc.id)
      .order('sort_order'),
    supabase
      .from('flowchart_edges')
      .select('id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order')
      .eq('flowchart_id', fc.id)
      .order('sort_order'),
    supabase
      .from('flowchart_callouts')
      .select('section, kind, title, body, sort_order')
      .eq('flowchart_id', fc.id)
      .order('sort_order'),
    supabase
      .from('flowchart_sections')
      .select('slug, title, group_name, intro, body, table_data, footer, sort_order')
      .eq('flowchart_id', fc.id)
      .order('sort_order'),
    supabase
      .from('flowchart_herb_terms')
      .select('term, herb_id')
      .eq('flowchart_id', fc.id),
  ]);
  for (const res of [nodesRes, edgesRes, calloutsRes, sectionsRes, termsRes]) {
    if (res.error) throw res.error;
  }

  const nodeRows = (nodesRes.data ?? []) as unknown as NodeRow[];
  const keyById = new Map<number, string>();
  const nodes = new Map<string, FlowchartNode>();
  for (const row of nodeRows) {
    keyById.set(row.id, row.node_key);
    nodes.set(row.node_key, {
      key: row.node_key,
      kind: row.kind,
      section: row.section,
      family: row.family,
      title: row.title,
      sources: row.sources,
      body: row.body,
      herbs: [...row.flowchart_node_herbs]
        .sort((a, b) => a.sort_order - b.sort_order)
        .map((h) => ({
          herbId: h.herb_id,
          name: h.herbs ? herbDisplayName(h.herbs.common_name, h.herbs.plant_part) : `Herb ${h.herb_id}`,
          note: h.note,
        })),
    });
  }

  const edges: FlowchartEdge[] = (edgesRes.data ?? []).map((e) => ({
    id: e.id,
    from: keyById.get(e.from_node_id) ?? '',
    to: keyById.get(e.to_node_id) ?? '',
    label: e.label,
    signs: e.signs,
    tongue: e.tongue,
    pulse: e.pulse,
    style: e.style,
  }));

  const outgoing = new Map<string, FlowchartEdge[]>();
  const incoming = new Map<string, FlowchartEdge[]>();
  for (const e of edges) {
    if (!outgoing.has(e.from)) outgoing.set(e.from, []);
    outgoing.get(e.from)!.push(e);
    if (!incoming.has(e.to)) incoming.set(e.to, []);
    incoming.get(e.to)!.push(e);
  }

  return {
    id: fc.id,
    slug: fc.slug,
    title: fc.title,
    source: fc.source,
    intro: fc.intro,
    howToUse: fc.how_to_use,
    rootKey: fc.root_node_key,
    sectionLabels: fc.section_labels ?? [],
    familyLabels: fc.family_labels ?? {},
    nodes,
    edges,
    outgoing,
    incoming,
    callouts: calloutsRes.data ?? [],
    sections: (sectionsRes.data ?? []).map((s) => ({
      slug: s.slug,
      title: s.title,
      groupName: s.group_name,
      intro: s.intro,
      body: s.body,
      table: s.table_data,
      footer: s.footer,
    })),
    herbTerms: (termsRes.data ?? []).map((t) => ({ term: t.term, herbId: t.herb_id })),
  };
}

// Shortest path from the root to a node. Solid edges are preferred so a
// cross-link (dashed) is only used when there is no other route.
export function pathToNode(data: FlowchartData, target: string): string[] {
  const search = (allowDashed: boolean): string[] | null => {
    const prev = new Map<string, string | null>([[data.rootKey, null]]);
    const queue = [data.rootKey];
    while (queue.length) {
      const key = queue.shift()!;
      if (key === target) {
        const path: string[] = [];
        for (let k: string | null = key; k !== null; k = prev.get(k) ?? null) path.unshift(k);
        return path;
      }
      for (const e of data.outgoing.get(key) ?? []) {
        if (!allowDashed && e.style === 'dashed') continue;
        if (!prev.has(e.to)) {
          prev.set(e.to, key);
          queue.push(e.to);
        }
      }
    }
    return null;
  };
  return search(false) ?? search(true) ?? [data.rootKey];
}

// Moving to a node: if it is already on the current path, step back to it;
// otherwise take the shortest route from the root.
export function jumpPath(data: FlowchartData, currentPath: string[], target: string): string[] {
  const idx = currentPath.indexOf(target);
  if (idx >= 0) return currentPath.slice(0, idx + 1);
  return pathToNode(data, target);
}

export function sectionLabel(data: FlowchartData, section: string | null): string | null {
  if (!section) return null;
  return data.sectionLabels.find((s) => s.key === section)?.label ?? section;
}

export function familyLabel(data: FlowchartData, family: FlowchartFamily): string {
  return data.familyLabels[family] ?? FAMILY_STYLES[family].label;
}

// Visual palette per family. Tailwind classes for cards; hex for the map minimap.
export const FAMILY_STYLES: Record<FlowchartFamily, { card: string; chip: string; dot: string; hex: string; label: string }> = {
  neutral: {
    card: 'bg-white border-gray-300 text-gray-900 dark:bg-gray-800 dark:border-gray-600 dark:text-gray-100',
    chip: 'bg-gray-100 text-gray-700 dark:bg-gray-700 dark:text-gray-200',
    dot: 'bg-gray-400',
    hex: '#9ca3af',
    label: 'General',
  },
  heat: {
    card: 'bg-red-50 border-red-300 text-red-950 dark:bg-red-950/40 dark:border-red-700 dark:text-red-50',
    chip: 'bg-red-100 text-red-800 dark:bg-red-900/60 dark:text-red-100',
    dot: 'bg-red-500',
    hex: '#ef4444',
    label: 'Full heat',
  },
  empty_heat: {
    card: 'bg-orange-50 border-orange-300 text-orange-950 dark:bg-orange-950/40 dark:border-orange-700 dark:text-orange-50',
    chip: 'bg-orange-100 text-orange-800 dark:bg-orange-900/60 dark:text-orange-100',
    dot: 'bg-orange-500',
    hex: '#f97316',
    label: 'Empty heat',
  },
  cold: {
    card: 'bg-sky-50 border-sky-300 text-sky-950 dark:bg-sky-950/40 dark:border-sky-700 dark:text-sky-50',
    chip: 'bg-sky-100 text-sky-800 dark:bg-sky-900/60 dark:text-sky-100',
    dot: 'bg-sky-500',
    hex: '#0ea5e9',
    label: 'Cold / depleted',
  },
  stuck: {
    card: 'bg-violet-50 border-violet-300 text-violet-950 dark:bg-violet-950/40 dark:border-violet-700 dark:text-violet-50',
    chip: 'bg-violet-100 text-violet-800 dark:bg-violet-900/60 dark:text-violet-100',
    dot: 'bg-violet-500',
    hex: '#8b5cf6',
    label: 'Stuck',
  },
  damp: {
    card: 'bg-emerald-50 border-emerald-300 text-emerald-950 dark:bg-emerald-950/40 dark:border-emerald-700 dark:text-emerald-50',
    chip: 'bg-emerald-100 text-emerald-800 dark:bg-emerald-900/60 dark:text-emerald-100',
    dot: 'bg-emerald-500',
    hex: '#10b981',
    label: 'Damp / phlegm',
  },
  rhythm: {
    card: 'bg-amber-50 border-amber-300 text-amber-950 dark:bg-amber-950/40 dark:border-amber-700 dark:text-amber-50',
    chip: 'bg-amber-100 text-amber-800 dark:bg-amber-900/60 dark:text-amber-100',
    dot: 'bg-amber-500',
    hex: '#f59e0b',
    label: 'Rhythm',
  },
  stop: {
    card: 'bg-yellow-50 border-yellow-500 text-yellow-950 dark:bg-yellow-950/40 dark:border-yellow-600 dark:text-yellow-50',
    chip: 'bg-yellow-100 text-yellow-900 dark:bg-yellow-900/60 dark:text-yellow-100',
    dot: 'bg-yellow-500',
    hex: '#eab308',
    label: 'Caution / refer',
  },
};
