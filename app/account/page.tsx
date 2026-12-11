'use client';

import { useEffect, useRef, useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import {
  ArrowLeftIcon,
  ArrowDownTrayIcon,
  ArrowUpTrayIcon,
  ArrowRightStartOnRectangleIcon,
  TrashIcon,
} from '@heroicons/react/24/outline';
import { supabase } from '@/lib/supabase';
import {
  buildExport,
  downloadExport,
  parseExportFile,
  previewImport,
  applyImport,
  deleteAllUserData,
  type ImportPreview,
  type ImportResult,
  type NoteConflictStrategy,
} from '@/lib/userDataTransfer';

interface Counts { tags: number; assignments: number; notes: number; inventory: number; items: number }

const card = 'bg-white rounded-lg shadow-lg p-6';
const primaryBtn = 'px-4 py-2 rounded-lg font-medium bg-green-600 text-white hover:bg-green-700 disabled:opacity-40 disabled:cursor-not-allowed transition-colors flex items-center gap-2';
const secondaryBtn = 'px-4 py-2 rounded-lg font-medium bg-white text-green-800 border border-green-300 hover:bg-green-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors flex items-center gap-2';

export default function AccountPage() {
  const router = useRouter();
  const [authChecked, setAuthChecked] = useState(false);
  const [email, setEmail] = useState<string | null>(null);
  const [counts, setCounts] = useState<Counts | null>(null);

  const [exporting, setExporting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fileInputRef = useRef<HTMLInputElement>(null);
  const [previewing, setPreviewing] = useState(false);
  const [preview, setPreview] = useState<ImportPreview | null>(null);
  const [fileName, setFileName] = useState('');
  const [strategy, setStrategy] = useState<NoteConflictStrategy>('keep');
  const [importing, setImporting] = useState(false);
  const [result, setResult] = useState<ImportResult | null>(null);

  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deleteConfirmText, setDeleteConfirmText] = useState('');
  const [deleting, setDeleting] = useState(false);
  const [deleteError, setDeleteError] = useState<string | null>(null);
  const [deleted, setDeleted] = useState(false);

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setEmail(session?.user.email ?? null);
      setAuthChecked(true);
    });
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setEmail(session?.user.email ?? null);
    });
    return () => subscription.unsubscribe();
  }, []);

  async function loadCounts() {
    const [t, a, n, i, it] = await Promise.all([
      supabase.from('user_tags').select('id', { count: 'exact', head: true }),
      supabase.from('user_herb_tag_assignments').select('id', { count: 'exact', head: true }),
      supabase.from('user_herb_notes').select('id', { count: 'exact', head: true }),
      supabase.from('user_inventory').select('id', { count: 'exact', head: true }),
      supabase.from('user_inventory_items').select('id', { count: 'exact', head: true }),
    ]);
    setCounts({ tags: t.count ?? 0, assignments: a.count ?? 0, notes: n.count ?? 0, inventory: i.count ?? 0, items: it.count ?? 0 });
  }

  useEffect(() => {
    if (email) loadCounts();
    else setCounts(null);
  }, [email]);

  function goBack() {
    if (window.history.length > 1) router.back();
    else router.push('/');
  }

  async function signOut() {
    await supabase.auth.signOut();
    router.push('/');
  }

  async function handleExport() {
    setExporting(true);
    setError(null);
    try {
      downloadExport(await buildExport());
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setExporting(false);
  }

  async function handleDelete() {
    setDeleting(true);
    setDeleteError(null);
    try {
      await deleteAllUserData();
      setDeleted(true);
      setDeleteOpen(false);
      setDeleteConfirmText('');
      setPreview(null);
      setResult(null);
    } catch (err) {
      setDeleteError(err instanceof Error ? err.message : String(err));
    }
    // Refresh counts either way: a partial failure may have removed some tables already
    await loadCounts();
    setDeleting(false);
  }

  async function handleFile(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;
    setError(null);
    setResult(null);
    setPreview(null);
    setFileName(file.name);
    setPreviewing(true);
    try {
      const parsed = parseExportFile(await file.text());
      setPreview(await previewImport(parsed));
      setStrategy('keep');
    } catch (err) {
      setError(err instanceof Error ? err.message : String(err));
    }
    setPreviewing(false);
  }

  async function handleImport() {
    if (!preview) return;
    setImporting(true);
    setError(null);
    try {
      setResult(await applyImport(preview, strategy));
      setPreview(null);
      await loadCounts();
    } catch (err) {
      setError(err instanceof Error ? err.message : String(err));
    }
    setImporting(false);
  }

  return (
    <div className="relative isolate min-h-screen p-4 sm:p-8 bg-gradient-to-br from-green-50 to-emerald-100">
      <div className="max-w-3xl mx-auto">
        <header className="mb-8">
          <button
            onClick={goBack}
            className="mb-4 text-sm text-green-700 hover:text-green-900 flex items-center gap-1 transition-colors"
          >
            <ArrowLeftIcon className="w-4 h-4" /> Back to Herbal Medicine Visualizer
          </button>
          <h1 className="text-4xl font-bold text-green-800 flex items-center gap-3">
            <img src="/icon-mark.svg" alt="" className="w-10 h-10" />
            Account
          </h1>
        </header>

        {!authChecked ? (
          <p className="text-gray-500">Loading...</p>
        ) : !email ? (
          <div className={card}>
            <p className="text-gray-700 mb-4">You are not logged in.</p>
            <Link href="/" className="text-green-700 underline hover:text-green-900">Go to the app to log in</Link>
          </div>
        ) : (
          <div className="space-y-6">
            {/* Profile */}
            <section className={card}>
              <div className="flex items-center justify-between gap-4 flex-wrap">
                <div>
                  <p className="text-xs uppercase tracking-widest text-gray-400 mb-1">Signed in as</p>
                  <p className="text-lg font-medium text-gray-800">{email}</p>
                </div>
                <button onClick={signOut} className={secondaryBtn}>
                  <ArrowRightStartOnRectangleIcon className="w-5 h-5" /> Sign out
                </button>
              </div>
            </section>

            {/* Your data */}
            <section className={card}>
              <h2 className="text-xl font-semibold text-gray-800 mb-1">Your Data</h2>
              <p className="text-sm text-gray-500 mb-5">
                Download your personal notes, tags and inventory as a file, or upload a file you downloaded earlier.
              </p>

              {counts && (
                <div className="grid grid-cols-2 sm:grid-cols-5 gap-3 mb-6">
                  {[
                    { label: 'Notes', value: counts.notes },
                    { label: 'Tags', value: counts.tags },
                    { label: 'Tagged herbs', value: counts.assignments },
                    { label: 'Inventory herbs', value: counts.inventory },
                    { label: 'Inventory items', value: counts.items },
                  ].map(({ label, value }) => (
                    <div key={label} className="rounded-lg border border-green-100 bg-green-50/50 px-4 py-3">
                      <div className="text-2xl font-semibold text-green-800 tabular-nums">{value}</div>
                      <div className="text-xs text-gray-500">{label}</div>
                    </div>
                  ))}
                </div>
              )}

              <div className="flex flex-wrap gap-3">
                <button onClick={handleExport} disabled={exporting} className={primaryBtn}>
                  <ArrowDownTrayIcon className="w-5 h-5" /> {exporting ? 'Preparing...' : 'Download my data'}
                </button>
                <button
                  onClick={() => fileInputRef.current?.click()}
                  disabled={previewing || importing}
                  className={secondaryBtn}
                >
                  <ArrowUpTrayIcon className="w-5 h-5" /> {previewing ? 'Reading file...' : 'Upload data file'}
                </button>
                <input ref={fileInputRef} type="file" accept="application/json,.json" className="hidden" onChange={handleFile} />
              </div>

              {error && <p className="mt-4 text-sm text-red-600">{error}</p>}

              {/* Import preview */}
              {preview && (
                <div className="mt-6 rounded-lg border border-amber-200 bg-amber-50/60 p-4">
                  <p className="text-sm font-medium text-gray-800 mb-1">Ready to import <span className="font-mono text-xs">{fileName}</span></p>
                  <p className="text-xs text-gray-500 mb-3">
                    Exported {new Date(preview.file.exported_at).toLocaleString()}. Importing only adds to your data - nothing is deleted.
                  </p>
                  <ul className="text-sm text-gray-700 space-y-1 mb-4 list-disc pl-5">
                    <li>{preview.tagCount} tags ({preview.newTagCount} new), {preview.assignmentCount} tagged herbs</li>
                    <li>
                      {preview.noteCount} notes: {preview.newNoteCount} new
                      {preview.identicalNoteCount > 0 && `, ${preview.identicalNoteCount} already identical`}
                      {preview.conflictingNotes.length > 0 && `, ${preview.conflictingNotes.length} differ from your current notes`}
                    </li>
                    {preview.inventoryCount > 0 && (
                      <li>
                        {preview.inventoryCount} inventory herbs: {preview.newInventoryCount} new
                        {preview.conflictingInventory.length > 0 && `, ${preview.conflictingInventory.length} differ from your current inventory`}
                      </li>
                    )}
                    {preview.itemCount > 0 && (
                      <li>
                        {preview.itemCount} inventory items ({preview.newItemCount} for herbs with no items yet)
                        {preview.usageCount > 0 && `, ${preview.usageCount} usage trackers`}
                      </li>
                    )}
                    {preview.unmatchedHerbs.length > 0 && (
                      <li className="text-red-600">
                        {preview.unmatchedHerbs.length} herb{preview.unmatchedHerbs.length === 1 ? '' : 's'} not found in this database and will be skipped: {preview.unmatchedHerbs.slice(0, 8).join(', ')}{preview.unmatchedHerbs.length > 8 ? '...' : ''}
                      </li>
                    )}
                  </ul>

                  {(preview.conflictingNotes.length > 0 || preview.conflictingInventory.length > 0) && (() => {
                    const names = [...new Set([...preview.conflictingNotes, ...preview.conflictingInventory].map((c) => c.common_name))];
                    return (
                    <fieldset className="mb-4">
                      <legend className="text-sm font-medium text-gray-800 mb-1">
                        When a herb already has a different note or inventory entry ({names.slice(0, 5).join(', ')}{names.length > 5 ? '...' : ''}):
                      </legend>
                      {([
                        ['keep', 'Keep mine'],
                        ['replace', 'Replace mine with the file\'s'],
                        ['append', 'Keep both (add the file\'s notes below mine and add its extra items; in stock if either says so)'],
                      ] as const).map(([value, label]) => (
                        <label key={value} className="flex items-center gap-2 text-sm text-gray-700 py-0.5 cursor-pointer">
                          <input type="radio" name="strategy" value={value} checked={strategy === value} onChange={() => setStrategy(value)} className="accent-green-600" />
                          {label}
                        </label>
                      ))}
                    </fieldset>
                    );
                  })()}

                  <div className="flex gap-2">
                    <button onClick={handleImport} disabled={importing} className={primaryBtn}>
                      {importing ? 'Importing...' : 'Import'}
                    </button>
                    <button onClick={() => setPreview(null)} disabled={importing} className={secondaryBtn}>Cancel</button>
                  </div>
                </div>
              )}

              {/* Import result */}
              {result && (
                <div className="mt-6 rounded-lg border border-green-200 bg-green-50 p-4 text-sm text-gray-700">
                  <p className="font-medium text-green-800 mb-1">Import complete</p>
                  <ul className="list-disc pl-5 space-y-0.5">
                    <li>{result.tagsCreated} tags created, {result.assignmentsAdded} herb tags added</li>
                    <li>
                      {result.notesAdded} notes added
                      {result.notesReplaced > 0 && `, ${result.notesReplaced} replaced`}
                      {result.notesAppended > 0 && `, ${result.notesAppended} combined`}
                      {result.notesKept > 0 && `, ${result.notesKept} kept as they were`}
                    </li>
                    <li>
                      {result.inventoryAdded} inventory herbs added
                      {result.inventoryReplaced > 0 && `, ${result.inventoryReplaced} replaced`}
                      {result.inventoryMerged > 0 && `, ${result.inventoryMerged} combined`}
                      {result.inventoryKept > 0 && `, ${result.inventoryKept} kept as they were`}
                    </li>
                    {(result.itemsAdded > 0 || result.itemHerbsReplaced > 0 || result.itemHerbsKept > 0 || result.locationsCreated > 0) && (
                      <li>
                        {result.itemsAdded} items added
                        {result.itemHerbsReplaced > 0 && `, items replaced for ${result.itemHerbsReplaced} herbs`}
                        {result.itemHerbsKept > 0 && `, ${result.itemHerbsKept} herbs kept as they were`}
                        {result.locationsCreated > 0 && `, ${result.locationsCreated} locations created`}
                      </li>
                    )}
                    {(result.usageAdded > 0 || result.usageReplaced > 0) && (
                      <li>{result.usageAdded} usage trackers added{result.usageReplaced > 0 && `, ${result.usageReplaced} replaced`}</li>
                    )}
                    {result.unmatchedHerbs.length > 0 && <li>{result.unmatchedHerbs.length} herbs skipped (not found)</li>}
                  </ul>
                </div>
              )}
            </section>

            {/* Delete data */}
            <section className={`${card} border border-red-100`}>
              <h2 className="text-xl font-semibold text-gray-800 mb-1">Delete My Data</h2>
              <p className="text-sm text-gray-500 mb-4">
                Permanently deletes all your notes, tags and inventory. Your login stays active. This cannot be undone.
              </p>

              {deleted && !deleteOpen && (
                <p className="mb-4 text-sm text-green-700">All your personal data has been deleted.</p>
              )}

              {!deleteOpen ? (
                <button
                  onClick={() => { setDeleteOpen(true); setDeleted(false); setDeleteError(null); }}
                  className="px-4 py-2 rounded-lg font-medium bg-white text-red-600 border border-red-300 hover:bg-red-50 transition-colors flex items-center gap-2"
                >
                  <TrashIcon className="w-5 h-5" /> Delete all my data
                </button>
              ) : (
                <div className="rounded-lg border border-red-200 bg-red-50/60 p-4">
                  <p className="text-sm text-gray-700 mb-3">
                    This will delete {counts ? `${counts.notes} notes, ${counts.tags} tags and ${counts.inventory} inventory herbs (${counts.items} items)` : 'all your notes, tags and inventory'}.
                    {' '}You may want to download a copy first.
                  </p>
                  <button onClick={handleExport} disabled={exporting} className={`${secondaryBtn} mb-4`}>
                    <ArrowDownTrayIcon className="w-5 h-5" /> {exporting ? 'Preparing...' : 'Download a copy first'}
                  </button>
                  <label className="block text-sm text-gray-700 mb-1" htmlFor="delete-confirm">
                    Type <span className="font-mono font-semibold">delete</span> to confirm:
                  </label>
                  <input
                    id="delete-confirm"
                    value={deleteConfirmText}
                    onChange={(e) => setDeleteConfirmText(e.target.value)}
                    autoComplete="off"
                    className="w-48 px-3 py-1.5 rounded-md border border-gray-300 text-sm focus:outline-none focus:border-red-400 mb-3 block"
                  />
                  {deleteError && <p className="text-sm text-red-600 mb-3">{deleteError}</p>}
                  <div className="flex gap-2">
                    <button
                      onClick={handleDelete}
                      disabled={deleting || deleteConfirmText.trim().toLowerCase() !== 'delete'}
                      className="px-4 py-2 rounded-lg font-medium bg-red-600 text-white hover:bg-red-700 disabled:opacity-40 disabled:cursor-not-allowed transition-colors flex items-center gap-2"
                    >
                      <TrashIcon className="w-5 h-5" /> {deleting ? 'Deleting...' : 'Permanently delete'}
                    </button>
                    <button
                      onClick={() => { setDeleteOpen(false); setDeleteConfirmText(''); setDeleteError(null); }}
                      disabled={deleting}
                      className={secondaryBtn}
                    >
                      Cancel
                    </button>
                  </div>
                </div>
              )}
            </section>
          </div>
        )}
      </div>
    </div>
  );
}
