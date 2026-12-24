'use client';

import { useEffect, useLayoutEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { CheckIcon, MagnifyingGlassIcon, XMarkIcon, ArrowRightIcon } from '@heroicons/react/24/outline';
import { isFeatureVisible } from '@/lib/features';
import type { InventoryMap } from '@/lib/inventory';
import { escapeRegExp } from '@/lib/text';
import {
  loadSearchIndex, searchIndex, searchNotes, sortHits,
  MIN_QUERY, MIN_NOTES_QUERY, SEARCH_GROUPS, TARGET_SECTION,
  type SearchGroupId, type SearchHit, type SearchIndex, type SearchTarget,
} from '@/lib/uber-search';

interface Props {
  isOpen: boolean;
  onClose: () => void;
  onNavigate: (target: SearchTarget) => void;
  isLoggedIn: boolean;
  userInventory: InventoryMap;
}

const STORAGE_KEY = 'uberSearch.query';
const GROUP_PREVIEW = 6;
const CHIP_PREVIEW = 16;
const NOTES_DEBOUNCE_MS = 350;

function Highlight({ text, query }: { text: string; query: string }) {
  const q = query.trim();
  if (q.length < MIN_QUERY) return <>{text}</>;
  const parts = text.split(new RegExp(`(${escapeRegExp(q)})`, 'gi'));
  return (
    <>
      {parts.map((p, i) =>
        p.toLowerCase() === q.toLowerCase()
          ? <mark key={i} className="bg-yellow-200 text-inherit rounded-sm px-0.5">{p}</mark>
          : p,
      )}
    </>
  );
}

function ChipList({ chips, onHerb }: { chips: NonNullable<SearchHit['herbs']>; onHerb: (herbId: number) => void }) {
  const [all, setAll] = useState(false);
  const shown = all ? chips : chips.slice(0, CHIP_PREVIEW);
  return (
    <div className="mt-1.5 flex flex-wrap gap-1">
      {shown.map((c) => (
        <button
          key={c.herbId}
          onClick={(e) => { e.stopPropagation(); onHerb(c.herbId); }}
          className="px-2 py-0.5 rounded-full text-xs bg-green-50 text-green-800 border border-green-200 hover:bg-green-100"
        >
          {c.name}
        </button>
      ))}
      {chips.length > CHIP_PREVIEW && (
        <button onClick={() => setAll(!all)} className="px-2 py-0.5 text-xs text-green-700 hover:underline">
          {all ? 'Show fewer' : `+${chips.length - CHIP_PREVIEW} more`}
        </button>
      )}
    </div>
  );
}

export function UberSearchModal({ isOpen, onClose, onNavigate, isLoggedIn, userInventory }: Props) {
  const [query, setQuery] = useState('');
  const [index, setIndex] = useState<SearchIndex | null>(null);
  const [indexError, setIndexError] = useState<string | null>(null);
  const [noteHits, setNoteHits] = useState<SearchHit[]>([]);
  const [notesLoading, setNotesLoading] = useState(false);
  const [onlyGroup, setOnlyGroup] = useState<SearchGroupId | null>(null);
  const [expanded, setExpanded] = useState<Set<SearchGroupId>>(new Set());
  const [visited, setVisited] = useState<Set<string>>(new Set());
  const [active, setActive] = useState(0);
  const inputRef = useRef<HTMLInputElement>(null);
  const listRef = useRef<HTMLDivElement>(null);
  const scrollTop = useRef(0);

  // Restore the last query; it stays until the user clears it.
  useEffect(() => { setQuery(localStorage.getItem(STORAGE_KEY) ?? ''); }, []);
  useEffect(() => { localStorage.setItem(STORAGE_KEY, query); }, [query]);

  useEffect(() => {
    if (!isOpen || index) return;
    loadSearchIndex().then(setIndex).catch((e) => setIndexError(e.message ?? String(e)));
  }, [isOpen, index]);

  // On open: focus the query and put the results back where they were scrolled.
  useLayoutEffect(() => {
    if (!isOpen) return;
    inputRef.current?.focus();
    inputRef.current?.select();
    if (listRef.current) listRef.current.scrollTop = scrollTop.current;
  }, [isOpen]);

  // Long note text is searched on the server, debounced.
  useEffect(() => {
    if (!index || query.trim().length < MIN_NOTES_QUERY) { setNoteHits([]); setNotesLoading(false); return; }
    let cancelled = false;
    setNotesLoading(true);
    const t = setTimeout(() => {
      searchNotes(index, query)
        .then((h) => { if (!cancelled) setNoteHits(h); })
        .catch(() => { if (!cancelled) setNoteHits([]); })
        .finally(() => { if (!cancelled) setNotesLoading(false); });
    }, NOTES_DEBOUNCE_MS);
    return () => { cancelled = true; clearTimeout(t); };
  }, [index, query]);

  const visibleGroups = useMemo(
    () => SEARCH_GROUPS.filter((g) => !('feature' in g) || isFeatureVisible(g.feature, isLoggedIn)),
    [isLoggedIn],
  );

  const groups = useMemo(() => {
    if (!index) return [];
    const hits = sortHits([...searchIndex(index, query, isLoggedIn ? userInventory : undefined), ...noteHits]);
    return visibleGroups
      .map((g) => ({ ...g, hits: hits.filter((h) => h.group === g.id) }))
      .filter((g) => g.hits.length > 0);
  }, [index, query, noteHits, visibleGroups, isLoggedIn, userInventory]);

  const shownGroups = useMemo(
    () => groups
      .filter((g) => !onlyGroup || g.id === onlyGroup)
      .map((g) => ({ ...g, shown: onlyGroup || expanded.has(g.id) ? g.hits : g.hits.slice(0, GROUP_PREVIEW) })),
    [groups, onlyGroup, expanded],
  );

  // Rows reachable with the arrow keys, in display order.
  const navigable = useMemo(() => shownGroups.flatMap((g) => g.shown.filter((h) => h.target)), [shownGroups]);
  const activeKey = navigable[Math.min(active, navigable.length - 1)]?.key;
  const total = groups.reduce((n, g) => n + g.hits.length, 0);

  useEffect(() => { setActive(0); setOnlyGroup(null); setExpanded(new Set()); }, [query]);
  useEffect(() => {
    if (onlyGroup && !groups.some((g) => g.id === onlyGroup)) setOnlyGroup(null);
  }, [groups, onlyGroup]);
  useEffect(() => {
    if (activeKey) listRef.current?.querySelector(`[data-key="${CSS.escape(activeKey)}"]`)?.scrollIntoView({ block: 'nearest' });
  }, [activeKey]);

  const open = (hit: SearchHit, target: SearchTarget | null = hit.target) => {
    if (!target) return;
    setVisited((prev) => new Set(prev).add(hit.key));
    onNavigate(target);
  };

  const clear = () => { setQuery(''); setNoteHits([]); setVisited(new Set()); inputRef.current?.focus(); };

  const onKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'ArrowDown') { e.preventDefault(); setActive((i) => Math.min(i + 1, navigable.length - 1)); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); setActive((i) => Math.max(i - 1, 0)); }
    else if (e.key === 'Enter') {
      const hit = navigable.find((h) => h.key === activeKey);
      if (hit) { e.preventDefault(); open(hit); }
    }
  };

  const toggleExpanded = (id: SearchGroupId) => setExpanded((prev) => {
    const next = new Set(prev);
    if (next.has(id)) next.delete(id); else next.add(id);
    return next;
  });

  const q = query.trim();
  let body: ReactNode;
  if (indexError) body = <p className="p-6 text-sm text-red-600">Could not load the search index: {indexError}</p>;
  else if (!index) body = <p className="p-6 text-sm text-gray-500">Loading...</p>;
  else if (q.length < MIN_QUERY) body = (
    <div className="p-6 text-sm text-gray-500 space-y-2">
      <p>Search herbs, actions, body systems, disorders, flowcharts, recipes, class notes topics, constituents, herb-drug interactions, supplements, flower essences{isLoggedIn ? ', your inventory' : ''}, and the text of class notes, clinical references, and disorder notes.</p>
      <p>Results stay here until you clear them, so you can come back to them with the search button or <kbd className="px-1 py-0.5 bg-gray-100 rounded font-mono text-gray-600">⌘F</kbd>.</p>
    </div>
  );
  else if (total === 0 && !notesLoading) body = <p className="p-6 text-sm text-gray-500">No matches for &quot;{q}&quot;.</p>;
  else body = (
    <div className="py-2">
      {shownGroups.map((g) => (
        <section key={g.id} className="mb-2">
          <h3 className="sticky top-0 z-10 px-5 py-1.5 bg-gray-50/95 backdrop-blur text-xs font-semibold uppercase tracking-wide text-gray-500 border-y border-gray-100">
            {g.label} <span className="font-normal text-gray-400">({g.hits.length})</span>
          </h3>
          <ul>
            {g.shown.map((hit) => {
              const isActive = hit.key === activeKey;
              const seen = visited.has(hit.key);
              const content = (
                <>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-1.5">
                        <span className={`font-medium ${seen ? 'text-gray-500' : 'text-gray-900'}`}><Highlight text={hit.title} query={q} /></span>
                        {seen && <CheckIcon className="w-3.5 h-3.5 text-green-600 shrink-0" title="Opened" />}
                      </div>
                      {hit.subtitle && <p className="text-xs text-gray-500 truncate"><Highlight text={hit.subtitle} query={q} /></p>}
                      {hit.snippet && <p className="text-sm text-gray-600 mt-0.5 line-clamp-2"><Highlight text={hit.snippet} query={q} /></p>}
                      {hit.herbs && <ChipList chips={hit.herbs} onHerb={(herbId) => open(hit, { kind: 'herb', herbId })} />}
                    </div>
                    {hit.target && (
                      <span className="shrink-0 mt-0.5 inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-xs font-medium bg-white border border-green-300 text-green-700">
                        {TARGET_SECTION[hit.target.kind]} <ArrowRightIcon className="w-3 h-3" />
                      </span>
                    )}
                </>
              );
              const rowClass = 'w-full text-left px-5 py-2.5 flex items-start gap-3';
              return (
                <li key={hit.key} data-key={hit.key}>
                  {hit.target ? (
                    // A div with role=button, since herb chips inside are buttons too.
                    <div
                      role="button"
                      tabIndex={-1}
                      onClick={() => open(hit)}
                      onMouseEnter={() => setActive(navigable.indexOf(hit))}
                      className={`${rowClass} cursor-pointer ${isActive ? 'bg-green-50' : 'hover:bg-gray-50'}`}
                    >
                      {content}
                    </div>
                  ) : (
                    <div className={rowClass}>{content}</div>
                  )}
                </li>
              );
            })}
          </ul>
          {!onlyGroup && g.hits.length > GROUP_PREVIEW && (
            <button onClick={() => toggleExpanded(g.id)} className="ml-5 mt-1 text-xs font-medium text-green-700 hover:underline">
              {expanded.has(g.id) ? 'Show fewer' : `Show all ${g.hits.length}`}
            </button>
          )}
        </section>
      ))}
      {notesLoading && <p className="px-5 py-2 text-xs text-gray-400">Searching note text...</p>}
    </div>
  );

  return (
    <div
      className={isOpen ? 'fixed inset-0 z-50 flex items-start justify-center bg-black/50 backdrop-blur-sm p-4 sm:pt-[8vh]' : 'hidden'}
      onClick={onClose}
    >
      <div
        className="relative bg-white rounded-2xl shadow-2xl w-full max-w-3xl flex flex-col overflow-hidden"
        style={{ maxHeight: 'calc(100vh - 2rem - 8vh)' }}
        onClick={(e) => e.stopPropagation()}
        role="dialog"
        aria-label="Search everything"
      >
        <div className="flex-shrink-0 px-5 pt-4 pb-3 bg-green-50 border-b border-green-200">
          <div className="flex items-center gap-3">
            <MagnifyingGlassIcon className="w-5 h-5 text-green-700 shrink-0" />
            <input
              ref={inputRef}
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              onKeyDown={onKeyDown}
              placeholder="Search everything..."
              className="flex-1 bg-transparent text-lg text-gray-900 placeholder:text-green-700/50 outline-none"
              aria-label="Search everything"
            />
            {query && (
              <button onClick={clear} className="text-sm font-medium text-red-500 hover:text-red-700">Clear</button>
            )}
            <button onClick={onClose} className="text-green-600 hover:text-green-800" aria-label="Close">
              <XMarkIcon className="w-5 h-5" />
            </button>
          </div>
          {groups.length > 1 && (
            <div className="mt-3 flex flex-wrap gap-1.5">
              <button
                onClick={() => setOnlyGroup(null)}
                className={`px-2.5 py-1 rounded-full text-xs font-medium border ${!onlyGroup ? 'bg-green-600 text-white border-green-600' : 'bg-white text-green-800 border-green-300 hover:bg-green-100'}`}
              >
                All ({total})
              </button>
              {groups.map((g) => (
                <button
                  key={g.id}
                  onClick={() => setOnlyGroup(onlyGroup === g.id ? null : g.id)}
                  className={`px-2.5 py-1 rounded-full text-xs font-medium border ${onlyGroup === g.id ? 'bg-green-600 text-white border-green-600' : 'bg-white text-green-800 border-green-300 hover:bg-green-100'}`}
                >
                  {g.label} ({g.hits.length})
                </button>
              ))}
            </div>
          )}
        </div>

        <div ref={listRef} className="overflow-y-auto" onScroll={(e) => { scrollTop.current = e.currentTarget.scrollTop; }}>
          {body}
        </div>

        <div className="flex-shrink-0 px-5 py-2.5 border-t border-gray-100 text-xs text-gray-400 text-center">
          <kbd className="font-mono">↑</kbd> <kbd className="font-mono">↓</kbd> to move · <kbd className="font-mono">Enter</kbd> to open · <kbd className="font-mono">Esc</kbd> to close · results are kept until you clear them
        </div>
      </div>
    </div>
  );
}
