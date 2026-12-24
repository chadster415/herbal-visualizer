'use client';

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import { supabase } from '@/lib/supabase';
import { isFeatureVisible, type FeatureKey } from '@/lib/features';
import { encodeNavToSearch, decodeSearchToNav } from '@/lib/deepLink';
import { HerbView } from '@/components/HerbView';
import { LoginModal } from '@/components/LoginModal';
import { ActionView } from '@/components/ActionView';
import { SystemView } from '@/components/SystemView';
import { ClassNotesAilmentView } from '@/components/ClassNotesAilmentView';
import { SoulConditionView } from '@/components/SoulConditionView';
import { FlashcardModal } from '@/components/FlashcardModal';
import { EnergeticsQuizModal } from '@/components/EnergeticsQuizModal';
import { HerbFilterPanel } from '@/components/HerbFilterPanel';
import { InventoryView } from '@/components/InventoryView';
import { TeaBuilderView } from '@/components/TeaBuilderView';
import { TeacupIcon } from '@/components/TeacupIcon';
import { FormulaBuilderModal } from '@/components/FormulaBuilderModal';
import { DosingCalculatorModal } from '@/components/DosingCalculatorModal';
import { DoubleExtractionCalculatorModal } from '@/components/DoubleExtractionCalculatorModal';
import { MenstruumCalculatorModal } from '@/components/MenstruumCalculatorModal';
import { MichaelMooreAssessmentModal } from '@/components/MichaelMooreAssessmentModal';
import { IntakeModal } from '@/components/IntakeModal';
import { BodyDiagramModal } from '@/components/BodyDiagramModal';
import { HelpModal } from '@/components/HelpModal';
import { FlowerEssenceQuizModal } from '@/components/FlowerEssenceQuizModal';
import { ClassQuizModal } from '@/components/ClassQuizModal';
import { MentalPictureModal } from '@/components/MentalPictureModal';
import { FlowchartModal, type FlowchartTarget } from '@/components/FlowchartModal';
import { UberSearchModal } from '@/components/UberSearchModal';
import type { SearchTarget } from '@/lib/uber-search';
import { useModalState } from '@/lib/useModalState';
import {
  AcademicCapIcon,
  ArrowLeftIcon,
  ArrowRightStartOnRectangleIcon,
  UserCircleIcon,
  BeakerIcon,
  ChevronDownIcon,
  ClipboardDocumentCheckIcon,
  ClipboardDocumentListIcon,
  DocumentTextIcon,
  FireIcon,
  MagnifyingGlassIcon,
  QuestionMarkCircleIcon,
  RectangleStackIcon,
  ShareIcon,
  SparklesIcon,
  UserIcon,
  CalculatorIcon,
  EyeDropperIcon,
  FunnelIcon,
  MapIcon,
} from '@heroicons/react/24/outline';

type ViewMode = 'herb' | 'action' | 'system' | 'soul_condition' | 'pairings' | 'class_notes' | 'inventory' | 'tea';

import { loadInventoryMap, type InventoryMap } from '@/lib/inventory';

interface NavEntry {
  viewMode: ViewMode;
  selectedHerbId: number | null;
  selectedActionId: number | null;
  selectedSystemId: number | null;
  selectedDisorderId: number | null;
  selectedRecipeId?: number | null;
  selectedSupplementId?: number | null;
  selectedEssenceId?: number | null;
  selectedSoulConditionCategory?: string | null;
  pairingsInitialFocusId?: number | null;
  selectedAilmentKeyword?: string | null;
  // Reproductive - Female Cycle Wheel tab: selected goal index (null = not on the wheel).
  systemCycleGoal?: number | null;
  // Going back to this entry reopens the flowchart (its walk is kept in the modal).
  flowchartOpen?: boolean;
  // Going back to this entry reopens the intake assessment (its answers are kept in the modal).
  intakeOpen?: boolean;
}

const GRAIN_TILE = `url("data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256"><filter id="g"><feTurbulence type="fractalNoise" baseFrequency="0.75" numOctaves="4" stitchTiles="stitch"/><feColorMatrix type="saturate" values="0"/></filter><rect width="100%" height="100%" filter="url(#g)"/></svg>',
)}")`;

export default function Home() {
  const [scrollTrigger, setScrollTrigger] = useState(0);
  const isFirstRender = useRef(true);

  useEffect(() => {
    if (isFirstRender.current) { isFirstRender.current = false; return; }
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }, [scrollTrigger]);

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if ((e.metaKey || e.ctrlKey) && e.key === 'f') {
        e.preventDefault();
        setUberSearchOpen(true);
      }
      if (e.key === 'Escape') closeAll();
    }
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, []);

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setIsLoggedIn(!!session);
      setUserEmail(session?.user.email ?? null);
    });
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setIsLoggedIn(!!session);
      setUserEmail(session?.user.email ?? null);
    });
    return () => subscription.unsubscribe();
  }, []);

  const [viewMode, setViewMode] = useState<ViewMode>('herb');
  const [selectedHerbId, setSelectedHerbId] = useState<number | null>(null);
  const [selectedActionId, setSelectedActionId] = useState<number | null>(null);
  const [selectedSystemId, setSelectedSystemId] = useState<number | null>(null);
  const [selectedDisorderId, setSelectedDisorderId] = useState<number | null>(null);
  const [selectedRecipeId, setSelectedRecipeId] = useState<number | null>(null);
  const [selectedSupplementId, setSelectedSupplementId] = useState<number | null>(null);
  const [selectedEssenceId, setSelectedEssenceId] = useState<number | null>(null);
  const [selectedSoulConditionCategory, setSelectedSoulConditionCategory] = useState<string | null>(null);
  const [systemCycleGoal, setSystemCycleGoal] = useState<number | null>(null);
  const [history, setHistory] = useState<NavEntry[]>([]);
  const {
    flashcardsOpen, setFlashcardsOpen,
    energeticsQuizOpen, setEnergeticsQuizOpen,
    herbFilterOpen, setHerbFilterOpen,
    formulaBuilderOpen, setFormulaBuilderOpen,
    dosingCalculatorOpen, setDosingCalculatorOpen,
    doubleExtractionOpen, setDoubleExtractionOpen,
    menstruumCalculatorOpen, setMenstruumCalculatorOpen,
    dosingInitialHerbs, setDosingInitialHerbs,
    mooreAssessmentOpen, setMooreAssessmentOpen,
    intakeOpen, setIntakeOpen,
    bodyDiagramOpen, setBodyDiagramOpen,
    helpOpen, setHelpOpen,
    flowerEssenceQuizOpen, setFlowerEssenceQuizOpen,
    classQuizOpen, setClassQuizOpen,
    openQuizClass, setOpenQuizClass,
    loginOpen, setLoginOpen,
    mentalPictureOpen, setMentalPictureOpen,
    flowchartOpen, setFlowchartOpen,
    uberSearchOpen, setUberSearchOpen,
    openDropdown, setOpenDropdown,
    closeAll,
  } = useModalState();
  // Inventory search term handed over from Search Everything; `n` makes repeat requests fire again.
  const [inventorySearch, setInventorySearch] = useState<{ term: string; n: number } | null>(null);
  const [pairingsInitialFocusId, setPairingsInitialFocusId] = useState<number | null>(null);
  const [flowchartTarget, setFlowchartTarget] = useState<FlowchartTarget | null>(null);
  const [flowchartFromIntake, setFlowchartFromIntake] = useState(false);
  const [mentalPictureInitialQuery, setMentalPictureInitialQuery] = useState('');
  const [selectedAilmentKeyword, setSelectedAilmentKeyword] = useState<string | null>(null);
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [userEmail, setUserEmail] = useState<string | null>(null);
  const [userInventory, setUserInventory] = useState<InventoryMap>(new Map());
  const [herbsLoaded, setHerbsLoaded] = useState(false);
  // Tea Builder mounts on first visit and then stays mounted (hidden) so Back keeps its state
  const [teaVisited, setTeaVisited] = useState(false);
  const [teaCloneRequest, setTeaCloneRequest] = useState<{ recipeId: number; n: number } | null>(null);
  // Bookmarked recipe ids (per user), shared by the recipe page and the Tea Builder
  const [recipeBookmarks, setRecipeBookmarks] = useState<Set<number>>(new Set());
  useEffect(() => { if (viewMode === 'tea') setTeaVisited(true); }, [viewMode]);
  const [deepLinkInitialized, setDeepLinkInitialized] = useState(false);

  useEffect(() => {
    if (!isLoggedIn) { setUserInventory(new Map()); return; }
    loadInventoryMap().then(setUserInventory).catch(() => {});
  }, [isLoggedIn]);

  useEffect(() => {
    if (!isLoggedIn) { setRecipeBookmarks(new Set()); return; }
    supabase.from('user_recipe_bookmarks').select('recipe_id')
      .then(({ data }) => setRecipeBookmarks(new Set((data ?? []).map((r: { recipe_id: number }) => r.recipe_id))));
  }, [isLoggedIn]);

  // Optimistic toggle; reverts if the write fails
  const toggleRecipeBookmark = async (recipeId: number) => {
    const was = recipeBookmarks.has(recipeId);
    const flip = (on: boolean) => setRecipeBookmarks((prev) => {
      const next = new Set(prev);
      if (on) next.add(recipeId); else next.delete(recipeId);
      return next;
    });
    flip(!was);
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { flip(was); return; }
    const { error } = was
      ? await supabase.from('user_recipe_bookmarks').delete().eq('user_id', user.id).eq('recipe_id', recipeId)
      : await supabase.from('user_recipe_bookmarks').insert({ user_id: user.id, recipe_id: recipeId });
    if (error) flip(was);
  };

  // On mount: restore view from URL search params
  useEffect(() => {
    if (!window.location.search) { setDeepLinkInitialized(true); return; }
    const d = decodeSearchToNav(window.location.search);
    setViewMode(d.viewMode);
    setSelectedHerbId(d.selectedHerbId);
    setSelectedActionId(d.selectedActionId);
    setSelectedSystemId(d.selectedSystemId);
    setSelectedDisorderId(d.selectedDisorderId);
    setSelectedRecipeId(d.selectedRecipeId);
    setSelectedSupplementId(d.selectedSupplementId);
    setSelectedEssenceId(d.selectedEssenceId);
    setSelectedSoulConditionCategory(d.selectedSoulConditionCategory);
    setPairingsInitialFocusId(d.pairingsInitialFocusId);
    setSelectedAilmentKeyword(d.selectedAilmentKeyword);
    setClassQuizOpen(d.classQuizOpen);
    setOpenQuizClass(d.openQuizClass);
    setEnergeticsQuizOpen(d.energeticsQuizOpen);
    setFlowerEssenceQuizOpen(d.flowerEssenceQuizOpen);
    setFormulaBuilderOpen(d.openTool === 'formula-builder');
    setDosingCalculatorOpen(d.openTool === 'dosing-calculator');
    setDoubleExtractionOpen(d.openTool === 'double-extraction');
    setMenstruumCalculatorOpen(d.openTool === 'menstruum-calculator');
    setDeepLinkInitialized(true);
  }, []);

  // Keep URL in sync with current view so the link is always copyable
  useEffect(() => {
    if (!deepLinkInitialized) return;
    const openTool = formulaBuilderOpen ? 'formula-builder' as const
      : dosingCalculatorOpen ? 'dosing-calculator' as const
      : doubleExtractionOpen ? 'double-extraction' as const
      : menstruumCalculatorOpen ? 'menstruum-calculator' as const
      : null;
    const search = encodeNavToSearch({
      viewMode, selectedHerbId, selectedActionId, selectedSystemId, selectedDisorderId,
      selectedRecipeId, selectedSupplementId, selectedEssenceId, selectedSoulConditionCategory,
      pairingsInitialFocusId, selectedAilmentKeyword,
      classQuizOpen, openQuizClass, energeticsQuizOpen, flowerEssenceQuizOpen,
      openTool,
    });
    window.history.replaceState(null, '', window.location.pathname + search);
  }, [deepLinkInitialized, viewMode, selectedHerbId, selectedActionId, selectedSystemId, selectedDisorderId,
      selectedRecipeId, selectedSupplementId, selectedEssenceId, selectedSoulConditionCategory,
      pairingsInitialFocusId, selectedAilmentKeyword, classQuizOpen, openQuizClass, energeticsQuizOpen, flowerEssenceQuizOpen,
      formulaBuilderOpen, dosingCalculatorOpen, doubleExtractionOpen, menstruumCalculatorOpen]);

  const pushAndNavigate = (next: NavEntry, opts?: { reopenFlowchartOnBack?: boolean; reopenIntakeOnBack?: boolean }) => {
    setHistory((prev) => [...prev, { viewMode, selectedHerbId, selectedActionId, selectedSystemId, selectedDisorderId, selectedRecipeId, selectedSupplementId, selectedEssenceId, selectedSoulConditionCategory, pairingsInitialFocusId, selectedAilmentKeyword, systemCycleGoal, flowchartOpen: opts?.reopenFlowchartOnBack, intakeOpen: opts?.reopenIntakeOnBack }]);
    setViewMode(next.viewMode);
    setSelectedHerbId(next.selectedHerbId);
    setSelectedActionId(next.selectedActionId);
    setSelectedSystemId(next.selectedSystemId);
    setSelectedDisorderId(next.selectedDisorderId);
    setSelectedRecipeId(next.selectedRecipeId ?? null);
    setSelectedSupplementId(next.selectedSupplementId ?? null);
    setSelectedEssenceId(next.selectedEssenceId ?? null);
    setSelectedSoulConditionCategory(next.selectedSoulConditionCategory ?? null);
    setPairingsInitialFocusId(next.pairingsInitialFocusId ?? null);
    setSelectedAilmentKeyword(next.selectedAilmentKeyword ?? null);
    setSystemCycleGoal(next.systemCycleGoal ?? null);
    setScrollTrigger((k) => k + 1);
  };

  const goBack = () => {
    setHistory((prev) => {
      if (prev.length === 0) return prev;
      const next = [...prev];
      const entry = next.pop()!;
      setViewMode(entry.viewMode);
      setSelectedHerbId(entry.selectedHerbId);
      setSelectedActionId(entry.selectedActionId);
      setSelectedSystemId(entry.selectedSystemId);
      setSelectedDisorderId(entry.selectedDisorderId);
      setSelectedRecipeId(entry.selectedRecipeId ?? null);
      setSelectedSupplementId(entry.selectedSupplementId ?? null);
      setSelectedEssenceId(entry.selectedEssenceId ?? null);
      setSelectedSoulConditionCategory(entry.selectedSoulConditionCategory ?? null);
      setPairingsInitialFocusId(entry.pairingsInitialFocusId ?? null);
      setSelectedAilmentKeyword(entry.selectedAilmentKeyword ?? null);
      setSystemCycleGoal(entry.systemCycleGoal ?? null);
      if (entry.flowchartOpen) setFlowchartOpen(true);
      if (entry.intakeOpen) setIntakeOpen(true);
      return next;
    });
  };

  // Herb clicked inside the flowchart: show the herb, and let Back return to the flowchart.
  const handleFlowchartHerbClick = (herbId: number) => {
    pushAndNavigate(
      { viewMode: 'herb', selectedHerbId: herbId, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: null },
      { reopenFlowchartOnBack: true },
    );
    setFlowchartOpen(false);
  };

  // Herb clicked inside the intake: show the herb, and let Back return to the intake.
  const handleIntakeHerbClick = (herbId: number) => {
    pushAndNavigate(
      { viewMode: 'herb', selectedHerbId: herbId, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: null },
      { reopenIntakeOnBack: true },
    );
    setIntakeOpen(false);
  };

  // Intake summary -> open a flowchart at a branch. Closing the flowchart returns to the intake.
  const handleIntakeOpenFlowchart = (slug: string, nodeKey: string) => {
    setFlowchartTarget({ slug, nodeKey, nonce: Date.now() });
    setFlowchartFromIntake(true);
    setIntakeOpen(false);
    setFlowchartOpen(true);
  };

  // "Appears in Flowcharts" on an herb page: open that flowchart at the pattern.
  const handleFlowchartNodeClick = (slug: string, nodeKey: string) => {
    setFlowchartTarget({ slug, nodeKey, nonce: Date.now() });
    setFlowchartOpen(true);
  };

  const switchTab = (mode: ViewMode) => {
    setHistory([]);
    setViewMode(mode);
    setSelectedSystemId(null);
    setSelectedDisorderId(null);
    setSelectedSoulConditionCategory(null);
    setPairingsInitialFocusId(null);
    setSelectedAilmentKeyword(null);
  };

  const handleClassNotesClick = () => {
    pushAndNavigate({ viewMode: 'class_notes', selectedHerbId: null, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null, selectedAilmentKeyword: null });
  };

  const handleAilmentKeywordClick = (keyword: string) => {
    pushAndNavigate({ viewMode: 'class_notes', selectedHerbId: null, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null, selectedAilmentKeyword: keyword });
  };

  const handleRecipeClick = (recipeId: number, bodySystemId: number) => {
    pushAndNavigate({ viewMode: 'system', selectedHerbId: null, selectedActionId: null, selectedSystemId: bodySystemId, selectedDisorderId: null, selectedRecipeId: recipeId });
  };

  // Recipe page "Open in Tea Builder": the Builder clones the recipe into its blend editor; Back returns to the recipe
  const handleOpenRecipeInTeaBuilder = (recipeId: number) => {
    setTeaCloneRequest((prev) => ({ recipeId, n: (prev?.n ?? 0) + 1 }));
    pushAndNavigate({ viewMode: 'tea', selectedHerbId: null, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null });
  };

  const handleHerbClick = (herbId: number) => {
    pushAndNavigate({ viewMode: 'herb', selectedHerbId: herbId, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: null });
  };

  const handleShowPairings = (herbId: number) => {
    pushAndNavigate({ viewMode: 'pairings', selectedHerbId: herbId, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: null, pairingsInitialFocusId: herbId });
  };

  const handlePairingsFocusChange = (herbId: number | null) => {
    if (herbId === null) return;
    pushAndNavigate({ viewMode: 'pairings', selectedHerbId: herbId, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: null, pairingsInitialFocusId: herbId });
  };

  const handleSupplementClick = (supplementId: number) => {
    pushAndNavigate({ viewMode: 'herb', selectedHerbId: null, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedSupplementId: supplementId });
  };

  const handleEssenceClick = (essenceId: number) => {
    pushAndNavigate({ viewMode: 'herb', selectedHerbId: null, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedEssenceId: essenceId, selectedSoulConditionCategory });
  };

  const handleSoulConditionClick = (category: string) => {
    pushAndNavigate({ viewMode: 'soul_condition', selectedHerbId: null, selectedActionId, selectedSystemId: null, selectedDisorderId: null, selectedSoulConditionCategory: category });
  };

  const handleActionClick = (actionId: number) => {
    pushAndNavigate({ viewMode: 'action', selectedHerbId, selectedActionId: actionId, selectedSystemId: null, selectedDisorderId: null });
  };

  const handleSystemClick = (systemId: number) => {
    pushAndNavigate({ viewMode: 'system', selectedHerbId: null, selectedActionId: null, selectedSystemId: systemId, selectedDisorderId: null });
  };

  const handleDisorderClick = (disorderId: number, systemId: number) => {
    pushAndNavigate({ viewMode: 'system', selectedHerbId: null, selectedActionId: null, selectedSystemId: systemId, selectedDisorderId: disorderId });
  };

  const handleActionNameClick = async (name: string) => {
    const { data } = await import('@/lib/supabase').then(({ supabase }) =>
      supabase.from('primary_actions').select('id').eq('name', name).single()
    );
    if (data) {
      pushAndNavigate({ viewMode: 'action', selectedHerbId, selectedActionId: data.id, selectedSystemId: null, selectedDisorderId: null });
    }
  };

  const handleQuizEssenceSelect = async (essenceName: string) => {
    const { supabase } = await import('@/lib/supabase');
    const { data } = await supabase.from('flower_essence_plants').select('id').eq('name', essenceName).single();
    if (data) {
      handleEssenceClick(data.id);
      if (typeof window !== 'undefined' && window.innerWidth < 640) setFlowerEssenceQuizOpen(false);
    }
  };

  const handleQuizHerbSelect = async (herbName: string) => {
    const { supabase } = await import('@/lib/supabase');
    const { data } = await supabase
      .from('herbs')
      .select('id')
      .ilike('common_name', herbName)
      .limit(1);
    const herb = data?.[0];
    if (herb) {
      pushAndNavigate({ viewMode: 'herb', selectedHerbId: herb.id, selectedActionId, selectedSystemId: null, selectedDisorderId: null });
    }
  };

  // Search Everything result -> the existing handler for that section.
  const handleSearchNavigate = (target: SearchTarget) => {
    setUberSearchOpen(false);
    switch (target.kind) {
      case 'herb': return handleHerbClick(target.herbId);
      case 'action': return handleActionClick(target.actionId);
      case 'system': return handleSystemClick(target.systemId);
      case 'disorder': return handleDisorderClick(target.disorderId, target.systemId);
      case 'recipe': return handleRecipeClick(target.recipeId, target.systemId);
      case 'supplement': return handleSupplementClick(target.supplementId);
      case 'essence': return handleEssenceClick(target.essenceId);
      case 'soulCondition': return handleSoulConditionClick(target.category);
      case 'flowchart': return handleFlowchartNodeClick(target.slug, target.nodeKey);
      case 'classNotes': return handleAilmentKeywordClick(target.keyword);
      case 'inventory':
        setInventorySearch((prev) => ({ term: target.herbName, n: (prev?.n ?? 0) + 1 }));
        return pushAndNavigate({ viewMode: 'inventory', selectedHerbId: null, selectedActionId: null, selectedSystemId: null, selectedDisorderId: null });
    }
  };

  const isBrowseMode = viewMode === 'herb' || viewMode === 'action' || viewMode === 'system' || viewMode === 'soul_condition';
  const isInventoryMode = viewMode === 'inventory';

  const viewModeLabel =
    viewMode === 'herb' ? 'By Herb' :
    viewMode === 'action' ? 'By Action' :
    viewMode === 'soul_condition' ? 'By Soul Condition' :
    'By Body System';

  const feat = (key: FeatureKey) => isFeatureVisible(key, isLoggedIn);

  return (
    <div className="relative isolate min-h-screen p-4 sm:p-8 bg-gradient-to-br from-green-50 to-emerald-100 dark:from-gray-900 dark:to-gray-800">
      {/* Grain: a seamless 256px noise tile repeated on a viewport-fixed layer. A full-page SVG filter
          (the old approach) is cached by the browser and does not repaint when the page height changes. */}
      <div className="fixed inset-0 pointer-events-none -z-10 opacity-60" aria-hidden="true" style={{ backgroundImage: GRAIN_TILE, backgroundSize: '256px 256px' }} />
      <header className="mb-8">
        {/* Right padding below md keeps the wrapped title clear of the account/help buttons pinned above the search button */}
        <h1 className="text-4xl font-bold text-green-800 dark:text-green-300 mb-4 flex items-center gap-3 pr-28 md:pr-0">
          <img src="/icon-mark.svg" alt="" className="w-10 h-10" />
          Herbal Medicine Visualizer
        </h1>

        {openDropdown && (
          <div className="fixed inset-0 z-0" onClick={() => setOpenDropdown(null)} />
        )}

        <div className="flex justify-between items-start mb-6 gap-4">
          <div className="flex gap-3 items-center flex-wrap">
            {history.length > 0 && (
              <button
                onClick={goBack}
                className="px-4 py-3 rounded-lg font-medium transition-all bg-blue-500 hover:bg-blue-600 text-white shadow-md flex items-center gap-1"
              >
                <ArrowLeftIcon className="w-4 h-4" /> <span className="hidden sm:inline">Back</span>
              </button>
            )}

            {/* Browse dropdown */}
            <div className="relative z-10">
              <button
                onClick={() => setOpenDropdown(openDropdown === 'browse' ? null : 'browse')}
                className={`px-6 py-3 rounded-lg font-medium transition-all flex items-center gap-2 ${
                  isBrowseMode
                    ? 'bg-green-600 text-white shadow-lg border border-green-500'
                    : 'bg-white text-green-800 hover:bg-green-100 border border-green-300'
                }`}
              >
                {isBrowseMode ? viewModeLabel : 'Browse'} <ChevronDownIcon className="w-4 h-4 opacity-80" />
              </button>
              {openDropdown === 'browse' && (
                <div className="absolute top-full mt-1 left-0 bg-white border border-green-200 rounded-lg shadow-lg min-w-[190px] overflow-hidden z-10">
                  {(['herb', 'action', 'system', 'soul_condition'] as const)
                    .filter((mode) =>
                      mode === 'herb' ? feat('herbBrowser') :
                      mode === 'action' ? feat('actionBrowser') :
                      mode === 'system' ? feat('bodySystemBrowser') :
                      feat('soulConditionBrowser')
                    )
                    .map((mode) => (
                    <div key={mode} className={`flex items-center ${viewMode === mode ? 'bg-green-100' : ''}`}>
                      <button
                        onClick={() => { switchTab(mode); setOpenDropdown(null); }}
                        className={`flex-1 text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all ${viewMode === mode ? 'font-semibold' : ''}`}
                      >
                        {mode === 'herb' ? 'By Herb' : mode === 'action' ? 'By Action' : mode === 'soul_condition' ? 'By Soul Condition' : 'By Body System'}
                      </button>
                      {mode === 'system' && (
                        <button
                          onClick={(e) => { e.stopPropagation(); setBodyDiagramOpen(true); setOpenDropdown(null); }}
                          title="Browse body diagram"
                          className="pr-3 pl-1 py-2.5 text-green-600 hover:text-green-800 transition-all"
                        >
                          <UserIcon className="w-4 h-4" />
                        </button>
                      )}
                    </div>
                  ))}
                  {/* Mobile-only: tools collapsed into browse dropdown */}
                  <div className="md:hidden border-t border-green-100">
                    {feat('flashcards') && (
                      <button
                        onClick={() => { setFlashcardsOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <RectangleStackIcon className="w-4 h-4 shrink-0" /> Flashcards
                      </button>
                    )}
                    {feat('formulaBuilder') && (
                      <button
                        onClick={() => { setFormulaBuilderOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <ClipboardDocumentListIcon className="w-4 h-4 shrink-0" /> Formula Builder
                      </button>
                    )}
                    {feat('teaBuilder') && (
                      <button
                        onClick={() => { switchTab('tea'); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <TeacupIcon className="w-4 h-4 shrink-0" /> Tea Builder
                      </button>
                    )}
                    {feat('dosingCalculator') && (
                      <button
                        onClick={() => { setDosingCalculatorOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <EyeDropperIcon className="w-4 h-4 shrink-0" /> Dosing Calculator
                      </button>
                    )}
                    {feat('doubleExtraction') && (
                      <button
                        onClick={() => { setDoubleExtractionOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <FunnelIcon className="w-4 h-4 shrink-0" /> Double Extraction
                      </button>
                    )}
                    {feat('menstruumCalculator') && (
                      <button
                        onClick={() => { setMenstruumCalculatorOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <CalculatorIcon className="w-4 h-4 shrink-0" /> Menstruum Calculator
                      </button>
                    )}
                    {feat('herbPairings') && (
                      <button
                        onClick={() => { switchTab('pairings'); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <ShareIcon className="w-4 h-4 shrink-0" /> Pairings
                      </button>
                    )}
                    {feat('energeticsQuiz') && (
                      <button
                        onClick={() => { setEnergeticsQuizOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <FireIcon className="w-4 h-4 shrink-0" /> Energetics Quiz
                      </button>
                    )}
                    {feat('intakeAssessment') && (
                      <button
                        onClick={() => { setIntakeOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <ClipboardDocumentCheckIcon className="w-4 h-4 shrink-0" /> Intake Assessment
                      </button>
                    )}
                    {feat('mooreAssessment') && (
                      <button
                        onClick={() => { setMooreAssessmentOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <ClipboardDocumentListIcon className="w-4 h-4 shrink-0" /> Michael Moore Assessment
                      </button>
                    )}
                    {feat('flowerEssenceQuiz') && (
                      <button
                        onClick={() => { setFlowerEssenceQuizOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <SparklesIcon className="w-4 h-4 shrink-0" /> Flower Essence Assessment
                      </button>
                    )}
                    {feat('herbFlowcharts') && (
                      <button
                        onClick={() => { setFlowchartOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <MapIcon className="w-4 h-4 shrink-0" /> Herb Selection Flowcharts
                      </button>
                    )}
                    {feat('classQuizzes') && (
                      <button
                        onClick={() => { setClassQuizOpen(true); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <AcademicCapIcon className="w-4 h-4 shrink-0" /> Class Quizzes
                      </button>
                    )}
                    {feat('classNotes') && (
                      <button
                        onClick={() => { switchTab('class_notes'); setOpenDropdown(null); }}
                        className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all flex items-center gap-2"
                      >
                        <DocumentTextIcon className="w-4 h-4 shrink-0" /> Class Notes
                      </button>
                    )}
                  </div>
                </div>
              )}
            </div>

            {/* Formulation dropdown */}
            <div className="hidden md:block relative z-10">
              <button
                onClick={() => setOpenDropdown(openDropdown === 'formulation' ? null : 'formulation')}
                className={`px-6 py-3 rounded-lg font-medium transition-all flex items-center gap-2 ${
                  viewMode === 'pairings' || viewMode === 'tea'
                    ? 'bg-green-600 text-white shadow-lg border border-green-500'
                    : 'bg-white text-green-800 hover:bg-green-100 border border-green-300'
                }`}
              >
                {viewMode === 'pairings'
                  ? <><ShareIcon className="w-5 h-5 shrink-0" /> Pairings</>
                  : viewMode === 'tea'
                    ? <><TeacupIcon className="w-5 h-5 shrink-0" /> Tea Builder</>
                    : <><BeakerIcon className="w-5 h-5 shrink-0" /> Formulation</>
                }
                <ChevronDownIcon className="w-4 h-4 opacity-60" />
              </button>
              {openDropdown === 'formulation' && (
                <div className="absolute top-full mt-1 left-0 bg-white border border-green-200 rounded-lg shadow-lg overflow-hidden z-10">
                  {feat('formulaBuilder') && (
                    <button
                      onClick={() => { setFormulaBuilderOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <ClipboardDocumentListIcon className="w-5 h-5 shrink-0" /> Formula Builder
                    </button>
                  )}
                  {feat('teaBuilder') && (
                    <button
                      onClick={() => { switchTab('tea'); setOpenDropdown(null); }}
                      className={`w-full text-left px-4 py-2.5 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2 ${viewMode === 'tea' ? 'font-semibold text-green-900 bg-green-50' : 'text-green-800'}`}
                    >
                      <TeacupIcon className="w-5 h-5 shrink-0" /> Tea Builder
                    </button>
                  )}
                  {feat('dosingCalculator') && (
                    <button
                      onClick={() => { setDosingCalculatorOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <EyeDropperIcon className="w-5 h-5 shrink-0" /> Dosing Calculator
                    </button>
                  )}
                  {feat('doubleExtraction') && (
                    <button
                      onClick={() => { setDoubleExtractionOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <FunnelIcon className="w-5 h-5 shrink-0" /> Double Extraction
                    </button>
                  )}
                  {feat('menstruumCalculator') && (
                    <button
                      onClick={() => { setMenstruumCalculatorOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <CalculatorIcon className="w-5 h-5 shrink-0" /> Menstruum Calculator
                    </button>
                  )}
                  <div className="border-t border-green-100" />
                  {feat('herbPairings') && (
                    <button
                      onClick={() => { switchTab('pairings'); setOpenDropdown(null); }}
                      className={`w-full text-left px-4 py-2.5 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2 ${viewMode === 'pairings' ? 'font-semibold text-green-900 bg-green-50' : 'text-green-800'}`}
                    >
                      <ShareIcon className="w-5 h-5 shrink-0" /> Pairings
                    </button>
                  )}
                </div>
              )}
            </div>

            {/* Assessments dropdown (formerly Quizzes) */}
            <div className="hidden md:block relative z-10">
              <button
                onClick={() => setOpenDropdown(openDropdown === 'practice' ? null : 'practice')}
                className="px-6 py-3 rounded-lg font-medium transition-all bg-white text-green-800 hover:bg-green-100 border border-green-300 flex items-center gap-2"
              >
                Assessments <ChevronDownIcon className="w-4 h-4 opacity-60" />
              </button>
              {openDropdown === 'practice' && (
                <div className="absolute top-full mt-1 left-0 bg-white border border-green-200 rounded-lg shadow-lg overflow-hidden z-10">
                  {feat('energeticsQuiz') && (
                    <button
                      onClick={() => { setEnergeticsQuizOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <FireIcon className="w-5 h-5 shrink-0" /> Energetics Quiz
                    </button>
                  )}
                  {feat('intakeAssessment') && (
                    <button
                      onClick={() => { setIntakeOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <ClipboardDocumentCheckIcon className="w-5 h-5 shrink-0" /> Intake Assessment
                    </button>
                  )}
                  {feat('mooreAssessment') && (
                    <button
                      onClick={() => { setMooreAssessmentOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <ClipboardDocumentListIcon className="w-5 h-5 shrink-0" /> Michael Moore Assessment
                    </button>
                  )}
                  {feat('flowerEssenceQuiz') && (
                    <button
                      onClick={() => { setFlowerEssenceQuizOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <SparklesIcon className="w-5 h-5 shrink-0" /> Flower Essence Assessment
                    </button>
                  )}
                  {feat('herbFlowcharts') && (
                    <button
                      onClick={() => { setFlowchartOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <MapIcon className="w-5 h-5 shrink-0" /> Herb Selection Flowcharts
                    </button>
                  )}
                  <button
                    onClick={() => { setMentalPictureInitialQuery(''); setMentalPictureOpen(true); setOpenDropdown(null); }}
                    className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                  >
                    <DocumentTextIcon className="w-5 h-5 shrink-0" /> Symptom Picture
                  </button>
                </div>
              )}
            </div>

            {/* Quizzes dropdown */}
            <div className="hidden md:block relative z-10">
              <button
                onClick={() => setOpenDropdown(openDropdown === 'quizzes' ? null : 'quizzes')}
                className="px-6 py-3 rounded-lg font-medium transition-all bg-white text-green-800 hover:bg-green-100 border border-green-300 flex items-center gap-2"
              >
                <AcademicCapIcon className="w-5 h-5 shrink-0" /> Quizzes <ChevronDownIcon className="w-4 h-4 opacity-60" />
              </button>
              {openDropdown === 'quizzes' && (
                <div className="absolute top-full mt-1 left-0 bg-white border border-green-200 rounded-lg shadow-lg overflow-hidden z-10">
                  {feat('classQuizzes') && (
                    <button
                      onClick={() => { setClassQuizOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <AcademicCapIcon className="w-5 h-5 shrink-0" /> Class Quizzes
                    </button>
                  )}
                  <div className="border-t border-green-100" />
                  {feat('flashcards') && (
                    <button
                      onClick={() => { setFlashcardsOpen(true); setOpenDropdown(null); }}
                      className="w-full text-left px-4 py-2.5 text-green-800 hover:bg-green-50 transition-all whitespace-nowrap flex items-center gap-2"
                    >
                      <RectangleStackIcon className="w-5 h-5 shrink-0" /> Flashcards
                    </button>
                  )}
                </div>
              )}
            </div>

            {/* Class Notes standalone button (desktop) */}
            {feat('classNotes') && (
              <button
                onClick={() => { switchTab('class_notes'); setOpenDropdown(null); }}
                className={`hidden md:flex px-6 py-3 rounded-lg font-medium transition-all border items-center gap-2 ${
                  viewMode === 'class_notes'
                    ? 'bg-green-100 text-green-900 border-green-400 font-semibold'
                    : 'bg-white text-green-800 hover:bg-green-100 border-green-300'
                }`}
              >
                <DocumentTextIcon className="w-5 h-5 shrink-0" /> Class Notes
              </button>
            )}
          </div>

          <div className="relative">
            <div className="absolute right-0 flex items-center gap-3" style={{ bottom: 'calc(100% + 10px)' }}>
              {isLoggedIn ? (
                <div className="flex items-center gap-1">
                  <Link
                    href="/account"
                    className="hidden md:inline text-xs text-green-700 hover:text-green-900 hover:underline font-medium transition-colors max-w-[12rem] truncate"
                    title="Account and data"
                  >
                    {userEmail ?? 'Account'}
                  </Link>
                  {/* Small screens: icon instead of the email so it doesn't overlap the title */}
                  <Link
                    href="/account"
                    className="md:hidden p-1 rounded-lg text-green-600 hover:text-green-900 hover:bg-green-100 transition-colors"
                    title={userEmail ? `Account and data (${userEmail})` : 'Account and data'}
                    aria-label="Account and data"
                  >
                    <UserCircleIcon className="w-6 h-6" />
                  </Link>
                  <button
                    onClick={() => supabase.auth.signOut()}
                    className="p-1 rounded-lg text-green-600 hover:text-green-900 hover:bg-green-100 transition-colors"
                    title="Sign out"
                    aria-label="Sign out"
                  >
                    <ArrowRightStartOnRectangleIcon className="w-5 h-5" />
                  </button>
                </div>
              ) : (
                <button
                  onClick={() => setLoginOpen(true)}
                  className="text-xs text-gray-400 hover:text-green-700 transition-colors"
                >
                  Login
                </button>
              )}
              <button
                onClick={() => setHelpOpen(true)}
                className="text-green-600 hover:text-green-800 transition-colors"
                aria-label="App guide"
                title="App guide"
              >
                <QuestionMarkCircleIcon className="w-8 h-8" />
              </button>
            </div>
            <div className="flex items-center gap-2">
              {/* Search Everything (also Cmd/Ctrl+F) */}
              <button
                onClick={() => setUberSearchOpen(true)}
                className="p-3 rounded-lg transition-all bg-white text-green-800 hover:bg-green-100 border-2 border-green-400 shadow-md"
                title="Search everything (⌘F)"
                aria-label="Search everything"
              >
                <MagnifyingGlassIcon className="w-5 h-5" />
              </button>
              {/* Filter Herbs */}
              <button
                onClick={() => setHerbFilterOpen(true)}
                className="px-5 py-3 rounded-lg font-medium transition-all bg-white text-green-800 hover:bg-green-100 border-2 border-green-400 shadow-md flex items-center gap-2 whitespace-nowrap"
              >
                <FunnelIcon className="w-5 h-5" /> <span className="hidden sm:inline">Filter Herbs</span>
              </button>
            </div>
          </div>
        </div>
      </header>

      <main>
        {teaVisited && feat('teaBuilder') && (
          <div className={viewMode !== 'tea' ? 'hidden' : ''}>
            <TeaBuilderView isLoggedIn={isLoggedIn} onHerbClick={handleHerbClick} onRecipeClick={handleRecipeClick} cloneRequest={teaCloneRequest} bookmarkedRecipeIds={recipeBookmarks} onToggleRecipeBookmark={toggleRecipeBookmark} />
          </div>
        )}
        {isInventoryMode && (
          <InventoryView
            onInventoryChange={setUserInventory}
            searchRequest={inventorySearch}
          />
        )}
        <div className={viewMode !== 'herb' && viewMode !== 'pairings' ? 'hidden' : ''}>
          <HerbView
            pairingsMode={viewMode === 'pairings'}
            onShowPairings={handleShowPairings}
            onFocusChange={handlePairingsFocusChange}
            pairingsInitialFocusId={pairingsInitialFocusId}
            selectedHerbId={selectedHerbId}
            onHerbIdChange={setSelectedHerbId}
            onHerbClick={handleHerbClick}
            onActionClick={handleActionClick}
            onActionNameClick={handleActionNameClick}
            onDisorderClick={handleDisorderClick}
            onSystemClick={handleSystemClick}
            onRecipeClick={handleRecipeClick}
            selectedSupplementId={selectedSupplementId}
            onSupplementClick={handleSupplementClick}
            selectedEssenceId={selectedEssenceId}
            onEssenceClick={handleEssenceClick}
            onSoulConditionClick={handleSoulConditionClick}
            isLoggedIn={isLoggedIn}
            userInventory={userInventory}
            onHerbsLoaded={() => setHerbsLoaded(true)}
            onMentalPictureSearch={(keyword) => { setMentalPictureInitialQuery(keyword); setMentalPictureOpen(true); }}
            onFlowchartNodeClick={feat('herbFlowcharts') ? handleFlowchartNodeClick : undefined}
          />
        </div>
        <div className={viewMode !== 'action' ? 'hidden' : ''}><ActionView selectedActionId={selectedActionId} onActionIdChange={setSelectedActionId} onHerbClick={handleHerbClick} onRecipeClick={handleRecipeClick} userInventory={userInventory} /></div>
        {viewMode === 'system' && (
          <SystemView
            onHerbClick={handleHerbClick}
            onActionClick={handleActionClick}
            onSupplementClick={handleSupplementClick}
            onTransferToDosing={feat('dosingCalculator') ? (herbs) => { setDosingInitialHerbs(herbs); setDosingCalculatorOpen(true); } : undefined}
            selectedSystemId={selectedSystemId}
            onSystemChange={setSelectedSystemId}
            selectedDisorderId={selectedDisorderId}
            onDisorderChange={setSelectedDisorderId}
            selectedRecipeId={selectedRecipeId}
            onRecipeChange={setSelectedRecipeId}
            cycleGoal={systemCycleGoal}
            onCycleGoalChange={setSystemCycleGoal}
            onClassNotesClick={handleClassNotesClick}
            onAilmentKeywordClick={handleAilmentKeywordClick}
            onSystemClick={handleSystemClick}
            onActionNameClick={handleActionNameClick}
            userInventory={userInventory}
            isLoggedIn={isLoggedIn}
            onOpenRecipeInTeaBuilder={feat('teaBuilder') ? handleOpenRecipeInTeaBuilder : undefined}
            bookmarkedRecipeIds={isLoggedIn ? recipeBookmarks : undefined}
            onToggleRecipeBookmark={isLoggedIn ? toggleRecipeBookmark : undefined}
          />
        )}
        {viewMode === 'soul_condition' && (
          <SoulConditionView
            selectedCategory={selectedSoulConditionCategory}
            onCategoryChange={setSelectedSoulConditionCategory}
            onEssenceClick={(name) => {
              import('@/lib/supabase').then(({ supabase }) =>
                supabase.from('flower_essence_plants').select('id').eq('name', name).single()
              ).then(({ data }) => {
                if (data) handleEssenceClick(data.id);
              });
            }}
          />
        )}
        {viewMode === 'class_notes' && (
          <ClassNotesAilmentView
            selectedAilmentKeyword={selectedAilmentKeyword}
            onAilmentChange={setSelectedAilmentKeyword}
            onHerbClick={handleHerbClick}
            onSupplementClick={handleSupplementClick}
          />
        )}
      </main>

      {feat('inventory') && !isInventoryMode && herbsLoaded && (
        <footer className="mt-12 pb-6 text-center">
          <button
            onClick={() => { setHistory([]); setViewMode('inventory'); setScrollTrigger((k) => k + 1); }}
            className="text-xs text-gray-400 hover:text-green-700 transition-colors underline underline-offset-2"
          >
            Manage Inventory
          </button>
        </footer>
      )}
      {isInventoryMode && (
        <footer className="mt-4 pb-6 text-center">
          <button
            onClick={() => { setHistory([]); setViewMode('herb'); setScrollTrigger((k) => k + 1); }}
            className="text-xs text-gray-400 hover:text-green-700 transition-colors underline underline-offset-2"
          >
            ← Back to herbs
          </button>
        </footer>
      )}

      <FlashcardModal isOpen={flashcardsOpen} onClose={() => setFlashcardsOpen(false)} />
      <FormulaBuilderModal
        isOpen={formulaBuilderOpen}
        onClose={() => setFormulaBuilderOpen(false)}
        onHerbClick={handleHerbClick}
        onTransferToDosing={feat('dosingCalculator') ? (herbs) => {
          setDosingInitialHerbs(herbs);
          setDosingCalculatorOpen(true);
        } : undefined}
      />
      {feat('dosingCalculator') && (
        <DosingCalculatorModal
          isOpen={dosingCalculatorOpen}
          onClose={() => setDosingCalculatorOpen(false)}
          initialHerbs={dosingInitialHerbs}
        />
      )}
      {(energeticsQuizOpen || mooreAssessmentOpen || flowerEssenceQuizOpen || classQuizOpen || mentalPictureOpen) && (
        <div className="fixed inset-0 z-[39]" onClick={() => { setEnergeticsQuizOpen(false); setMooreAssessmentOpen(false); setFlowerEssenceQuizOpen(false); setClassQuizOpen(false); setOpenQuizClass(null); setMentalPictureOpen(false); }} aria-hidden="true" />
      )}
      <EnergeticsQuizModal isOpen={energeticsQuizOpen} onClose={() => setEnergeticsQuizOpen(false)} onHerbSelect={(herbName) => { handleQuizHerbSelect(herbName); if (typeof window !== 'undefined' && window.innerWidth < 640) setEnergeticsQuizOpen(false); }} />
      <MichaelMooreAssessmentModal isOpen={mooreAssessmentOpen} onClose={() => setMooreAssessmentOpen(false)} onHerbSelect={(herbId) => { handleHerbClick(herbId); if (typeof window !== 'undefined' && window.innerWidth < 640) setMooreAssessmentOpen(false); }} />
      <FlowerEssenceQuizModal isOpen={flowerEssenceQuizOpen} onClose={() => setFlowerEssenceQuizOpen(false)} onEssenceSelect={handleQuizEssenceSelect} />
      <ClassQuizModal isOpen={classQuizOpen} onClose={() => { setClassQuizOpen(false); setOpenQuizClass(null); }} initialClass={openQuizClass} onClassSelect={setOpenQuizClass} />
      {feat('doubleExtraction') && (
        <DoubleExtractionCalculatorModal isOpen={doubleExtractionOpen} onClose={() => setDoubleExtractionOpen(false)} />
      )}
      {feat('menstruumCalculator') && (
        <MenstruumCalculatorModal isOpen={menstruumCalculatorOpen} onClose={() => setMenstruumCalculatorOpen(false)} />
      )}
      <BodyDiagramModal
        open={bodyDiagramOpen}
        onClose={() => setBodyDiagramOpen(false)}
        onSystemSelect={(systemId) => {
          setHistory([]);
          setViewMode('system');
          setSelectedSystemId(systemId);
          setSelectedDisorderId(null);
          setSelectedHerbId(null);
          setSelectedActionId(null);
        }}
        onDisorderSelect={(systemId, disorderId) => {
          setHistory([]);
          setViewMode('system');
          setSelectedSystemId(systemId);
          setSelectedDisorderId(disorderId);
          setSelectedHerbId(null);
          setSelectedActionId(null);
        }}
      />
      <HerbFilterPanel
        isOpen={herbFilterOpen}
        onClose={() => setHerbFilterOpen(false)}
        onHerbSelect={(herbId) => { handleHerbClick(herbId); if (typeof window !== 'undefined' && window.innerWidth < 640) setHerbFilterOpen(false); }}
        onSystemSelect={(systemId) => {
          setHerbFilterOpen(false);
          pushAndNavigate({ viewMode: 'system', selectedHerbId: null, selectedActionId: null, selectedSystemId: systemId, selectedDisorderId: null });
        }}
        userInventory={userInventory}
        isLoggedIn={isLoggedIn}
      />
      <UberSearchModal
        isOpen={uberSearchOpen}
        onClose={() => setUberSearchOpen(false)}
        onNavigate={handleSearchNavigate}
        isLoggedIn={isLoggedIn}
        userInventory={userInventory}
      />
      <HelpModal isOpen={helpOpen} onClose={() => setHelpOpen(false)} />
      <LoginModal isOpen={loginOpen} onClose={() => setLoginOpen(false)} />
      <MentalPictureModal
        isOpen={mentalPictureOpen}
        onClose={() => setMentalPictureOpen(false)}
        initialQuery={mentalPictureInitialQuery}
        onHerbSelect={(herbId) => { handleHerbClick(herbId); if (typeof window !== 'undefined' && window.innerWidth < 640) setMentalPictureOpen(false); }}
      />
      {feat('herbFlowcharts') && (
        <FlowchartModal
          isOpen={flowchartOpen}
          onClose={() => {
            setFlowchartOpen(false);
            if (flowchartFromIntake) { setFlowchartFromIntake(false); setIntakeOpen(true); }
          }}
          onHerbSelect={handleFlowchartHerbClick}
          target={flowchartTarget}
        />
      )}
      {feat('intakeAssessment') && (
        <IntakeModal
          isOpen={intakeOpen}
          onClose={() => setIntakeOpen(false)}
          isLoggedIn={isLoggedIn}
          onHerbSelect={handleIntakeHerbClick}
          onOpenFlowchart={handleIntakeOpenFlowchart}
        />
      )}
    </div>
  );
}
