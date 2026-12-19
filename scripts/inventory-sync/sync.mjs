#!/usr/bin/env node
// Inventory sync: Obsidian "Herbal Instances" notes -> prod, then prod -> local.
//
//   npm run sync-inventory               # full sync
//   npm run sync-inventory -- --dry-run  # show the plan, write nothing
//   add --verbose for full lists, --allow-deletes if more than 15 rows would be deleted
//
// Step 1 (Obsidian -> prod), keyed by user_inventory_items.obsidian_key:
//   - new note (or new herb / extra container in a note) -> insert with its starting quantity
//   - existing row -> update only what Obsidian owns: preparation, cut, location, cost per lb
//     (quantity, unit and notes belong to the app once the row exists)
//   - note deleted or moved to Archive -> row deleted
//   - rows with no obsidian_key (added in the app) are never touched
//   - first run: existing unlinked rows are adopted when herb, preparation, unit and
//     location match a note, so nothing is duplicated
// Step 2 (prod -> local): local inventory for the same user is replaced with prod's.
//
// Env: .env.prod and .env.local (NEXT_PUBLIC_SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY),
//      INVENTORY_SYNC_EMAIL in .env.local (the account that owns the inventory).
// Herb matching misses can be fixed in herb-aliases.json: { "<Obsidian herb name>": "<DB common_name>" },
// or { "name": "<DB common_name>", "plant_part": "<herbs.plant_part>" } when the DB has one row per
// part (two "Dandelion": leaf and root), or null to skip that herb on purpose.
// Names, not ids: local and prod herb ids can differ.

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';
import { createClient } from '@supabase/supabase-js';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(HERE, '../..');
const VAULT = path.join(os.homedir(), 'Obsidian/Obsidian Vault');
const INSTANCES_DIR = path.join(VAULT, 'Databases/Herbal Instances/Data');
const HERBS_DIR = path.join(VAULT, 'Databases/Herbs/Data');
const ALIASES_FILE = path.join(HERE, 'herb-aliases.json');

const DRY = process.argv.includes('--dry-run');
const VERBOSE = process.argv.includes('--verbose');
const ALLOW_DELETES = process.argv.includes('--allow-deletes');
const MAX_DELETES = 15;
const SKIP = Symbol('skip'); // herb-aliases.json value null

// ─── env / clients ───────────────────────────────────────────────────────────

function readEnv(file) {
  const out = {};
  for (const line of fs.readFileSync(path.join(REPO, file), 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) out[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
  return out;
}
const envLocal = readEnv('.env.local');
const envProd = readEnv('.env.prod');
const EMAIL = process.env.INVENTORY_SYNC_EMAIL || envLocal.INVENTORY_SYNC_EMAIL;
if (!EMAIL) fail('Set INVENTORY_SYNC_EMAIL in .env.local');

const client = (env) => createClient(env.NEXT_PUBLIC_SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, {
  db: { schema: 'herbal' }, auth: { persistSession: false },
});
const prod = client(envProd);
const local = client(envLocal);

function fail(msg) { console.error(`\n✗ ${msg}`); process.exit(1); }

async function fetchAll(db, table, columns, filter = (q) => q) {
  const rows = [];
  for (let from = 0; ; from += 1000) {
    const { data, error } = await filter(db.from(table).select(columns)).order('id').range(from, from + 999);
    if (error && DRY && table === 'user_inventory') { console.log(`(${table}: ${error.message}; run migration 539. Previewing without it)`); return rows; }
    if (error) fail(`${table}: ${error.message}`);
    rows.push(...data);
    if (data.length < 1000) return rows;
  }
}

async function userIdFor(db, label) {
  for (let page = 1; ; page++) {
    const { data, error } = await db.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) fail(`${label} users: ${error.message}`);
    const u = data.users.find((x) => x.email?.toLowerCase() === EMAIL.toLowerCase());
    if (u) return u.id;
    if (data.users.length < 1000) fail(`No ${label} user with INVENTORY_SYNC_EMAIL`);
  }
}

// ─── Obsidian parsing ────────────────────────────────────────────────────────

function parseFrontmatter(text) {
  const m = text.match(/^---\n([\s\S]*?)\n---/);
  const fm = {};
  if (!m) return fm;
  let key = null;
  for (const line of m[1].split('\n')) {
    const item = line.match(/^\s+-\s+(.*)$/) || line.match(/^-\s+(.*)$/);
    if (item && key) { (fm[key] = Array.isArray(fm[key]) ? fm[key] : []).push(clean(item[1])); continue; }
    const kv = line.match(/^([^:]+):\s*(.*)$/);
    if (kv) { key = kv[1].trim(); fm[key] = kv[2].trim() === '' ? [] : clean(kv[2]); }
  }
  return fm;
}
const clean = (v) => v.trim().replace(/^["']|["']$/g, '');
const missing = (v) => v == null || v === '' || v === 'null' || v === 'undefined' || /<%/.test(v);

function herbLinks(text) {
  const line = text.split('\n').find((l) => l.startsWith('Herb_relation::'));
  if (!line) return [];
  return [...line.matchAll(/\[\[([^\]|]+)(?:\|[^\]]*)?\]\]/g)].map((m) => path.basename(m[1].trim(), '.md'));
}

const LIQUID_PREPS = ['tincture', 'glycerite', 'vinegar', 'oxymel', 'honey', 'syrup', 'cordial',
  'oil', 'salve', 'essential-oil', 'essence', 'spray', 'capsule'];
const DRY_CUTS = ['whole', 'powder', 'root', 'leaf', 'resin'];

// Same rules as migration 500, applied to a note's Form list
function prepAndCut(forms) {
  const f = forms.map((x) => x.toLowerCase().trim().replace(/\s+/g, '-'));
  const prep = f.find((x) => LIQUID_PREPS.includes(x));
  if (prep) return { preparation: prep, cut: null };
  if (f.includes('dry') || f.includes('dried')) return { preparation: 'dried', cut: f.find((x) => DRY_CUTS.includes(x)) ?? null };
  const cut = f.find((x) => DRY_CUTS.includes(x));
  if (cut) return { preparation: 'dried', cut };
  return { preparation: 'other', cut: null };
}

// "Cost per lb": "$12.50", "12.5", "$1,200" -> 12.5; blank or unparseable -> null
function parseCost(raw) {
  if (Array.isArray(raw) || missing(raw)) return null;
  const n = Number(String(raw).replace(/[$,\s]/g, ''));
  return Number.isFinite(n) && n >= 0 ? Math.round(n * 100) / 100 : null;
}

function unitFor(rawUnit, preparation) {
  const u = String(rawUnit ?? '').toLowerCase();
  if (u === 'cup') return 'cup';
  if (u === 'ounce') return ['dried', 'salve'].includes(preparation) ? 'oz' : 'fl oz';
  return null;
}

// ─── herb matching ───────────────────────────────────────────────────────────

const norm = (s) => String(s ?? '').toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, ' ').trim();

function buildHerbMatcher(herbs, inUse) {
  const aliases = fs.existsSync(ALIASES_FILE) ? JSON.parse(fs.readFileSync(ALIASES_FILE, 'utf8')) : {};
  const byLatin = new Map(), byCommon = new Map(), byPart = new Map();
  const add = (map, k, h) => { if (!k) return; const a = map.get(k) ?? []; a.push(h); map.set(k, a); };
  for (const h of herbs) {
    add(byLatin, norm(h.latin_name), h);
    add(byCommon, norm(h.common_name), h);
    // "Jujube / Chinese Red Date" can match "Jujube" or "Chinese Red Date", but only as a last resort
    const parts = String(h.common_name ?? '').split(' / ');
    if (parts.length > 1) for (const n of parts) add(byPart, norm(n), h);
  }
  // duplicate herb rows (two "Rose", two "Elder"): prefer the one already in your inventory, then the oldest
  const best = (hits) => [...hits].sort((a, b) => (inUse.get(b.id) ?? 0) - (inUse.get(a.id) ?? 0) || a.id - b.id)[0].id;
  const herbNotes = new Map();

  // Some herbs have one DB row per plant part (Rose hips / petal, Nettle leaf / root). Obsidian
  // links the herb, not the part, so pick the part row from the note's Plant Part and file name.
  const PART_WORDS = {
    root: ['root'], leaf: ['leaf', 'leaves'], berry: ['berry', 'berries', 'fruit'], hips: ['hip', 'fruit'],
    flower: ['flower', 'blossom'], flowers: ['flower', 'blossom'], petal: ['petal', 'flower', 'absolute'],
    'leaf & flower': ['leaf', 'leaves', 'flower'], bark: ['bark'], straw: ['straw'], 'milky oats': ['milky'],
    colloidal: ['colloidal'], 'whole herb': ['whole herb'],
  };
  const partScore = (h, text) => (PART_WORDS[String(h.plant_part ?? '').toLowerCase()] ?? []).filter((w) => text.includes(w)).length;
  const byPartOf = (id, text) => {
    const h = herbs.find((x) => x.id === id);
    const siblings = byCommon.get(norm(h.common_name)) ?? [];
    if (siblings.length < 2 || !text) return id;
    const scored = siblings.map((s) => ({ id: s.id, score: partScore(s, text) })).sort((a, b) => b.score - a.score);
    if (scored[0].score === 0 || scored[0].score === scored[1].score) return id; // no clear part: keep the default
    return scored[0].id;
  };

  // partText: the note's file name, Name and Plant Part, lowercased
  return (name, partText = '') => {
    const id = resolve(name);
    if (id == null || id === SKIP) return id;
    const a = aliases[name];
    if (a && typeof a === 'object' && a.plant_part) return id; // alias names the part explicitly
    return byPartOf(id, partText);
  };

  function resolve(name) {
    // aliases map an Obsidian name to a DB common_name (null = skip on purpose)
    if (name in aliases) {
      const a = aliases[name];
      if (a === null) return SKIP;
      const target = typeof a === 'string' ? { name: a } : a;
      const hits = (byCommon.get(norm(target.name)) ?? [])
        .filter((h) => !target.plant_part || norm(h.plant_part) === norm(target.plant_part));
      if (hits.length) return best(hits);
      console.log(`  ! alias "${name}" -> ${JSON.stringify(a)}: no herb with that name${target.plant_part ? ' and plant_part' : ''} in this DB`);
      return null;
    }
    // 1. exact full common name
    const exact = byCommon.get(norm(name));
    if (exact?.length) return best(exact);
    if (!herbNotes.has(name)) {
      const f = path.join(HERBS_DIR, `${name}.md`);
      herbNotes.set(name, fs.existsSync(f) ? parseFrontmatter(fs.readFileSync(f, 'utf8')) : {});
    }
    const fm = herbNotes.get(name);
    const names = [fm.Name, ...(Array.isArray(fm.aliases) ? fm.aliases : [])].map(norm).filter(Boolean);
    // 2. Latin name from the Obsidian herb note
    const latin = typeof fm['Latin Name'] === 'string' && !missing(fm['Latin Name']) ? norm(fm['Latin Name']) : null;
    if (latin) {
      const hits = byLatin.get(latin) ?? [];
      const named = hits.filter((h) => names.includes(norm(h.common_name)));
      if (named.length) return best(named);
      if (hits.length) return best(hits);
    }
    // 3. the herb note's Name / aliases as full common names
    for (const n of names) { const hits = byCommon.get(n); if (hits?.length) return best(hits); }
    // 4. half of a slash name
    for (const n of [norm(name), ...names]) { const hits = byPart.get(n); if (hits?.length) return best(hits); }
    return null;
  }
}

// ─── desired rows from the vault ─────────────────────────────────────────────

function readVault(matchHerb, herbName) {
  const desired = [];
  const problems = { noHerb: [], unmatched: new Map(), formulations: [] };
  for (const file of fs.readdirSync(INSTANCES_DIR).filter((f) => f.endsWith('.md')).sort()) {
    const text = fs.readFileSync(path.join(INSTANCES_DIR, file), 'utf8');
    const fm = parseFrontmatter(text);
    const links = herbLinks(text);
    if (!links.length) { problems.noHerb.push(file); continue; }

    // distinct herbs; an unmatched link still counts, so a blend never passes as single-herb
    const distinct = new Map();
    const parts = Array.isArray(fm['Plant Part']) ? fm['Plant Part'] : missing(fm['Plant Part']) ? [] : [fm['Plant Part']];
    const partText = [file, fm.Name ?? '', ...parts].join(' ').toLowerCase();
    for (const l of links) { const id = matchHerb(l, partText); distinct.set(id ?? `?${l}`, { id, link: l }); }
    if (distinct.size > 1) { problems.formulations.push(file); continue; } // formulations are skipped
    const [{ id: herb_id, link }] = distinct.values();
    if (herb_id === SKIP) continue;
    if (herb_id == null) { const a = problems.unmatched.get(link) ?? []; a.push(file); problems.unmatched.set(link, a); continue; }

    const forms = (Array.isArray(fm.Form) ? fm.Form : missing(fm.Form) ? [] : [fm.Form])
      .flatMap((f) => f.split(',')).map((f) => f.trim()).filter(Boolean);
    let { preparation, cut } = prepAndCut(forms);
    const tags = Array.isArray(fm.tags) ? fm.tags : [];
    const loc = tags.find((t) => t.startsWith('location/'))?.slice('location/'.length) || null;
    // confirmed typos (migration 500): tinctures entered as "whole" / "root"
    if (['Cleavers', 'Siberian Ginseng'].includes(herbName.get(herb_id)) && ['whole', 'root'].includes(cut)
      && ['kitchen/narrow-space', 'kitchen/tincture-cabinet'].includes(loc)) { preparation = 'tincture'; cut = null; }
    const vol = missing(fm.Volume) ? null : Number(fm.Volume);
    const quantity = Number.isFinite(vol) && vol >= 0 ? vol : null;
    const unit = unitFor(fm.Unit, preparation);
    const count = Math.max(1, Math.round(Number(fm.Quantity) >= 1 ? Number(fm.Quantity) : 1));
    const cost_per_lb = parseCost(fm['Cost per lb']);
    for (let n = 1; n <= count; n++) {
      desired.push({ obsidian_key: `${file}#${herb_id}#${n}`, herb_id, preparation, cut, quantity, unit, loc, cost_per_lb, notes: '' });
    }
  }
  return { desired, problems };
}

// ─── locations ───────────────────────────────────────────────────────────────

function locationPaths(locs) {
  const byId = new Map(locs.map((l) => [l.id, l]));
  const pathOf = (l) => (l.parent_id ? `${pathOf(byId.get(l.parent_id))}/${l.name}` : l.name);
  return new Map(locs.map((l) => [pathOf(l), l.id]));
}

async function ensureLocation(db, userId, pathToId, locPath, created) {
  if (!locPath) return null;
  if (pathToId.has(locPath)) return pathToId.get(locPath);
  let parent = null, so = '';
  for (const seg of locPath.split('/')) {
    so = so ? `${so}/${seg}` : seg;
    if (pathToId.has(so)) { parent = pathToId.get(so); continue; }
    created.push(so);
    if (DRY) { pathToId.set(so, `new:${so}`); parent = `new:${so}`; continue; }
    const { data, error } = await db.from('user_locations').insert({ user_id: userId, parent_id: parent, name: seg }).select('id').single();
    if (error) fail(`location ${so}: ${error.message}`);
    pathToId.set(so, data.id); parent = data.id;
  }
  return parent;
}

// ─── step 1: Obsidian -> prod ────────────────────────────────────────────────

async function syncObsidianToProd() {
  const userId = await userIdFor(prod, 'prod');
  const herbs = await fetchAll(prod, 'herbs', 'id, common_name, latin_name, plant_part');
  const herbName = new Map(herbs.map((h) => [h.id, h.common_name]));

  const cols = 'id, herb_id, preparation, cut, quantity, unit, location_id, cost_per_lb';
  const { error: colErr } = await prod.from('user_inventory_items').select('obsidian_key').limit(1);
  if (colErr && !DRY) fail(`prod is missing migration 539 (${colErr.message})`);
  if (colErr) console.log('(prod has no obsidian_key column yet: previewing as if migration 539 were applied)');
  const items = await fetchAll(prod, 'user_inventory_items', colErr ? cols : `${cols}, obsidian_key`, (q) => q.eq('user_id', userId));
  const inUse = new Map();
  for (const i of items) inUse.set(i.herb_id, (inUse.get(i.herb_id) ?? 0) + 1);
  const { desired, problems } = readVault(buildHerbMatcher(herbs, inUse), herbName);
  const locs = await fetchAll(prod, 'user_locations', 'id, parent_id, name', (q) => q.eq('user_id', userId));
  const pathToId = locationPaths(locs);
  const createdLocs = [];

  const byKey = new Map(items.filter((i) => i.obsidian_key).map((i) => [i.obsidian_key, i]));
  const unlinked = items.filter((i) => !i.obsidian_key);
  const inserts = [], updates = [], adopts = [], rekeys = [];

  const pending = [];
  for (const d of desired) {
    d.location_id = await ensureLocation(prod, userId, pathToId, d.loc, createdLocs);
    const existing = byKey.get(d.obsidian_key);
    if (!existing) {
      // same note and container, but the note now matches a different herb (alias fixed):
      // move the row to the new herb instead of deleting it, so the app's quantity/notes stay
      const [file, , n] = d.obsidian_key.split('#');
      const moved = [...byKey.values()].find((i) => { const [f, , m] = i.obsidian_key.split('#'); return f === file && m === n; });
      if (moved) {
        rekeys.push({ id: moved.id, herb_id: d.herb_id, obsidian_key: d.obsidian_key, preparation: d.preparation, cut: d.cut,
          location_id: d.location_id, cost_per_lb: d.cost_per_lb, from: moved.herb_id });
        byKey.delete(moved.obsidian_key);
        continue;
      }
      pending.push(d); continue;
    }
    const oldCost = existing.cost_per_lb == null ? null : Number(existing.cost_per_lb);
    if (existing.preparation !== d.preparation || existing.cut !== d.cut || existing.location_id !== d.location_id || oldCost !== d.cost_per_lb) {
      updates.push({ id: existing.id, preparation: d.preparation, cut: d.cut, location_id: d.location_id, cost_per_lb: d.cost_per_lb, label: d.obsidian_key });
    }
    byKey.delete(d.obsidian_key);
  }

  // Adopt rows created before obsidian_key existed, strictest match first across all notes,
  // so a loose match never takes a row that a better match needed. Adopted rows take
  // Obsidian's preparation/cut/location and keep the app's quantity/unit/notes.
  const sameQty = (i, d) => i.unit === d.unit && Number(i.quantity) === d.quantity;
  const passes = [
    (i, d) => i.location_id === d.location_id && sameQty(i, d),
    (i, d) => i.location_id === d.location_id && i.unit === d.unit,
    (i, d) => sameQty(i, d),                        // moved in Obsidian or the app
    (i, d) => i.location_id === d.location_id,      // amount/unit changed in the app
  ];
  const adopted = new Set();
  for (const pass of passes) {
    for (const d of pending) {
      if (adopted.has(d)) continue;
      const idx = unlinked.findIndex((i) => i.herb_id === d.herb_id && i.preparation === d.preparation && pass(i, d));
      if (idx < 0) continue;
      adopts.push({ id: unlinked[idx].id, obsidian_key: d.obsidian_key, preparation: d.preparation, cut: d.cut, location_id: d.location_id, cost_per_lb: d.cost_per_lb });
      unlinked.splice(idx, 1);
      adopted.add(d);
    }
  }
  for (const d of pending) {
    if (adopted.has(d)) continue;
    inserts.push({ user_id: userId, herb_id: d.herb_id, preparation: d.preparation, cut: d.cut,
      quantity: d.quantity, unit: d.unit, location_id: d.location_id, cost_per_lb: d.cost_per_lb, notes: d.notes, obsidian_key: d.obsidian_key });
  }
  const deletes = [...byKey.values()];

  // herbs getting a new item must have an in-stock user_inventory row or the app won't show them
  const base = await fetchAll(prod, 'user_inventory', 'id, herb_id, in_stock', (q) => q.eq('user_id', userId));
  const baseByHerb = new Map(base.map((b) => [b.herb_id, b]));
  const insertHerbs = [...new Set([...inserts, ...rekeys].map((i) => i.herb_id))];
  const baseInserts = insertHerbs.filter((h) => !baseByHerb.has(h));
  const baseFlags = insertHerbs.filter((h) => baseByHerb.get(h)?.in_stock === false);

  // a new bottle counts as a recount for its usage tracker, same as adding an item in the app
  const d = new Date();
  const today = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  const trackers = await fetchAll(prod, 'user_inventory_usage', 'id, herb_id, preparation, counted_at', (q) => q.eq('user_id', userId));
  const recounts = trackers.filter((t) => t.counted_at !== today
    && inserts.some((i) => i.herb_id === t.herb_id && i.preparation === t.preparation));

  // report
  console.log(`\nObsidian -> prod  (${desired.length} rows from ${fs.readdirSync(INSTANCES_DIR).filter((f) => f.endsWith('.md')).length} notes)`);
  console.log(`  insert ${inserts.length}, update ${updates.length}, delete ${deletes.length}, link existing ${adopts.length}, herb changed ${rekeys.length}, new locations ${createdLocs.length}`);
  if (recounts.length) console.log(`  usage trackers recounted (new bottle added; check older bottles' amounts in the app): ${recounts.map((t) => `${herbName.get(t.herb_id)} (${t.preparation})`).join(', ')}`);
  if (baseInserts.length || baseFlags.length) console.log(`  herbs newly in stock: ${[...baseInserts, ...baseFlags].map((h) => herbName.get(h)).join(', ')}`);
  const show = (label, rows, fmt) => { if (rows.length && (VERBOSE || rows.length <= 25)) { console.log(`  ${label}:`); rows.forEach((r) => console.log(`    ${fmt(r)}`)); } };
  show('insert', inserts, (r) => `${herbName.get(r.herb_id)} - ${r.preparation}${r.cut ? `/${r.cut}` : ''} - ${r.quantity ?? '?'} ${r.unit ?? ''}  [${r.obsidian_key.split('#')[0]}]`);
  show('update', updates, (r) => r.label.split('#')[0]);
  show('herb changed', rekeys, (r) => `${herbName.get(r.from)} #${r.from} -> ${herbName.get(r.herb_id)} #${r.herb_id}  [${r.obsidian_key.split('#')[0]}]`);
  show('delete', deletes, (r) => `${herbName.get(r.herb_id)} [${r.obsidian_key.split('#')[0]}]`);
  show('new locations', createdLocs, (r) => r);
  if (unlinked.length) console.log(`  ${unlinked.length} app-only items left as-is (no matching note)`);
  if (VERBOSE && unlinked.length) {
    const locName = new Map([...pathToId].map(([p, id]) => [id, p]));
    for (const u of unlinked) {
      const cands = inserts.filter((i) => i.herb_id === u.herb_id)
        .map((i) => `${i.preparation}/${i.cut ?? '-'} ${i.quantity} ${i.unit} @${locName.get(i.location_id)} [${i.obsidian_key.split('#')[0]}]`);
      console.log(`    ${herbName.get(u.herb_id)}: ${u.preparation}/${u.cut ?? '-'} ${u.quantity} ${u.unit} @${locName.get(u.location_id)}  <-> ${cands.join(' | ') || 'none'}`);
    }
  }
  if (problems.unmatched.size) {
    console.log(`  ! ${problems.unmatched.size} herb names with no DB match, skipped${VERBOSE ? ' (map them in scripts/inventory-sync/herb-aliases.json)' : ' (--verbose to list)'}`);
    if (VERBOSE) for (const [h, files] of [...problems.unmatched].sort()) console.log(`      ${h}  (${files.join(', ')})`);
  }
  if (problems.formulations.length) {
    console.log(`  ${problems.formulations.length} formulations skipped (more than one herb)${VERBOSE ? ':' : ''}`);
    if (VERBOSE) problems.formulations.forEach((f) => console.log(`      ${f}`));
  }
  if (problems.noHerb.length) console.log(`  ${problems.noHerb.length} notes with no Herb_relation link, skipped${VERBOSE ? `: ${problems.noHerb.join(', ')}` : ''}`);

  if (DRY) return;
  if (deletes.length > MAX_DELETES && !ALLOW_DELETES) fail(`${deletes.length} rows would be deleted. Check the vault path, then re-run with --allow-deletes`);
  for (const a of adopts) {
    const { error } = await prod.from('user_inventory_items')
      .update({ obsidian_key: a.obsidian_key, preparation: a.preparation, cut: a.cut, location_id: a.location_id, cost_per_lb: a.cost_per_lb }).eq('id', a.id);
    if (error) fail(`link ${a.obsidian_key}: ${error.message}`);
  }
  for (const r of rekeys) {
    const { error } = await prod.from('user_inventory_items').update({ herb_id: r.herb_id, obsidian_key: r.obsidian_key,
      preparation: r.preparation, cut: r.cut, location_id: r.location_id, cost_per_lb: r.cost_per_lb, updated_at: new Date().toISOString() }).eq('id', r.id);
    if (error) fail(`herb change ${r.obsidian_key}: ${error.message}`);
  }
  for (const u of updates) {
    const { error } = await prod.from('user_inventory_items')
      .update({ preparation: u.preparation, cut: u.cut, location_id: u.location_id, cost_per_lb: u.cost_per_lb, updated_at: new Date().toISOString() }).eq('id', u.id);
    if (error) fail(`update ${u.label}: ${error.message}`);
  }
  for (let i = 0; i < inserts.length; i += 500) {
    const { error } = await prod.from('user_inventory_items').insert(inserts.slice(i, i + 500));
    if (error) fail(`insert: ${error.message}`);
  }
  if (deletes.length) {
    const { error } = await prod.from('user_inventory_items').delete().in('id', deletes.map((d) => d.id));
    if (error) fail(`delete: ${error.message}`);
  }
  if (baseInserts.length) {
    const { error } = await prod.from('user_inventory').insert(baseInserts.map((herb_id) => ({ user_id: userId, herb_id, in_stock: true })));
    if (error) fail(`user_inventory insert: ${error.message}`);
  }
  if (baseFlags.length) {
    const { error } = await prod.from('user_inventory').update({ in_stock: true, updated_at: new Date().toISOString() })
      .eq('user_id', userId).in('herb_id', baseFlags);
    if (error) fail(`user_inventory flag: ${error.message}`);
  }
  if (recounts.length) {
    const { error } = await prod.from('user_inventory_usage').update({ counted_at: today, updated_at: new Date().toISOString() })
      .in('id', recounts.map((t) => t.id));
    if (error) fail(`usage recount: ${error.message}`);
  }
}

// ─── step 2: prod -> local ───────────────────────────────────────────────────

const ITEM_COLS = 'herb_id, preparation, cut, quantity, unit, location_id, cost_per_lb, notes, obsidian_key, created_at, updated_at';

async function copyProdToLocal() {
  const prodUser = await userIdFor(prod, 'prod');
  const localUser = await userIdFor(local, 'local');
  const byUser = (u) => (q) => q.eq('user_id', u);

  const locs = await fetchAll(prod, 'user_locations', 'id, parent_id, name', byUser(prodUser));
  const items = await fetchAll(prod, 'user_inventory_items', DRY ? 'id' : `id, ${ITEM_COLS}`, byUser(prodUser));
  const usage = await fetchAll(prod, 'user_inventory_usage', '*', byUser(prodUser));
  const inv = await fetchAll(prod, 'user_inventory', '*', byUser(prodUser));

  console.log(`\nprod -> local  (replace local with ${inv.length} herbs, ${items.length} items, ${locs.length} locations, ${usage.length} usage rows)`);
  if (DRY) return;

  for (const t of ['user_inventory_usage', 'user_inventory_items', 'user_locations', 'user_inventory']) {
    const { error } = await local.from(t).delete().eq('user_id', localUser);
    if (error) fail(`clear local ${t}: ${error.message}`);
  }

  // locations parent-first, remapping ids
  const idMap = new Map();
  let pending = [...locs];
  while (pending.length) {
    const ready = pending.filter((l) => l.parent_id == null || idMap.has(l.parent_id));
    if (!ready.length) fail('location tree has a cycle or orphan');
    for (const l of ready) {
      const { data, error } = await local.from('user_locations')
        .insert({ user_id: localUser, parent_id: l.parent_id == null ? null : idMap.get(l.parent_id), name: l.name, created_at: l.created_at }).select('id').single();
      if (error) fail(`local location ${l.name}: ${error.message}`);
      idMap.set(l.id, data.id);
    }
    pending = pending.filter((l) => !idMap.has(l.id));
  }

  const strip = (r) => { const { id, ...rest } = r; return { ...rest, user_id: localUser }; };
  const insertAll = async (t, rows) => {
    for (let i = 0; i < rows.length; i += 500) {
      const { error } = await local.from(t).insert(rows.slice(i, i + 500));
      if (error) fail(`local ${t}: ${error.message}`);
    }
  };
  await insertAll('user_inventory', inv.map(strip));
  await insertAll('user_inventory_items', items.map((r) => ({ ...strip(r), location_id: r.location_id == null ? null : idMap.get(r.location_id) })));
  await insertAll('user_inventory_usage', usage.map(strip));
}

// ─── herb id drift check ─────────────────────────────────────────────────────
// Local and prod herbs should share ids (see migration 540). Warn only; the sync itself
// resolves herbs by name, so drift can't misfile items, but other things can break.

async function checkHerbDrift() {
  const cols = 'id, common_name, latin_name';
  const [l, p] = await Promise.all([fetchAll(local, 'herbs', cols), fetchAll(prod, 'herbs', cols)]);
  const key = (h) => `${h.common_name}|${h.latin_name ?? ''}`;
  const prodById = new Map(p.map((h) => [h.id, h]));
  const localIds = new Set(l.map((h) => h.id));
  const moved = l.filter((h) => prodById.has(h.id) && key(prodById.get(h.id)) !== key(h));
  const localOnly = l.filter((h) => !prodById.has(h.id));
  const prodOnly = p.filter((h) => !localIds.has(h.id));
  if (!moved.length && !localOnly.length && !prodOnly.length) return;

  const names = (hs) => hs.slice(0, 10).map((h) => `${h.common_name} (${h.id})`).join(', ') + (hs.length > 10 ? ', …' : '');
  console.log('\n⚠ Herb ids differ between local and prod:');
  if (moved.length) console.log(`  ${moved.length} ids hold a different herb locally: ${names(moved)}`);
  if (localOnly.length) console.log(`  ${localOnly.length} only in local (migration not run in prod yet?): ${names(localOnly)}`);
  if (prodOnly.length) console.log(`  ${prodOnly.length} only in prod (migration not run locally yet?): ${names(prodOnly)}`);
  if (moved.length) console.log('  Realign with a targeted renumber like migration 540.');
}

// ─── main ────────────────────────────────────────────────────────────────────

if (DRY) console.log('DRY RUN: nothing will be written');
await checkHerbDrift();
await syncObsidianToProd();
await copyProdToLocal();
console.log(DRY ? '\nDry run complete.' : '\n✓ Inventory synced.');
