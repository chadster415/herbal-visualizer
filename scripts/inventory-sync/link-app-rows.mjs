#!/usr/bin/env node
// One-off fix: link an item you added in the app to the Obsidian note you made for it later.
//
// When a note is created after the item already exists in the app, and the sync can't match
// them (different location or amount), the sync inserts a second row for the note. This script
// moves that note's obsidian_key onto the original app row and deletes the duplicate, so the
// app's quantity, unit, notes and usage history are kept. The next sync then sets
// preparation, cut and location from the note, as it does for every linked row.
//
//   node scripts/inventory-sync/link-app-rows.mjs "Hawthorn berry - 4 cups.md" ...   # preview
//   node scripts/inventory-sync/link-app-rows.mjs --apply "Hawthorn berry - 4 cups.md" ...
//
// Each argument is a note filename in Herbal Instances/Data. Works on prod; run
// `npm run sync-inventory` afterwards to apply Obsidian's fields and copy prod to local.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createClient } from '@supabase/supabase-js';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(HERE, '../..');
const APPLY = process.argv.includes('--apply');
const notes = process.argv.slice(2).filter((a) => !a.startsWith('--'));

function fail(msg) { console.error(`\n✗ ${msg}`); process.exit(1); }
function readEnv(file) {
  const out = {};
  for (const line of fs.readFileSync(path.join(REPO, file), 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) out[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
  return out;
}

if (!notes.length) fail('Pass one or more note filenames, e.g. "Hawthorn berry - 4 cups.md"');
const envLocal = readEnv('.env.local');
const envProd = readEnv('.env.prod');
const EMAIL = process.env.INVENTORY_SYNC_EMAIL || envLocal.INVENTORY_SYNC_EMAIL;
if (!EMAIL) fail('Set INVENTORY_SYNC_EMAIL in .env.local');
const prod = createClient(envProd.NEXT_PUBLIC_SUPABASE_URL, envProd.SUPABASE_SERVICE_ROLE_KEY, {
  db: { schema: 'herbal' }, auth: { persistSession: false },
});

async function userId() {
  for (let page = 1; ; page++) {
    const { data, error } = await prod.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) fail(`users: ${error.message}`);
    const u = data.users.find((x) => x.email?.toLowerCase() === EMAIL.toLowerCase());
    if (u) return u.id;
    if (data.users.length < 1000) fail('No prod user with INVENTORY_SYNC_EMAIL');
  }
}

const uid = await userId();
const { data: items, error } = await prod.from('user_inventory_items')
  .select('id, herb_id, preparation, cut, quantity, unit, location_id, obsidian_key, created_at, herbs(common_name)')
  .eq('user_id', uid);
if (error) fail(`items: ${error.message}`);

const fmt = (r) => `#${r.id} ${r.preparation}${r.cut ? `/${r.cut}` : ''} ${r.quantity} ${r.unit ?? ''} (added ${r.created_at.slice(0, 10)})`;
const plan = [];
let problems = 0;
for (const note of notes) {
  const linked = items.filter((i) => i.obsidian_key?.split('#')[0] === note);
  if (!linked.length) { console.log(`! ${note}: no synced row with this note. Run npm run sync-inventory first (it may link the app row itself).`); problems++; continue; }
  if (linked.length > 1) { console.log(`! ${note}: ${linked.length} containers (Quantity > 1); link these by hand.`); problems++; continue; }
  const [dup] = linked;
  // match by name, not id: the DB has duplicate herb rows (two "Dandelion"), and the app
  // may have used a different one than the sync's matcher picked for the note
  const candidates = items.filter((i) => !i.obsidian_key && i.herbs.common_name === dup.herbs.common_name
    && i.preparation === dup.preparation);
  if (candidates.length !== 1) {
    console.log(`! ${note}: ${candidates.length} app-only ${dup.herbs.common_name} (${dup.preparation}) rows, need exactly 1.`);
    candidates.forEach((c) => console.log(`    ${fmt(c)}`));
    problems++; continue;
  }
  const [app] = candidates;
  plan.push({ note, key: dup.obsidian_key, app, dup });
  console.log(`${dup.herbs.common_name}  [${note}]`);
  console.log(`    keep   ${fmt(app)}  <- gets the note link`);
  console.log(`    delete ${fmt(dup)}  (row the sync inserted)`);
  if (app.herb_id !== dup.herb_id) console.log(`    herb id ${app.herb_id} -> ${dup.herb_id} (duplicate herb row; the note's herb wins)`);
}

if (!APPLY) { console.log(`\nPreview only: ${plan.length} to link${problems ? `, ${problems} skipped` : ''}. Re-run with --apply to write to prod.`); process.exit(0); }
if (problems) fail('Fix or drop the skipped notes before applying.');

for (const p of plan) {
  // delete first: (user_id, obsidian_key) is unique
  const del = await prod.from('user_inventory_items').delete().eq('id', p.dup.id);
  if (del.error) fail(`delete #${p.dup.id}: ${del.error.message}`);
  const upd = await prod.from('user_inventory_items').update({ obsidian_key: p.key, herb_id: p.dup.herb_id }).eq('id', p.app.id);
  if (upd.error) fail(`link #${p.app.id}: ${upd.error.message} (duplicate #${p.dup.id} already deleted; re-run npm run sync-inventory to restore it)`);
  console.log(`✓ ${p.dup.herbs.common_name} linked`);
}
console.log('\nDone. Now run: npm run sync-inventory -- --dry-run, then npm run sync-inventory');
