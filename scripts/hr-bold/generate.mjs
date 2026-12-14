#!/usr/bin/env node
// Generate a migration that adds curated <strong> / herb-link markup to Herbal Reality
// Clinical References notes (herbal.herb_source_notes, source short_name = 'herbal_reality').
//
// Usage: node scripts/hr-bold/generate.mjs <curation.json> <migration-number> <title-slug>
//
// Curation file format (one entry per herb id):
// {
//   "1234": {
//     "name": "California Poppy",                      // for comments only
//     "bold":    ["hypnotic", "neuralgia", ...],        // actions, body systems, disorders (all occurrences)
//     "herbs":   ["passionflower", "skullcap=2274"],   // other herbs: bold + linked to ?herb=ID ("name=ID" pins the id)
//     "caution": ["exact contraindication clause", ...] // whole clause bolded, nothing nested inside
//   }
// }
// Herb names resolve via scripts/hr-bold/herb-aliases.json first, then an exact
// case-insensitive common_name match in the DB (non-TCM preferred, lowest id).
//
// Matching is case-insensitive on word boundaries (letters, digits and hyphens count as word chars),
// longest term first, never overlapping. The text is never changed: the script verifies that
// stripping the tags gives back the exact original content.

import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = join(HERE, '..', '..');
const PSQL = '/opt/homebrew/Cellar/libpq/18.6/bin/psql';
const PSQL_ARGS = ['-h', '127.0.0.1', '-p', '54322', '-U', 'postgres', '-d', 'postgres', '-At', '-c'];

const [curationPath, migNum, titleSlug] = process.argv.slice(2);
if (!curationPath || !migNum || !titleSlug) {
  console.error('Usage: node generate.mjs <curation.json> <migration-number> <title-slug>');
  process.exit(1);
}

const sql = (q) => execFileSync(PSQL, [...PSQL_ARGS, q], { env: { ...process.env, PGPASSWORD: 'postgres' } }).toString();
const curation = JSON.parse(readFileSync(curationPath, 'utf8'));
const aliasPath = join(HERE, 'herb-aliases.json');
const aliases = existsSync(aliasPath) ? JSON.parse(readFileSync(aliasPath, 'utf8')) : {};

const herbIds = Object.keys(curation).map(Number);
const notes = JSON.parse(sql(`
  SELECT coalesce(json_agg(json_build_object('herb_id', n.herb_id, 'section', n.section_type, 'content', n.content)
         ORDER BY n.herb_id, n.section_type), '[]')
  FROM herbal.herb_source_notes n JOIN herbal.sources s ON s.id = n.source_id
  WHERE s.short_name = 'herbal_reality' AND n.herb_id IN (${herbIds.join(',')})`));

const allHerbs = JSON.parse(sql(`SELECT json_agg(json_build_object('id', id, 'name', lower(common_name), 'tcm', coalesce(is_tcm, false))) FROM herbal.herbs`));

function resolveHerb(name) {
  const key = name.toLowerCase();
  if (aliases[key] != null) return aliases[key];
  const hits = allHerbs.filter((h) => h.name === key).sort((a, b) => (a.tcm - b.tcm) || (a.id - b.id));
  return hits.length ? hits[0].id : null;
}

const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const termRe = (t) => new RegExp(`(?<![A-Za-z0-9-])${esc(t)}(?![A-Za-z0-9-])`, 'gi');

const problems = [];
const updates = [];

for (const id of herbIds) {
  const cur = curation[id];
  const herbNotes = notes.filter((n) => n.herb_id === id);
  if (!herbNotes.length) { problems.push(`${id} ${cur.name}: no herbal_reality notes`); continue; }

  const herbLinks = (cur.herbs ?? []).map((entry) => {
    // "name=ID" pins the link for this herb only (e.g. "skullcap=2274" where the text means Chinese skullcap)
    const [name, pinned] = entry.split('=');
    const hid = pinned ? Number(pinned) : resolveHerb(name);
    if (hid == null) problems.push(`${id} ${cur.name}: herb "${name}" not found (add to herb-aliases.json)`);
    if (hid === id) problems.push(`${id} ${cur.name}: herb "${name}" is the subject herb, put it in "bold"`);
    return { term: name, id: hid };
  });

  const used = new Set();
  for (const note of herbNotes) {
    const text = note.content;
    const spans = []; // {start, end, open, close}
    const free = (s, e) => spans.every((sp) => e <= sp.start || s >= sp.end);
    const add = (s, e, open, close) => { if (free(s, e)) { spans.push({ start: s, end: e, open, close }); return true; } return false; };
    // Reserve "Label:" lead-ins (bolded by the UI with the same regexes as HerbView.tsx) so no markup lands inside them
    for (const m of text.matchAll(/^([^:\n<>]{2,50}):(?=\s)/gm)) add(m.index, m.index + m[0].length, '', '');
    for (const m of text.matchAll(/([.;]\s+)([A-Z][A-Za-z0-9'’&\- ]{1,40}(?:\s?\([^)<>]{1,40}\))?):(?=\s)/g)) {
      const s = m.index + m[1].length;
      add(s, s + m[2].length + 1, '', '');
    }

    for (const clause of cur.caution ?? []) {
      let from = 0, idx;
      while ((idx = text.indexOf(clause, from)) !== -1) {
        if (add(idx, idx + clause.length, '<strong>', '</strong>')) used.add('c:' + clause);
        from = idx + clause.length;
      }
    }
    const terms = [
      ...herbLinks.filter((h) => h.id != null && h.id !== id).map((h) => ({ term: h.term, kind: 'h', id: h.id })),
      ...(cur.bold ?? []).map((t) => ({ term: t, kind: 'b' })),
    ].sort((a, b) => b.term.length - a.term.length);
    for (const t of terms) {
      for (const m of text.matchAll(termRe(t.term))) {
        const open = t.kind === 'h' ? `<a href="?herb=${t.id}"><strong>` : '<strong>';
        const close = t.kind === 'h' ? '</strong></a>' : '</strong>';
        if (add(m.index, m.index + m[0].length, open, close)) used.add(t.kind + ':' + t.term.toLowerCase());
      }
    }

    spans.sort((a, b) => a.start - b.start);
    let out = '', pos = 0;
    for (const sp of spans) { out += text.slice(pos, sp.start) + sp.open + text.slice(sp.start, sp.end) + sp.close; pos = sp.end; }
    out += text.slice(pos);

    if (out.replace(/<[^>]+>/g, '') !== text) problems.push(`${id} ${cur.name} ${note.section}: stripped output differs from original`);
    if (out.includes('$hr$')) problems.push(`${id} ${cur.name} ${note.section}: content contains $hr$`);
    if (out !== text) updates.push({ id, name: cur.name, section: note.section, content: out });
  }

  for (const c of cur.caution ?? []) if (!used.has('c:' + c)) problems.push(`${id} ${cur.name}: caution clause not found: "${c}"`);
  for (const h of herbLinks) if (h.id != null && h.id !== id && !used.has('h:' + h.term.toLowerCase())) problems.push(`${id} ${cur.name}: herb "${h.term}" not found in text`);
  for (const b of cur.bold ?? []) if (!used.has('b:' + b.toLowerCase())) problems.push(`${id} ${cur.name}: term "${b}" not found in text`);
}

if (problems.length) {
  console.error('Problems:\n  ' + problems.join('\n  '));
  process.exit(1);
}

const names = herbIds.map((id) => curation[id].name).sort((a, b) => a.localeCompare(b));
const file = join(ROOT, 'supabase', 'migrations', `${migNum}_${titleSlug}.sql`);
const body = [
  `-- ${migNum}: Herbal Reality Clinical References - curated bold + herb links (${names[0]} to ${names[names.length - 1]}, ${herbIds.length} herbs)`,
  '--',
  '-- Generated by scripts/hr-bold/generate.mjs from scripts/hr-bold/' + curationPath.split('/').pop() + '.',
  '-- Markup only: the text is unchanged (verified by stripping tags). Same convention as class_notes_synopsis:',
  '-- <strong> for actions, body systems, disorders and contraindication clauses; <a href="?herb=ID"><strong> for other herbs.',
  '-- Line-start and source labels ("Nervous:", "Culpeper:") are bolded by the UI, not here.',
  '',
  ...updates.map((u) => [
    `-- ${u.name} (${u.id}) - ${u.section}`,
    `UPDATE herbal.herb_source_notes SET content = $hr$${u.content}$hr$`,
    `WHERE herb_id = ${u.id} AND section_type = '${u.section}'`,
    `  AND source_id = (SELECT id FROM herbal.sources WHERE short_name = 'herbal_reality');`,
    '',
  ].join('\n')),
].join('\n');
writeFileSync(file, body);
console.log(`Wrote ${file}: ${updates.length} notes updated for ${herbIds.length} herbs`);
