// Export / import of a user's personal data (tags + herb notes) as a JSON file.
// Herbs are referenced by id AND names, so an import can fall back to name
// matching if ids ever differ between databases.

import { supabase } from '@/lib/supabase';

export const EXPORT_APP = 'herbal-visualizer';
// v1: tags + notes. v2: adds inventory (v1 files still import, with no inventory).
export const EXPORT_VERSION = 2;

interface HerbRef { herb_id: number; common_name: string; latin_name: string }

export interface ExportFile {
  app: typeof EXPORT_APP;
  version: number;
  exported_at: string;
  tags: { tag_text: string; herbs: HerbRef[] }[];
  notes: (HerbRef & { content_html: string; plain_text: string; updated_at: string })[];
  inventory: (HerbRef & { in_stock: boolean; notes: string; updated_at: string })[];
}

export type NoteConflictStrategy = 'keep' | 'replace' | 'append';

export interface ImportPreview {
  file: ExportFile;
  tagCount: number;
  newTagCount: number;
  assignmentCount: number;
  noteCount: number;
  newNoteCount: number;
  identicalNoteCount: number;
  conflictingNotes: { herb_id: number; common_name: string }[];
  inventoryCount: number;
  newInventoryCount: number;
  conflictingInventory: { herb_id: number; common_name: string }[];
  unmatchedHerbs: string[];
  /** file herb_id -> herb_id in this database */
  herbIdMap: Map<number, number>;
}

export interface ImportResult {
  tagsCreated: number;
  assignmentsAdded: number;
  notesAdded: number;
  notesReplaced: number;
  notesAppended: number;
  notesKept: number;
  inventoryAdded: number;
  inventoryReplaced: number;
  inventoryMerged: number;
  inventoryKept: number;
  unmatchedHerbs: string[];
}

// Supabase caps responses at 1000 rows; page through to be safe.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
async function fetchAll<T>(build: () => any): Promise<T[]> {
  const pageSize = 1000;
  const out: T[] = [];
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await build().range(from, from + pageSize - 1);
    if (error) throw new Error(error.message);
    out.push(...((data ?? []) as T[]));
    if (!data || data.length < pageSize) break;
  }
  return out;
}

function chunk<T>(arr: T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
  return out;
}

async function requireUserId(): Promise<string> {
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) throw new Error('You need to be logged in.');
  return user.id;
}

type HerbJoin = { common_name: string; latin_name: string } | null;

// ─── Export ──────────────────────────────────────────────────────────────────

export async function buildExport(): Promise<ExportFile> {
  await requireUserId();
  const [tags, assignments, notes, inventory] = await Promise.all([
    fetchAll<{ id: number; tag_text: string }>(() =>
      supabase.from('user_tags').select('id, tag_text').order('tag_text')),
    fetchAll<{ tag_id: number; herb_id: number; herbs: HerbJoin }>(() =>
      supabase.from('user_herb_tag_assignments').select('tag_id, herb_id, herbs ( common_name, latin_name )').order('id')),
    fetchAll<{ herb_id: number; content_html: string; plain_text: string; updated_at: string; herbs: HerbJoin }>(() =>
      supabase.from('user_herb_notes').select('herb_id, content_html, plain_text, updated_at, herbs ( common_name, latin_name )').order('herb_id')),
    fetchAll<{ herb_id: number; in_stock: boolean; notes: string; updated_at: string; herbs: HerbJoin }>(() =>
      supabase.from('user_inventory').select('herb_id, in_stock, notes, updated_at, herbs ( common_name, latin_name )').order('herb_id')),
  ]);

  const herbsByTag = new Map<number, HerbRef[]>();
  for (const a of assignments) {
    const list = herbsByTag.get(a.tag_id) ?? [];
    list.push({ herb_id: a.herb_id, common_name: a.herbs?.common_name ?? '', latin_name: a.herbs?.latin_name ?? '' });
    herbsByTag.set(a.tag_id, list);
  }

  return {
    app: EXPORT_APP,
    version: EXPORT_VERSION,
    exported_at: new Date().toISOString(),
    tags: tags.map((t) => ({ tag_text: t.tag_text, herbs: herbsByTag.get(t.id) ?? [] })),
    notes: notes.map((n) => ({
      herb_id: n.herb_id,
      common_name: n.herbs?.common_name ?? '',
      latin_name: n.herbs?.latin_name ?? '',
      content_html: n.content_html,
      plain_text: n.plain_text,
      updated_at: n.updated_at,
    })),
    inventory: inventory.map((i) => ({
      herb_id: i.herb_id,
      common_name: i.herbs?.common_name ?? '',
      latin_name: i.herbs?.latin_name ?? '',
      in_stock: i.in_stock,
      notes: i.notes,
      updated_at: i.updated_at,
    })),
  };
}

export function downloadExport(data: ExportFile) {
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `herbal-visualizer-my-data-${data.exported_at.slice(0, 10)}.json`;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}

// ─── Delete ──────────────────────────────────────────────────────────────────

/** Deletes all of the user's personal data (not the login account). Assignments go before tags. */
export async function deleteAllUserData(): Promise<void> {
  const userId = await requireUserId();
  for (const table of ['user_herb_tag_assignments', 'user_tags', 'user_herb_notes', 'user_inventory'] as const) {
    const { error } = await supabase.from(table).delete().eq('user_id', userId);
    if (error) throw new Error(`Could not delete ${table}: ${error.message}`);
  }
}

// ─── Import ──────────────────────────────────────────────────────────────────

export function parseExportFile(text: string): ExportFile {
  let raw: unknown;
  try { raw = JSON.parse(text); } catch { throw new Error('That file is not valid JSON.'); }
  const f = raw as Partial<ExportFile>;
  if (f?.app !== EXPORT_APP) throw new Error('That file is not a Herbal Visualizer data export.');
  if (typeof f.version !== 'number' || f.version > EXPORT_VERSION) {
    throw new Error(`Unsupported export version (${String(f.version)}). Update the app and try again.`);
  }
  if (!Array.isArray(f.tags) || !Array.isArray(f.notes)) throw new Error('The export file is missing its tags or notes.');
  if (f.inventory !== undefined && !Array.isArray(f.inventory)) throw new Error('The export file has an invalid inventory section.');
  return { ...f, inventory: f.inventory ?? [] } as ExportFile;
}

/** Resolve the file's herb ids against this database (id first, then latin + common name). */
async function resolveHerbs(refs: HerbRef[]): Promise<{ map: Map<number, number>; unmatched: string[] }> {
  const unique = new Map<number, HerbRef>();
  for (const r of refs) unique.set(r.herb_id, r);
  const ids = [...unique.keys()];

  const found = new Map<number, { common_name: string; latin_name: string }>();
  for (const part of chunk(ids, 200)) {
    const { data, error } = await supabase.from('herbs').select('id, common_name, latin_name').in('id', part);
    if (error) throw new Error(error.message);
    for (const h of (data ?? []) as { id: number; common_name: string; latin_name: string }[]) found.set(h.id, h);
  }

  const norm = (s: string) => s.trim().toLowerCase();
  const map = new Map<number, number>();
  const needNameMatch: HerbRef[] = [];
  for (const [id, ref] of unique) {
    const h = found.get(id);
    // Same id but a different herb (names don't match) is treated as a miss
    if (h && (norm(h.latin_name) === norm(ref.latin_name) || norm(h.common_name) === norm(ref.common_name) || !ref.latin_name)) {
      map.set(id, id);
    } else {
      needNameMatch.push(ref);
    }
  }

  const unmatched: string[] = [];
  if (needNameMatch.length > 0) {
    const latinNames = [...new Set(needNameMatch.map((r) => r.latin_name).filter(Boolean))];
    const candidates: { id: number; common_name: string; latin_name: string }[] = [];
    for (const part of chunk(latinNames, 100)) {
      const { data, error } = await supabase.from('herbs').select('id, common_name, latin_name').in('latin_name', part);
      if (error) throw new Error(error.message);
      candidates.push(...((data ?? []) as typeof candidates));
    }
    for (const ref of needNameMatch) {
      const sameLatin = candidates.filter((c) => norm(c.latin_name) === norm(ref.latin_name));
      const match = sameLatin.find((c) => norm(c.common_name) === norm(ref.common_name)) ?? (sameLatin.length === 1 ? sameLatin[0] : undefined);
      if (match) map.set(ref.herb_id, match.id);
      else unmatched.push(ref.common_name || ref.latin_name || `herb #${ref.herb_id}`);
    }
  }
  return { map, unmatched };
}

export async function previewImport(file: ExportFile): Promise<ImportPreview> {
  await requireUserId();
  const allRefs: HerbRef[] = [...file.tags.flatMap((t) => t.herbs), ...file.notes, ...file.inventory];
  const [{ map, unmatched }, existingTags, existingNotes, existingInventory] = await Promise.all([
    resolveHerbs(allRefs),
    fetchAll<{ tag_text: string }>(() => supabase.from('user_tags').select('tag_text').order('id')),
    fetchAll<{ herb_id: number; content_html: string }>(() => supabase.from('user_herb_notes').select('herb_id, content_html').order('id')),
    fetchAll<{ herb_id: number; in_stock: boolean; notes: string }>(() => supabase.from('user_inventory').select('herb_id, in_stock, notes').order('id')),
  ]);

  const existingInvMap = new Map(existingInventory.map((i) => [i.herb_id, i]));
  let newInventoryCount = 0;
  const conflictingInventory: ImportPreview['conflictingInventory'] = [];
  for (const i of file.inventory) {
    const target = map.get(i.herb_id);
    if (target === undefined) continue;
    const existing = existingInvMap.get(target);
    if (!existing) newInventoryCount++;
    else if (inventoryDiffers(existing, i)) conflictingInventory.push({ herb_id: target, common_name: i.common_name });
  }

  const existingTagSet = new Set(existingTags.map((t) => t.tag_text.trim().toLowerCase()));
  const existingNoteMap = new Map(existingNotes.map((n) => [n.herb_id, n.content_html]));

  let newNoteCount = 0;
  let identicalNoteCount = 0;
  const conflictingNotes: ImportPreview['conflictingNotes'] = [];
  for (const n of file.notes) {
    const target = map.get(n.herb_id);
    if (target === undefined || !n.plain_text.trim()) continue;
    const existing = existingNoteMap.get(target);
    if (existing === undefined) newNoteCount++;
    else if (existing === n.content_html) identicalNoteCount++;
    else conflictingNotes.push({ herb_id: target, common_name: n.common_name });
  }

  return {
    file,
    tagCount: file.tags.length,
    newTagCount: new Set(file.tags.map((t) => t.tag_text.trim().toLowerCase()).filter((t) => t && !existingTagSet.has(t))).size,
    assignmentCount: file.tags.reduce((sum, t) => sum + t.herbs.filter((h) => map.has(h.herb_id)).length, 0),
    noteCount: file.notes.length,
    newNoteCount,
    identicalNoteCount,
    conflictingNotes,
    inventoryCount: file.inventory.length,
    newInventoryCount,
    conflictingInventory,
    unmatchedHerbs: unmatched,
    herbIdMap: map,
  };
}

function inventoryDiffers(a: { in_stock: boolean; notes: string }, b: { in_stock: boolean; notes: string }) {
  return a.in_stock !== b.in_stock || a.notes.trim() !== b.notes.trim();
}

export async function applyImport(preview: ImportPreview, strategy: NoteConflictStrategy): Promise<ImportResult> {
  const userId = await requireUserId();
  const { file, herbIdMap } = preview;
  const result: ImportResult = {
    tagsCreated: 0, assignmentsAdded: 0, notesAdded: 0, notesReplaced: 0, notesAppended: 0, notesKept: 0,
    inventoryAdded: 0, inventoryReplaced: 0, inventoryMerged: 0, inventoryKept: 0,
    unmatchedHerbs: preview.unmatchedHerbs,
  };

  // ── Tags: match existing by text (case-insensitive), create the rest
  const existingTags = await fetchAll<{ id: number; tag_text: string }>(() =>
    supabase.from('user_tags').select('id, tag_text').order('id'));
  const tagIdByText = new Map(existingTags.map((t) => [t.tag_text.trim().toLowerCase(), t.id]));
  const toCreate = [...new Map(
    file.tags
      .map((t) => t.tag_text.trim())
      .filter((t) => t && !tagIdByText.has(t.toLowerCase()))
      .map((t) => [t.toLowerCase(), t] as const),
  ).values()];
  for (const part of chunk(toCreate, 200)) {
    const { data, error } = await supabase
      .from('user_tags')
      .insert(part.map((tag_text) => ({ user_id: userId, tag_text })))
      .select('id, tag_text');
    if (error) throw new Error(error.message);
    for (const t of (data ?? []) as { id: number; tag_text: string }[]) tagIdByText.set(t.tag_text.trim().toLowerCase(), t.id);
    result.tagsCreated += data?.length ?? 0;
  }

  // ── Tag assignments: insert, ignoring ones that already exist
  const existingAssignments = await fetchAll<{ tag_id: number; herb_id: number }>(() =>
    supabase.from('user_herb_tag_assignments').select('tag_id, herb_id').order('id'));
  const assignmentKeys = new Set(existingAssignments.map((a) => `${a.tag_id}:${a.herb_id}`));
  const newAssignments: { user_id: string; tag_id: number; herb_id: number }[] = [];
  for (const t of file.tags) {
    const tagId = tagIdByText.get(t.tag_text.trim().toLowerCase());
    if (tagId === undefined) continue;
    for (const h of t.herbs) {
      const herbId = herbIdMap.get(h.herb_id);
      if (herbId === undefined) continue;
      const key = `${tagId}:${herbId}`;
      if (assignmentKeys.has(key)) continue;
      assignmentKeys.add(key);
      newAssignments.push({ user_id: userId, tag_id: tagId, herb_id: herbId });
    }
  }
  for (const part of chunk(newAssignments, 500)) {
    const { error } = await supabase.from('user_herb_tag_assignments').insert(part);
    if (error) throw new Error(error.message);
    result.assignmentsAdded += part.length;
  }

  // ── Notes
  const existingNotes = await fetchAll<{ herb_id: number; content_html: string; plain_text: string }>(() =>
    supabase.from('user_herb_notes').select('herb_id, content_html, plain_text').order('id'));
  const existingByHerb = new Map(existingNotes.map((n) => [n.herb_id, n]));
  const now = new Date().toISOString();
  const upserts = new Map<number, { user_id: string; herb_id: number; content_html: string; plain_text: string; updated_at: string }>();

  for (const n of file.notes) {
    const herbId = herbIdMap.get(n.herb_id);
    if (herbId === undefined || !n.plain_text.trim()) continue;
    const existing = upserts.get(herbId) ?? existingByHerb.get(herbId);
    if (!existing) {
      upserts.set(herbId, { user_id: userId, herb_id: herbId, content_html: n.content_html, plain_text: n.plain_text, updated_at: now });
      result.notesAdded++;
    } else if (existing.content_html === n.content_html) {
      continue;
    } else if (strategy === 'replace') {
      upserts.set(herbId, { user_id: userId, herb_id: herbId, content_html: n.content_html, plain_text: n.plain_text, updated_at: now });
      result.notesReplaced++;
    } else if (strategy === 'append') {
      upserts.set(herbId, {
        user_id: userId,
        herb_id: herbId,
        content_html: `${existing.content_html}<hr><p><em>Imported ${now.slice(0, 10)}:</em></p>${n.content_html}`,
        plain_text: `${existing.plain_text}\n\nImported ${now.slice(0, 10)}:\n${n.plain_text}`,
        updated_at: now,
      });
      result.notesAppended++;
    } else {
      result.notesKept++;
    }
  }
  for (const part of chunk([...upserts.values()], 200)) {
    const { error } = await supabase.from('user_herb_notes').upsert(part, { onConflict: 'user_id,herb_id' });
    if (error) throw new Error(error.message);
  }

  // ── Inventory: same keep / replace / append choice as notes.
  // "append" merges: in stock if either says so, notes combined.
  const existingInv = await fetchAll<{ herb_id: number; in_stock: boolean; notes: string }>(() =>
    supabase.from('user_inventory').select('herb_id, in_stock, notes').order('id'));
  const invByHerb = new Map(existingInv.map((i) => [i.herb_id, i]));
  const invUpserts = new Map<number, { user_id: string; herb_id: number; in_stock: boolean; notes: string; updated_at: string }>();

  for (const i of file.inventory) {
    const herbId = herbIdMap.get(i.herb_id);
    if (herbId === undefined) continue;
    const fileRow = { in_stock: !!i.in_stock, notes: i.notes ?? '' };
    const existing = invUpserts.get(herbId) ?? invByHerb.get(herbId);
    if (!existing) {
      invUpserts.set(herbId, { user_id: userId, herb_id: herbId, ...fileRow, updated_at: now });
      result.inventoryAdded++;
    } else if (!inventoryDiffers(existing, fileRow)) {
      continue;
    } else if (strategy === 'replace') {
      invUpserts.set(herbId, { user_id: userId, herb_id: herbId, ...fileRow, updated_at: now });
      result.inventoryReplaced++;
    } else if (strategy === 'append') {
      const a = existing.notes.trim();
      const b = fileRow.notes.trim();
      invUpserts.set(herbId, {
        user_id: userId,
        herb_id: herbId,
        in_stock: existing.in_stock || fileRow.in_stock,
        notes: !b || a === b ? existing.notes : !a ? fileRow.notes : `${existing.notes}\n\nImported ${now.slice(0, 10)}:\n${fileRow.notes}`,
        updated_at: now,
      });
      result.inventoryMerged++;
    } else {
      result.inventoryKept++;
    }
  }
  for (const part of chunk([...invUpserts.values()], 200)) {
    const { error } = await supabase.from('user_inventory').upsert(part, { onConflict: 'user_id,herb_id' });
    if (error) throw new Error(error.message);
  }

  return result;
}
