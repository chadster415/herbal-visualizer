'use client';

import { useState, useEffect, useRef, useMemo } from 'react';
import Fuse from 'fuse.js';
import { supabase } from '@/lib/supabase';
import type { BodySystem, Herb, PrimaryAction, StrengthLevel } from '@/types/database';
import { DisorderView } from './DisorderView';
import { RecipeView } from './RecipeView';
import { EnergeticEmojis, SourceBadge } from './EnergeticEmojis';
import { MenstrualCycleWheel } from './MenstrualCycleWheel';

const CYCLE_WHEEL_SYSTEM = 'Reproductive - Female';

interface SystemNote {
  id: number;
  note_text: string;
  sort_order: number;
  heading?: string | null;
}

interface DisorderListItem {
  id: number;
  name: string;
  sort_order: number;
  is_case_study: boolean;
  search_keywords: string[];
}

interface SystemData extends BodySystem {
  herb_primary_actions: Array<{
    herbs: Herb;
    primary_actions: PrimaryAction;
    relative_strength: StrengthLevel | null;
  }>;
  disorder_count?: number;
  recipe_count?: number;
  system_notes?: SystemNote[];
  disorders?: DisorderListItem[];
}

interface InferredAilment {
  keyword: string;
  synonyms: string[];
}

type FuseEntry =
  | { type: 'regular'; disorder: DisorderListItem; system: SystemData }
  | { type: 'inferred'; ailment: InferredAilment };

interface InventoryEntry { in_stock: boolean; notes: string; }

type SourceInfo = { id: number; short_name: string; display_name: string; full_title: string | null; year: number | null };

interface SystemViewProps {
  onHerbClick?: (herbId: number) => void;
  onActionClick?: (actionId: number) => void;
  onSupplementClick?: (supplementId: number) => void;
  onTransferToDosing?: (herbs: Array<{ id: number; common_name: string; latin_name: string; plant_part: string | null }>) => void;
  selectedSystemId?: number | null;
  onSystemChange?: (id: number | null) => void;
  selectedDisorderId?: number | null;
  onDisorderChange?: (id: number | null) => void;
  selectedRecipeId?: number | null;
  onRecipeChange?: (id: number | null) => void;
  cycleGoal?: number | null;
  onCycleGoalChange?: (goal: number | null) => void;
  onClassNotesClick?: () => void;
  onAilmentKeywordClick?: (keyword: string) => void;
  onSystemClick?: (systemId: number) => void;
  onActionNameClick?: (name: string) => void;
  userInventory?: Map<number, InventoryEntry>;
  isLoggedIn?: boolean;
  onOpenRecipeInTeaBuilder?: (recipeId: number) => void;
  bookmarkedRecipeIds?: Set<number>;
  onToggleRecipeBookmark?: (recipeId: number) => void;
}

export function SystemView({ onHerbClick, onActionClick, onSupplementClick, onTransferToDosing, selectedSystemId, onSystemChange, selectedDisorderId, onDisorderChange, selectedRecipeId, onRecipeChange, cycleGoal, onCycleGoalChange, onClassNotesClick, onAilmentKeywordClick, onSystemClick, onActionNameClick, userInventory, isLoggedIn, onOpenRecipeInTeaBuilder, bookmarkedRecipeIds, onToggleRecipeBookmark }: SystemViewProps) {
  const [systems, setSystems] = useState<SystemData[]>([]);
  const [bookActionNotes, setBookActionNotes] = useState<Map<string, { text: string; sourceId: number }>>(new Map());
  const [sourceMap, setSourceMap] = useState<Map<number, SourceInfo>>(new Map());
  const [inferredAilments, setInferredAilments] = useState<InferredAilment[]>([]);
  const [selectedSystem, setSelectedSystem] = useState<SystemData | null>(null);
  const [loading, setLoading] = useState(true);
  const [viewMode, setViewMode] = useState<'actions' | 'disorders' | 'recipes' | 'cycle'>(cycleGoal != null ? 'cycle' : 'actions');
  const [disorderSearch, setDisorderSearch] = useState('');
  const [dropdownIndex, setDropdownIndex] = useState(-1);
  const [mobileListOpen, setMobileListOpen] = useState(false);
  const dropdownRef = useRef<HTMLDivElement>(null);
  const detailPanelRef = useRef<HTMLDivElement>(null);
  const scrollSkipRef = useRef(true);

  const disorderFuse = useMemo(() => {
    const regularEntries: FuseEntry[] = systems.flatMap((s) =>
      (s.disorders ?? []).map((d) => ({ type: 'regular' as const, disorder: d, system: s }))
    );
    const ailmentEntries: FuseEntry[] = inferredAilments.map((a) => ({
      type: 'inferred' as const,
      ailment: a,
    }));
    return new Fuse<FuseEntry>([...regularEntries, ...ailmentEntries], {
      keys: [
        { name: 'disorder.name', weight: 2 },
        { name: 'disorder.search_keywords', weight: 1 },
        { name: 'ailment.keyword', weight: 2 },
        { name: 'ailment.synonyms', weight: 1 },
      ],
      threshold: 0.4,
      ignoreLocation: true,
      minMatchCharLength: 2,
    });
  }, [systems, inferredAilments]);

  useEffect(() => {
    fetchSystems();
  }, []);

  useEffect(() => {
    if (dropdownIndex < 0 || !dropdownRef.current) return;
    const items = dropdownRef.current.querySelectorAll('li');
    items[dropdownIndex]?.scrollIntoView({ block: 'nearest' });
  }, [dropdownIndex]);

  useEffect(() => {
    if (scrollSkipRef.current) { scrollSkipRef.current = false; return; }
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }, [viewMode, selectedSystem?.id]);

  // Respond to external selectedSystemId changes (back button, body diagram modal, etc.)
  useEffect(() => {
    if (selectedSystemId == null) {
      setSelectedSystem(null);
      return;
    }
    if (systems.length === 0) return;
    if (selectedSystem?.id === selectedSystemId) return;
    const system = systems.find((s) => s.id === selectedSystemId);
    if (system) {
      setSelectedSystem(system);
      if (cycleGoal != null && system.name === CYCLE_WHEEL_SYSTEM) setViewMode('cycle');
      else if (selectedDisorderId != null) setViewMode('disorders');
      else if (selectedRecipeId != null) setViewMode('recipes');
      else setViewMode('actions');
    }
  }, [selectedSystemId, systems]);

  // Keep the page's nav state in step with the Cycle Wheel tab so Back returns to it.
  useEffect(() => {
    if (viewMode === 'cycle' && cycleGoal == null) onCycleGoalChange?.(0);
    else if (viewMode !== 'cycle' && cycleGoal != null && selectedSystem) onCycleGoalChange?.(null);
  }, [viewMode, selectedSystem?.id]);

  async function fetchSystems() {
    try {
      const [{ data, error }, { data: disorderData }, { data: notesData }, { data: kwData }, { data: synonymsData }, { data: recipeData }, { data: bookData }, { data: sourceData }] = await Promise.all([
        supabase
          .from('body_systems')
          .select(`*, herb_primary_actions (herbs (*), primary_actions (*), relative_strength)`)
          .order('name'),
        supabase.from('disorders').select('id, name, body_system_id, sort_order, is_case_study, search_keywords').order('sort_order'),
        supabase.from('body_system_notes').select('body_system_id, id, note_text, sort_order, heading').order('sort_order'),
        supabase.rpc('get_ailment_keywords'),
        supabase.from('ailment_search_terms').select('ailment_keyword, synonyms'),
        supabase.from('recipe_body_systems').select('body_system_id, recipe_id'),
        supabase
          .from('body_system_formulary_herbs')
          .select('body_system_id, primary_action_id, herb_id, description, source_id')
          .not('primary_action_id', 'is', null)
          .not('description', 'is', null),
        supabase.from('sources').select('id, short_name, display_name, full_title, year'),
      ]);

      // Book text per body system + action + herb
      const notes = new Map<string, { text: string; sourceId: number }>();
      (bookData ?? []).forEach((r: { body_system_id: number; primary_action_id: number; herb_id: number; description: string; source_id: number }) => {
        const k = `${r.body_system_id}|${r.primary_action_id}|${r.herb_id}`;
        if (!notes.has(k)) notes.set(k, { text: r.description, sourceId: r.source_id });
      });
      setBookActionNotes(notes);
      setSourceMap(new Map((sourceData ?? []).map((src: { id: number }) => [src.id, src as SourceInfo])));

      if (error) throw error;

      const disorderMap = new Map<number, DisorderListItem[]>();
      disorderData?.forEach((d) => {
        if (!disorderMap.has(d.body_system_id)) disorderMap.set(d.body_system_id, []);
        disorderMap.get(d.body_system_id)!.push({ id: d.id, name: d.name, sort_order: d.sort_order, is_case_study: d.is_case_study ?? false, search_keywords: d.search_keywords ?? [] });
      });

      const notesMap = new Map<number, SystemNote[]>();
      notesData?.forEach((n) => {
        if (!notesMap.has(n.body_system_id)) notesMap.set(n.body_system_id, []);
        notesMap.get(n.body_system_id)!.push({ id: n.id, note_text: n.note_text, sort_order: n.sort_order, heading: n.heading });
      });

      const recipeCountMap = new Map<number, number>();
      recipeData?.forEach((r) => {
        recipeCountMap.set(r.body_system_id, (recipeCountMap.get(r.body_system_id) ?? 0) + 1);
      });

      const systemsWithData = (data || [])
        .filter((system) => system.name !== 'All')
        .map((system) => ({
          ...system,
          disorders: disorderMap.get(system.id) ?? [],
          disorder_count: disorderMap.get(system.id)?.length ?? 0,
          recipe_count: recipeCountMap.get(system.id) ?? 0,
          system_notes: notesMap.get(system.id) ?? [],
        }));

      setSystems(systemsWithData);

      const uniqueKeywords = ((kwData ?? []) as { keyword: string }[]).map((r) => r.keyword);
      const synonymsMap = new Map(
        (synonymsData ?? []).map((r: { ailment_keyword: string; synonyms: string[] }) => [r.ailment_keyword, r.synonyms])
      );
      setInferredAilments(
        uniqueKeywords.map((k) => ({ keyword: k, synonyms: synonymsMap.get(k) ?? [] }))
      );
    } catch (error) {
      console.error('Error fetching systems:', error);
    } finally {
      setLoading(false);
    }
  }

  const navigateToSystem = (system: SystemData) => {
    setSelectedSystem(system);
    setViewMode('actions');
    onSystemChange?.(system.id);
    onDisorderChange?.(null);
    if (typeof window !== 'undefined' && window.innerWidth < 1024) {
      setMobileListOpen(false);
      setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
    }
  };

  const navigateToDisorder = (system: SystemData, disorderId: number) => {
    setSelectedSystem(system);
    setViewMode('disorders');
    onSystemChange?.(system.id);
    onDisorderChange?.(disorderId);
    if (typeof window !== 'undefined' && window.innerWidth < 1024) {
      setMobileListOpen(false);
      setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
    }
  };

  const groupByAction = (systemData: SystemData) => {
    const grouped = new Map<string, Array<{ herb: Herb; strength: StrengthLevel | null; actionId: number }>>();
    systemData.herb_primary_actions.forEach((item) => {
      const actionName = item.primary_actions.name;
      if (!grouped.has(actionName)) grouped.set(actionName, []);
      grouped.get(actionName)!.push({ herb: item.herbs, strength: item.relative_strength, actionId: item.primary_actions.id });
    });
    return grouped;
  };

  const getTemperatureCard = (herb: Herb) => {
    switch (herb.temperature) {
      case 'warming': return 'bg-amber-50 border-amber-200 hover:bg-amber-100';
      case 'cooling': return 'bg-sky-50 border-sky-200 hover:bg-sky-100';
      default:        return 'bg-gray-50 border-gray-200 hover:bg-gray-100';
    }
  };

  const getStrengthBadge = (strength: StrengthLevel | null) => {
    switch (strength) {
      case 'mild':        return 'bg-yellow-100 text-yellow-700';
      case 'strong':      return 'bg-orange-100 text-orange-700';
      case 'very_strong': return 'bg-red-100 text-red-700';
      default:            return null;
    }
  };

  if (loading) {
    return <div className="text-center py-8">Loading body systems...</div>;
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 items-start">
      {/* System List */}
      <div className={`lg:col-span-1 bg-white rounded-lg shadow-lg lg:p-6 ${mobileListOpen ? 'p-6' : 'p-3'}`}>
        <div className={`flex items-center justify-between lg:mb-4 ${mobileListOpen ? 'mb-4' : ''}`}>
          <h3 className="text-lg font-semibold text-gray-800">Body Systems</h3>
          <button
            className="lg:hidden p-2 rounded-lg text-gray-500 hover:text-gray-700 hover:bg-gray-100 transition-all"
            onClick={() => setMobileListOpen((prev) => !prev)}
            aria-label="Toggle body systems list"
          >
            <svg className={`w-5 h-5 transition-transform duration-200 ${mobileListOpen ? 'rotate-180' : ''}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
            </svg>
          </button>
        </div>
        <div className={`${mobileListOpen ? '' : 'hidden'} lg:block space-y-2`}>
          {systems.map((system) => (
            <button
              key={system.id}
              onClick={() => navigateToSystem(system)}
              className={`w-full text-left p-3 rounded-lg transition-all ${
                selectedSystem?.id === system.id
                  ? 'bg-green-100 border-2 border-green-500'
                  : 'bg-gray-50 hover:bg-gray-100'
              }`}
            >
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-gray-900">{system.name}</span>
                {(() => {
                  const caseStudy = system.disorders?.find((d) => d.is_case_study);
                  if (!caseStudy) return null;
                  return (
                    <span
                      role="button"
                      onClick={(e) => { e.stopPropagation(); navigateToDisorder(system, caseStudy.id); }}
                      className="text-[10px] font-medium bg-purple-100 text-purple-700 px-1.5 py-0.5 rounded-full border border-purple-200 leading-tight shrink-0 hover:bg-purple-200 hover:border-purple-400 transition-colors cursor-pointer"
                    >
                      Case Study
                    </span>
                  );
                })()}
              </div>
              <div className="text-xs text-gray-500 mt-1">
                {(system.disorder_count ?? 0) > 0 && (
                  <div>{system.disorder_count} disorder{system.disorder_count !== 1 ? 's' : ''}</div>
                )}
                <div>{system.herb_primary_actions.length} herb{system.herb_primary_actions.length !== 1 ? 's' : ''}</div>
                {(system.recipe_count ?? 0) > 0 && (
                  <div>{system.recipe_count} recipe{system.recipe_count !== 1 ? 's' : ''}</div>
                )}
              </div>
            </button>
          ))}
        </div>
      </div>

      {/* Main panel */}
      <div ref={detailPanelRef} className="lg:col-span-3 bg-white rounded-lg shadow-lg p-6">
        {selectedSystem ? (
          // ── Detail view ────────────────────────────────────────────────────
          <div>
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-6">
              <h2 className="text-3xl font-bold text-green-800">
                {selectedSystem.name} System
              </h2>
              {((selectedSystem.disorder_count ?? 0) > 0 || (selectedSystem.recipe_count ?? 0) > 0 || selectedSystem.name === CYCLE_WHEEL_SYSTEM) && (
                <div className="flex gap-2 shrink-0 flex-wrap">
                  {(selectedSystem.disorder_count ?? 0) > 0 && (
                    <button
                      onClick={() => setViewMode('disorders')}
                      className={`px-4 py-2 rounded-lg font-medium transition-all ${
                        viewMode === 'disorders'
                          ? 'bg-green-600 text-white'
                          : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                      }`}
                    >
                      Disorders ({selectedSystem.disorder_count})
                    </button>
                  )}
                  <button
                    onClick={() => setViewMode('actions')}
                    className={`px-4 py-2 rounded-lg font-medium transition-all ${
                      viewMode === 'actions'
                        ? 'bg-green-600 text-white'
                        : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                    }`}
                  >
                    Actions &amp; Herbs
                  </button>
                  {(selectedSystem.recipe_count ?? 0) > 0 && (
                    <button
                      onClick={() => setViewMode('recipes')}
                      className={`px-4 py-2 rounded-lg font-medium transition-all ${
                        viewMode === 'recipes'
                          ? 'bg-green-600 text-white'
                          : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                      }`}
                    >
                      Recipes ({selectedSystem.recipe_count})
                    </button>
                  )}
                  {selectedSystem.name === CYCLE_WHEEL_SYSTEM && (
                    <button
                      onClick={() => setViewMode('cycle')}
                      className={`px-4 py-2 rounded-lg font-medium transition-all ${
                        viewMode === 'cycle'
                          ? 'bg-green-600 text-white'
                          : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                      }`}
                    >
                      Cycle Wheel
                    </button>
                  )}
                </div>
              )}
            </div>

            {viewMode === 'cycle' && selectedSystem.name === CYCLE_WHEEL_SYSTEM ? (
              <div className="mt-4">
                <MenstrualCycleWheel
                  selected={cycleGoal ?? 0}
                  onSelect={(i) => onCycleGoalChange?.(i)}
                  onHerbClick={onHerbClick}
                  onViewRecipe={(recipeId) => {
                    onRecipeChange?.(recipeId);
                    setViewMode('recipes');
                  }}
                  onOpenInTeaBuilder={onOpenRecipeInTeaBuilder}
                  userInventory={userInventory}
                />
              </div>
            ) : viewMode === 'disorders' && (selectedSystem.disorder_count ?? 0) > 0 ? (
              <div className="mt-4">
                <DisorderView
                  bodySystemId={selectedSystem.id}
                  onHerbClick={onHerbClick}
                  onActionClick={onActionClick}
                  onSupplementClick={onSupplementClick}
                  onTransferToDosing={onTransferToDosing}
                  selectedDisorderId={selectedDisorderId}
                  onDisorderChange={onDisorderChange}
                  userInventory={userInventory}
                />
              </div>
            ) : viewMode === 'recipes' && (selectedSystem.recipe_count ?? 0) > 0 ? (
              <div className="mt-4">
                <RecipeView
                  bodySystemId={selectedSystem.id}
                  selectedRecipeId={selectedRecipeId}
                  onRecipeChange={onRecipeChange}
                  onHerbClick={onHerbClick}
                  onSystemClick={onSystemClick}
                  onActionNameClick={onActionNameClick}
                  isLoggedIn={isLoggedIn}
                  onOpenInTeaBuilder={onOpenRecipeInTeaBuilder}
                  bookmarkedRecipeIds={bookmarkedRecipeIds}
                  onToggleBookmark={onToggleRecipeBookmark}
                />
              </div>
            ) : (
              <div className="space-y-6">
                {(selectedSystem.system_notes?.length ?? 0) > 0 && (
                  <div className="bg-green-50 border border-green-200 border-l-4 border-l-green-600 rounded-lg p-4">
                    <h3 className="text-xs font-semibold text-green-600 uppercase tracking-widest mb-3">Notes</h3>
                    <ul className="list-disc list-inside space-y-2">
                      {selectedSystem.system_notes!.map((note) => (
                        <li key={note.id} className="text-gray-700">
                          {note.heading && <span className="font-semibold text-green-800">{note.heading}: </span>}
                          {note.note_text}
                        </li>
                      ))}
                    </ul>
                  </div>
                )}
                {selectedSystem.herb_primary_actions.length > 0 ? (
                  Array.from(groupByAction(selectedSystem))
                    .sort(([a], [b]) => a.localeCompare(b))
                    .map(([actionName, herbs]) => (
                      <div key={actionName} className="border-l-4 border-blue-500 pl-4 pb-4">
                        <h3 className="text-xl font-semibold text-gray-800 mb-3">{actionName}</h3>
                        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3">
                          {herbs.slice().sort((a, b) => a.herb.common_name.localeCompare(b.herb.common_name)).map((item, idx) => (
                            <button
                              key={idx}
                              onClick={() => onHerbClick?.(item.herb.id)}
                              className={`border rounded-lg py-2.5 px-3 hover:shadow-md hover:scale-105 transition-all cursor-pointer text-left ${getTemperatureCard(item.herb)}`}
                            >
                              <div className="flex items-center justify-between gap-1 mb-1">
                                <span className="font-medium text-sm">{item.herb.common_name}{item.herb.plant_part ? ` (${item.herb.plant_part})` : ''}</span>
                                <EnergeticEmojis temperature={item.herb.temperature} moisture={item.herb.moisture} tone={item.herb.tone} temperatureInferred={item.herb.temperature_inferred} moistureInferred={item.herb.moisture_inferred} toneInferred={item.herb.tone_inferred} className="text-sm leading-none shrink-0" inStock={userInventory?.get(item.herb.id)?.in_stock} inventoryNotes={userInventory?.get(item.herb.id)?.notes} />
                              </div>
                              <div className="flex items-center justify-between gap-1">
                                <span className="text-xs italic text-gray-600">{item.herb.latin_name}</span>
                                {item.strength && getStrengthBadge(item.strength) && (
                                  <span className={`text-xs font-semibold px-1.5 py-0.5 rounded shrink-0 ${getStrengthBadge(item.strength)}`}>
                                    {item.strength.replace('_', ' ')}
                                  </span>
                                )}
                              </div>
                              {(() => {
                                const note = bookActionNotes.get(`${selectedSystem.id}|${item.actionId}|${item.herb.id}`);
                                if (!note) return null;
                                return (
                                  <div className="mt-1.5 pt-1.5 border-t border-black/5 flex items-start gap-1.5" title={note.text}>
                                    <SourceBadge source={sourceMap.get(note.sourceId)} className="shrink-0 mt-0.5" />
                                    <p className="text-xs text-gray-600 line-clamp-3">{note.text}</p>
                                  </div>
                                );
                              })()}
                            </button>
                          ))}
                        </div>
                      </div>
                    ))
                ) : (
                  <p className="text-gray-500 italic">No herbs recorded for this body system.</p>
                )}
              </div>
            )}
          </div>
        ) : (
          // ── Overview: all systems + disorders ───────────────────────────────
          <div>
            <div className="flex flex-col sm:flex-row sm:items-center gap-2 mb-4">
              <h3 className="text-lg font-semibold text-gray-700 shrink-0">All Systems &amp; Disorders</h3>
              <div className="relative">
                {(() => {
                  const matches = disorderSearch.length >= 2
                    ? disorderFuse.search(disorderSearch).map((r) => r.item)
                    : [];
                  const selectMatch = (idx: number) => {
                    const m = matches[idx];
                    if (!m) return;
                    if (m.type === 'regular') {
                      navigateToDisorder(m.system, m.disorder.id);
                    } else {
                      onAilmentKeywordClick?.(m.ailment.keyword);
                    }
                    setDisorderSearch('');
                    setDropdownIndex(-1);
                  };
                  return (
                    <>
                      <input
                        type="text"
                        value={disorderSearch}
                        onChange={(e) => { setDisorderSearch(e.target.value); setDropdownIndex(-1); }}
                        onKeyDown={(e) => {
                          if (e.key === 'Escape') { setDisorderSearch(''); setDropdownIndex(-1); }
                          else if (e.key === 'ArrowDown') { e.preventDefault(); setDropdownIndex((i) => Math.min(i + 1, matches.length - 1)); }
                          else if (e.key === 'ArrowUp') { e.preventDefault(); setDropdownIndex((i) => Math.max(i - 1, -1)); }
                          else if (e.key === 'Enter') { selectMatch(dropdownIndex); }
                        }}
                        placeholder="Search disorders…"
                        className="border border-gray-200 rounded-lg px-3 py-1 text-sm text-gray-700 placeholder-gray-400 focus:outline-none focus:border-green-400 w-52"
                      />
                      {disorderSearch.length >= 2 && (
                        <div ref={dropdownRef} className="absolute left-0 top-full mt-1 z-20 bg-white border border-gray-200 rounded-lg shadow-lg w-80 max-h-72 overflow-y-auto">
                          {matches.length > 0 ? (
                            <ul className="py-1">
                              {matches.map((entry, idx) => (
                                <li key={entry.type === 'regular' ? entry.disorder.id : `ailment-${entry.ailment.keyword}`}>
                                  <button
                                    onClick={() => selectMatch(idx)}
                                    onMouseEnter={() => setDropdownIndex(idx)}
                                    className={`w-full text-left px-3 py-2 flex items-baseline justify-between gap-2 ${idx === dropdownIndex ? 'bg-green-50' : 'hover:bg-green-50'}`}
                                  >
                                    <span className="text-sm text-gray-800 capitalize">
                                      {entry.type === 'regular' ? entry.disorder.name : entry.ailment.keyword}
                                    </span>
                                    {entry.type === 'regular' ? (
                                      <span className="text-xs text-gray-400 shrink-0">{entry.system.name}</span>
                                    ) : (
                                      <span className="text-[10px] font-medium bg-amber-100 text-amber-700 border border-amber-200 px-1.5 py-0.5 rounded-full shrink-0 whitespace-nowrap">class notes</span>
                                    )}
                                  </button>
                                </li>
                              ))}
                            </ul>
                          ) : (
                            <p className="text-sm text-gray-400 italic px-3 py-2">No matches</p>
                          )}
                        </div>
                      )}
                    </>
                  );
                })()}
              </div>
            </div>
            {onClassNotesClick && (
              <div className="mb-4">
                <button
                  onClick={onClassNotesClick}
                  className="w-full text-left border border-amber-200 bg-amber-50/50 hover:bg-amber-100 hover:border-amber-300 rounded-lg p-3 transition-all"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-semibold text-gray-900">Class Notes</span>
                    <span className="text-xs font-medium bg-amber-100 text-amber-700 border border-amber-200 px-2 py-0.5 rounded-full shrink-0">
                      inferred ailments
                    </span>
                  </div>
                  <p className="text-xs text-gray-500 mt-0.5">Browse disorders extracted from class notes</p>
                </button>
              </div>
            )}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 items-start">
              {systems.map((system) => (
                <div key={system.id} className="border border-gray-100 rounded-lg p-3 flex flex-col gap-1.5">
                  <div className="flex items-start justify-between gap-2">
                    <button
                      onClick={() => navigateToSystem(system)}
                      className="font-semibold text-green-800 hover:text-green-600 hover:underline text-left leading-tight"
                    >
                      {system.name}
                    </button>
                    <button
                      onClick={() => navigateToSystem(system)}
                      className="text-xs text-green-700 hover:text-green-500 hover:underline whitespace-nowrap pt-0.5 shrink-0"
                    >
                      {system.herb_primary_actions.length} herbs
                    </button>
                  </div>
                  {(system.disorders?.length ?? 0) > 0 ? (
                    <ul className="space-y-0.5 border-t border-gray-100 pt-1.5">
                      {[...system.disorders!]
                        .sort((a, b) => {
                          if (a.is_case_study && !b.is_case_study) return -1;
                          if (!a.is_case_study && b.is_case_study) return 1;
                          return a.name.localeCompare(b.name);
                        })
                        .map((disorder) => (
                          <li key={disorder.id}>
                            <button
                              onClick={() => navigateToDisorder(system, disorder.id)}
                              className={`text-sm text-left w-full hover:underline ${
                                disorder.is_case_study
                                  ? 'text-purple-600 hover:text-purple-800 font-medium'
                                  : 'text-gray-500 hover:text-green-700'
                              }`}
                            >
                              {disorder.name}
                            </button>
                          </li>
                        ))}
                    </ul>
                  ) : (
                    <p className="text-xs text-gray-400 italic border-t border-gray-100 pt-1.5">No disorders recorded</p>
                  )}
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
