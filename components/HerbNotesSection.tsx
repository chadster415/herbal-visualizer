'use client';

import { useEffect, useState } from 'react';
import { supabase } from '@/lib/supabase';
import { RichTextEditor, RichTextViewer } from './RichTextEditor';

// Unsaved drafts survive switching herbs or collapsing the section (cleared on Save/Cancel).
const draftCache = new Map<number, { html: string; text: string }>();

interface HerbNotesSectionProps {
  herbId: number;
  herbName: string;
}

export function HerbNotesSection({ herbId, herbName }: HerbNotesSectionProps) {
  const [loading, setLoading] = useState(true);
  const [savedHtml, setSavedHtml] = useState<string | null>(null);
  const [editing, setEditing] = useState(false);
  const [draftHtml, setDraftHtml] = useState('');
  const [draftText, setDraftText] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError(null);
    supabase
      .from('user_herb_notes')
      .select('content_html')
      .eq('herb_id', herbId)
      .maybeSingle()
      .then(({ data, error: err }) => {
        if (cancelled) return;
        if (err) setError(err.message);
        const html = (data as { content_html: string } | null)?.content_html ?? null;
        setSavedHtml(html);
        const draft = draftCache.get(herbId);
        if (draft) {
          setDraftHtml(draft.html);
          setDraftText(draft.text);
          setEditing(true);
        } else {
          setEditing(false);
        }
        setLoading(false);
      });
    return () => { cancelled = true; };
  }, [herbId]);

  const dirty = editing && (draftText.trim() ? draftHtml !== savedHtml : savedHtml !== null);

  // Warn on tab close / reload with unsaved changes
  useEffect(() => {
    if (!dirty) return;
    const handler = (e: BeforeUnloadEvent) => { e.preventDefault(); };
    window.addEventListener('beforeunload', handler);
    return () => window.removeEventListener('beforeunload', handler);
  }, [dirty]);

  function startEditing() {
    setDraftHtml(savedHtml ?? '');
    // Seed the text from the saved HTML so an untouched note isn't treated as "cleared"
    setDraftText(savedHtml ? (new DOMParser().parseFromString(savedHtml, 'text/html').body.textContent ?? '') : '');
    setEditing(true);
    setError(null);
  }

  function handleChange(html: string, text: string) {
    setDraftHtml(html);
    setDraftText(text);
    draftCache.set(herbId, { html, text });
  }

  function cancel() {
    if (dirty && !window.confirm('Discard unsaved changes to your notes?')) return;
    draftCache.delete(herbId);
    setEditing(false);
    setError(null);
  }

  async function save() {
    setSaving(true);
    setError(null);
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { setError('You need to be logged in to save notes.'); setSaving(false); return; }

    // Clearing all the text deletes the note, which brings back the "Add" button
    if (!draftText.trim()) {
      const { error: err } = await supabase.from('user_herb_notes').delete().eq('herb_id', herbId);
      if (err) { setError(err.message); setSaving(false); return; }
      setSavedHtml(null);
    } else {
      const { error: err } = await supabase
        .from('user_herb_notes')
        .upsert(
          { user_id: user.id, herb_id: herbId, content_html: draftHtml, plain_text: draftText, updated_at: new Date().toISOString() },
          { onConflict: 'user_id,herb_id' },
        );
      if (err) { setError(err.message); setSaving(false); return; }
      setSavedHtml(draftHtml);
    }
    draftCache.delete(herbId);
    setEditing(false);
    setSaving(false);
  }

  if (loading) return <p className="text-sm text-gray-400 italic">Loading notes...</p>;

  if (editing) {
    return (
      <div>
        <RichTextEditor
          key={herbId}
          content={draftHtml}
          onChange={handleChange}
          placeholder={`Your notes on ${herbName}...`}
          autoFocus
        />
        {error && <p className="text-xs text-red-600 mt-2">{error}</p>}
        <div className="flex items-center gap-2 mt-2">
          <button
            onClick={save}
            disabled={saving || !dirty}
            className="px-3 py-1.5 rounded-md bg-green-600 text-white text-sm font-medium hover:bg-green-700 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
          >
            {saving ? 'Saving...' : 'Save'}
          </button>
          <button
            onClick={cancel}
            disabled={saving}
            className="px-3 py-1.5 rounded-md border border-gray-300 text-gray-600 text-sm hover:border-gray-400 hover:text-gray-800 transition-colors"
          >
            Cancel
          </button>
          {dirty && <span className="text-xs text-amber-600">Unsaved changes</span>}
        </div>
      </div>
    );
  }

  if (!savedHtml) {
    return (
      <div>
        {error && <p className="text-xs text-red-600 mb-2">{error}</p>}
        <button
          onClick={startEditing}
          className="px-3 py-1.5 rounded-full border border-dashed border-gray-300 text-sm text-gray-500 hover:border-green-500 hover:text-green-700 transition-colors"
        >
          + Add Personal Notes
        </button>
      </div>
    );
  }

  return (
    <div className="pl-4 border-l-2 border-green-100">
      <RichTextViewer content={savedHtml} />
      <button
        onClick={startEditing}
        className="mt-2 text-xs text-gray-400 hover:text-green-700 transition-colors"
      >
        Edit notes
      </button>
    </div>
  );
}
