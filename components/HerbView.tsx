'use client';

import { useState, useEffect, useRef, useCallback, Fragment, type ReactNode } from 'react';
import { PairingsView } from './PairingsView';
import { LinkIcon, CameraIcon, ChevronDownIcon, XMarkIcon } from '@heroicons/react/24/outline';
import { supabase } from '@/lib/supabase';
import { EnergeticEmojis, PPBadge, SourceBadge } from './EnergeticEmojis';
import { InferredEnergeticsModal } from './InferredEnergeticsModal';
import { InferredTasteModal } from './InferredTasteModal';
import { ContraindicationsModal } from './ContraindicationsModal';
import { CONTRAINDICATIONS } from '@/lib/contraindications-manifest';
import { HerbImageUpload } from './HerbImageUpload';
import { HerbNotesSection } from './HerbNotesSection';
import { MM_MATERIA_MEDICA } from '@/lib/mm-materia-medica';
import { MM_HERBAL_TINCTURES } from '@/lib/mm-herbal-tinctures';
import { SupplementDetail } from './SupplementDetail';
import { FlowerEssenceDetail } from './FlowerEssenceDetail';
import { FAMILY_STYLES, type FlowchartFamily } from '@/lib/flowcharts';
import { herbMatches } from '@/lib/herb-search';
import type {
  Herb,
  PrimaryAction,
  SecondaryAction,
  BodySystem,
  StrengthLevel,
  Disorder,
  ConcentrationLevel,
  Constituent,
  HerbMenstruum,
  Supplement,
  FlowerEssencePlant,
} from '@/types/database';

// ─── Types ────────────────────────────────────────────────────────────────────

interface ConstituentProfile {
  id: number;
  herb_id: number | null;
  common_name: string;
  latin_name: string;
  plant_part: string | null;
  constituent: string;
  class: string | null;
  subclass: string | null;
  importance: string | null;
  status: string | null;
  notes: string | null;
  editorial_note: string | null;
}

interface SourceNote {
  id: number;
  source_id: number;
  section_type: string;
  content: string;
  sources: {
    id: number;
    short_name: string;
    display_name: string;
    full_title: string | null;
    authors: string | null;
    year: number | null;
  };
}

interface DrugInteraction {
  id: number;
  drug_or_class: string;
  interaction_text: string;
  severity: string | null;
  sources: {
    id: number;
    short_name: string;
    display_name: string;
    url: string | null;
  };
}

interface HerbData extends Herb {
  herb_primary_actions: Array<{
    primary_actions: PrimaryAction;
    body_systems: BodySystem | null;
    body_system_note: string | null;
    relative_strength: StrengthLevel | null;
    source_id: number | null;
    sources: { short_name: string; display_name: string; full_title: string | null; year: number | null } | null;
  }>;
  body_system_formulary_herbs?: Array<{
    primary_action_id: number | null;
    body_system_id: number;
    description: string | null;
    sources: { short_name: string; display_name: string; full_title: string | null; year: number | null };
  }>;
  herb_source_notes?: SourceNote[];
  herb_drug_interactions?: DrugInteraction[];
  disorder_action_herbs?: Array<{
    disorders: Disorder & { body_systems: BodySystem };
    primary_actions: PrimaryAction;
  }>;
  disorder_specific_remedies?: Array<{
    disorders: Disorder & { body_systems: BodySystem };
    description: string;
    source_id: number | null;
  }>;
  disorder_formulary_herbs?: Array<{
    disorders: Disorder & { body_systems: BodySystem };
    tiers: number[];
    is_mention: boolean;
    sources: { short_name: string; display_name: string; full_title: string | null; year: number | null };
  }>;
  herb_ups_listings?: Array<{
    list_name: string;
    region_note: string | null;
    sources: { display_name: string; full_title: string | null; year: number | null };
  }>;
  herb_secondary_actions: Array<{ secondary_actions: SecondaryAction }>;
  herb_constituents?: Array<{
    constituent_id: number;
    concentration_level: ConcentrationLevel;
    notes: string | null;
    needs_review: boolean;
    sort_order: number;
    constituents: Constituent;
  }>;
  herb_menstruum?: HerbMenstruum | null;
  herb_monograph_links?: Array<{
    id: number;
    url: string;
    label: string | null;
    sort_order: number;
  }>;
}

interface ClassNoteSnippet {
  id: number;
  herb_id: number;
  snippet_text: string;
  class_name: string;
  note_type: 'generated' | 'personal';
  section_header: string | null;
  sort_order: number;
  source_block: string | null;
}

// flat cross-reference: constituent_id → list of {herb_id, level}
interface ConstituentHerbRef {
  herb_id: number;
  concentration_level: ConcentrationLevel;
}

interface DuiYaoHerbStub { id: number; common_name: string; latin_name: string; pinyin_name: string | null; }
interface DuiYaoPair {
  id: number;
  herb1_id: number;
  herb2_id: number;
  book_page: number | null;
  image_file: string | null;
  combined_summary: string | null;
  herb1: DuiYaoHerbStub;
  herb2: DuiYaoHerbStub;
  dui_yao_indications: { indication: string; sort_order: number }[];
  dui_yao_herb_properties: { herb_id: number; property: string; sort_order: number }[];
}

interface HerbPairStub { id: number; common_name: string; latin_name: string; }
interface HerbPair {
  id: number;
  herb1_id: number;
  herb2_id: number;
  source: string;
  combined_summary: string | null;
  herb1: HerbPairStub;
  herb2: HerbPairStub;
  herb_pair_indications: { indication: string; sort_order: number }[];
  herb_pair_herb_properties: { herb_id: number; property: string; sort_order: number }[];
}

interface InventoryEntry {
  in_stock: boolean;
  notes: string;
}

interface HerbViewProps {
  selectedHerbId?: number | null;
  onHerbIdChange?: (herbId: number | null) => void;
  onHerbClick?: (herbId: number) => void;
  onActionClick?: (actionId: number) => void;
  onActionNameClick?: (name: string) => void;
  onDisorderClick?: (disorderId: number, systemId: number) => void;
  onSystemClick?: (systemId: number) => void;
  onRecipeClick?: (recipeId: number, bodySystemId: number) => void;
  selectedSupplementId?: number | null;
  onSupplementClick?: (supplementId: number) => void;
  selectedEssenceId?: number | null;
  onEssenceClick?: (essenceId: number) => void;
  onSoulConditionClick?: (category: string) => void;
  pairingsMode?: boolean;
  onShowPairings?: (herbId: number) => void;
  onFocusChange?: (herbId: number | null) => void;
  pairingsInitialFocusId?: number | null;
  isLoggedIn?: boolean;
  userInventory?: Map<number, InventoryEntry>;
  onHerbsLoaded?: () => void;
  onMentalPictureSearch?: (keyword: string) => void;
  onFlowchartNodeClick?: (slug: string, nodeKey: string) => void;
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

const LEVEL_WEIGHT: Record<ConcentrationLevel, number> = {
  trace: 0, minor: 1, moderate: 2, major: 3, primary: 4,
};

const LEVEL_COLOR: Record<ConcentrationLevel, string> = {
  primary:  'bg-green-100 text-green-800 border-green-300',
  major:    'bg-teal-100 text-teal-800 border-teal-300',
  moderate: 'bg-sky-100 text-sky-800 border-sky-300',
  minor:    'bg-gray-100 text-gray-700 border-gray-300',
  trace:    'bg-gray-50 text-gray-500 border-gray-200',
};

const STATUS_WEIGHT: Record<string, number> = {
  'Marker': 8, 'Major': 5, 'Present': 2, 'Reported': 1,
};

const IMP_WEIGHT: Record<string, number> = {
  'High': 5, 'Moderate': 3, 'Low-Moderate': 2, 'Low–Moderate': 2, 'Low': 1,
};

function statusBadgeColor(status: string | null) {
  switch (status) {
    case 'Marker':   return 'bg-amber-100 text-amber-800 border-amber-300';
    case 'Major':    return 'bg-orange-100 text-orange-700 border-orange-300';
    case 'Present':  return 'bg-sky-100 text-sky-700 border-sky-300';
    default:         return 'bg-gray-100 text-gray-500 border-gray-200';
  }
}

function importanceBadgeColor(importance: string | null) {
  switch (importance) {
    case 'High':         return 'bg-amber-100 text-amber-800 border-amber-300';
    case 'Moderate':     return 'bg-yellow-100 text-yellow-700 border-yellow-300';
    default:             return 'bg-gray-100 text-gray-600 border-gray-200';
  }
}

/** "Respiratory - Lower" -> "lower respiratory", "Nervous" -> "nervous" */
function formatSystemName(name: string): string {
  const m = name.match(/^(.+?) - (.+)$/);
  return (m ? `${m[2]} ${m[1]}` : name).toLowerCase();
}

function getStrengthColor(strength: StrengthLevel | null) {
  switch (strength) {
    case 'mild':       return 'bg-yellow-100 text-yellow-800';
    case 'strong':     return 'bg-orange-100 text-orange-800';
    case 'very_strong':return 'bg-red-100 text-red-800';
    default:           return 'bg-gray-100 text-gray-800';
  }
}

function solubilityStyles(s: string | null) {
  switch (s) {
    case 'water-soluble':       return { badge: 'bg-sky-100 border-sky-200 text-sky-700',    card: 'bg-sky-50/40 border-sky-100 hover:bg-sky-50 hover:border-sky-200',    cardSelected: 'ring-2 ring-sky-400 ring-offset-1 bg-sky-50 border-sky-200' };
    case 'fat-soluble':         return { badge: 'bg-amber-100 border-amber-200 text-amber-700', card: 'bg-amber-50/40 border-amber-100 hover:bg-amber-50 hover:border-amber-200', cardSelected: 'ring-2 ring-amber-400 ring-offset-1 bg-amber-50 border-amber-200' };
    case 'water & fat-soluble': return { badge: 'bg-purple-100 border-purple-200 text-purple-700', card: 'bg-purple-50/40 border-purple-100 hover:bg-purple-50 hover:border-purple-200', cardSelected: 'ring-2 ring-purple-400 ring-offset-1 bg-purple-50 border-purple-200' };
    case 'oil-soluble':         return { badge: 'bg-amber-100 border-amber-200 text-amber-700', card: 'bg-amber-50/40 border-amber-100 hover:bg-amber-50 hover:border-amber-200', cardSelected: 'ring-2 ring-amber-400 ring-offset-1 bg-amber-50 border-amber-200' };
    default:                    return { badge: 'bg-indigo-100 border-indigo-200 text-indigo-700', card: 'bg-indigo-50/40 border-indigo-100 hover:bg-indigo-50 hover:border-indigo-200', cardSelected: 'ring-2 ring-indigo-500 ring-offset-1 bg-indigo-50 border-indigo-200' };
  }
}

function solubilityLabel(s: string | null) {
  switch (s) {
    case 'fat-soluble':         return 'fat-sol';
    case 'water-soluble':       return 'water-sol';
    case 'water & fat-soluble': return 'water+fat';
    default:                    return s ?? '';
  }
}

function menstruumBadges(m: HerbMenstruum) {
  const badges: { label: string; color: string }[] = [];
  if (m.alcohol_pct_min != null || m.alcohol_pct_max != null) {
    const range = m.alcohol_pct_min === m.alcohol_pct_max
      ? `${m.alcohol_pct_min}%`
      : `${m.alcohol_pct_min ?? '?'}–${m.alcohol_pct_max ?? '?'}%`;
    badges.push({ label: `Alcohol ${range}`, color: 'bg-purple-100 text-purple-800 border-purple-200' });
  }
  if (m.glycerin_pct != null)
    badges.push({ label: `Glycerin ${m.glycerin_pct}%`, color: 'bg-pink-100 text-pink-800 border-pink-200' });
  if (m.vinegar_pct != null)
    badges.push({ label: `Vinegar ${m.vinegar_pct}%`, color: 'bg-yellow-100 text-yellow-800 border-yellow-200' });
  if (m.water_effective)
    badges.push({ label: 'Water effective', color: 'bg-blue-100 text-blue-800 border-blue-200' });
  if (m.powder_effective)
    badges.push({ label: 'Powder effective', color: 'bg-yellow-100 text-yellow-900 border-yellow-300' });
  if (m.oil_effective)
    badges.push({ label: 'Oil effective', color: 'bg-orange-100 text-orange-900 border-orange-200' });
  return badges;
}

function powderEffectiveReason(constituents: HerbData['herb_constituents']): string {
  if (!constituents?.length) return 'constituent profile suits whole-herb ingestion';

  const cats = constituents.map((c) => c.constituents.category ?? '');
  const hasMod = (cat: string) =>
    constituents
      .filter((c) => c.constituents.category === cat)
      .some((c) => ['moderate', 'major', 'primary'].includes(c.concentration_level));

  const reasons: string[] = [];

  const polyCats = ['polysaccharide', 'sulfated polysaccharide', 'beta-glucan polysaccharide',
                    'acidic polysaccharide', 'alpha-glucan polysaccharide'];
  if (cats.some((c) => polyCats.includes(c)))
    reasons.push('polysaccharides / mucilage');

  const fosCats = ['fructo-oligosaccharide', 'fructooligosaccharide polysaccharide', 'oligosaccharide'];
  if (cats.some((c) => fosCats.includes(c)))
    reasons.push('prebiotic fiber (inulin / FOS)');

  if (cats.includes('lectin'))
    reasons.push('lectins (proteins, GI-active)');

  if (cats.includes('mineral') && hasMod('mineral'))
    reasons.push('minerals (lost in the marc)');

  const anthraCats = ['anthraquinone', 'anthraquinone glycoside'];
  if (cats.some((c) => anthraCats.includes(c)) && anthraCats.some((c) => hasMod(c)))
    reasons.push('anthraquinones (gut-bacterial activation)');

  return reasons.length > 0 ? reasons.join(', ') : 'constituent profile suits whole-herb ingestion';
}

function highlightHerbName(text: string, terms: string[], minLength = 3): React.ReactNode[] {
  const valid = terms.filter(t => t && t.length >= minLength);
  if (valid.length === 0) return [text];
  // Normalize curly apostrophes (U+2018, U+2019) to straight (U+0027) before
  // matching so "Devil's Claw" (DB) matches "Devil's claw" (notes).
  const S = String.fromCharCode(0x27);
  const normApos = (s: string) =>
    s.split(String.fromCharCode(0x2018)).join(S).split(String.fromCharCode(0x2019)).join(S);
  const normText = normApos(text);
  const toPattern = (t: string) => normApos(t).replace(/[.*+?^${}()|[\]\\]/g, '\\\$&');
  const pattern = valid.map(toPattern).join('|');
  const parts = normText.split(new RegExp(`(${pattern})`, 'gi'));
  let pos = 0;
  return parts.map((part, i) => {
    const orig = text.slice(pos, pos + part.length);
    pos += part.length;
    return i % 2 === 1
      ? <strong key={i} className="font-bold text-teal-900 bg-yellow-200 rounded px-0.5">{orig}</strong>
      : orig;
  });
}

// Clinical References content is HTML (curated <strong> and <a href="?herb=ID"> markup, same
// convention as class_notes_synopsis). On top of that, "Label:" lead-ins are bolded automatically:
// body systems at line start ("Nervous:") and sources mid-text (". Culpeper:").
const NOTE_LINE_LABEL = /^([^:\n<>]{2,50}):(?=\s)/gm;
const NOTE_MID_LABEL = /([.;]\s+)([A-Z][A-Za-z0-9'’&\- ]{1,40}(?:\s?\([^)<>]{1,40}\))?):(?=\s)/g;

function sourceNoteHtml(content: string): string {
  return content
    .replace(NOTE_LINE_LABEL, '<strong>$1:</strong>')
    .replace(NOTE_MID_LABEL, '$1<strong>$2:</strong>');
}

// Click handler for HTML blocks containing <a href="?herb=ID"> links
function herbLinkClickHandler(onNavigateToHerb?: (id: number) => void) {
  return (e: React.MouseEvent<HTMLElement>) => {
    const anchor = (e.target as HTMLElement).closest('a[href]');
    if (!anchor) return;
    const match = (anchor.getAttribute('href') ?? '').match(/[?&]herb=(\d+)/);
    if (!match) return;
    e.preventDefault();
    onNavigateToHerb?.(Number(match[1]));
  };
}

function SectionHeader({ title, open, onToggle }: { title: string; open: boolean; onToggle: () => void }) {
  return (
    <div
      onClick={onToggle}
      className="flex items-center gap-2 cursor-pointer select-none group mb-4"
    >
      <svg
        className={`w-5 h-5 text-gray-400 group-hover:text-gray-600 transition-transform ${open ? '' : '-rotate-90'}`}
        fill="none" stroke="currentColor" viewBox="0 0 24 24"
      >
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
      </svg>
      <h3 className="text-xl font-semibold text-gray-800 group-hover:text-gray-600 transition-colors">{title}</h3>
    </div>
  );
}

// ─── HerbDetailPanel ──────────────────────────────────────────────────────────

interface HerbRecipeRef {
  id: number;
  name: string;
  quantity: string;
  body_system_id: number;
  body_system_name: string;
}

interface HerbFlowchartRef {
  slug: string;
  flowchartTitle: string;
  nodeKey: string;
  nodeTitle: string;
  family: FlowchartFamily;
  section: string | null;
  sectionLabel: string | null;
  note: string | null;
}

interface HerbDetailPanelProps {
  herb: HerbData;
  profiles: ConstituentProfile[];
  classNoteSnippets: ClassNoteSnippet[];
  duiYaoPairs: DuiYaoPair[];
  duiYaoLoading: boolean;
  herbPairs: HerbPair[];
  herbPairsLoading: boolean;
  constituentIndex: Map<number, ConstituentHerbRef[]>;
  allHerbs: HerbData[];
  allProfiles: ConstituentProfile[];
  detailLoading: boolean;
  frozen?: boolean;
  isLoggedIn?: boolean;
  userInventory?: Map<number, InventoryEntry>;
  onActionClick?: (actionId: number) => void;
  onActionNameClick?: (name: string) => void;
  onDisorderClick?: (disorderId: number, systemId: number) => void;
  onSystemClick?: (systemId: number) => void;
  onNavigateToHerb?: (herbId: number) => void;
  onMonographLinkAdded?: (newLink: { id: number; url: string; label: string | null; sort_order: number }) => void;
  onRecipeClick?: (recipeId: number, bodySystemId: number) => void;
  onMentalPictureSearch?: (keyword: string) => void;
  onFlowchartNodeClick?: (slug: string, nodeKey: string) => void;
}

function HerbDetailPanel({
  herb,
  profiles,
  classNoteSnippets,
  duiYaoPairs,
  duiYaoLoading,
  herbPairs,
  herbPairsLoading,
  constituentIndex,
  allHerbs,
  allProfiles,
  detailLoading,
  frozen,
  isLoggedIn,
  userInventory,
  onActionClick,
  onActionNameClick,
  onDisorderClick,
  onSystemClick,
  onNavigateToHerb,
  onMonographLinkAdded,
  onRecipeClick,
  onMentalPictureSearch,
  onFlowchartNodeClick,
}: HerbDetailPanelProps) {
  const [alternatesOpen, setAlternatesOpen] = useState(false);
  const [mentalPictureData, setMentalPictureData] = useState<{ mental_picture: string; keywords: string[] } | null>(null);
  const [keywordsExpanded, setKeywordsExpanded] = useState(false);
  const [classNoteQuery, setClassNoteQuery] = useState('');
  const [sectionsOpen, setSectionsOpen] = useState({
    notes: true, tags: true,
    primaryActions: true, secondaryActions: true, mentalPicture: true,
    constituentProfile: true, constituents: true, disorders: true, pairings: true,
    contraindications: true, mmMateriaMedica: true, herbContraindications: true,
    classNotes: true, sourceNotes: true, recipes: true, stock: true, flowcharts: true,
  });
  const [herbRecipes, setHerbRecipes] = useState<HerbRecipeRef[]>([]);
  const [flowchartRefs, setFlowchartRefs] = useState<HerbFlowchartRef[]>([]);
  const toggleSection = (key: keyof typeof sectionsOpen) =>
    setSectionsOpen((prev) => ({ ...prev, [key]: !prev[key] }));

  const [contraindicationsOpen, setContraindicationsOpen] = useState(false);
  const [expandedDrugSources, setExpandedDrugSources] = useState<Set<number>>(new Set());
  useEffect(() => { setExpandedDrugSources(new Set()); }, [herb.id]);
  const [inferredEnergeticsOpen, setInferredEnergeticsOpen] = useState(false);
  const [inferredTasteOpen, setInferredTasteOpen] = useState(false);
  const [monographDropdownOpen, setMonographDropdownOpen] = useState(false);
  const [addLinkOpen, setAddLinkOpen] = useState(false);
  const [newLinkUrl, setNewLinkUrl] = useState('');
  const [addLinkSaving, setAddLinkSaving] = useState(false);

  const [hoveredConstituentId, setHoveredConstituentId] = useState<number | null>(null);
  const [tooltipPos, setTooltipPos] = useState<{ x: number; y: number } | null>(null);
  const hoverTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const [userAllTags, setUserAllTags] = useState<{ id: number; tag_text: string }[]>([]);
  const [herbTagIds, setHerbTagIds] = useState<Set<number>>(new Set());
  const [tagInputOpen, setTagInputOpen] = useState(false);
  const [tagInputText, setTagInputText] = useState('');
  const [tagSuggestionIndex, setTagSuggestionIndex] = useState(-1);
  const [tagSaving, setTagSaving] = useState(false);
  const [editingTagId, setEditingTagId] = useState<number | null>(null);
  const [editingTagText, setEditingTagText] = useState('');
  const tagInputRef = useRef<HTMLInputElement>(null);

  const monographDropdownRef = useRef<HTMLDivElement>(null);
  const sectionRefs = useRef<Partial<Record<keyof typeof sectionsOpen, HTMLDivElement | null>>>({});

  // Reset per-herb UI state when the herb changes
  useEffect(() => {
    setSectionsOpen({ notes: true, tags: true, primaryActions: true, secondaryActions: true, mentalPicture: true, constituentProfile: true, constituents: true, disorders: true, pairings: true, contraindications: true, mmMateriaMedica: true, herbContraindications: true, classNotes: true, sourceNotes: true, recipes: true, stock: true, flowcharts: true });
    setAlternatesOpen(false);
    setFlowchartRefs([]);
    setMentalPictureData(null);
    setKeywordsExpanded(false);
    setClassNoteQuery('');
    setHerbRecipes([]);
    setHoveredConstituentId(null);
    setTooltipPos(null);
    setHerbTagIds(new Set());
    setTagInputOpen(false);
    setTagInputText('');
    setTagSuggestionIndex(-1);
    setEditingTagId(null);
  }, [herb.id]);

  useEffect(() => {
    if (!monographDropdownOpen) return;
    function handleClickOutside(e: MouseEvent) {
      if (monographDropdownRef.current && !monographDropdownRef.current.contains(e.target as Node)) {
        setMonographDropdownOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, [monographDropdownOpen]);

  useEffect(() => {
    supabase
      .from('recipe_herbs')
      .select('recipe_id, quantity, recipes ( id, name, recipe_body_systems ( body_system_id, body_systems ( id, name ) ) )')
      .eq('herb_id', herb.id)
      .then(({ data }) => {
        if (!data) return;
        const refs: HerbRecipeRef[] = [];
        for (const row of data as any[]) {
          const recipe = row.recipes;
          if (!recipe) continue;
          const bs = recipe.recipe_body_systems?.[0];
          refs.push({
            id: recipe.id,
            name: recipe.name,
            quantity: row.quantity,
            body_system_id: bs?.body_system_id ?? 0,
            body_system_name: bs?.body_systems?.name ?? '',
          });
        }
        setHerbRecipes(refs);
      });
  }, [herb.id]);

  // Flowchart patterns that recommend this herb (only when the flowchart feature is wired up).
  useEffect(() => {
    if (!onFlowchartNodeClick) return;
    let cancelled = false;
    supabase
      .from('flowchart_node_herbs')
      .select('note, sort_order, flowchart_nodes!inner ( node_key, title, family, section, sort_order, flowcharts!inner ( slug, title, section_labels, sort_order ) )')
      .eq('herb_id', herb.id)
      .then(({ data }) => {
        if (cancelled || !data) return;
        // eslint-disable-next-line @typescript-eslint/no-explicit-any
        const rows = (data as any[]).map((r) => {
          const n = r.flowchart_nodes;
          const fc = n.flowcharts;
          const labels: { key: string; label: string }[] = fc.section_labels ?? [];
          return {
            ref: {
              slug: fc.slug,
              flowchartTitle: fc.title,
              nodeKey: n.node_key,
              nodeTitle: n.title,
              family: n.family,
              section: n.section,
              sectionLabel: labels.find((l) => l.key === n.section)?.label ?? null,
              note: r.note,
            } as HerbFlowchartRef,
            order: [fc.sort_order as number, n.sort_order as number],
          };
        });
        rows.sort((a, b) => a.order[0] - b.order[0] || a.order[1] - b.order[1]);
        setFlowchartRefs(rows.map((r) => r.ref));
      });
    return () => { cancelled = true; };
  }, [herb.id, onFlowchartNodeClick]);

  useEffect(() => {
    supabase
      .from('herb_mental_pictures')
      .select('mental_picture, keywords')
      .eq('herb_id', herb.id)
      .single()
      .then(({ data }) => { setMentalPictureData(data ? (data as any) : null); });
  }, [herb.id]);

  useEffect(() => {
    if (!isLoggedIn) return;
    Promise.all([
      supabase.from('user_tags').select('id, tag_text').order('tag_text'),
      supabase.from('user_herb_tag_assignments').select('tag_id').eq('herb_id', herb.id),
    ]).then(([tagsRes, assignRes]) => {
      setUserAllTags((tagsRes.data ?? []) as { id: number; tag_text: string }[]);
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      setHerbTagIds(new Set((assignRes.data ?? []).map((a: any) => a.tag_id)));
    });
  }, [herb.id, isLoggedIn]);

  async function addTag(text: string) {
    const trimmed = text.trim();
    if (!trimmed || tagSaving) return;
    setTagSaving(true);
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { setTagSaving(false); return; }
    const existing = userAllTags.find((t) => t.tag_text.toLowerCase() === trimmed.toLowerCase());
    let tagId: number;
    if (existing) {
      tagId = existing.id;
    } else {
      const { data, error } = await supabase
        .from('user_tags')
        .insert({ user_id: user.id, tag_text: trimmed })
        .select('id')
        .single();
      if (error || !data) { setTagSaving(false); return; }
      tagId = (data as { id: number }).id;
      setUserAllTags((prev) =>
        [...prev, { id: tagId, tag_text: trimmed }].sort((a, b) => a.tag_text.localeCompare(b.tag_text))
      );
    }
    if (!herbTagIds.has(tagId)) {
      const { error: assignError } = await supabase
        .from('user_herb_tag_assignments')
        .insert({ user_id: user.id, herb_id: herb.id, tag_id: tagId });
      if (!assignError) setHerbTagIds((prev) => new Set([...prev, tagId]));
    }
    setTagInputOpen(false);
    setTagInputText('');
    setTagSuggestionIndex(-1);
    setTagSaving(false);
  }

  async function removeTag(tagId: number) {
    await supabase
      .from('user_herb_tag_assignments')
      .delete()
      .eq('herb_id', herb.id)
      .eq('tag_id', tagId);
    setHerbTagIds((prev) => { const next = new Set(prev); next.delete(tagId); return next; });
  }

  async function renameTag(tagId: number, newText: string) {
    const trimmed = newText.trim();
    setEditingTagId(null);
    if (!trimmed) return;
    const { error } = await supabase
      .from('user_tags')
      .update({ tag_text: trimmed, updated_at: new Date().toISOString() })
      .eq('id', tagId);
    if (!error) {
      setUserAllTags((prev) =>
        prev.map((t) => (t.id === tagId ? { ...t, tag_text: trimmed } : t))
      );
    }
  }

  const scrollToSection = (key: keyof typeof sectionsOpen) => {
    setSectionsOpen((prev) => ({ ...prev, [key]: true }));
    setTimeout(() => {
      sectionRefs.current[key]?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }, 50);
  };

  const VINEGAR_SKIP_SUBCLASSES = new Set([
    'Purine alkaloid', 'Pyrrolizidine alkaloid', 'Capsaicinoid',
  ]);
  const herbHasExtractableAlkaloids = profiles.some(
    (p) => p.class === 'Alkaloid' && !VINEGAR_SKIP_SUBCLASSES.has(p.subclass ?? '')
  );

  // Alternates computation
  const computedAlternates = (() => {
    if (profiles.length === 0) return [];
    let selfScore = 0;
    for (const p of profiles) {
      selfScore += (STATUS_WEIGHT[p.status ?? ''] ?? 1) * (IMP_WEIGHT[p.importance ?? ''] ?? 1) * 100;
    }
    if (selfScore === 0) return [];

    const byName    = new Map<string, ConstituentProfile[]>();
    const bySubclass = new Map<string, ConstituentProfile[]>();
    const byClass   = new Map<string, ConstituentProfile[]>();

    for (const p of allProfiles) {
      if (p.herb_id == null || p.herb_id === herb.id) continue;
      const nk = p.constituent.toLowerCase();
      if (!byName.has(nk)) byName.set(nk, []);
      byName.get(nk)!.push(p);
      if (p.subclass) {
        const sk = p.subclass.toLowerCase();
        if (!bySubclass.has(sk)) bySubclass.set(sk, []);
        bySubclass.get(sk)!.push(p);
      }
      if (p.class) {
        const ck = p.class.toLowerCase();
        if (!byClass.has(ck)) byClass.set(ck, []);
        byClass.get(ck)!.push(p);
      }
    }

    const scores      = new Map<number, number>();
    const exactMap    = new Map<number, Set<string>>();
    const subclassMap = new Map<number, Set<string>>();
    const classMap    = new Map<number, Set<string>>();

    for (const p of profiles) {
      const W = (STATUS_WEIGHT[p.status ?? ''] ?? 1) * (IMP_WEIGHT[p.importance ?? ''] ?? 1);
      const nk = p.constituent.toLowerCase();

      const exactHerbs    = new Set<number>();
      const subclassHerbs = new Set<number>();

      for (const q of byName.get(nk) ?? []) {
        if (q.herb_id == null) continue;
        exactHerbs.add(q.herb_id);
        scores.set(q.herb_id, (scores.get(q.herb_id) ?? 0) + W * 100);
        if (!exactMap.has(q.herb_id)) exactMap.set(q.herb_id, new Set());
        exactMap.get(q.herb_id)!.add(p.constituent);
      }

      if (p.subclass) {
        for (const q of bySubclass.get(p.subclass.toLowerCase()) ?? []) {
          if (q.herb_id == null || exactHerbs.has(q.herb_id) || subclassHerbs.has(q.herb_id)) continue;
          subclassHerbs.add(q.herb_id);
          scores.set(q.herb_id, (scores.get(q.herb_id) ?? 0) + W * 50);
          if (!subclassMap.has(q.herb_id)) subclassMap.set(q.herb_id, new Set());
          subclassMap.get(q.herb_id)!.add(p.subclass);
        }
      }

      if (p.class) {
        const classHerbs = new Set<number>();
        for (const q of byClass.get(p.class.toLowerCase()) ?? []) {
          if (q.herb_id == null || exactHerbs.has(q.herb_id) || subclassHerbs.has(q.herb_id) || classHerbs.has(q.herb_id)) continue;
          classHerbs.add(q.herb_id);
          scores.set(q.herb_id, (scores.get(q.herb_id) ?? 0) + W * 15);
          if (!classMap.has(q.herb_id)) classMap.set(q.herb_id, new Set());
          classMap.get(q.herb_id)!.add(p.class);
        }
      }
    }

    return [...scores.entries()]
      .sort((a, b) => b[1] - a[1])
      .slice(0, 8)
      .map(([herbId, score]) => ({
        herb: allHerbs.find((h) => h.id === herbId),
        similarity: Math.min(100, Math.round((score / selfScore) * 100)),
        exactConstituents: [...(exactMap.get(herbId) ?? [])],
        sharedSubclasses:  [...(subclassMap.get(herbId) ?? [])],
        sharedClasses:     [...(classMap.get(herbId) ?? [])],
      }))
      .filter((a) => a.herb != null);
  })();

  // Tooltip herb list for hovered constituent
  const tooltipHerbs = (() => {
    if (hoveredConstituentId == null) return [];
    return (constituentIndex.get(hoveredConstituentId) ?? [])
      .filter((r) => r.herb_id !== herb.id && r.concentration_level !== 'trace')
      .sort((a, b) => LEVEL_WEIGHT[b.concentration_level] - LEVEL_WEIGHT[a.concentration_level])
      .map((r) => ({ herb: allHerbs.find((h) => h.id === r.herb_id), level: r.concentration_level }))
      .filter((x) => x.herb != null);
  })();

  function calcTooltipPos(el: HTMLElement) {
    const rect = el.getBoundingClientRect();
    const POPUP_W = 272;
    const x = Math.min(rect.left, window.innerWidth - POPUP_W - 8);
    const spaceBelow = window.innerHeight - rect.bottom - 6;
    const y = spaceBelow > 200 ? rect.bottom + 6 : Math.max(8, rect.top - 300);
    return { x, y };
  }

  function handlePillMouseEnter(constituentId: number, e: React.MouseEvent) {
    if (hoverTimerRef.current) clearTimeout(hoverTimerRef.current);
    setTooltipPos(calcTooltipPos(e.currentTarget as HTMLElement));
    hoverTimerRef.current = setTimeout(() => setHoveredConstituentId(constituentId), 120);
  }

  function handlePillClick(constituentId: number, e: React.MouseEvent) {
    e.stopPropagation();
    if (hoveredConstituentId === constituentId) {
      setHoveredConstituentId(null);
      setTooltipPos(null);
    } else {
      setTooltipPos(calcTooltipPos(e.currentTarget as HTMLElement));
      setHoveredConstituentId(constituentId);
    }
  }

  function handlePillMouseLeave() {
    if (hoverTimerRef.current) clearTimeout(hoverTimerRef.current);
    hoverTimerRef.current = setTimeout(() => {
      setHoveredConstituentId(null);
      setTooltipPos(null);
    }, 200);
  }

  function handleTooltipMouseEnter() {
    if (hoverTimerRef.current) clearTimeout(hoverTimerRef.current);
  }

  function handleTooltipMouseLeave() {
    setHoveredConstituentId(null);
    setTooltipPos(null);
  }

  async function handleAddLink() {
    if (!newLinkUrl.trim()) return;
    setAddLinkSaving(true);
    try {
      const { data: { session } } = await supabase.auth.getSession();
      const res = await fetch('/api/monograph-links', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(session ? { Authorization: `Bearer ${session.access_token}` } : {}),
        },
        body: JSON.stringify({ herb_id: herb.id, url: newLinkUrl.trim() }),
      });
      if (!res.ok) throw new Error('Failed to add link');
      const newLink = await res.json();
      onMonographLinkAdded?.(newLink);
      setAddLinkOpen(false);
      setNewLinkUrl('');
    } catch (err) {
      console.error('Error adding monograph link:', err);
    } finally {
      setAddLinkSaving(false);
    }
  }

  const tagSuggestions = tagInputOpen && tagInputText.trim()
    ? userAllTags.filter(
        (t) => !herbTagIds.has(t.id) && t.tag_text.toLowerCase().includes(tagInputText.toLowerCase())
      )
    : [];

  return (
    <div onClick={() => { if (hoveredConstituentId != null) { setHoveredConstituentId(null); setTooltipPos(null); } }}>
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between mb-3">
        <div>
          <h2 className="text-3xl font-bold text-green-800">{herb.common_name}{herb.plant_part ? ` (${herb.plant_part})` : ''}</h2>
          {herb.pinyin_name && (
            <p className="text-lg text-gray-500 mt-0.5">{herb.pinyin_name}</p>
          )}
          <p className="text-xl italic text-gray-600">{herb.latin_name}</p>
          {herb.synonyms && herb.synonyms.length > 0 && (
            <p className="text-sm text-gray-400 mt-0.5">{herb.synonyms.join(' · ')}</p>
          )}
        </div>
        <div className="flex flex-col items-end gap-1.5 mt-2 sm:mt-0 sm:ml-4 sm:mr-7 min-w-0">
          {/* Monograph links */}
          {(() => {
            const sorted = (herb.herb_monograph_links ?? []).slice().sort((a, b) => a.sort_order - b.sort_order);
            const addBtn = isLoggedIn && !frozen ? (
              <button
                onClick={() => { setNewLinkUrl(''); setAddLinkOpen(true); }}
                className="px-3 py-1 text-green-700 border border-green-300 rounded hover:bg-green-50 transition-colors text-sm font-bold leading-none shrink-0"
                title="Add monograph link"
              >
                +
              </button>
            ) : null;
            if (sorted.length === 0) return addBtn ? <div className="flex items-center gap-1.5">{addBtn}</div> : null;
            if (sorted.length === 1) {
              return (
                <div className="flex items-center gap-1.5">
                  <a href={sorted[0].url} target="_blank" rel="noopener noreferrer"
                    className="px-2 py-1 bg-green-700 text-white text-xs font-bold rounded hover:bg-green-800 transition-colors">
                    {sorted[0].label || 'BHC MONOGRAPH'}
                  </a>
                  {addBtn}
                </div>
              );
            }
            return (
              <div ref={monographDropdownRef} className="flex items-center gap-1.5">
                <div className="relative">
                  <button
                    onClick={() => setMonographDropdownOpen((v) => !v)}
                    className="flex items-center gap-1.5 px-2 py-1 bg-green-700 text-white text-xs font-bold rounded hover:bg-green-800 transition-colors"
                  >
                    MONOGRAPHS
                    <svg className={`w-3 h-3 transition-transform ${monographDropdownOpen ? 'rotate-180' : ''}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                    </svg>
                  </button>
                  {monographDropdownOpen && (
                    <div className="absolute top-full right-0 mt-1 bg-white rounded-lg shadow-lg border border-gray-200 z-50 min-w-full">
                      {sorted.map((link) => (
                        <a
                          key={link.id}
                          href={link.url}
                          target="_blank"
                          rel="noopener noreferrer"
                          onClick={() => setMonographDropdownOpen(false)}
                          className="block px-4 py-2 text-sm text-green-700 font-semibold hover:bg-green-50 first:rounded-t-lg last:rounded-b-lg whitespace-nowrap"
                        >
                          {link.label || 'BHC MONOGRAPH'}
                        </a>
                      ))}
                    </div>
                  )}
                </div>
                {addBtn}
              </div>
            );
          })()}
          {/* UPS conservation status */}
          {!herb.ups_status && (herb.herb_ups_listings?.length ?? 0) > 0 && (() => {
            const l = herb.herb_ups_listings![0];
            return (
              <div className="flex justify-end mt-1.5">
                <a
                  href="https://unitedplantsavers.org/species-at-risk-list/"
                  target="_blank"
                  rel="noopener noreferrer"
                  title={`Listed on the United Plant Savers ${l.list_name} list${l.region_note ? ` (${l.region_note})` : ''} as printed in ${l.sources.display_name}, ${l.sources.full_title ?? ''}${l.sources.year ? ` (${l.sources.year})` : ''}. The current UpS list may differ.`}
                  className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-sm font-medium transition-colors border-gray-300 bg-gray-50 text-gray-600 hover:border-gray-500"
                >
                  🌿 UpS {l.sources.year ?? ''} {l.list_name}
                </a>
              </div>
            );
          })()}
          {herb.ups_status && (() => {
            const statusConfig = {
              critical: {
                label: 'Critical',
                className: 'border-red-300 bg-red-50 text-red-700 hover:border-red-500',
                title: 'CRITICAL: United Plant Savers recommends these plants should not be wild harvested or purchased under any circumstance except for research that directly supports the health of the population and sustainable use by Indigenous societies that have a traditional history of connection with these plants. These species have been evaluated by the Board of Directors of UpS which carefully reserves this category for species that are federally, or state protected and/or are at a very high risk of extinction.',
              },
              at_risk: {
                label: 'At-Risk',
                className: 'border-amber-300 bg-amber-50 text-amber-700 hover:border-amber-500',
                title: 'AT-RISK: The United Plant Savers recommends that At-Risk plants should be used in cultivated forms whenever possible. Because of pressures facing these plant populations and significant variability in abundance, wild harvesting should be very limited and carefully monitored. Any wild harvest of these plants should align with rules established by federal, state, and local governments.',
              },
              in_review: {
                label: 'In Review',
                className: 'border-blue-300 bg-blue-50 text-blue-700 hover:border-blue-500',
                title: 'IN REVIEW: The In Review list contains native plants that have significant known medicinal, edible, and/or ornamental uses that have been recommended through our membership or the UpS Board. We will review and, if necessary, score these plants for consideration for the At-Risk and Critical listing. We advise caution and careful consideration when using these plants for either personal or commercial use.',
              },
            };
            const { label, className, title: baseTitle } = statusConfig[herb.ups_status];
            const bookListing = herb.herb_ups_listings?.[0];
            const title = bookListing
              ? `${baseTitle}\n\n${bookListing.sources.display_name} (${bookListing.sources.year ?? ''}) printed this plant on the UpS ${bookListing.list_name} list${bookListing.region_note ? ` (${bookListing.region_note})` : ''}.`
              : baseTitle;
            return (
              <div className="flex justify-end mt-1.5">
                <a
                  href={herb.ups_url ?? 'https://unitedplantsavers.org/species-at-risk-list/'}
                  target="_blank"
                  rel="noopener noreferrer"
                  title={title}
                  className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-sm font-medium transition-colors ${className}`}
                >
                  🌿 UPS Status: {label}
                </a>
              </div>
            );
          })()}
          {/* Energetics badges */}
          {(() => {
            const badges: { emoji: string; label: string; inferred: boolean; isTaste: boolean }[] = [];
            if (herb.temperature === 'warming')  badges.push({ emoji: '🔥', label: 'Warming',      inferred: !!herb.temperature_inferred, isTaste: false });
            if (herb.temperature === 'cooling')  badges.push({ emoji: '❄️', label: 'Cooling',      inferred: !!herb.temperature_inferred, isTaste: false });
            if (herb.moisture === 'moistening')  badges.push({ emoji: '💧', label: 'Moistening',   inferred: !!herb.moisture_inferred,     isTaste: false });
            if (herb.moisture === 'drying')      badges.push({ emoji: '🌵', label: 'Drying',       inferred: !!herb.moisture_inferred,     isTaste: false });
            if (herb.tone === 'toning')          badges.push({ emoji: '⚡', label: 'Toning',       inferred: !!herb.tone_inferred,         isTaste: false });
            if (herb.tone === 'relaxing')        badges.push({ emoji: '🌊', label: 'Relaxing',     inferred: !!herb.tone_inferred,         isTaste: false });
            if (herb.taste === 'sweet')          badges.push({ emoji: '🍯', label: 'Sweet taste',  inferred: !!herb.taste_inferred,        isTaste: true });
            if (herb.taste === 'bitter')         badges.push({ emoji: '☕', label: 'Bitter taste', inferred: !!herb.taste_inferred,        isTaste: true });
            if (herb.taste === 'pungent')        badges.push({ emoji: '🌶️', label: 'Pungent taste', inferred: !!herb.taste_inferred,      isTaste: true });
            if (herb.taste === 'salty')          badges.push({ emoji: '🧂', label: 'Salty taste',  inferred: !!herb.taste_inferred,        isTaste: true });
            if (herb.taste === 'sour')           badges.push({ emoji: '🍋', label: 'Sour taste',   inferred: !!herb.taste_inferred,        isTaste: true });
            if (badges.length === 0) return null;
            const anyEnergeticsInferred = badges.some((b) => b.inferred && !b.isTaste);
            const tasteInferred = badges.some((b) => b.inferred && b.isTaste);
            return (
              <div className="flex items-center gap-1.5 flex-wrap justify-end mt-2">
                {badges.map(({ emoji, label, inferred }) => (
                  <span
                    key={label}
                    className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-sm font-medium ${
                      inferred
                        ? 'border-gray-200 bg-gray-50 text-gray-400'
                        : 'border-green-200 bg-green-50 text-green-700'
                    }`}
                  >
                    <span>{emoji}</span>
                    <span>{label}</span>
                    {inferred && <span className="text-xs opacity-60 italic">inferred</span>}
                  </span>
                ))}
                {anyEnergeticsInferred && (
                  <button
                    onClick={() => setInferredEnergeticsOpen(true)}
                    className="w-5 h-5 rounded-full border border-gray-300 text-gray-400 text-xs flex items-center justify-center hover:border-gray-500 hover:text-gray-600 transition-colors font-serif italic leading-none shrink-0"
                    title="How were these energetics inferred?"
                  >
                    i
                  </button>
                )}
                {tasteInferred && (
                  <button
                    onClick={() => setInferredTasteOpen(true)}
                    className="w-5 h-5 rounded-full border border-amber-300 text-amber-500 text-xs flex items-center justify-center hover:border-amber-500 hover:text-amber-700 transition-colors font-serif italic leading-none shrink-0"
                    title="How was this taste inferred?"
                  >
                    i
                  </button>
                )}
                {userInventory?.get(herb.id)?.in_stock && (
                  <button
                    onClick={() => scrollToSection('stock')}
                    className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border border-green-300 bg-green-50 text-green-700 text-sm font-medium hover:border-green-500 transition-colors"
                  >
                    📦 In Stock
                  </button>
                )}
              </div>
            );
          })()}
        </div>
      </div>

      {/* Section nav + expand/collapse all */}
      <div className="flex flex-wrap gap-1.5 mb-2 text-xs">
        {[
          ...(isLoggedIn ? [{ key: 'notes' as const, label: 'My Notes', pink: false }] : []),
          ...(isLoggedIn ? [{ key: 'tags' as const, label: 'My Tags', pink: false }] : []),
          { key: 'primaryActions' as const, label: 'Actions', pink: false },
          ...(mentalPictureData ? [{ key: 'mentalPicture' as const, label: 'Symptom Picture', pink: false }] : []),
          ...((herb.herb_source_notes?.length ?? 0) > 0 ? [{ key: 'sourceNotes' as const, label: 'Clinical References', pink: false }] : []),
          ...((classNoteSnippets.length > 0 || !!herb.class_notes_synopsis) ? [{ key: 'classNotes' as const, label: 'Class Notes', pink: false }] : []),
          ...(flowchartRefs.length > 0 ? [{ key: 'flowcharts' as const, label: 'Flowcharts', pink: false }] : []),
          ...(profiles.length > 0 ? [{ key: 'constituentProfile' as const, label: 'Constituents', pink: false }] : []),
          ...(((herb.herb_constituents?.length ?? 0) > 0 || herb.herb_menstruum) ? [{ key: 'constituents' as const, label: 'General Constituents', pink: false }] : []),
          ...((((herb.disorder_action_herbs?.length ?? 0) > 0) || ((herb.disorder_specific_remedies?.length ?? 0) > 0) || ((herb.disorder_formulary_herbs?.length ?? 0) > 0)) ? [{ key: 'disorders' as const, label: 'Disorders', pink: false }] : []),
          ...((duiYaoPairs.length > 0 || herbPairs.length > 0) ? [{ key: 'pairings' as const, label: 'Pairings', pink: false }] : []),
          ...((MM_MATERIA_MEDICA[herb.id] || MM_HERBAL_TINCTURES[herb.id]) ? [{ key: 'mmMateriaMedica' as const, label: 'Michael Moore', pink: false }] : []),
          ...((CONTRAINDICATIONS[herb.id] || (herb.herb_drug_interactions?.length ?? 0) > 0) ? [{ key: 'contraindications' as const, label: 'Drug Interactions', pink: true }] : []),
          ...(herb.contraindications ? [{ key: 'herbContraindications' as const, label: 'Contraindications', pink: true }] : []),
          ...(herbRecipes.length > 0 ? [{ key: 'recipes' as const, label: 'Recipes', pink: false }] : []),
          ...(userInventory?.get(herb.id)?.in_stock ? [{ key: 'stock' as const, label: 'My Stock', pink: false }] : []),
        ].map(({ key, label, pink }) => (
          <button
            key={key}
            onClick={() => scrollToSection(key)}
            className={pink
              ? 'px-2.5 py-1 rounded-full border border-red-200 text-red-400 bg-red-50 hover:border-red-400 hover:text-red-600 transition-colors'
              : 'px-2.5 py-1 rounded-full border border-gray-300 text-gray-500 hover:border-green-500 hover:text-green-700 transition-colors'}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Herb image - only in active (non-frozen) pane */}
      {!frozen && <HerbImageUpload herbId={herb.id} isLoggedIn={isLoggedIn} />}

      <div className="flex justify-end mb-5">
        <button
          onClick={() => {
            const allOpen = Object.values(sectionsOpen).every(Boolean);
            setSectionsOpen({ notes: !allOpen, tags: !allOpen, primaryActions: !allOpen, secondaryActions: !allOpen, mentalPicture: !allOpen, constituentProfile: !allOpen, constituents: !allOpen, disorders: !allOpen, pairings: !allOpen, contraindications: !allOpen, mmMateriaMedica: !allOpen, herbContraindications: !allOpen, classNotes: !allOpen, sourceNotes: !allOpen, recipes: !allOpen, stock: !allOpen, flowcharts: !allOpen });
          }}
          className="flex items-center gap-1.5 px-3 py-1 rounded-full border border-gray-300 text-xs text-gray-500 hover:border-gray-400 hover:text-gray-700 transition-colors"
        >
          <svg className={`w-3 h-3 transition-transform ${Object.values(sectionsOpen).every(Boolean) ? '' : '-rotate-90'}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
          </svg>
          {Object.values(sectionsOpen).every(Boolean) ? 'Collapse all' : 'Expand all'}
        </button>
      </div>

      {/* My Notes */}
      {isLoggedIn && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.notes = el; }}>
          <SectionHeader title="My Notes" open={sectionsOpen.notes} onToggle={() => toggleSection('notes')} />
          {sectionsOpen.notes && <HerbNotesSection key={herb.id} herbId={herb.id} herbName={herb.common_name} />}
        </div>
      )}

      {/* My Tags */}
      {isLoggedIn && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.tags = el; }}>
          <SectionHeader title="My Tags" open={sectionsOpen.tags} onToggle={() => toggleSection('tags')} />
          {sectionsOpen.tags && (
            <div className="flex flex-wrap gap-2 items-center">
              {[...herbTagIds].map((tagId) => {
                const tag = userAllTags.find((t) => t.id === tagId);
                if (!tag) return null;
                if (editingTagId === tagId) {
                  return (
                    <div key={tagId} className="flex items-center bg-rose-50 border border-rose-300 rounded-full px-3 py-1">
                      <input
                        autoFocus
                        value={editingTagText}
                        onChange={(e) => setEditingTagText(e.target.value)}
                        onKeyDown={(e) => {
                          if (e.key === 'Enter') renameTag(tagId, editingTagText);
                          if (e.key === 'Escape') setEditingTagId(null);
                        }}
                        onBlur={() => renameTag(tagId, editingTagText)}
                        className="text-sm text-rose-800 bg-transparent outline-none w-28"
                      />
                    </div>
                  );
                }
                return (
                  <span key={tagId} className="flex items-center gap-1 bg-rose-50 border border-rose-200 rounded-full pl-3 pr-1.5 py-1">
                    <span className="text-sm text-rose-800">{tag.tag_text}</span>
                    <button
                      onClick={() => { setEditingTagId(tagId); setEditingTagText(tag.tag_text); }}
                      className="p-0.5 rounded-full hover:bg-rose-100 text-rose-300 hover:text-rose-600 transition-colors"
                      title="Rename tag everywhere"
                    >
                      <svg className="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z" />
                      </svg>
                    </button>
                    <button
                      onClick={() => removeTag(tagId)}
                      className="p-0.5 rounded-full hover:bg-rose-100 text-rose-300 hover:text-rose-600 transition-colors"
                      title="Remove from this herb"
                    >
                      <svg className="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M18 12H6" />
                      </svg>
                    </button>
                  </span>
                );
              })}

              {tagInputOpen ? (
                <div className="relative">
                  <input
                    ref={tagInputRef}
                    autoFocus
                    value={tagInputText}
                    onChange={(e) => { setTagInputText(e.target.value); setTagSuggestionIndex(-1); }}
                    onKeyDown={(e) => {
                      if (e.key === 'ArrowDown') {
                        e.preventDefault();
                        setTagSuggestionIndex((i) => Math.min(i + 1, tagSuggestions.length - 1));
                      } else if (e.key === 'ArrowUp') {
                        e.preventDefault();
                        setTagSuggestionIndex((i) => Math.max(i - 1, -1));
                      } else if (e.key === 'Enter') {
                        const sel = tagSuggestions[tagSuggestionIndex];
                        addTag(sel ? sel.tag_text : tagInputText);
                      } else if (e.key === 'Escape') {
                        setTagInputOpen(false);
                        setTagInputText('');
                        setTagSuggestionIndex(-1);
                      }
                    }}
                    placeholder="Tag name…"
                    disabled={tagSaving}
                    className="px-3 py-1 text-sm border border-rose-300 rounded-full focus:outline-none focus:border-rose-500 focus:ring-1 focus:ring-rose-200 w-32 disabled:opacity-50"
                  />
                  {tagSuggestions.length > 0 && (
                    <div className="absolute top-full left-0 mt-1 bg-white border border-gray-200 rounded-lg shadow-lg z-50 min-w-[140px]">
                      {tagSuggestions.map((t, idx) => (
                        <button
                          key={t.id}
                          onMouseDown={(e) => { e.preventDefault(); addTag(t.tag_text); }}
                          className={`w-full text-left px-3 py-1.5 text-sm first:rounded-t-lg last:rounded-b-lg transition-colors ${
                            idx === tagSuggestionIndex
                              ? 'bg-rose-50 text-rose-800'
                              : 'text-gray-700 hover:bg-gray-50'
                          }`}
                        >
                          {t.tag_text}
                        </button>
                      ))}
                    </div>
                  )}
                </div>
              ) : (
                <button
                  onClick={() => setTagInputOpen(true)}
                  className="flex items-center gap-1 px-3 py-1 text-sm text-rose-400 border border-dashed border-rose-300 rounded-full hover:border-rose-400 hover:text-rose-600 transition-colors"
                >
                  <svg className="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4v16m8-8H4" />
                  </svg>
                  Add tag
                </button>
              )}
            </div>
          )}
        </div>
      )}

      {/* Actions & Body Systems (primary actions as sentences, secondary actions as a final "Also" line) */}
      <div className="mb-6" ref={(el) => { sectionRefs.current.primaryActions = el; }}>
        <SectionHeader title="Actions & Body Systems" open={sectionsOpen.primaryActions} onToggle={() => toggleSection('primaryActions')} />
        {sectionsOpen.primaryActions && (
          herb.herb_primary_actions.length > 0 || herb.herb_secondary_actions.length > 0
            ? (() => {
                // One line per action: "[Action] for the [systems]", notes indented underneath
                const byAction = new Map<number, typeof herb.herb_primary_actions>();
                herb.herb_primary_actions.forEach((a) => {
                  const list = byAction.get(a.primary_actions.id) ?? [];
                  list.push(a);
                  byAction.set(a.primary_actions.id, list);
                });
                const rows = [...byAction.values()].sort((a, b) => a[0].primary_actions.name.localeCompare(b[0].primary_actions.name));
                const secondary = [...new Set(herb.herb_secondary_actions.map((i) => i.secondary_actions.name))].sort((a, b) => a.localeCompare(b));
                return (
                  <ul className="pl-4 border-l-2 border-green-100 space-y-3">
                    {rows.map((entries) => {
                      const action = entries[0].primary_actions;
                      const strengths = [...new Set(entries.map((e) => e.relative_strength).filter(Boolean))] as StrengthLevel[];
                      const mixedStrength = strengths.length > 1;
                      const hasAll = entries.some((e) => e.body_systems?.name === 'All');
                      const hasGeneral = entries.some((e) => !e.body_systems);
                      // Body systems that don't read as "the ___ system"
                      const STANDALONE: Record<string, string> = { Aging: 'elders', Skin: 'the skin' };
                      const specific = [...new Map(
                        entries.filter((e) => e.body_systems && e.body_systems.name !== 'All' && !STANDALONE[e.body_systems.name])
                          .map((e) => [e.body_systems!.name, e]),
                      ).values()].sort((a, b) => a.body_systems!.name.localeCompare(b.body_systems!.name));
                      const standalone = [...new Map(
                        entries.filter((e) => e.body_systems && STANDALONE[e.body_systems.name]).map((e) => [e.body_systems!.name, e]),
                      ).values()];

                      // System names link to that body system's page
                      const sysLink = (e: (typeof entries)[number], text: string) => {
                        const strength = mixedStrength && e.relative_strength ? ` (${e.relative_strength.replace('_', ' ')})` : '';
                        const sys = e.body_systems!;
                        return (
                          <span key={sys.id}>
                            {onSystemClick ? (
                              <button
                                onClick={() => onSystemClick(sys.id)}
                                className="text-gray-700 underline decoration-dotted decoration-gray-400 underline-offset-2 hover:text-green-700 hover:decoration-solid hover:decoration-green-600"
                              >{text}</button>
                            ) : text}
                            {strength}
                          </span>
                        );
                      };
                      const joinNodes = (nodes: ReactNode[], last = 'and'): ReactNode[] =>
                        nodes.flatMap((n, i) => i === 0 ? [n]
                          : [i === nodes.length - 1 ? (nodes.length > 2 ? `, ${last} ` : ` ${last} `) : ', ', n]);

                      const parts: ReactNode[] = [];
                      if (hasAll) parts.push('all body systems');
                      if (specific.length > 0) {
                        parts.push(
                          <span key="specific">
                            the {joinNodes(specific.map((e) => sysLink(e, formatSystemName(e.body_systems!.name))))} system{specific.length === 1 ? '' : 's'}
                          </span>,
                        );
                      }
                      for (const e of standalone) parts.push(sysLink(e, STANDALONE[e.body_systems!.name]));
                      const phrase: ReactNode = parts.length === 0 ? null : (
                        <>for {joinNodes(parts)}{hasGeneral ? ', and in general' : ''}</>
                      );

                      // Notes: show once when identical; label by system when they differ
                      const notes = entries.filter((e) => e.body_system_note?.trim());
                      const distinctNotes = [...new Set(notes.map((e) => e.body_system_note!.trim()))];
                      const noteLines = distinctNotes.length <= 1
                        ? distinctNotes.map((text) => ({ label: '', text }))
                        : notes.map((e) => ({ label: e.body_systems ? formatSystemName(e.body_systems.name) : 'general', text: e.body_system_note!.trim() }));

                      return (
                        <li key={action.id} className="text-sm leading-snug">
                          <div className="flex flex-wrap items-baseline gap-x-1.5 gap-y-0.5">
                            <button
                              onClick={() => onActionClick?.(action.id)}
                              className="font-semibold text-green-700 hover:text-green-900 hover:underline underline-offset-2"
                            >
                              {action.name}
                            </button>
                            {phrase && <span className="text-gray-600">{phrase}</span>}
                            {!mixedStrength && strengths[0] && (
                              <span className={`px-1.5 py-px rounded-full text-[11px] font-medium self-center ${getStrengthColor(strengths[0])}`}>
                                {strengths[0].replace('_', ' ')}
                              </span>
                            )}
                            {entries.some((e) => e.sources?.short_name === 'priest_priest') && <PPBadge className="self-center" />}
                            {[...new Map(entries.filter((e) => e.sources && e.sources.short_name !== 'priest_priest').map((e) => [e.sources!.short_name, e.sources!])).values()].map((src) => (
                              <SourceBadge key={src.short_name} source={src} className="self-center" />
                            ))}
                          </div>
                          {noteLines.map((n, i) => (
                            <p key={i} className="text-xs text-gray-500 mt-0.5 pl-4">
                              {n.label && <span className="font-medium text-gray-600">{n.label}: </span>}
                              {n.text}
                            </p>
                          ))}
                          {(() => {
                            // Book text for this herb under this action, per body system
                            const sysName = new Map(entries.filter((e) => e.body_systems).map((e) => [e.body_systems!.id, e.body_systems!.name]));
                            const book = (herb.body_system_formulary_herbs ?? []).filter((r) => r.primary_action_id === action.id && r.description && sysName.has(r.body_system_id));
                            const distinct = [...new Map(book.map((r) => [r.description!, r])).values()];
                            return distinct.map((r, i) => (
                              <p key={`book-${i}`} className="text-xs text-gray-500 mt-0.5 pl-4 flex items-baseline gap-1.5">
                                <SourceBadge source={r.sources} className="shrink-0 self-center" />
                                <span>
                                  {sysName.size > 1 && <span className="font-medium text-gray-600">{formatSystemName(sysName.get(r.body_system_id)!)}: </span>}
                                  {r.description}
                                </span>
                              </p>
                            ));
                          })()}
                        </li>
                      );
                    })}
                    {secondary.length > 0 && (
                      <li className={`text-sm leading-snug ${rows.length > 0 ? 'pt-2 border-t border-gray-100' : ''}`}>
                        <span className="text-gray-500 mr-1.5">{rows.length > 0 ? 'Also:' : 'Secondary actions:'}</span>
                        {secondary.map((name, i) => (
                          <Fragment key={name}>
                            {i > 0 && <span className="text-gray-400">, </span>}
                            <button
                              onClick={() => onActionNameClick?.(name)}
                              className="text-teal-700 hover:text-teal-900 hover:underline underline-offset-2"
                            >{name}</button>
                          </Fragment>
                        ))}
                      </li>
                    )}
                  </ul>
                );
              })()
            : <p className="text-gray-500 italic">No actions recorded for this herb.</p>
        )}
      </div>

      {/* Mental Picture */}
      {mentalPictureData && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.mentalPicture = el; }}>
          <SectionHeader title="Symptom Picture" open={sectionsOpen.mentalPicture} onToggle={() => toggleSection('mentalPicture')} />
          {sectionsOpen.mentalPicture && (
            <div className="pl-4 border-l-2 border-violet-100">
              <div className="bg-violet-50/60 dark:bg-violet-900/20 border border-violet-100 dark:border-violet-800 rounded-lg px-4 py-3 mb-3">
                <p className="text-sm text-gray-700 dark:text-gray-300 leading-relaxed">
                  {mentalPictureData.mental_picture.split(/(\*\*[^*]+\*\*)/).map((part, i) =>
                    part.startsWith('**') && part.endsWith('**')
                      ? <strong key={i} className="font-semibold text-gray-900 dark:text-gray-100">{part.slice(2, -2)}</strong>
                      : part
                  )}
                </p>
              </div>
              <button
                onClick={() => setKeywordsExpanded((v) => !v)}
                className="flex items-center gap-1.5 text-xs text-gray-400 hover:text-green-700 transition-colors mb-1"
              >
                <ChevronDownIcon className={`w-3.5 h-3.5 transition-transform ${keywordsExpanded ? '' : '-rotate-90'}`} />
                {keywordsExpanded ? 'Hide keywords' : 'Show keywords'}
              </button>
              {keywordsExpanded && (
                <div className="flex flex-wrap gap-1.5 mt-2">
                  {mentalPictureData.keywords.map((kw) => (
                    <button
                      key={kw}
                      onClick={() => onMentalPictureSearch?.(kw)}
                      className="px-2.5 py-1 text-xs bg-violet-50 text-violet-700 border border-violet-200 rounded-full hover:bg-violet-100 hover:border-violet-400 transition-colors"
                    >
                      {kw}
                    </button>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* Clinical References */}
      {(herb.herb_source_notes?.length ?? 0) > 0 && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.sourceNotes = el; }}>
          <SectionHeader title="Clinical References" open={sectionsOpen.sourceNotes} onToggle={() => toggleSection('sourceNotes')} />
          {sectionsOpen.sourceNotes && (() => {
            const SECTION_ORDER = [
              'special_characteristics', 'individual_indications', 'combinations_technique',
              'summary', 'clinical_use', 'energetics', 'traditional_use', 'formulary_tonic',
            ];
            const SECTION_LABELS: Record<string, string> = {
              special_characteristics: 'Clinical Profile',
              individual_indications: 'Indications',
              combinations_technique: 'Formulation & Technique',
              summary: 'Summary',
              clinical_use: 'Clinical Use',
              energetics: 'Energetics',
              traditional_use: 'Traditional Use',
              formulary_tonic: 'Herbal Tonic Profile',
            };
            const bySource = new Map<number, SourceNote[]>();
            (herb.herb_source_notes ?? []).forEach((note) => {
              if (!bySource.has(note.source_id)) bySource.set(note.source_id, []);
              bySource.get(note.source_id)!.push(note);
            });
            return (
              <div className="space-y-6 pl-4 border-l-2 border-amber-100">
                {[...bySource.values()].map((notes) => {
                  const src = notes[0].sources;
                  const sorted = [...notes].sort((a, b) =>
                    SECTION_ORDER.indexOf(a.section_type) - SECTION_ORDER.indexOf(b.section_type)
                  );
                  const monographUrl = src.short_name === 'herbal_reality'
                    ? herb.herb_monograph_links?.find((l) => l.url.includes('herbalreality.com'))?.url
                    : undefined;
                  return (
                    <div key={src.id}>
                      <div className="mb-3">
                        <h4 className="text-sm font-semibold text-amber-800">{src.display_name}</h4>
                        {src.full_title && (
                          <p className="text-xs text-gray-500 italic">{src.full_title}{src.authors ? ` - ${src.authors}` : ''}{src.year ? ` (${src.year})` : ''}</p>
                        )}
                        {monographUrl && (
                          <a
                            href={monographUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="text-xs text-amber-700 hover:text-amber-900 hover:underline"
                          >
                            View full monograph
                          </a>
                        )}
                      </div>
                      <div className="space-y-3">
                        {sorted.map((note) => (
                          <div key={note.id}>
                            <h5 className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">
                              {SECTION_LABELS[note.section_type] ?? note.section_type}
                            </h5>
                            <div
                              className="text-sm text-gray-700 whitespace-pre-line leading-relaxed bg-amber-50 border border-amber-100 rounded-lg px-3 py-2 synopsis-text"
                              onClick={herbLinkClickHandler(onNavigateToHerb)}
                              dangerouslySetInnerHTML={{ __html: sourceNoteHtml(note.content) }}
                            />
                          </div>
                        ))}
                      </div>
                    </div>
                  );
                })}
              </div>
            );
          })()}
        </div>
      )}

      {/* Detail loading indicator */}
      {detailLoading && !herb.herb_constituents && (
        <div className="text-sm text-gray-400 py-4 text-center">Loading constituents…</div>
      )}

      {/* Class Notes */}
      {(classNoteSnippets.length > 0 || !!herb.class_notes_synopsis) && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.classNotes = el; }}>
          <SectionHeader title="Class Notes" open={sectionsOpen.classNotes} onToggle={() => toggleSection('classNotes')} />
          {sectionsOpen.classNotes && (
            <div className="pl-4 border-l-2 border-teal-100 space-y-2">
              {herb.class_notes_synopsis && (
                <div className="border border-teal-300 rounded-lg px-4 py-3 bg-teal-100/60">
                  <p
                    className="text-sm text-gray-800 leading-relaxed synopsis-text"
                    onClick={herbLinkClickHandler(onNavigateToHerb)}
                    dangerouslySetInnerHTML={{ __html: herb.class_notes_synopsis }}
                  />
                </div>
              )}
              {(() => {
                const q = classNoteQuery.trim();
                const searching = q.length >= 2;
                const qLower = q.toLowerCase();
                const contains = (s: string | null) => !!s && s.toLowerCase().includes(qLower);
                const visible = searching
                  ? classNoteSnippets.filter((s) =>
                      contains(s.snippet_text) || contains(s.source_block) || contains(s.class_name) || contains(s.section_header))
                  : classNoteSnippets;
                return (
                  <>
              {classNoteSnippets.length > 0 && (
                <div className="flex items-center gap-2 pt-1">
                  <div className="relative flex-1 max-w-md">
                    <input
                      type="search"
                      value={classNoteQuery}
                      onChange={(e) => setClassNoteQuery(e.target.value)}
                      onKeyDown={(e) => { if (e.key === 'Escape') setClassNoteQuery(''); }}
                      placeholder="Search class notes..."
                      className="w-full text-sm pl-3 pr-8 py-1.5 border border-teal-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-teal-300 focus:border-teal-300 bg-white [&::-webkit-search-cancel-button]:hidden"
                    />
                    {classNoteQuery && (
                      <button
                        type="button"
                        onClick={() => setClassNoteQuery('')}
                        className="absolute right-2 top-1/2 -translate-y-1/2 p-0.5 text-teal-500 hover:text-teal-800 rounded"
                        title="Clear search"
                        aria-label="Clear search"
                      >
                        <XMarkIcon className="w-4 h-4" />
                      </button>
                    )}
                  </div>
                  {searching && (
                    <span className="text-xs text-teal-700 whitespace-nowrap">
                      {visible.length} of {classNoteSnippets.length} notes
                    </span>
                  )}
                </div>
              )}
              {searching && visible.length === 0 && (
                <p className="text-sm text-gray-400 italic">No class notes match &quot;{q}&quot;.</p>
              )}
              {visible.map((snippet) => (
                <div key={snippet.id} className="border border-teal-200 rounded-lg px-4 py-3 bg-teal-50/50">
                  <p className="text-sm text-gray-800">
                    {searching ? highlightHerbName(snippet.snippet_text, [q], 1) : snippet.snippet_text}
                  </p>
                  <div className="flex flex-wrap items-center gap-2 mt-1.5">
                    <a
                      href="https://1drv.ms/f/c/2C944FF46704ED09/IgDp6eLOYY2nSqOl4q-5M-MjAXgrqOPXRbJsZZFM8nCRBeA?e=YPDjNw"
                      target="_blank"
                      rel="noopener noreferrer"
                      className="text-xs text-teal-700 font-medium hover:text-teal-900 hover:underline"
                      onClick={(e) => e.stopPropagation()}
                    >
                      {snippet.class_name}
                    </a>
                    {snippet.section_header && (
                      <>
                        <span className="text-xs text-teal-300">·</span>
                        <span className="text-xs text-teal-600">{snippet.section_header}</span>
                      </>
                    )}
                    <span className={`ml-auto text-[10px] px-1.5 py-0.5 rounded-full border font-semibold ${
                      snippet.note_type === 'personal'
                        ? 'bg-purple-50 border-purple-200 text-purple-700'
                        : 'bg-sky-50 border-sky-200 text-sky-700'
                    }`}>
                      {snippet.note_type === 'personal' ? 'personal' : 'generated'}
                    </span>
                  </div>
                  {snippet.source_block && (
                    <details
                      // re-mount per query so a matching reference auto-opens and others close
                      key={searching ? `q:${qLower}` : 'all'}
                      open={searching && contains(snippet.source_block) ? true : undefined}
                      className="mt-2"
                    >
                      <summary className="text-xs text-teal-500 cursor-pointer select-none hover:text-teal-700">
                        View in context
                      </summary>
                      <blockquote className="mt-1.5 pl-3 border-l-2 border-teal-300 text-xs text-gray-600 whitespace-pre-wrap font-mono leading-relaxed">
                        {searching
                          ? highlightHerbName(snippet.source_block, [q], 1)
                          : highlightHerbName(snippet.source_block, [
                              herb.common_name,
                              herb.latin_name,
                              herb.latin_name.split(' ')[0],
                              ...(herb.synonyms ?? []),
                            ])}
                      </blockquote>
                    </details>
                  )}
                </div>
              ))}
                  </>
                );
              })()}
            </div>
          )}
        </div>
      )}

      {/* Appears in Flowcharts */}
      {flowchartRefs.length > 0 && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.flowcharts = el; }}>
          <SectionHeader title="Appears in Flowcharts" open={sectionsOpen.flowcharts} onToggle={() => toggleSection('flowcharts')} />
          {sectionsOpen.flowcharts && (
            <div className="pl-4 border-l-2 border-green-100 space-y-4">
              {[...new Set(flowchartRefs.map((r) => r.slug))].map((slug) => {
                const refs = flowchartRefs.filter((r) => r.slug === slug);
                return (
                  <div key={slug}>
                    <div className="text-sm font-semibold text-gray-700 mb-1.5">{refs[0].flowchartTitle}</div>
                    <div className="space-y-1.5">
                      {refs.map((r) => (
                        <button
                          key={r.nodeKey}
                          type="button"
                          onClick={() => onFlowchartNodeClick?.(r.slug, r.nodeKey)}
                          className={`w-full text-left rounded-lg border px-3 py-2 hover:ring-2 hover:ring-green-500 transition-all ${FAMILY_STYLES[r.family].card}`}
                        >
                          <div className="flex items-center gap-2">
                            <span className={`w-2.5 h-2.5 rounded-full shrink-0 ${FAMILY_STYLES[r.family].dot}`} />
                            <span className="text-sm font-semibold">{r.nodeTitle}</span>
                            {r.sectionLabel && <span className="text-xs opacity-60">{r.sectionLabel}</span>}
                          </div>
                          {r.note && <div className="text-xs opacity-80 mt-0.5 ml-[18px]">{r.note}</div>}
                        </button>
                      ))}
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      )}

      {/* Constituent Profile Markers */}
      {profiles.length > 0 && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.constituentProfile = el; }}>
          <SectionHeader title="Constituent Profile Markers" open={sectionsOpen.constituentProfile} onToggle={() => toggleSection('constituentProfile')} />
          {sectionsOpen.constituentProfile && (
            <div>
              <div className="flex flex-col gap-2 mb-4">
                {[...profiles]
                  .sort((a, b) => {
                    const SO: Record<string, number> = { Marker: 0, Major: 1, Present: 2, Reported: 3 };
                    const IO: Record<string, number> = { High: 0, Moderate: 1, 'Low-Moderate': 2, 'Low–Moderate': 2, Low: 3 };
                    const s = (SO[a.status ?? ''] ?? 4) - (SO[b.status ?? ''] ?? 4);
                    return s !== 0 ? s : (IO[a.importance ?? ''] ?? 4) - (IO[b.importance ?? ''] ?? 4);
                  })
                  .map((p) => (
                    <div
                      key={p.id}
                      className="flex flex-col px-3 py-1.5 rounded-lg border bg-amber-50 border-amber-300 cursor-default select-none"
                    >
                      <span className="text-base font-semibold text-amber-900">{p.constituent}</span>
                      <div className="flex flex-col sm:flex-row sm:flex-wrap sm:items-center gap-1 sm:gap-1.5 mt-0.5">
                        {(p.class || p.subclass) && (
                          <div className="flex items-center gap-1.5">
                            {p.class && <span className="text-xs text-gray-500">{p.class}</span>}
                            {p.class && p.subclass && <span className="text-xs text-gray-400">›</span>}
                            {p.subclass && <span className="text-xs text-amber-700 font-medium">{p.subclass}</span>}
                          </div>
                        )}
                        {(p.status || p.importance) && (
                          <div className="flex flex-wrap items-center gap-1.5">
                            {p.status && (
                              <span className={`text-xs px-1.5 py-0.5 rounded-full border font-medium ${statusBadgeColor(p.status)}`}>
                                {p.status}
                              </span>
                            )}
                            {p.importance && (
                              <span className={`text-xs px-1.5 py-0.5 rounded-full border font-medium ${importanceBadgeColor(p.importance)}`}>
                                {p.importance}
                              </span>
                            )}
                          </div>
                        )}
                      </div>
                      {p.notes && (
                        <p className="text-xs text-gray-600 italic mt-1 leading-snug">{p.notes}</p>
                      )}
                    </div>
                  ))}
              </div>

              {/* Editorial note(s) */}
              {(() => {
                const notes = [...new Set(
                  profiles.map((p) => p.editorial_note?.trim()).filter(Boolean) as string[]
                )];
                if (notes.length === 0) return null;
                return (
                  <div className="mb-4 space-y-2">
                    {notes.map((note, i) => (
                      <p key={i} className="text-sm italic text-amber-800 bg-amber-50 border border-amber-200 rounded-lg px-3 py-2">
                        {note}
                      </p>
                    ))}
                  </div>
                );
              })()}

              {/* Alternates */}
              {computedAlternates.length > 0 && (
                <div>
                  <button
                    onClick={() => setAlternatesOpen((o) => !o)}
                    className="flex items-center gap-2 text-sm font-semibold text-gray-600 hover:text-amber-700 transition-colors"
                  >
                    <svg
                      className={`w-4 h-4 transition-transform ${alternatesOpen ? '' : '-rotate-90'}`}
                      fill="none" stroke="currentColor" viewBox="0 0 24 24"
                    >
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                    </svg>
                    <span className="hidden sm:inline">Ranked Alternates Based on Markers ({computedAlternates.length})</span>
                    <span className="sm:hidden">Ranked Alternates ({computedAlternates.length})</span>
                  </button>
                  {alternatesOpen && (
                    <div className="mt-3 space-y-2">
                      {computedAlternates.map(({ herb: altHerb, similarity, exactConstituents, sharedSubclasses, sharedClasses }) => {
                        if (!altHerb) return null;
                        const simColor = similarity >= 50
                          ? 'bg-emerald-100 text-emerald-700 border-emerald-300'
                          : similarity >= 25
                          ? 'bg-amber-100 text-amber-700 border-amber-300'
                          : 'bg-gray-100 text-gray-500 border-gray-200';
                        return (
                          <button
                            key={altHerb.id}
                            onClick={() => onNavigateToHerb?.(altHerb.id)}
                            className={`w-full text-left border rounded-lg px-4 py-2.5 transition-all hover:shadow-md hover:scale-[1.005] ${
                              altHerb.temperature === 'warming' ? 'bg-amber-50 border-amber-200 hover:bg-amber-100' :
                              altHerb.temperature === 'cooling' ? 'bg-sky-50 border-sky-200 hover:bg-sky-100' :
                              'bg-gray-50 border-gray-200 hover:bg-gray-100'
                            }`}
                          >
                            <div className="flex items-center justify-between gap-2 mb-1.5">
                              <div>
                                <span className="font-medium text-gray-900 text-sm">{altHerb.common_name}{altHerb.plant_part ? ` (${altHerb.plant_part})` : ''}</span>
                                <span className="text-xs italic text-gray-500 ml-2">{altHerb.latin_name}</span>
                              </div>
                              <div className="flex items-center gap-1.5 shrink-0">
                                <span className={`text-xs px-2 py-0.5 rounded-full border font-semibold ${simColor}`}>
                                  {similarity}%
                                </span>
                              </div>
                            </div>
                            <div className="flex flex-wrap gap-1">
                              {exactConstituents.map((name) => (
                                <span key={name} className="text-xs px-1.5 py-0.5 rounded border bg-amber-50 text-amber-800 border-amber-300">
                                  {name}
                                </span>
                              ))}
                              {sharedSubclasses.map((sub) => (
                                <span key={sub} className="text-xs px-1.5 py-0.5 rounded border bg-yellow-50 text-yellow-700 border-yellow-300 italic">
                                  {sub}
                                </span>
                              ))}
                              {exactConstituents.length === 0 && sharedSubclasses.length === 0 && sharedClasses.map((cls) => (
                                <span key={cls} className="text-xs px-1.5 py-0.5 rounded border bg-gray-50 text-gray-500 border-gray-200 italic">
                                  {cls}
                                </span>
                              ))}
                            </div>
                          </button>
                        );
                      })}
                    </div>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* General Constituents */}
      {((herb.herb_constituents?.length ?? 0) > 0 || herb.herb_menstruum) && (
        <div className="mb-6" ref={(el) => { sectionRefs.current.constituents = el; }}>
          <SectionHeader title="General Constituents" open={sectionsOpen.constituents} onToggle={() => toggleSection('constituents')} />
          {sectionsOpen.constituents && (
            <div>
              <div className="flex flex-wrap gap-2 mb-4">
                {(herb.herb_constituents ?? []).slice()
                  .sort((a, b) => {
                    const w = LEVEL_WEIGHT[a.concentration_level] - LEVEL_WEIGHT[b.concentration_level];
                    return w !== 0 ? -w : a.sort_order - b.sort_order;
                  })
                  .map((hc) => {
                    const refs = constituentIndex.get(hc.constituent_id) ?? [];
                    const otherHerbCount = refs.filter(
                      (r) => r.herb_id !== herb.id && r.concentration_level !== 'trace'
                    ).length;
                    return (
                      <div
                        key={hc.constituent_id}
                        className="relative cursor-pointer"
                        onMouseEnter={(e) => handlePillMouseEnter(hc.constituent_id, e)}
                        onMouseLeave={handlePillMouseLeave}
                        onClick={(e) => handlePillClick(hc.constituent_id, e)}
                      >
                        <span className={`inline-flex items-center gap-1 px-3 py-1 rounded-full text-xs font-medium border cursor-default select-none ${LEVEL_COLOR[hc.concentration_level as ConcentrationLevel]}`}>
                          {hc.constituents.name}
                          {hc.needs_review && <span title="Data needs review" className="opacity-60">*</span>}
                          {otherHerbCount > 0 && <span className="opacity-50 text-[10px]">({otherHerbCount})</span>}
                        </span>
                      </div>
                    );
                  })}
              </div>
              {herb.herb_menstruum && (
                <div className="bg-gray-50 border border-gray-200 rounded-lg p-4">
                  <div className="flex items-center gap-1.5 mb-2">
                    <p className="text-xs font-semibold text-gray-400 uppercase tracking-widest">Best Menstruum</p>
                    <span className="relative group cursor-help">
                      <span className="w-3.5 h-3.5 rounded-full bg-gray-300 hover:bg-gray-400 text-gray-600 text-[9px] font-bold flex items-center justify-center leading-none transition-colors select-none">i</span>
                      <div className="absolute left-1/2 -translate-x-1/2 bottom-full mb-2 w-64 bg-gray-900 text-white text-xs rounded-lg p-3 shadow-xl pointer-events-none opacity-0 group-hover:opacity-100 transition-opacity z-50 text-left normal-case tracking-normal font-normal">
                        <p className="font-semibold mb-2 text-gray-200">Constituent Solubility</p>
                        <ul className="space-y-1 text-gray-300">
                          <li><span className="text-white font-medium">Mucilage</span> - cold water only; alcohol destroys it</li>
                          <li><span className="text-white font-medium">Polysaccharides</span> - hot water or very dilute alcohol</li>
                          <li><span className="text-white font-medium">Tannins</span> - water or low alcohol + 5-10% glycerin</li>
                          <li><span className="text-white font-medium">Volatile oils</span> - glycerite preserves best; degrade in alcohol over time</li>
                          <li><span className="text-white font-medium">Resins</span> - high alcohol (70-90%) only; not water-soluble</li>
                          <li><span className="text-white font-medium">Alkaloids</span> - min 45% alcohol + 5-10% vinegar</li>
                          <li><span className="text-white font-medium">Saponins</span> - typically water-soluble</li>
                          <li><span className="text-white font-medium">Flavonoids / Glycosides</span> - water and alcohol</li>
                        </ul>
                        <div className="absolute left-1/2 -translate-x-1/2 top-full w-0 h-0 border-l-[5px] border-r-[5px] border-t-[5px] border-l-transparent border-r-transparent border-t-gray-900" />
                      </div>
                    </span>
                  </div>
                  <div className="flex flex-wrap gap-2 mb-2">
                    {menstruumBadges(herb.herb_menstruum).map((b) => (
                      <span key={b.label} className={`px-3 py-1 rounded-full text-xs font-medium border ${b.color}`}>
                        {b.label}
                      </span>
                    ))}
                    {herbHasExtractableAlkaloids && (
                      <span className="px-3 py-1 rounded-full text-xs font-medium border bg-amber-50 text-amber-800 border-amber-300">
                        + 5–10% vinegar
                      </span>
                    )}
                  </div>
                  {herb.herb_menstruum.notes && (
                    <p className="text-xs text-gray-600 mt-1 italic">{herb.herb_menstruum.notes}</p>
                  )}
                  {herb.herb_menstruum.powder_effective && (
                    <p className="text-xs text-yellow-700 mt-2 italic">
                      Powder effective - {powderEffectiveReason(herb.herb_constituents)} work better ingested whole than extracted into a menstruum.
                    </p>
                  )}
                  {herb.herb_menstruum.oil_effective && (
                    <p className="text-xs text-orange-700 mt-2 italic">
                      Oil effective - key constituents are lipophilic and extract well into a fixed oil (infused or cold-pressed).
                    </p>
                  )}
                  {herbHasExtractableAlkaloids && (
                    <p className="text-xs text-amber-700 mt-2 italic">
                      Alkaloids present - adding 5–10% apple cider vinegar improves their extraction.
                    </p>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* Disorders */}
      {((herb.disorder_action_herbs?.length ?? 0) > 0 ||
        (herb.disorder_specific_remedies?.length ?? 0) > 0 ||
        (herb.disorder_formulary_herbs?.length ?? 0) > 0) && (
        <div ref={(el) => { sectionRefs.current.disorders = el; }}>
          <SectionHeader title="Used for Disorders" open={sectionsOpen.disorders} onToggle={() => toggleSection('disorders')} />
          {sectionsOpen.disorders && (
            <ul className="pl-4 border-l-2 border-blue-100 space-y-3">
              {(() => {
                const disorderMap = new Map<number, {
                  disorder: Disorder & { body_systems: BodySystem };
                  actions: PrimaryAction[];
                  specificRemedy?: string;
                  ppRemedy?: string;
                  formulary?: { tiers: number[]; mention: boolean; source: NonNullable<HerbData['disorder_formulary_herbs']>[number]['sources'] };
                }>();
                herb.disorder_action_herbs?.forEach((item) => {
                  if (!disorderMap.has(item.disorders.id)) {
                    disorderMap.set(item.disorders.id, { disorder: item.disorders, actions: [] });
                  }
                  disorderMap.get(item.disorders.id)!.actions.push(item.primary_actions);
                });
                herb.disorder_specific_remedies?.forEach((item) => {
                  if (!disorderMap.has(item.disorders.id)) {
                    disorderMap.set(item.disorders.id, { disorder: item.disorders, actions: [] });
                  }
                  const entry = disorderMap.get(item.disorders.id)!;
                  if (item.source_id === 1) {
                    entry.ppRemedy = item.description;
                  } else {
                    entry.specificRemedy = item.description;
                  }
                });
                herb.disorder_formulary_herbs?.forEach((item) => {
                  if (!disorderMap.has(item.disorders.id)) {
                    disorderMap.set(item.disorders.id, { disorder: item.disorders, actions: [] });
                  }
                  disorderMap.get(item.disorders.id)!.formulary = { tiers: item.tiers, mention: item.is_mention, source: item.sources };
                });
                // Disorders in the same body system that only share an identical P&P note collapse into one line
                const sorted = Array.from(disorderMap.values()).sort((a, b) => a.disorder.name.localeCompare(b.disorder.name));
                const groups = new Map<string, typeof sorted>();
                for (const item of sorted) {
                  const key = !item.specificRemedy && item.actions.length === 0 && item.ppRemedy && !item.formulary
                    ? `pp:${item.disorder.body_systems.id}:${item.ppRemedy.trim()}`
                    : `d:${item.disorder.id}`;
                  const list = groups.get(key) ?? [];
                  list.push(item);
                  groups.set(key, list);
                }
                return [...groups.entries()].map(([key, items]) => {
                  const first = items[0];
                  const sys = first.disorder.body_systems;
                  const actions = [...new Map(first.actions.map((a) => [a.id, a])).values()].sort((a, b) => a.name.localeCompare(b.name));
                  return (
                    <li key={key} className="text-sm leading-snug">
                      <div className="flex flex-wrap items-baseline gap-x-1.5 gap-y-0.5">
                        <span>
                          {items.map((item, i) => (
                            <Fragment key={item.disorder.id}>
                              {i > 0 && <span className="text-gray-400">, </span>}
                              <button
                                onClick={() => onDisorderClick?.(item.disorder.id, sys.id)}
                                className="font-semibold text-blue-700 hover:text-blue-900 hover:underline underline-offset-2"
                              >{item.disorder.name}</button>
                            </Fragment>
                          ))}
                        </span>
                        <span className="text-gray-600">
                          for the{' '}
                          {onSystemClick ? (
                            <button
                              onClick={() => onSystemClick(sys.id)}
                              className="text-gray-700 underline decoration-dotted decoration-gray-400 underline-offset-2 hover:text-green-700 hover:decoration-solid hover:decoration-green-600"
                            >{formatSystemName(sys.name)}</button>
                          ) : formatSystemName(sys.name)}{' '}
                          system
                        </span>
                        {actions.length > 0 && (
                          <span className="text-gray-500">
                            as{' '}
                            {actions.map((a, i) => (
                              <Fragment key={a.id}>
                                {i > 0 && (i === actions.length - 1 ? (actions.length > 2 ? ', and ' : ' and ') : ', ')}
                                <button
                                  onClick={() => onActionClick?.(a.id)}
                                  className="text-green-700 hover:text-green-900 hover:underline underline-offset-2"
                                >{a.name.toLowerCase()}</button>
                              </Fragment>
                            ))}
                          </span>
                        )}
                      </div>
                      {first.specificRemedy && (
                        <p className="text-xs text-gray-500 mt-0.5 pl-4">
                          <span className="font-semibold text-green-700">Specific remedy: </span>
                          {first.specificRemedy}
                        </p>
                      )}
                      {first.ppRemedy && (
                        <p className="text-xs text-gray-500 mt-0.5 pl-4 flex items-baseline gap-1.5">
                          <PPBadge className="shrink-0 self-center" />
                          <span>{first.ppRemedy}</span>
                        </p>
                      )}
                      {first.formulary && (
                        <p className="text-xs text-gray-500 mt-0.5 pl-4 flex items-baseline gap-1.5">
                          <SourceBadge source={first.formulary.source} className="shrink-0 self-center" />
                          <span>
                            {first.formulary.tiers.length > 0
                              ? first.formulary.tiers.map((t) => ['', 'Tier 1 tonic', 'Tier 2 specific', 'Tier 3 corollary', 'Tier 4 vehicle'][t]).join(', ')
                              : first.formulary.mention ? 'Named in the text (no tier given)' : 'Described (no tier given)'}
                          </span>
                        </p>
                      )}
                    </li>
                  );
                });
              })()}
            </ul>
          )}
        </div>
      )}

      {/* Pairings (Dui Yao + Western Herb Pairs) */}
      {(duiYaoPairs.length > 0 || duiYaoLoading || herbPairs.length > 0 || herbPairsLoading) && (
        <div className="mt-6" ref={(el) => { sectionRefs.current.pairings = el; }}>
          <SectionHeader title="Pairings" open={sectionsOpen.pairings} onToggle={() => toggleSection('pairings')} />
          {sectionsOpen.pairings && (
            <div className="space-y-6">
              {/* Dui Yao */}
              {(duiYaoPairs.length > 0 || duiYaoLoading) && (
                <div>
                  <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-3 px-1">Dui Yao</p>
                  {duiYaoLoading ? (
                    <p className="text-gray-400 text-sm italic">Loading pairings…</p>
                  ) : (
                    <div className="space-y-4">
                      {duiYaoPairs.map((pair) => {
                        const partner = pair.herb1_id === herb.id ? pair.herb2 : pair.herb1;
                        const myProps = pair.dui_yao_herb_properties
                          .filter((p) => p.herb_id === herb.id)
                          .sort((a, b) => a.sort_order - b.sort_order);
                        const partnerProps = pair.dui_yao_herb_properties
                          .filter((p) => p.herb_id === partner.id)
                          .sort((a, b) => a.sort_order - b.sort_order);
                        const indications = [...pair.dui_yao_indications].sort((a, b) => a.sort_order - b.sort_order);
                        return (
                          <div key={pair.id} className="border border-gray-200 rounded-lg overflow-hidden">
                            <div className="bg-gray-50 px-4 py-2.5 flex items-start justify-between gap-2">
                              <button
                                onClick={() => onNavigateToHerb?.(partner.id)}
                                className="text-left group"
                              >
                                <div className="font-semibold text-sm text-green-700 group-hover:text-green-900 group-hover:underline transition-colors">
                                  Paired with: {partner.common_name}
                                  {partner.pinyin_name && (
                                    <span className="ml-1.5 font-normal text-gray-500 group-hover:text-gray-700">({partner.pinyin_name})</span>
                                  )}
                                </div>
                                <div className="text-xs italic text-gray-500">{partner.latin_name}</div>
                              </button>
                              {pair.book_page && (
                                <span className="shrink-0 text-xs text-gray-400 mt-0.5">p. {pair.book_page}</span>
                              )}
                            </div>
                            {(myProps.length > 0 || partnerProps.length > 0) && (
                              <div className="grid grid-cols-2 gap-3 px-4 py-3 border-t border-gray-100">
                                {myProps.length > 0 && (
                                  <div>
                                    <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1">{herb.common_name}</p>
                                    <ul className="space-y-0.5">
                                      {myProps.map((prop, i) => (
                                        <li key={i} className="text-xs text-gray-700 flex gap-1.5">
                                          <span className="text-gray-400 shrink-0">•</span>{prop.property}
                                        </li>
                                      ))}
                                    </ul>
                                  </div>
                                )}
                                {partnerProps.length > 0 && (
                                  <div>
                                    <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1">{partner.common_name}</p>
                                    <ul className="space-y-0.5">
                                      {partnerProps.map((prop, i) => (
                                        <li key={i} className="text-xs text-gray-700 flex gap-1.5">
                                          <span className="text-gray-400 shrink-0">•</span>{prop.property}
                                        </li>
                                      ))}
                                    </ul>
                                  </div>
                                )}
                              </div>
                            )}
                            {pair.combined_summary && (
                              <div className="px-4 py-3 border-t border-gray-100">
                                <p className="text-sm text-gray-700 leading-relaxed">{pair.combined_summary}</p>
                              </div>
                            )}
                            {indications.length > 0 && (
                              <div className="px-4 py-3 border-t border-gray-100">
                                <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1.5">Indications</p>
                                <ol className="space-y-0.5 list-decimal list-inside">
                                  {indications.map((ind, i) => (
                                    <li key={i} className="text-xs text-gray-700">{ind.indication}</li>
                                  ))}
                                </ol>
                              </div>
                            )}
                          </div>
                        );
                      })}
                    </div>
                  )}
                </div>
              )}
              {/* Western Herb Pairs */}
              {(herbPairs.length > 0 || herbPairsLoading) && (
                <div className={duiYaoPairs.length > 0 ? 'border-t border-gray-100 pt-6' : ''}>
                  <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-3 px-1">Western Pairs</p>
                  {herbPairsLoading ? (
                    <p className="text-gray-400 text-sm italic">Loading pairings…</p>
                  ) : (
                    <div className="space-y-4">
                      {herbPairs.map((pair) => {
                        const partner = pair.herb1_id === herb.id ? pair.herb2 : pair.herb1;
                        const myProps = pair.herb_pair_herb_properties
                          .filter((p) => p.herb_id === herb.id)
                          .sort((a, b) => a.sort_order - b.sort_order);
                        const partnerProps = pair.herb_pair_herb_properties
                          .filter((p) => p.herb_id === partner.id)
                          .sort((a, b) => a.sort_order - b.sort_order);
                        const indications = [...pair.herb_pair_indications].sort((a, b) => a.sort_order - b.sort_order);
                        return (
                          <div key={pair.id} className="border border-amber-200 rounded-lg overflow-hidden">
                            <div className="bg-amber-50 px-4 py-2.5 flex items-start justify-between gap-2">
                              <button onClick={() => onNavigateToHerb?.(partner.id)} className="text-left group">
                                <div className="font-semibold text-sm text-amber-800 group-hover:text-amber-950 group-hover:underline transition-colors">
                                  Paired with: {partner.common_name}
                                </div>
                                <div className="text-xs italic text-gray-500">{partner.latin_name}</div>
                              </button>
                              <span className="shrink-0 text-[10px] text-amber-600 mt-0.5 text-right leading-tight max-w-[140px]">{pair.source}</span>
                            </div>
                            {(myProps.length > 0 || partnerProps.length > 0) && (
                              <div className="grid grid-cols-2 gap-3 px-4 py-3 border-t border-amber-100">
                                {myProps.length > 0 && (
                                  <div>
                                    <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1">{herb.common_name}</p>
                                    <ul className="space-y-0.5">
                                      {myProps.map((prop, i) => (
                                        <li key={i} className="text-xs text-gray-700 flex gap-1.5">
                                          <span className="text-gray-400 shrink-0">•</span>{prop.property}
                                        </li>
                                      ))}
                                    </ul>
                                  </div>
                                )}
                                {partnerProps.length > 0 && (
                                  <div>
                                    <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1">{partner.common_name}</p>
                                    <ul className="space-y-0.5">
                                      {partnerProps.map((prop, i) => (
                                        <li key={i} className="text-xs text-gray-700 flex gap-1.5">
                                          <span className="text-gray-400 shrink-0">•</span>{prop.property}
                                        </li>
                                      ))}
                                    </ul>
                                  </div>
                                )}
                              </div>
                            )}
                            {pair.combined_summary && (
                              <div className="px-4 py-3 border-t border-amber-100">
                                <p className="text-sm text-gray-700 leading-relaxed">{pair.combined_summary}</p>
                              </div>
                            )}
                            {indications.length > 0 && (
                              <div className="px-4 py-3 border-t border-amber-100">
                                <p className="text-[10px] font-semibold text-gray-400 uppercase tracking-widest mb-1.5">Indications</p>
                                <ol className="space-y-0.5 list-decimal list-inside">
                                  {indications.map((ind, i) => (
                                    <li key={i} className="text-xs text-gray-700">{ind.indication}</li>
                                  ))}
                                </ol>
                              </div>
                            )}
                          </div>
                        );
                      })}
                    </div>
                  )}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* Michael Moore (Herbal Materia Medica 5.0 + Herbal Tinctures in Clinical Practice 3.0) */}
      {(MM_MATERIA_MEDICA[herb.id] || MM_HERBAL_TINCTURES[herb.id]) && (() => {
        const pregnancyBadge = (label: string) => (
          <div className="flex items-center gap-1.5 px-3 py-1.5 bg-amber-50 border border-amber-200 rounded-lg w-fit">
            <svg className="w-3.5 h-3.5 text-amber-600 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
            </svg>
            <span className="text-xs font-semibold text-amber-800">{label}</span>
          </div>
        );

        // Herbal Materia Medica 5.0
        const mmBlock = (() => {
          const rawText = MM_MATERIA_MEDICA[herb.id];
          if (!rawText) return null;
          const isPregnancyContraindicated = rawText.startsWith('*');
          const lines = rawText.split('\n');
          const header = lines[0].replace(/^\*/, '').trim();
          const bodyLines = lines.slice(1);
          const statusLine = bodyLines.find((l) => l.trim().startsWith('STATUS'));
          const statusCode = statusLine ? statusLine.replace(/.*STATUS\s*:\s*/, '').trim() : null;
          const bodyText = bodyLines
            .filter((l) => !l.trim().startsWith('STATUS'))
            .join('\n')
            .trim();
          const STATUS_LABELS: Record<string, string> = {
            'W': 'Wildcrafted', 'C': 'Cultivated', 'A': 'Abundant',
            'LA': 'Limited', 'Rare': 'Rare', 'E': 'Endangered', 'U': 'Unknown',
          };
          const statusParts = statusCode
            ? statusCode.split('/').map((s) => STATUS_LABELS[s.trim()] ?? s.trim())
            : [];
          return (
            <div className="space-y-3">
              <h4 className="text-xs font-semibold text-gray-500 uppercase tracking-widest">Herbal Materia Medica</h4>
              {isPregnancyContraindicated && pregnancyBadge('Avoid in pregnancy')}
              <p className="text-xs text-gray-400 italic">{header}</p>
              <pre className="text-sm text-gray-700 whitespace-pre-wrap font-sans leading-relaxed">{bodyText}</pre>
              {statusParts.length > 0 && (
                <div className="flex items-center gap-2 flex-wrap pt-1">
                  <span className="text-xs font-semibold text-gray-400 uppercase tracking-widest">Ecological status</span>
                  {statusParts.map((part) => (
                    <span key={part} className="text-xs px-2 py-0.5 rounded-full bg-green-50 border border-green-200 text-green-800 font-medium">
                      {part}
                    </span>
                  ))}
                </div>
              )}
              <p className="text-xs text-gray-400 pt-1">
                Source: <span className="italic">Herbal Materia Medica 5.0</span> © Michael Moore (1995)
              </p>
            </div>
          );
        })();

        // Herbal Tinctures in Clinical Practice 3.0
        const tinctBlock = (() => {
          const rawText = MM_HERBAL_TINCTURES[herb.id];
          if (!rawText) return null;
          const isPregnancyCaution = rawText.startsWith('*');
          const lines = rawText.split('\n');
          const header = lines[0].replace(/^\*/, '').trim();
          const bodyLines = lines.slice(1);
          const contraIdx = bodyLines.findIndex((l) => /^\s*CONTRA\s*:/.test(l));
          const mainText = (contraIdx >= 0 ? bodyLines.slice(0, contraIdx) : bodyLines).join('\n').trim();
          const contraText = contraIdx >= 0
            ? bodyLines.slice(contraIdx).join('\n').replace(/^\s*CONTRA\s*:\s*/, '').trim()
            : null;
          return (
            <div className="space-y-3">
              <h4 className="text-xs font-semibold text-gray-500 uppercase tracking-widest">Herbal Tinctures in Clinical Practice</h4>
              {isPregnancyCaution && pregnancyBadge('Some degree of risk in pregnancy')}
              <p className="text-xs text-gray-400 italic">{header}</p>
              <pre className="text-sm text-gray-700 whitespace-pre-wrap font-sans leading-relaxed">{mainText}</pre>
              {contraText && (
                <div className="px-3 py-2 bg-rose-50 border border-rose-200 rounded-lg">
                  <span className="text-xs font-semibold text-rose-700 uppercase tracking-widest">Contraindications</span>
                  <pre className="text-sm text-rose-900 whitespace-pre-wrap font-sans leading-relaxed mt-1">{contraText}</pre>
                </div>
              )}
              <p className="text-xs text-gray-400 pt-1">
                Source: <span className="italic">Herbal Tinctures in Clinical Practice 3.0</span> © Michael Moore (1996)
              </p>
            </div>
          );
        })();

        return (
          <div className="mt-6" ref={(el) => { sectionRefs.current.mmMateriaMedica = el; }}>
            <SectionHeader title="Michael Moore" open={sectionsOpen.mmMateriaMedica} onToggle={() => toggleSection('mmMateriaMedica')} />
            {sectionsOpen.mmMateriaMedica && (
              <div className="pl-4 border-l-2 border-green-100 space-y-6">
                {mmBlock}
                {mmBlock && tinctBlock && <hr className="border-gray-100" />}
                {tinctBlock}
              </div>
            )}
          </div>
        );
      })()}

      {/* Drug Interactions */}
      {(CONTRAINDICATIONS[herb.id] || (herb.herb_drug_interactions?.length ?? 0) > 0) && (
        <div className="mt-6" ref={(el) => { sectionRefs.current.contraindications = el; }}>
          <SectionHeader title={`Drug Interactions · ${herb.common_name}`} open={sectionsOpen.contraindications} onToggle={() => toggleSection('contraindications')} />
          {sectionsOpen.contraindications && (
            <div className="pl-4 border-l-2 border-red-100 flex flex-col gap-3">
              {/* Stockley's block */}
              {CONTRAINDICATIONS[herb.id] && (
                <button
                  onClick={() => setContraindicationsOpen(true)}
                  className="flex items-center gap-3 w-full text-left border border-red-200 rounded-lg px-4 py-3 bg-red-50 hover:bg-red-100 hover:border-red-300 transition-all group"
                >
                  <svg className="w-5 h-5 text-red-500 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
                  </svg>
                  <div>
                    <p className="text-sm font-semibold text-red-800">View Drug Interactions</p>
                    <p className="text-xs text-red-600 mt-0.5">
                      {CONTRAINDICATIONS[herb.id]} page{CONTRAINDICATIONS[herb.id] === 1 ? '' : 's'} · Stockley&rsquo;s Herbal Medicines Interactions
                    </p>
                  </div>
                  <svg className="w-4 h-4 text-red-400 ml-auto group-hover:text-red-600 transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                  </svg>
                </button>
              )}
              {/* Web source blocks */}
              {(() => {
                const interactions = herb.herb_drug_interactions ?? [];
                if (interactions.length === 0) return null;
                const bySource = new Map<number, { source: DrugInteraction['sources']; items: DrugInteraction[] }>();
                for (const di of interactions) {
                  if (!bySource.has(di.sources.id)) bySource.set(di.sources.id, { source: di.sources, items: [] });
                  bySource.get(di.sources.id)!.items.push(di);
                }
                return Array.from(bySource.values()).map(({ source, items }) => {
                  const isExpanded = expandedDrugSources.has(source.id);
                  const toggle = () => setExpandedDrugSources(prev => {
                    const next = new Set(prev);
                    isExpanded ? next.delete(source.id) : next.add(source.id);
                    return next;
                  });
                  return (
                    <div key={source.id}>
                      <button
                        onClick={toggle}
                        className="flex items-center gap-3 w-full text-left border border-red-200 rounded-lg px-4 py-3 bg-red-50 hover:bg-red-100 hover:border-red-300 transition-all group"
                      >
                        <svg className="w-5 h-5 text-red-500 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
                        </svg>
                        <div>
                          <p className="text-sm font-semibold text-red-800">Drug Interactions</p>
                          <p className="text-xs text-red-600 mt-0.5 flex items-center gap-1">
                            <span>{items.length} interaction{items.length === 1 ? '' : 's'} · {source.display_name}</span>
                            {source.url && (
                              <a
                                href={source.url}
                                target="_blank"
                                rel="noopener noreferrer"
                                onClick={e => e.stopPropagation()}
                                className="ml-1 px-1.5 py-0.5 rounded bg-red-200 text-red-800 font-semibold hover:bg-red-300 transition-colors text-xs"
                              >Ref</a>
                            )}
                          </p>
                        </div>
                        <svg className={`w-4 h-4 text-red-400 ml-auto transition-transform group-hover:text-red-600 ${isExpanded ? 'rotate-90' : ''}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                        </svg>
                      </button>
                      {isExpanded && (
                        <div className="mt-1 border border-red-100 rounded-lg bg-white divide-y divide-red-50 overflow-hidden">
                          {items.map(item => (
                            <div key={item.id} className="px-4 py-3">
                              <p className="text-xs font-semibold text-red-700 uppercase tracking-wide mb-1">{item.drug_or_class}</p>
                              <p className="text-sm text-gray-700">{item.interaction_text}</p>
                            </div>
                          ))}
                        </div>
                      )}
                    </div>
                  );
                });
              })()}
            </div>
          )}
        </div>
      )}

      {/* Contraindications */}
      {herb.contraindications && (
        <div className="mt-6" ref={(el) => { sectionRefs.current.herbContraindications = el; }}>
          <SectionHeader title="Contraindications" open={sectionsOpen.herbContraindications} onToggle={() => toggleSection('herbContraindications')} />
          {sectionsOpen.herbContraindications && (
            <div className="pl-4 border-l-2 border-red-100">
              <div className="border border-red-200 rounded-lg px-4 py-3 bg-red-50">
                <div className="flex items-start gap-3">
                  <svg className="w-5 h-5 text-red-500 shrink-0 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
                  </svg>
                  <div>
                    <p className="text-sm text-red-800">{herb.contraindications}</p>
                    {herb.contraindications_source && (
                      <p className="text-xs text-red-400 mt-1">Source: {herb.contraindications_source}</p>
                    )}
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Recipes */}
      {herbRecipes.length > 0 && (
        <div className="mt-6" ref={(el) => { sectionRefs.current.recipes = el; }}>
          <SectionHeader title="Recipes" open={sectionsOpen.recipes} onToggle={() => toggleSection('recipes')} />
          {sectionsOpen.recipes && (
            <div className="pl-4 border-l-2 border-green-100">
              <div className="flex flex-wrap gap-2">
                {herbRecipes.map((r) => (
                  <button
                    key={r.id}
                    onClick={() => onRecipeClick?.(r.id, r.body_system_id)}
                    className="px-3 py-1.5 rounded-full bg-green-50 text-green-800 text-sm font-medium border border-green-200 hover:bg-green-100 hover:border-green-400 transition-colors flex items-center gap-1.5"
                  >
                    <span>{r.name}</span>
                    <span className="text-xs text-gray-400">{r.quantity}</span>
                  </button>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {/* My Stock */}
      {userInventory?.get(herb.id)?.in_stock && (
        <div className="mt-6" ref={(el) => { sectionRefs.current.stock = el; }}>
          <SectionHeader title="My Stock" open={sectionsOpen.stock} onToggle={() => toggleSection('stock')} />
          {sectionsOpen.stock && (
            <div className="pl-4 border-l-2 border-green-100">
              {userInventory.get(herb.id)!.notes ? (
                <p className="text-sm text-gray-700 whitespace-pre-wrap">{userInventory.get(herb.id)!.notes}</p>
              ) : (
                <p className="text-sm text-gray-400 italic">No notes - add them on the Manage Inventory page.</p>
              )}
            </div>
          )}
        </div>
      )}

      {/* Inferred energetics modal */}
      <InferredEnergeticsModal
        isOpen={inferredEnergeticsOpen}
        onClose={() => setInferredEnergeticsOpen(false)}
        herbName={`${herb.common_name}${herb.plant_part ? ` (${herb.plant_part})` : ''}`}
        temperatureInferred={!!herb.temperature_inferred}
        moistureInferred={!!herb.moisture_inferred}
        herbConstituents={herb.herb_constituents ?? []}
        profiles={profiles}
      />

      {/* Inferred taste modal */}
      {herb.taste_inferred && (
        <InferredTasteModal
          isOpen={inferredTasteOpen}
          onClose={() => setInferredTasteOpen(false)}
          herbName={`${herb.common_name}${herb.plant_part ? ` (${herb.plant_part})` : ''}`}
          herbConstituents={herb.herb_constituents ?? []}
          profiles={profiles}
        />
      )}

      {/* Drug interactions modal */}
      {CONTRAINDICATIONS[herb.id] && (
        <ContraindicationsModal
          isOpen={contraindicationsOpen}
          onClose={() => setContraindicationsOpen(false)}
          herbId={herb.id}
          pageCount={CONTRAINDICATIONS[herb.id]}
          herbName={herb.common_name}
        />
      )}

      {/* Add monograph link modal */}
      {addLinkOpen && (
        <div
          className="fixed inset-0 bg-black/40 z-50 flex items-center justify-center"
          onClick={() => setAddLinkOpen(false)}
        >
          <div
            className="bg-white rounded-lg shadow-xl p-6 w-full max-w-md mx-4"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-lg font-bold text-gray-800 mb-4">Add Monograph Link</h3>
            <input
              type="url"
              value={newLinkUrl}
              onChange={(e) => setNewLinkUrl(e.target.value)}
              onKeyDown={(e) => { if (e.key === 'Enter') handleAddLink(); }}
              placeholder="https://docs.google.com/..."
              className="w-full border border-gray-300 rounded px-3 py-2 text-sm mb-4 focus:outline-none focus:border-green-500"
              autoFocus
            />
            <div className="flex justify-end gap-2">
              <button
                onClick={() => setAddLinkOpen(false)}
                className="px-4 py-2 text-sm text-gray-600 hover:text-gray-800 transition-colors"
              >
                Cancel
              </button>
              <button
                onClick={handleAddLink}
                disabled={!newLinkUrl.trim() || addLinkSaving}
                className="px-4 py-2 text-sm font-bold bg-green-700 text-white rounded hover:bg-green-800 disabled:opacity-50 transition-colors"
              >
                {addLinkSaving ? 'Adding...' : 'Add'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Constituent hover tooltip */}
      {hoveredConstituentId != null && tooltipPos != null && tooltipHerbs.length > 0 && (() => {
        const con = herb.herb_constituents?.find((c) => c.constituent_id === hoveredConstituentId);
        return (
          <div
            onMouseEnter={handleTooltipMouseEnter}
            onMouseLeave={handleTooltipMouseLeave}
            onClick={(e) => e.stopPropagation()}
            style={{ position: 'fixed', left: tooltipPos.x, top: tooltipPos.y, zIndex: 9999 }}
            className="bg-white border border-gray-200 rounded-lg shadow-xl p-3 w-64 max-h-96 overflow-y-auto"
          >
            <p className="text-xs font-semibold text-gray-500 mb-1 uppercase tracking-wide">
              {con?.constituents.name}
            </p>
            {con?.constituents.category && (
              <p className="text-xs text-gray-400 italic mb-2">{con.constituents.category}</p>
            )}
            {con?.constituents.description && (
              <p className="text-xs text-gray-600 mb-2">{con.constituents.description}</p>
            )}
            <p className="text-xs font-medium text-gray-600 mb-1">Also found in:</p>
            <div className="space-y-1">
              {tooltipHerbs.map(({ herb: tooltipHerb, level }) => (
                <button
                  key={tooltipHerb!.id}
                  onClick={() => {
                    setHoveredConstituentId(null);
                    setTooltipPos(null);
                    onNavigateToHerb?.(tooltipHerb!.id);
                  }}
                  className="w-full text-left flex items-center justify-between gap-2 px-2 py-1 rounded hover:bg-gray-50 transition-colors"
                >
                  <span className="text-xs text-gray-800 font-medium">{tooltipHerb!.common_name}{tooltipHerb!.plant_part ? ` (${tooltipHerb!.plant_part})` : ''}</span>
                  <span className={`text-[10px] px-1.5 py-0.5 rounded-full border ${LEVEL_COLOR[level]}`}>
                    {level}
                  </span>
                </button>
              ))}
            </div>
          </div>
        );
      })()}
    </div>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function HerbView({ selectedHerbId, onHerbIdChange, onHerbClick, onActionClick, onActionNameClick, onDisorderClick, onSystemClick, onRecipeClick, selectedSupplementId, onSupplementClick, selectedEssenceId, onEssenceClick, onSoulConditionClick, pairingsMode, onShowPairings, onFocusChange, pairingsInitialFocusId, isLoggedIn, userInventory, onHerbsLoaded, onMentalPictureSearch, onFlowchartNodeClick }: HerbViewProps) {
  const [herbs, setHerbs] = useState<HerbData[]>([]);
  const [allProfiles, setAllProfiles] = useState<ConstituentProfile[]>([]);
  const [selectedHerb, setSelectedHerb] = useState<HerbData | null>(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [highlightedIndex, setHighlightedIndex] = useState(-1);
  const [loading, setLoading] = useState(true);
  const [includeTCM, setIncludeTCM] = useState(false);
  const [supplements, setSupplements] = useState<Supplement[]>([]);
  const [selectedSupplement, setSelectedSupplement] = useState<Supplement | null>(null);
  const [essences, setEssences] = useState<FlowerEssencePlant[]>([]);
  const [selectedEssence, setSelectedEssence] = useState<FlowerEssencePlant | null>(null);
  const [pairedHerbIds, setPairedHerbIds] = useState<Set<number>>(new Set());
  const [herbIdsWithImages, setHerbIdsWithImages] = useState<Set<number>>(new Set());
  const [duiYaoPairs, setDuiYaoPairs] = useState<DuiYaoPair[]>([]);
  const [duiYaoLoading, setDuiYaoLoading] = useState(false);
  const [herbPairs, setHerbPairs] = useState<HerbPair[]>([]);
  const [herbPairsLoading, setHerbPairsLoading] = useState(false);
  const [mobileListOpen, setMobileListOpen] = useState(true);
  const [classNoteSnippets, setClassNoteSnippets] = useState<ClassNoteSnippet[]>([]);
  const [keywordHerbIds, setKeywordHerbIds] = useState<Set<number>>(new Set());
  const [keywordLabels, setKeywordLabels] = useState<Map<number, string[]>>(new Map());
  const [noteMatchHerbIds, setNoteMatchHerbIds] = useState<Set<number>>(new Set());
  const [symptomPictureLabels, setSymptomPictureLabels] = useState<Map<number, string[]>>(new Map());

  // constituent_id → array of herb refs (for tooltip & existing Constituents section)
  const [constituentIndex, setConstituentIndex] = useState<Map<number, ConstituentHerbRef[]>>(new Map());

  // per-herb detail cache (herb_constituents, herb_menstruum, herb_monograph_links)
  const [herbDetailCache, setHerbDetailCache] = useState<Record<number, {
    herb_constituents: HerbData['herb_constituents'];
    herb_menstruum: HerbMenstruum | null;
    herb_monograph_links: HerbData['herb_monograph_links'];
  }>>({});
  const [detailLoading, setDetailLoading] = useState(false);

  const [frozenPanes, setFrozenPanes] = useState<Array<{
    herb: HerbData;
    profiles: ConstituentProfile[];
    classNoteSnippets: ClassNoteSnippet[];
    duiYaoPairs: DuiYaoPair[];
    herbPairs: HerbPair[];
  }>>([]);

  const herbRefs = useRef<Map<number, HTMLButtonElement>>(new Map());
  const supplementRefs = useRef<Map<number, HTMLButtonElement>>(new Map());
  const essenceRefs = useRef<Map<number, HTMLButtonElement>>(new Map());
  const vitaminsSectionRef = useRef<HTMLDivElement | null>(null);
  const essenceSectionRef = useRef<HTMLDivElement | null>(null);
  const detailPanelRef = useRef<HTMLDivElement>(null);

  // Scroll an element into view within the sidebar's overflow-y container
  function scrollItemInSidebar(el: HTMLElement) {
    let container: HTMLElement | null = el.parentElement;
    while (container) {
      const { overflowY } = getComputedStyle(container);
      if (overflowY === 'auto' || overflowY === 'scroll') break;
      container = container.parentElement;
    }
    if (!container) return;
    const cRect = container.getBoundingClientRect();
    const eRect = el.getBoundingClientRect();
    const scrollTop = eRect.top - cRect.top + container.scrollTop - 20;
    container.scrollTo({ top: Math.max(0, scrollTop), behavior: 'smooth' });
  }

  function scrollHerbInSidebar(herbId: number) {
    const el = herbRefs.current.get(herbId);
    if (el) scrollItemInSidebar(el);
  }

  function scrollSupplementInSidebar(supplementId: number) {
    const el = supplementRefs.current.get(supplementId);
    if (el) scrollItemInSidebar(el);
  }

  function scrollEssenceInSidebar(essenceId: number) {
    const el = essenceRefs.current.get(essenceId);
    if (el) scrollItemInSidebar(el);
  }

  const filteredHerbs = herbs.filter((h) => {
    if (!includeTCM && h.is_tcm) return false;
    const term = searchTerm.toLowerCase();
    return herbMatches(h, term);
  });

  const filteredSupplements = supplements.filter((s) => {
    const term = searchTerm.toLowerCase();
    return !term || s.name.toLowerCase().includes(term) || s.category.toLowerCase().includes(term);
  });

  const filteredEssences = essences.filter((e) => {
    const term = searchTerm.toLowerCase();
    return !term || e.name.toLowerCase().includes(term) || (e.latin_name ?? '').toLowerCase().includes(term);
  });

  // Herbs matched via herb_keywords / class notes / personal notes / symptom picture but not already in filteredHerbs.
  // Ordered so notes/keyword matches come first, then symptom-picture-only matches (rendered under their own header).
  const allKeywordMatchedHerbs = searchTerm.trim().length >= 2
    ? herbs.filter((h) => {
        if (!includeTCM && h.is_tcm) return false;
        if (!keywordHerbIds.has(h.id)) return false;
        const term = searchTerm.trim().toLowerCase();
        return !herbMatches(h, term);
      })
    : [];
  const notesMatchedHerbs = allKeywordMatchedHerbs.filter((h) => keywordLabels.has(h.id) || noteMatchHerbIds.has(h.id));
  const symptomPictureOnlyHerbs = allKeywordMatchedHerbs.filter((h) => !keywordLabels.has(h.id) && !noteMatchHerbIds.has(h.id));
  const keywordMatchedHerbs = [...notesMatchedHerbs, ...symptomPictureOnlyHerbs];

  useEffect(() => {
    if (highlightedIndex < 0) return;
    const herbCount = filteredHerbs.length + keywordMatchedHerbs.length;
    if (highlightedIndex < filteredHerbs.length) {
      scrollHerbInSidebar(filteredHerbs[highlightedIndex].id);
    } else if (highlightedIndex < herbCount) {
      scrollHerbInSidebar(keywordMatchedHerbs[highlightedIndex - filteredHerbs.length].id);
    } else {
      const suppIdx = highlightedIndex - herbCount;
      if (suppIdx < filteredSupplements.length) {
        scrollSupplementInSidebar(filteredSupplements[suppIdx].id);
      } else {
        const ess = filteredEssences[suppIdx - filteredSupplements.length];
        if (ess) scrollEssenceInSidebar(ess.id);
      }
    }
  }, [highlightedIndex, filteredHerbs, keywordMatchedHerbs, filteredSupplements, filteredEssences]);

  useEffect(() => { fetchHerbs(); }, []);

  useEffect(() => {
    supabase.from('herb_images').select('herb_id').then(({ data }) => {
      setHerbIdsWithImages(new Set((data ?? []).map(r => r.herb_id)));
    });
  }, []);

  useEffect(() => {
    Promise.all([
      supabase.from('dui_yao_pairs').select('herb1_id, herb2_id'),
      supabase.from('herb_pairs').select('herb1_id, herb2_id'),
    ]).then(([duiRes, wpRes]) => {
      const ids = new Set<number>();
      for (const { herb1_id, herb2_id } of duiRes.data ?? []) { ids.add(herb1_id); ids.add(herb2_id); }
      for (const { herb1_id, herb2_id } of wpRes.data ?? []) { ids.add(herb1_id); ids.add(herb2_id); }
      setPairedHerbIds(ids);
    });
  }, []);

  useEffect(() => {
    supabase
      .from('supplements')
      .select('*')
      .order('name')
      .then(({ data }) => { if (data) setSupplements(data as Supplement[]); });
  }, []);

  useEffect(() => {
    supabase
      .from('flower_essence_plants')
      .select('*')
      .order('name')
      .then(({ data }) => { if (data) setEssences(data as FlowerEssencePlant[]); });
  }, []);

  // Keyword search: query herb_keywords + class_note_snippets when searchTerm changes
  useEffect(() => {
    const term = searchTerm.trim();
    if (term.length < 2) { setKeywordHerbIds(new Set()); setKeywordLabels(new Map()); setSymptomPictureLabels(new Map()); setNoteMatchHerbIds(new Set()); return; }
    const escaped = term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    Promise.all([
      supabase.from('herb_keywords').select('herb_id, keyword').ilike('keyword', `%${term}%`),
      supabase.from('class_note_snippets').select('herb_id, snippet_text').ilike('snippet_text', `%${term}%`),
      supabase.from('herb_mental_pictures').select('herb_id, mental_picture').ilike('mental_picture', `%${term}%`),
      // Personal notes: RLS limits this to the logged-in user's own rows
      isLoggedIn
        ? supabase.from('user_herb_notes').select('herb_id, plain_text').ilike('plain_text', `%${term}%`)
        : Promise.resolve({ data: [] as { herb_id: number; plain_text: string }[] }),
    ]).then(([{ data: kw }, { data: sn }, { data: mp }, { data: notes }]) => {
      const labels = new Map<number, string[]>();
      // keyword matches: use the keyword itself as the label
      for (const row of (kw ?? []) as { herb_id: number; keyword: string }[]) {
        const existing = labels.get(row.herb_id) ?? [];
        labels.set(row.herb_id, [...existing, row.keyword]);
      }
      // snippet matches: extract the actual matching word(s) from the text
      for (const row of (sn ?? []) as { herb_id: number; snippet_text: string }[]) {
        const matches = row.snippet_text.match(new RegExp(`\\w*${escaped}\\w*`, 'gi')) ?? [];
        const words = [...new Set(matches.map(m => m.trim()).filter(Boolean))];
        const existing = labels.get(row.herb_id) ?? [];
        labels.set(row.herb_id, [...new Set([...existing, ...words])]);
      }
      // symptom picture matches: kept in a separate label map so they get their own section
      const spLabels = new Map<number, string[]>();
      for (const row of (mp ?? []) as { herb_id: number; mental_picture: string }[]) {
        const matches = row.mental_picture.match(new RegExp(`\\w*${escaped}\\w*`, 'gi')) ?? [];
        const words = [...new Set(matches.map(m => m.trim()).filter(Boolean))];
        spLabels.set(row.herb_id, words);
      }
      // personal note matches: same word extraction as snippets, flagged separately for the chip
      const noteIds = new Set<number>();
      for (const row of (notes ?? []) as { herb_id: number; plain_text: string }[]) {
        noteIds.add(row.herb_id);
        const matches = row.plain_text.match(new RegExp(`\\w*${escaped}\\w*`, 'gi')) ?? [];
        const words = [...new Set(matches.map(m => m.trim()).filter(Boolean))];
        const existing = labels.get(row.herb_id) ?? [];
        labels.set(row.herb_id, [...new Set([...existing, ...words])]);
      }
      setKeywordHerbIds(new Set([...labels.keys(), ...spLabels.keys()]));
      setKeywordLabels(labels);
      setSymptomPictureLabels(spLabels);
      setNoteMatchHerbIds(noteIds);
    });
  }, [searchTerm, isLoggedIn]);

  // Fetch class note snippets whenever the selected herb changes
  useEffect(() => {
    if (!selectedHerb) { setClassNoteSnippets([]); return; }
    supabase
      .from('class_note_snippets')
      .select('*')
      .eq('herb_id', selectedHerb.id)
      .order('note_type')
      .order('sort_order')
      .then(({ data }) => { setClassNoteSnippets((data ?? []) as ClassNoteSnippet[]); });
  }, [selectedHerb?.id]);

  useEffect(() => {
    if (selectedEssenceId == null) return;
    const scrollToDetail = () => {
      if (typeof window !== 'undefined' && window.innerWidth < 1024) {
        setMobileListOpen(false);
        setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
      } else {
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }
    };
    const found = essences.find((e) => e.id === selectedEssenceId);
    if (found) {
      setSelectedEssence(found);
      setSelectedHerb(null);
      setSelectedSupplement(null);
      scrollToDetail();
      setTimeout(() => scrollEssenceInSidebar(selectedEssenceId), 100);
      return;
    }
    supabase
      .from('flower_essence_plants')
      .select('*')
      .eq('id', selectedEssenceId)
      .single()
      .then(({ data }) => {
        if (data) {
          setSelectedEssence(data as FlowerEssencePlant);
          setSelectedHerb(null);
          setSelectedSupplement(null);
          if (!essences.find((e) => e.id === selectedEssenceId)) {
            setEssences((prev) => [...prev, data as FlowerEssencePlant]);
          }
          scrollToDetail();
          setTimeout(() => scrollEssenceInSidebar(selectedEssenceId), 100);
        }
      });
  }, [selectedEssenceId, essences]);

  useEffect(() => {
    if (selectedSupplementId == null) return;
    const found = supplements.find((s) => s.id === selectedSupplementId);
    if (found) {
      setSelectedSupplement(found);
      setSelectedHerb(null);
      setTimeout(() => scrollSupplementInSidebar(selectedSupplementId), 100);
      return;
    }
    supabase
      .from('supplements')
      .select('*')
      .eq('id', selectedSupplementId)
      .single()
      .then(({ data }) => {
        if (data) {
          setSelectedSupplement(data as Supplement);
          setSelectedHerb(null);
          if (!supplements.find((s) => s.id === selectedSupplementId)) {
            setSupplements((prev) => [...prev, data as Supplement]);
          }
          setTimeout(() => scrollSupplementInSidebar(selectedSupplementId), 100);
        }
      });
  }, [selectedSupplementId]);

  useEffect(() => {
    if (selectedHerb == null) { setDuiYaoPairs([]); return; }
    setDuiYaoPairs([]);
    setDuiYaoLoading(true);
    supabase
      .from('dui_yao_pairs')
      .select(`
        id, herb1_id, herb2_id, book_page, image_file, combined_summary,
        herb1:herbs!dui_yao_pairs_herb1_id_fkey(id, common_name, latin_name, pinyin_name),
        herb2:herbs!dui_yao_pairs_herb2_id_fkey(id, common_name, latin_name, pinyin_name),
        dui_yao_indications(indication, sort_order),
        dui_yao_herb_properties(herb_id, property, sort_order)
      `)
      .or(`herb1_id.eq.${selectedHerb.id},herb2_id.eq.${selectedHerb.id}`)
      .then(({ data, error }) => {
        if (!error && data) setDuiYaoPairs(data as unknown as DuiYaoPair[]);
        else setDuiYaoPairs([]);
        setDuiYaoLoading(false);
      });
  }, [selectedHerb?.id]);

  useEffect(() => {
    if (selectedHerb == null) { setHerbPairs([]); return; }
    setHerbPairs([]);
    setHerbPairsLoading(true);
    supabase
      .from('herb_pairs')
      .select(`
        id, herb1_id, herb2_id, source, combined_summary,
        herb1:herbs!herb_pairs_herb1_id_fkey(id, common_name, latin_name),
        herb2:herbs!herb_pairs_herb2_id_fkey(id, common_name, latin_name),
        herb_pair_indications(indication, sort_order),
        herb_pair_herb_properties(herb_id, property, sort_order)
      `)
      .or(`herb1_id.eq.${selectedHerb.id},herb2_id.eq.${selectedHerb.id}`)
      .then(({ data, error }) => {
        if (!error && data) setHerbPairs(data as unknown as HerbPair[]);
        else setHerbPairs([]);
        setHerbPairsLoading(false);
      });
  }, [selectedHerb?.id]);

  useEffect(() => {
    if (selectedHerbId == null) {
      setMobileListOpen(true);
      return;
    }
    if (herbs.length > 0) {
      const herb = herbs.find((h) => h.id === selectedHerbId);
      if (herb) {
        setSelectedSupplement(null);
        setMobileListOpen(false);
        setTimeout(() => { scrollHerbInSidebar(selectedHerbId); }, 100);
        fetchHerbDetail(selectedHerbId);
      }
    }
  }, [selectedHerbId, herbs]);

  // Merge detail into selectedHerb when cache entry arrives
  useEffect(() => {
    if (selectedHerbId == null) return;
    const listItem = herbs.find(h => h.id === selectedHerbId);
    const detail = herbDetailCache[selectedHerbId];
    if (!listItem) return;
    setSelectedHerb({ ...listItem, ...(detail ?? {}) } as HerbData);
  }, [selectedHerbId, herbs, herbDetailCache]);

  async function fetchHerbs() {
    try {
      const herbResult = await supabase
        .from('herbs')
        .select(`
          *,
          herb_primary_actions (
            primary_actions (*),
            body_systems (*),
            body_system_note,
            relative_strength,
            source_id,
            sources ( short_name, display_name, full_title, year )
          ),
          body_system_formulary_herbs (
            primary_action_id, body_system_id, description,
            sources ( short_name, display_name, full_title, year )
          ),
          disorder_action_herbs (
            disorders ( *, body_systems (*) ),
            primary_actions (*)
          ),
          disorder_specific_remedies (
            disorders ( *, body_systems (*) ),
            description,
            source_id
          ),
          disorder_formulary_herbs (
            disorders ( *, body_systems (*) ),
            tiers,
            is_mention,
            sources ( short_name, display_name, full_title, year )
          ),
          herb_ups_listings (
            list_name, region_note,
            sources ( display_name, full_title, year )
          ),
          herb_secondary_actions ( secondary_actions (*) ),
          herb_source_notes (
            id, source_id, section_type, content,
            sources ( id, short_name, display_name, full_title, authors, year )
          ),
          herb_drug_interactions (
            id, drug_or_class, interaction_text, severity,
            sources ( id, short_name, display_name, url )
          )
        `)
        .order('common_name');

      if (herbResult.error) throw herbResult.error;

      const herbList: HerbData[] = herbResult.data || [];

      setHerbs(herbList);
    } catch (err) {
      console.error('Error fetching herbs:', err);
    } finally {
      setLoading(false);
      onHerbsLoaded?.();
    }

    // Build constituent → herbs cross-reference index in background (paginated - table exceeds 1000 rows)
    (async () => {
      const PAGE = 1000;
      let from = 0;
      const idx = new Map<number, ConstituentHerbRef[]>();
      while (true) {
        const { data } = await supabase.from('herb_constituents')
          .select('herb_id, constituent_id, concentration_level')
          .range(from, from + PAGE - 1);
        if (!data || data.length === 0) break;
        for (const row of data) {
          if (!idx.has(row.constituent_id)) idx.set(row.constituent_id, []);
          idx.get(row.constituent_id)!.push({ herb_id: row.herb_id, concentration_level: row.concentration_level });
        }
        if (data.length < PAGE) break;
        from += PAGE;
      }
      setConstituentIndex(idx);
    })();

    // Fetch all constituent profiles in background, paginating past PostgREST's 1000-row cap
    (async () => {
      const PAGE = 1000;
      let from = 0;
      const accumulated: ConstituentProfile[] = [];
      while (true) {
        const { data } = await supabase.from('constituent_profiles')
          .select('*').not('herb_id', 'is', null).order('herb_id').range(from, from + PAGE - 1);
        if (!data || data.length === 0) break;
        accumulated.push(...(data as ConstituentProfile[]));
        if (data.length < PAGE) break;
        from += PAGE;
      }
      if (accumulated.length > 0) setAllProfiles(accumulated);
    })();
  }

  async function fetchHerbDetail(herbId: number) {
    if (herbDetailCache[herbId]) return;
    setDetailLoading(true);
    const [hcRes, mmRes, linksRes] = await Promise.all([
      supabase.from('herb_constituents')
        .select('constituent_id, concentration_level, notes, needs_review, sort_order, constituents(*)')
        .eq('herb_id', herbId)
        .order('sort_order'),
      supabase.from('herb_menstruum').select('*').eq('herb_id', herbId).maybeSingle(),
      supabase.from('herb_monograph_links').select('id, url, label, sort_order').eq('herb_id', herbId).order('sort_order'),
    ]);
    const detail = {
      herb_constituents: (hcRes.data ?? []) as unknown as HerbData['herb_constituents'],
      herb_menstruum: (mmRes.data ?? null) as HerbMenstruum | null,
      herb_monograph_links: (linksRes.data ?? []) as HerbData['herb_monograph_links'],
    };
    setHerbDetailCache(prev => ({ ...prev, [herbId]: detail }));
    setDetailLoading(false);
  }

  const navigateToHerb = useCallback((herbId: number) => {
    const herb = herbs.find((h) => h.id === herbId);
    if (!herb) return;
    setSelectedSupplement(null);
    onHerbClick?.(herbId);
    fetchHerbDetail(herbId);
    window.scrollTo({ top: 0, behavior: 'smooth' });
    scrollHerbInSidebar(herbId);
  }, [herbs, onHerbClick, herbDetailCache]);

  // All profiles for the selected herb
  const selectedProfiles = selectedHerb
    ? allProfiles.filter((p) => p.herb_id === selectedHerb.id)
    : [];

  function handleSplit() {
    if (!selectedHerb || frozenPanes.length >= 2) return;
    setFrozenPanes(prev => [{
      herb: selectedHerb,
      profiles: selectedProfiles,
      classNoteSnippets,
      duiYaoPairs,
      herbPairs,
    }, ...prev]);
  }

  function handleMonographLinkAdded(newLink: { id: number; url: string; label: string | null; sort_order: number }) {
    if (!selectedHerb) return;
    const updatedLinks = [...(selectedHerb.herb_monograph_links ?? []), newLink];
    setSelectedHerb({ ...selectedHerb, herb_monograph_links: updatedLinks });
    setHerbDetailCache(prev => ({
      ...prev,
      [selectedHerb.id]: { ...prev[selectedHerb.id], herb_monograph_links: updatedLinks },
    }));
  }

  if (loading) return (
    <div className="flex flex-col items-center justify-center py-24 gap-4">
      <style>{`@keyframes inv-spin { to { transform: rotate(360deg); } }`}</style>
      <div style={{ width: 36, height: 36, borderRadius: '50%', border: '4px solid #d1fae5', borderTopColor: '#10b981', animation: 'inv-spin 0.8s linear infinite' }} />
      <span className="text-gray-400 text-sm">Loading herbs…</span>
    </div>
  );

  return (
    <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 items-start">
      {/* Herb List */}
      <div className="lg:col-span-1 bg-white rounded-lg shadow-lg p-6">
        <div className="flex gap-2 items-center mb-4">
          <div className="relative flex-1">
            <input
              type="text"
              placeholder="Search herbs..."
              value={searchTerm}
              onChange={(e) => { setSearchTerm(e.target.value); setHighlightedIndex(-1); if (e.target.value) setMobileListOpen(true); }}
              onFocus={() => setMobileListOpen(true)}
              onKeyDown={(e) => {
                if (e.key === 'ArrowDown') {
                  e.preventDefault();
                  const total = filteredHerbs.length + keywordMatchedHerbs.length + filteredSupplements.length + filteredEssences.length;
                  setHighlightedIndex((i) => Math.min(i + 1, total - 1));
                } else if (e.key === 'ArrowUp') {
                  e.preventDefault();
                  setHighlightedIndex((i) => Math.max(i - 1, -1));
                } else if (e.key === 'Enter' && highlightedIndex >= 0) {
                  const herbCount = filteredHerbs.length + keywordMatchedHerbs.length;
                  setSearchTerm('');
                  setHighlightedIndex(-1);
                  setMobileListOpen(false);
                  if (highlightedIndex < filteredHerbs.length) {
                    const herb = filteredHerbs[highlightedIndex];
                    setSelectedSupplement(null);
                    fetchHerbDetail(herb.id);
                    onHerbIdChange?.(herb.id);
                  } else if (highlightedIndex < herbCount) {
                    const herb = keywordMatchedHerbs[highlightedIndex - filteredHerbs.length];
                    setSelectedSupplement(null);
                    fetchHerbDetail(herb.id);
                    onHerbIdChange?.(herb.id);
                  } else {
                    const suppIdx = highlightedIndex - herbCount;
                    if (suppIdx < filteredSupplements.length) {
                      const supp = filteredSupplements[suppIdx];
                      setSelectedSupplement(supp);
                      setSelectedHerb(null);
                      onSupplementClick?.(supp.id);
                    } else {
                      const ess = filteredEssences[suppIdx - filteredSupplements.length];
                      if (ess) {
                        setSelectedEssence(ess);
                        setSelectedHerb(null);
                        setSelectedSupplement(null);
                        onEssenceClick?.(ess.id);
                      }
                    }
                  }
                  if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                    setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
                  } else {
                    window.scrollTo({ top: 0, behavior: 'smooth' });
                  }
                } else if (e.key === 'Escape') {
                  setHighlightedIndex(-1);
                  setSearchTerm('');
                }
              }}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-green-500 focus:border-transparent"
            />
            {searchTerm && (
              <button
                onClick={() => setSearchTerm('')}
                className="absolute right-2 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600 px-1"
                aria-label="Clear search"
              >
                ×
              </button>
            )}
          </div>
          <button
            className="lg:hidden flex-shrink-0 p-2 rounded-lg text-gray-500 hover:text-gray-700 hover:bg-gray-100 transition-all"
            onClick={() => setMobileListOpen((prev) => !prev)}
            aria-label="Toggle herb list"
          >
            <svg className={`w-5 h-5 transition-transform duration-200 ${mobileListOpen ? 'rotate-180' : ''}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
            </svg>
          </button>
        </div>

        <div className={`${mobileListOpen ? '' : 'hidden'} lg:block`}>
        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mb-3">
          <label className="flex items-center gap-2 cursor-pointer select-none text-sm text-gray-600">
            <input
              type="checkbox"
              checked={includeTCM}
              onChange={(e) => setIncludeTCM(e.target.checked)}
              className="h-4 w-4 rounded border-gray-300 text-green-600 focus:ring-green-500"
            />
            Include TCM-only herbs
          </label>
          <div className="ml-auto flex flex-col items-end gap-1">
            {filteredSupplements.length > 0 && (
              <button
                onClick={() => {
                  const el = vitaminsSectionRef.current;
                  if (!el) return;
                  let container: HTMLElement | null = el.parentElement;
                  while (container) {
                    const { overflowY } = getComputedStyle(container);
                    if (overflowY === 'auto' || overflowY === 'scroll') break;
                    container = container.parentElement;
                  }
                  if (!container) return;
                  const cRect = container.getBoundingClientRect();
                  const eRect = el.getBoundingClientRect();
                  container.scrollTo({ top: eRect.top - cRect.top + container.scrollTop - 8, behavior: 'smooth' });
                }}
                className="text-sm text-indigo-500 hover:text-indigo-700 hover:underline transition-colors"
              >
                Jump to vitamins &amp; supplements ↓
              </button>
            )}
            {filteredEssences.length > 0 && (
              <button
                onClick={() => {
                  const el = essenceSectionRef.current;
                  if (!el) return;
                  let container: HTMLElement | null = el.parentElement;
                  while (container) {
                    const { overflowY } = getComputedStyle(container);
                    if (overflowY === 'auto' || overflowY === 'scroll') break;
                    container = container.parentElement;
                  }
                  if (!container) return;
                  const cRect = container.getBoundingClientRect();
                  const eRect = el.getBoundingClientRect();
                  container.scrollTo({ top: eRect.top - cRect.top + container.scrollTop - 8, behavior: 'smooth' });
                }}
                className="text-sm text-purple-500 hover:text-purple-700 hover:underline transition-colors"
              >
                Jump to flower essences ↓
              </button>
            )}
          </div>
        </div>

        <div className="space-y-2 max-h-[70vh] overflow-y-auto px-1 py-1">
          {filteredHerbs.map((herb, idx) => (
            <div key={herb.id} className="relative group/herbcard">
            <button
              ref={(el) => {
                if (el) herbRefs.current.set(herb.id, el);
                else herbRefs.current.delete(herb.id);
              }}
              onClick={() => {
                setSearchTerm('');
                setHighlightedIndex(-1);
                setMobileListOpen(false);
                if (pairingsMode) {
                  onHerbClick?.(herb.id);
                } else {
                  setSelectedSupplement(null);
                  fetchHerbDetail(herb.id);
                  onHerbIdChange?.(herb.id);
                  if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                    setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
                  } else {
                    window.scrollTo({ top: 0, behavior: 'smooth' });
                  }
                }
              }}
              className={`w-full text-left p-3 rounded-lg border transition-all scroll-my-1 ${
                selectedHerb?.id === herb.id ? 'ring-2 ring-green-500 ring-offset-1' :
                highlightedIndex === idx ? 'ring-2 ring-green-300 ring-offset-1' : ''
              } ${
                herb.temperature === 'warming' ? 'bg-amber-50 border-amber-200 hover:bg-amber-100' :
                herb.temperature === 'cooling' ? 'bg-sky-50 border-sky-200 hover:bg-sky-100' :
                'bg-gray-50 border-gray-200 hover:bg-gray-100'
              }`}
            >
              <div className="flex items-start justify-between gap-1">
                <div>
                  <div className="font-semibold text-gray-900">{herb.common_name}{herb.plant_part ? ` (${herb.plant_part})` : ''}</div>
                  {herb.pinyin_name && (
                    <div className="text-xs text-gray-500">{herb.pinyin_name}</div>
                  )}
                  <div className="text-sm italic text-gray-600">{herb.latin_name}</div>
                </div>
                <div className="flex items-center gap-1 shrink-0 mt-0.5">
                  {herb.is_tcm && (
                    <span className="text-[10px] px-1.5 py-0.5 rounded-full bg-red-50 border border-red-200 text-red-700 font-semibold">TCM</span>
                  )}
                  <EnergeticEmojis temperature={herb.temperature} moisture={herb.moisture} tone={herb.tone} taste={herb.taste} temperatureInferred={herb.temperature_inferred} moistureInferred={herb.moisture_inferred} toneInferred={herb.tone_inferred} tasteInferred={herb.taste_inferred} className="text-sm leading-none" inStock={userInventory?.get(herb.id)?.in_stock} inventoryNotes={userInventory?.get(herb.id)?.notes} />
                </div>
              </div>
            </button>
            {(herbIdsWithImages.has(herb.id) || pairedHerbIds.has(herb.id)) && (
              <div className="absolute bottom-2 right-2 flex items-center gap-0.5">
                {herbIdsWithImages.has(herb.id) && (
                  <CameraIcon className="w-3.5 h-3.5 text-gray-400" />
                )}
                {pairedHerbIds.has(herb.id) && (
                  <button
                    onClick={() => onShowPairings?.(herb.id)}
                    className="p-1 rounded text-gray-400 hover:text-indigo-500 transition-colors"
                    title="View in pairings graph"
                    tabIndex={-1}
                  >
                    <LinkIcon className="w-3.5 h-3.5" />
                  </button>
                )}
              </div>
            )}
            </div>
          ))}

          {/* Keyword-matched herbs: class notes / personal notes first, then symptom-picture-only matches */}
          {[
            { key: 'notes', herbs: notesMatchedHerbs, offset: 0, title: noteMatchHerbIds.size > 0 ? 'Found in notes' : 'Found in class notes' },
            { key: 'symptom', herbs: symptomPictureOnlyHerbs, offset: notesMatchedHerbs.length, title: 'Found in symptom picture' },
          ].filter((section) => section.herbs.length > 0).map((section) => (
            <Fragment key={section.key}>
              <div className="pt-3 pb-1 px-1">
                <div className="border-t border-amber-200 mb-2" />
                <p className="text-xs font-semibold text-amber-600 uppercase tracking-widest">{section.title}</p>
              </div>
              {section.herbs.map((herb, sectionIdx) => { const kwIdx = section.offset + sectionIdx; const chipLabels = [...new Set([...(keywordLabels.get(herb.id) ?? []), ...(symptomPictureLabels.get(herb.id) ?? [])])]; return (
                <button
                  key={`kw-${herb.id}`}
                  ref={(el) => { if (el) herbRefs.current.set(herb.id, el); else herbRefs.current.delete(herb.id); }}
                  onClick={() => {
                    setSearchTerm('');
                    setHighlightedIndex(-1);
                    setMobileListOpen(false);
                    setSelectedSupplement(null);
                    fetchHerbDetail(herb.id);
                    onHerbIdChange?.(herb.id);
                    if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                      setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
                    } else {
                      window.scrollTo({ top: 0, behavior: 'smooth' });
                    }
                  }}
                  className={`w-full text-left p-3 rounded-lg border transition-all ${
                    highlightedIndex === filteredHerbs.length + kwIdx
                      ? 'ring-2 ring-amber-400 ring-offset-1 bg-amber-100 border-amber-300'
                      : selectedHerb?.id === herb.id
                        ? 'ring-2 ring-amber-400 ring-offset-1 bg-amber-50 border-amber-300'
                        : 'bg-amber-50/60 border-amber-200 hover:bg-amber-100 hover:border-amber-300'
                  }`}
                >
                  <div className="flex items-start gap-2">
                    <div className="flex-1 min-w-0">
                      <div className="font-semibold text-gray-900 text-sm">{herb.common_name}{herb.plant_part ? ` (${herb.plant_part})` : ''}</div>
                      <div className="text-xs italic text-gray-500">{herb.latin_name}</div>
                    </div>
                    {(chipLabels.length > 0 || noteMatchHerbIds.has(herb.id)) && (
                      <div className="flex flex-wrap gap-1 justify-end shrink-0 pt-0.5">
                        {noteMatchHerbIds.has(herb.id) && (
                          <span className="text-[10px] text-rose-700 bg-rose-50 border border-rose-300 px-1.5 py-0.5 rounded-full whitespace-nowrap">
                            my notes
                          </span>
                        )}
                        {chipLabels.slice(0, 3).map((kw) => (
                          <span key={kw} className="text-[10px] text-amber-700 bg-white border border-amber-300 px-1.5 py-0.5 rounded-full whitespace-nowrap">
                            {kw}
                          </span>
                        ))}
                      </div>
                    )}
                  </div>
                </button>
              ); })}
            </Fragment>
          ))}

          {/* Supplements section */}
          {filteredSupplements.length > 0 && (
            <>
              <div ref={vitaminsSectionRef} className="pt-3 pb-1 px-1">
                <p className="text-xs font-semibold text-indigo-400 uppercase tracking-widest">Vitamins &amp; Supplements</p>
              </div>
              {filteredSupplements.map((supplement, suppIdx) => {
                const suppNavIdx = filteredHerbs.length + keywordMatchedHerbs.length + suppIdx;
                return (
                  <button
                    key={`supp-${supplement.id}`}
                    ref={(el) => { if (el) supplementRefs.current.set(supplement.id, el); else supplementRefs.current.delete(supplement.id); }}
                    onClick={() => {
                      setSelectedSupplement(supplement);
                      setSelectedHerb(null);
                      onSupplementClick?.(supplement.id);
                      setSearchTerm('');
                      setMobileListOpen(false);
                      if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                        setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
                      } else {
                        window.scrollTo({ top: 0, behavior: 'smooth' });
                      }
                    }}
                    className={`w-full text-left p-3 rounded-lg border transition-all ${
                      highlightedIndex === suppNavIdx
                        ? 'ring-2 ring-indigo-400 ring-offset-1 bg-indigo-100 border-indigo-300'
                        : selectedSupplement?.id === supplement.id
                          ? solubilityStyles(supplement.solubility).cardSelected
                          : solubilityStyles(supplement.solubility).card
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2 min-w-0">
                      <div className="font-semibold text-gray-900 truncate">{supplement.name}</div>
                      {supplement.category === 'Mineral' && supplement.temperature !== 'warming' && (
                        <EnergeticEmojis temperature="cooling" className="text-base leading-none shrink-0" />
                      )}
                    </div>
                    <div className="flex items-center justify-between gap-2 mt-1.5">
                      <div className="text-sm text-indigo-600 min-w-0 truncate">{supplement.category}{supplement.subcategory ? ` · ${supplement.subcategory}` : ''}</div>
                      {supplement.solubility && (
                        <span className={`text-[10px] px-1.5 py-0.5 rounded-full border font-medium shrink-0 ${solubilityStyles(supplement.solubility).badge}`}>
                          {solubilityLabel(supplement.solubility)}
                        </span>
                      )}
                    </div>
                  </button>
                );
              })}
            </>
          )}

          {/* Flower Essences section */}
          {filteredEssences.length > 0 && (
            <>
              <div ref={essenceSectionRef} className="pt-3 pb-1 px-1">
                <p className="text-xs font-semibold text-purple-400 uppercase tracking-widest">Flower Essences</p>
              </div>
              {filteredEssences.map((essence) => (
                <button
                  key={`ess-${essence.id}`}
                  ref={(el) => { if (el) essenceRefs.current.set(essence.id, el); else essenceRefs.current.delete(essence.id); }}
                  onClick={() => {
                    setSelectedEssence(essence);
                    setSelectedHerb(null);
                    setSelectedSupplement(null);
                    onEssenceClick?.(essence.id);
                    setSearchTerm('');
                    setMobileListOpen(false);
                    if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                      setTimeout(() => detailPanelRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 50);
                    } else {
                      window.scrollTo({ top: 0, behavior: 'smooth' });
                    }
                  }}
                  className={`w-full text-left p-3 rounded-lg border transition-all ${
                    selectedEssence?.id === essence.id
                      ? 'ring-2 ring-purple-400 ring-offset-1 bg-purple-50 border-purple-200'
                      : 'bg-purple-50/40 border-purple-100 hover:bg-purple-50 hover:border-purple-200'
                  }`}
                >
                  <div className="flex items-center justify-between gap-2 min-w-0">
                    <div className="font-semibold text-gray-900 truncate">{essence.name} <span className="font-normal text-purple-400">(essence)</span></div>
                  </div>
                  {essence.latin_name && (
                    <div className="text-sm italic text-gray-500 mt-0.5 truncate">{essence.latin_name}</div>
                  )}
                </button>
              ))}
            </>
          )}
        </div>
        </div>
      </div>

      {/* Herb / Supplement / Essence Details - or Pairings graph */}
      {pairingsMode ? (
        <div className="lg:col-span-3 bg-white rounded-lg shadow-lg overflow-hidden flex flex-col" style={{ height: 'calc(100vh - 11rem)' }}>
          <PairingsView onHerbClick={(id) => onHerbClick?.(id)} onFocusChange={onFocusChange} initialFocusId={pairingsInitialFocusId} />
        </div>
      ) : null}
      <div className={`lg:col-span-3 flex gap-4 items-start${pairingsMode ? ' hidden' : ''}`}>
        {/* Active panel */}
        <div ref={detailPanelRef} className="flex-1 bg-white rounded-lg shadow-lg p-6 relative min-w-0">
          {/* Split button - desktop only */}
          {selectedHerb && frozenPanes.length < 2 && (
            <button
              onClick={handleSplit}
              className="hidden lg:flex absolute top-3 right-3 z-10 p-1.5 rounded-lg text-gray-300 hover:text-gray-500 hover:bg-gray-100 transition-colors"
              title="Compare side by side"
            >
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <rect x="3" y="3" width="8" height="18" rx="1" strokeWidth="1.5"/>
                <rect x="13" y="3" width="8" height="18" rx="1" strokeWidth="1.5"/>
              </svg>
            </button>
          )}
          {selectedSupplement && !selectedHerb && !selectedEssence ? (
            <SupplementDetail
              supplement={selectedSupplement}
              onDisorderClick={onDisorderClick}
            />
          ) : selectedEssence && !selectedHerb && !selectedSupplement ? (
            <FlowerEssenceDetail
              essence={selectedEssence}
              onSoulConditionClick={onSoulConditionClick}
            />
          ) : selectedHerb ? (
            <HerbDetailPanel
              herb={selectedHerb}
              profiles={selectedProfiles}
              classNoteSnippets={classNoteSnippets}
              duiYaoPairs={duiYaoPairs}
              duiYaoLoading={duiYaoLoading}
              herbPairs={herbPairs}
              herbPairsLoading={herbPairsLoading}
              constituentIndex={constituentIndex}
              allHerbs={herbs}
              allProfiles={allProfiles}
              detailLoading={detailLoading}
              isLoggedIn={isLoggedIn}
              userInventory={userInventory}
              onActionClick={onActionClick}
              onSystemClick={onSystemClick}
              onActionNameClick={onActionNameClick}
              onDisorderClick={onDisorderClick}
              onRecipeClick={onRecipeClick}
              onNavigateToHerb={navigateToHerb}
              onMonographLinkAdded={handleMonographLinkAdded}
              onMentalPictureSearch={onMentalPictureSearch}
              onFlowchartNodeClick={onFlowchartNodeClick}
            />
          ) : (
            <div className="flex items-center justify-center h-full text-gray-400">
              <p className="text-lg">Select an herb, supplement, or flower essence to view details</p>
            </div>
          )}
        </div>
        {/* Frozen comparison panes */}
        {frozenPanes.map((pane, idx) => (
          <div key={`${pane.herb.id}-${idx}`} className="flex-1 relative min-w-0">
            <button
              onClick={() => setFrozenPanes(prev => prev.filter((_, i) => i !== idx))}
              className="absolute top-3 right-3 z-10 p-1.5 rounded-lg bg-white shadow border border-gray-200 text-gray-400 hover:text-gray-700 hover:border-gray-400 transition-colors"
              title="Close comparison"
            >
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12"/>
              </svg>
            </button>
            <div className="bg-white rounded-lg shadow-lg p-6 opacity-70">
              <HerbDetailPanel
                herb={pane.herb}
                profiles={pane.profiles}
                classNoteSnippets={pane.classNoteSnippets}
                duiYaoPairs={pane.duiYaoPairs}
                duiYaoLoading={false}
                herbPairs={pane.herbPairs}
                herbPairsLoading={false}
                constituentIndex={constituentIndex}
                allHerbs={herbs}
                allProfiles={allProfiles}
                detailLoading={false}
                frozen
                userInventory={userInventory}
                onNavigateToHerb={navigateToHerb}
                onMentalPictureSearch={onMentalPictureSearch}
                onFlowchartNodeClick={onFlowchartNodeClick}
              />
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
