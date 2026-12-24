'use client';

// Tea Builder: build herbal tea blends by body system, disorder or season, tuned to a
// constitution (tissue states) and how tasty the tea should be, using the ABCs method
// from Herbal Academy's Tea Blending 101. Engine: lib/tea-builder.ts.
// Data: herb_tea_profiles, herb_tea_substitutes, recipe_disorders, recipe_seasons (532-534),
// user_tea_blends for saved blends, user_inventory_items (dried) for stock.

import { useEffect, useMemo, useRef, useState } from 'react';
import { supabase } from '@/lib/supabase';
import { nameWithPart } from '@/lib/plant-part';
import { RecipeBookmarkButton } from './RecipeBookmarkButton';
import { isItemInStock, normalizeItem, ITEM_COLUMNS, type ItemRow } from '@/lib/inventory';
import { fetchAllRows } from '@/lib/fetch-all-rows';
import { fmt } from '@/lib/tea-dosing';
import {
  ROLES, ROLE_INFO, SEASONS, SEASON_INFO,
  alternativesForRole, batchGrams, blendEnergetics, blendPalatability, buildBlend, describeTilt,
  ADDITIVE_KIND_LABEL, SIX_TASTES, TASTE_INFO, additivePool, blendTasteProfile, missingTastes, suggestAdditives,
  flavorPool, gramsToTsp, herbDensity, makeItem, preparationFor, rescaleItem, safetyNotes,
  scoreCandidates, targetPalatability, toParts, mooreTinctureDose, guessRole, recipeGrams, pickChoiceOption,
  type BlendItem, type CompanionTincture, type BlendRole, type BuilderInput, type Candidate, type Constitution,
  type AdditiveKind, type DisorderLinks, type Goal, type Taste, type Season, type Suitability, type TeaHerb,
} from '@/lib/tea-builder';
import {
  ArrowPathIcon, ArrowTopRightOnSquareIcon, BookmarkIcon, LinkIcon, CheckCircleIcon, DocumentDuplicateIcon, ChevronRightIcon, ExclamationTriangleIcon, PlusIcon, TrashIcon, XMarkIcon,
} from '@heroicons/react/24/outline';

interface Props {
  isLoggedIn: boolean;
  onHerbClick: (herbId: number) => void;
  onRecipeClick: (recipeId: number, bodySystemId: number) => void;
  // Set from a recipe page's "Open in Tea Builder" button; n changes on every click so the same recipe can be re-sent
  cloneRequest?: { recipeId: number; n: number } | null;
  bookmarkedRecipeIds?: Set<number>;
  onToggleRecipeBookmark?: (recipeId: number) => void;
}

interface SystemRow { id: number; name: string }
interface DisorderRow { id: number; name: string; body_system_id: number }
interface SubstituteRow { herb_id: number; substitute_herb_id: number | null; substitute_name: string | null; note: string | null; is_primary: boolean; sort_order: number }
interface RecipeRow {
  id: number;
  name: string;
  description: string | null;
  preparation_label: string | null;
  taste: string | null;
  source: string | null;
  recipe_herbs: { herb_id: number | null; herb_name_override: string | null; quantity: string | null; sort_order: number; choice_group: string | null; herbs: { common_name: string; latin_name: string | null; synonyms: string[] | null } | null }[];
  recipe_body_systems: { body_system_id: number }[];
  recipe_disorders: { disorder_id: number }[];
  recipe_seasons: { season: Season }[];
}
interface PairRow {
  id: number;
  herb1_id: number;
  herb2_id: number;
  source: string;
  combined_summary: string | null;
  herb_pair_indications: { indication: string; sort_order: number | null }[];
}
/** A recipe's "choose one" ingredient group (e.g. the Tea Blending Wheel's balance herbs), carried by a clone. */
interface ChoiceGroup { label: string; options: number[] }

/** Recipe ingredients for a card: fixed herbs by name, each choice group as "a / b / c". */
function recipeHerbSummary(r: RecipeRow): string {
  const out: string[] = [];
  let lastGroup: string | null = null;
  for (const h of r.recipe_herbs.slice().sort((a, b) => a.sort_order - b.sort_order)) {
    const name = h.herbs?.common_name ?? h.herb_name_override ?? '';
    if (h.choice_group && h.choice_group === lastGroup) out[out.length - 1] += ` / ${name}`;
    else out.push(name);
    lastGroup = h.choice_group;
  }
  return out.join(', ');
}

/** One side of a classic herb pair, seen from the other herb. */
interface PairLink { otherId: number; source: string; note: string }

/** "Priest & Priest, Herbal Medication (1982)" -> "Priest & Priest" */
const shortSource = (s: string) => s.split(',')[0].replace(/\s*\(\d{4}\)$/, '').replace(/^"|"$/g, '').trim();

interface SavedBlend {
  id: number;
  name: string;
  goal: string;
  params: Record<string, unknown>;
  herbs: { herb_id: number; name: string; role: BlendRole; grams_per_cup: number }[];
  instructions: string;
  tasting_notes: string;
  updated_at: string;
}

const TASTE_LABELS: Record<number, string> = {
  1: 'Medicine first',
  2: 'Mostly medicine',
  3: 'Balanced',
  4: 'Tasty',
  5: 'Delicious',
};

const ROLE_HELP: Record<BlendRole, string> = {
  activate: 'A direct, noticeable effect you can feel soon after drinking: aromatics, carminatives, circulatory stimulants, relaxing nervines, antispasmodics. Often carries the flavor too.',
  build: 'Nourishes, tones and strengthens over weeks: adaptogens, nutritives, tonics for a body system. The long-term foundation, often the largest share.',
  cleanse: 'Opens the routes of elimination (kidneys, bowels, skin, lungs, lymph): alteratives, diuretics, diaphoretics, expectorants.',
  support: 'Maintains the tissues you are targeting, usually an herb with an affinity for that organ: demulcents, astringents, antimicrobials, organ tonics.',
  flavor: 'Mainly there for taste, aroma or color, in a small amount. Safe to drop or swap freely.',
};

const CARD ='bg-white/90 dark:bg-gray-800/90 rounded-xl border border-green-200 dark:border-gray-700 shadow-sm';
const LABEL = 'text-[10px] font-bold tracking-widest text-gray-500 dark:text-gray-400 uppercase';

export function TeaBuilderView({ isLoggedIn, onHerbClick, onRecipeClick, cloneRequest, bookmarkedRecipeIds, onToggleRecipeBookmark }: Props) {
  // ─── Reference data ────────────────────────────────────────────────────────
  const [herbs, setHerbs] = useState<TeaHerb[]>([]);
  const [systems, setSystems] = useState<SystemRow[]>([]);
  const [disorders, setDisorders] = useState<DisorderRow[]>([]);
  const [substitutes, setSubstitutes] = useState<SubstituteRow[]>([]);
  const [pairs, setPairs] = useState<PairRow[]>([]);
  const [recipes, setRecipes] = useState<RecipeRow[]>([]);
  const [stock, setStock] = useState<Set<number>>(new Set());
  // herb id -> cost per lb from dried inventory items (Obsidian "Cost per lb")
  const [costs, setCosts] = useState<Map<number, number>>(new Map());
  const [savedBlends, setSavedBlends] = useState<SavedBlend[]>([]);
  const [savedTab, setSavedTab] = useState<'blends' | 'recipes'>('blends');
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);

  // ─── Inputs ────────────────────────────────────────────────────────────────
  const [goal, setGoal] = useState<Goal>('system');
  const [systemId, setSystemId] = useState<number | null>(null);
  const [disorderId, setDisorderId] = useState<number | null>(null);
  const [disorderQuery, setDisorderQuery] = useState('');
  const [season, setSeason] = useState<Season | null>(null);
  const [constitution, setConstitution] = useState<Constitution>({ temp: null, moisture: null, tone: null });
  const [taste, setTaste] = useState(3);
  const [stockOnly, setStockOnly] = useState(false);
  const [includeTcm, setIncludeTcm] = useState(false);
  const [disorderLinks, setDisorderLinks] = useState<DisorderLinks | null>(null);

  // ─── Blend ─────────────────────────────────────────────────────────────────
  const [items, setItems] = useState<BlendItem[]>([]);
  const [tinctures, setTinctures] = useState<CompanionTincture[]>([]);
  const [edited, setEdited] = useState(false);
  const [cupsPerDay, setCupsPerDay] = useState(3);
  const [batchDays, setBatchDays] = useState(30);
  const [swapIndex, setSwapIndex] = useState<number | null>(null);
  const [showAllRecipes, setShowAllRecipes] = useState(false);
  const [recipeQuery, setRecipeQuery] = useState('');
  const [addOpen, setAddOpen] = useState(false);
  const [addQuery, setAddQuery] = useState('');
  const [blendName, setBlendName] = useState('');
  const [tastingNotes, setTastingNotes] = useState('');
  const [saveState, setSaveState] = useState<'idle' | 'saving' | 'saved' | 'error'>('idle');
  const [loadedBlendId, setLoadedBlendId] = useState<number | null>(null);
  // Set while the blend is a copy of a recipe: its description rides along and is saved with the blend
  const [clonedFrom, setClonedFrom] = useState<{ id: number; name: string; skipped: string[]; tinctureBest: boolean } | null>(null);
  const [blendDescription, setBlendDescription] = useState('');
  const [pairsOpenIndex, setPairsOpenIndex] = useState<number | null>(null);
  const [choiceGroups, setChoiceGroups] = useState<ChoiceGroup[]>([]);
  const [showAllPairs, setShowAllPairs] = useState(false);
  const blendRef = useRef<HTMLElement | null>(null);

  // ─── Load reference data ───────────────────────────────────────────────────
  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [profilesRes, actionRows, systemsRes, disordersRes, subsRes, recipesRes, pairsRes] = await Promise.all([
          supabase.from('herb_tea_profiles').select(
            'herb_id, tea_suitability, palatability, palatability_inferred, flavor_notes, aroma, color, seasons, tea_note, tastes, additive_kind, everyday_tcm, herbs ( id, common_name, latin_name, pinyin_name, synonyms, plant_part, temperature, moisture, tone, contraindications, is_tcm )',
          ),
          fetchAllRows<{ herb_id: number; body_system_id: number; primary_actions: { name: string } | null }>(
            'herb_primary_actions', 'id, herb_id, body_system_id, primary_actions ( name )',
          ),
          supabase.from('body_systems').select('id, name').order('name'),
          supabase.from('disorders').select('id, name, body_system_id').eq('is_case_study', false).order('name'),
          supabase.from('herb_tea_substitutes').select('herb_id, substitute_herb_id, substitute_name, note, is_primary, sort_order').order('sort_order'),
          supabase.from('recipes').select(`
            id, name, description, preparation_label, taste, source,
            recipe_herbs ( herb_id, herb_name_override, quantity, sort_order, choice_group, herbs ( common_name, latin_name, synonyms ) ),
            recipe_body_systems ( body_system_id ),
            recipe_disorders ( disorder_id ),
            recipe_seasons ( season )
          `).order('sort_order'),
          supabase.from('herb_pairs').select('id, herb1_id, herb2_id, source, combined_summary, herb_pair_indications ( indication, sort_order )'),
        ]);
        const err = profilesRes.error ?? systemsRes.error ?? disordersRes.error ?? subsRes.error ?? recipesRes.error ?? pairsRes.error;
        if (err) throw new Error(err.message);

        const actionsByHerb = new Map<number, { name: string; systemId: number }[]>();
        for (const r of actionRows) {
          if (!r.primary_actions) continue;
          const list = actionsByHerb.get(r.herb_id) ?? [];
          list.push({ name: r.primary_actions.name, systemId: r.body_system_id });
          actionsByHerb.set(r.herb_id, list);
        }
        const teaHerbs: TeaHerb[] = (profilesRes.data ?? [])
          .filter((p: any) => p.herbs)
          .map((p: any) => ({
            id: p.herb_id,
            name: nameWithPart(p.herbs.common_name, p.herbs.plant_part),
            latin: p.herbs.latin_name,
            aliases: [...(p.herbs.synonyms ?? []), ...(p.herbs.pinyin_name ? [p.herbs.pinyin_name] : [])],
            part: p.herbs.plant_part,
            temperature: p.herbs.temperature,
            moisture: p.herbs.moisture,
            tone: p.herbs.tone,
            contraindications: p.herbs.contraindications,
            suitability: p.tea_suitability as Suitability,
            palatability: p.palatability,
            palatabilityInferred: p.palatability_inferred,
            flavors: p.flavor_notes ?? [],
            aroma: p.aroma ?? [],
            color: p.color,
            seasons: p.seasons ?? [],
            teaNote: p.tea_note,
            tastes: (p.tastes ?? []) as Taste[],
            additiveKind: (p.additive_kind ?? null) as AdditiveKind | null,
            isTcm: !!p.herbs.is_tcm,
            everydayTcm: !!p.everyday_tcm,
            actions: actionsByHerb.get(p.herb_id) ?? [],
          }));
        if (cancelled) return;
        setHerbs(teaHerbs);
        setSystems((systemsRes.data ?? []).filter((s: SystemRow) => s.name !== 'All'));
        setDisorders(disordersRes.data ?? []);
        setSubstitutes(subsRes.data ?? []);
        setRecipes((recipesRes.data ?? []) as unknown as RecipeRow[]);
        setPairs((pairsRes.data ?? []) as PairRow[]);
      } catch (e) {
        if (!cancelled) setLoadError(e instanceof Error ? e.message : 'Could not load tea data');
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, []);

  // Stock (dried herbs only) and saved blends follow the login.
  useEffect(() => {
    if (!isLoggedIn) { setStock(new Set()); setCosts(new Map()); setSavedBlends([]); setStockOnly(false); return; }
    (async () => {
      const { data } = await supabase.from('user_inventory_items').select(`${ITEM_COLUMNS}, cost_per_lb`).eq('preparation', 'dried');
      const ids = new Set<number>();
      // average the containers that have a cost, preferring in-stock ones over used-up ones
      const priced = new Map<number, { inStock: number[]; any: number[] }>();
      for (const r of (data ?? []) as unknown as (ItemRow & { cost_per_lb: string | number | null })[]) {
        const item = normalizeItem(r);
        const inStock = isItemInStock(item);
        if (inStock) ids.add(item.herb_id);
        if (r.cost_per_lb == null) continue;
        const p = priced.get(item.herb_id) ?? { inStock: [], any: [] };
        p.any.push(Number(r.cost_per_lb));
        if (inStock) p.inStock.push(Number(r.cost_per_lb));
        priced.set(item.herb_id, p);
      }
      const avg = (xs: number[]) => xs.reduce((a, b) => a + b, 0) / xs.length;
      setStock(ids);
      setCosts(new Map([...priced].map(([id, p]) => [id, avg(p.inStock.length ? p.inStock : p.any)])));
      await refreshSaved();
    })().catch(() => {});
  }, [isLoggedIn]);

  async function refreshSaved() {
    const { data } = await supabase.from('user_tea_blends').select('id, name, goal, params, herbs, instructions, tasting_notes, updated_at').order('updated_at', { ascending: false });
    setSavedBlends((data ?? []) as SavedBlend[]);
  }

  // Disorder links load on demand.
  useEffect(() => {
    if (goal !== 'disorder' || disorderId == null) { setDisorderLinks(null); return; }
    const d = disorders.find((x) => x.id === disorderId);
    if (!d) return;
    let cancelled = false;
    (async () => {
      const [dah, dsr, dp, dai] = await Promise.all([
        supabase.from('disorder_action_herbs').select('herb_id, primary_actions ( name )').eq('disorder_id', disorderId),
        supabase.from('disorder_specific_remedies').select('herb_id').eq('disorder_id', disorderId),
        supabase.from('disorder_prescriptions').select('prescription_herbs ( herb_id )').eq('disorder_id', disorderId),
        supabase.from('disorder_actions_indicated').select('primary_actions ( name )').eq('disorder_id', disorderId),
      ]);
      if (cancelled) return;
      const actionHerbs = new Map<number, string[]>();
      for (const r of (dah.data ?? []) as any[]) {
        if (!r.primary_actions?.name) continue;
        actionHerbs.set(r.herb_id, [...(actionHerbs.get(r.herb_id) ?? []), r.primary_actions.name]);
      }
      setDisorderLinks({
        disorderId: d.id,
        systemId: d.body_system_id,
        actionHerbs,
        specificRemedies: new Set(((dsr.data ?? []) as any[]).map((r) => r.herb_id).filter(Boolean)),
        prescriptionHerbs: new Set(((dp.data ?? []) as any[]).flatMap((p) => (p.prescription_herbs ?? []).map((ph: any) => ph.herb_id)).filter(Boolean)),
        actionsIndicated: ((dai.data ?? []) as any[]).map((r) => r.primary_actions?.name).filter(Boolean),
      });
    })();
    return () => { cancelled = true; };
  }, [goal, disorderId, disorders]);

  // ─── Derived ───────────────────────────────────────────────────────────────
  const herbById = useMemo(() => new Map(herbs.map((h) => [h.id, h])), [herbs]);
  const systemName = useMemo(() => new Map(systems.map((s) => [s.id, s.name])), [systems]);
  // Classic herb pairs (herb_pairs), indexed from both sides. The note is the pair's summary, else its indications.
  const pairsByHerb = useMemo(() => {
    const m = new Map<number, PairLink[]>();
    for (const p of pairs) {
      const note = p.combined_summary?.trim()
        || p.herb_pair_indications.slice().sort((a, b) => (a.sort_order ?? 0) - (b.sort_order ?? 0)).map((i) => i.indication).join('; ');
      const source = shortSource(p.source);
      for (const [a, b] of [[p.herb1_id, p.herb2_id], [p.herb2_id, p.herb1_id]]) {
        const list = m.get(a) ?? [];
        if (!list.some((x) => x.otherId === b)) list.push({ otherId: b, source, note });
        m.set(a, list);
      }
    }
    return m;
  }, [pairs]);

  // Parent systems include their "X - Sub" children (Respiratory, Reproductive).
  const topSystems = useMemo(() => systems.filter((s) => !s.name.includes(' - ')), [systems]);
  const expandedSystemIds = useMemo(() => {
    if (systemId == null) return [];
    const name = systemName.get(systemId);
    if (!name) return [systemId];
    return [systemId, ...systems.filter((s) => s.name.startsWith(`${name} - `)).map((s) => s.id)];
  }, [systemId, systems, systemName]);

  const ready = goal === 'system'
    ? systemId != null
    : goal === 'disorder' ? disorderLinks != null && disorderLinks.disorderId === disorderId : season != null;
  const keyFor = (g: Goal, sys: number | null, dis: number | null, sea: Season | null, c: Constitution, t: number, tcm: boolean) =>
    JSON.stringify([g, g === 'system' ? sys : null, g === 'disorder' ? dis : null, sea, c.temp, c.moisture, c.tone, t, tcm]);
  const inputKey = keyFor(goal, systemId, disorderId, season, constitution, taste, includeTcm);
  // Herbs the builder may suggest on its own. TCM herbs are left out unless included, except the
  // everyday additives (goji, jujube, citrus peels...) and everyday TCM teas (chrysanthemum, honeysuckle...); search and saved blends still reach every herb.
  const builderHerbs = useMemo(() => (includeTcm ? herbs : herbs.filter((h) => !h.isTcm || h.additiveKind || h.everydayTcm)), [herbs, includeTcm]);

  const input: BuilderInput = useMemo(() => ({
    goal,
    systemIds: expandedSystemIds,
    disorder: disorderLinks,
    season,
    constitution,
    taste,
    stockOnly: stockOnly && isLoggedIn,
    stock,
  }), [goal, expandedSystemIds, disorderLinks, season, constitution, taste, stockOnly, isLoggedIn, stock]);

  const candidates = useMemo(() => (ready ? scoreCandidates(builderHerbs, input, { includeTincture: true }) : []), [ready, builderHerbs, input]);
  const teaCandidates = useMemo(() => candidates.filter((c) => c.herb.suitability !== 'tincture_better'), [candidates]);
  const tinctureSuggestions = useMemo(() => candidates.filter((c) => c.herb.suitability === 'tincture_better').slice(0, 4), [candidates]);
  const flavorCands = useMemo(() => flavorPool(builderHerbs, input), [builderHerbs, input]);
  const additiveCands = useMemo(() => additivePool(builderHerbs, input, candidates), [builderHerbs, input, candidates]);

  // A saved blend being restored: applied once the inputs it was saved with are in place.
  const pendingRestore = useRef<{ key: string; items: BlendItem[] } | null>(null);

  // Rebuild the blend whenever the inputs change.
  useEffect(() => {
    const pending = pendingRestore.current;
    if (pending) {
      if (pending.key !== inputKey || !ready) return; // still waiting for inputs / disorder links
      pendingRestore.current = null;
      setItems(pending.items);
      setSwapIndex(null);
      return;
    }
    if (!ready) { setItems([]); setTinctures([]); return; }
    setItems(buildBlend(teaCandidates, input, cupsPerDay, flavorCands, additiveCands));
    setTinctures([]);
    setEdited(false);
    setLoadedBlendId(null);
    setClonedFrom(null);
    setChoiceGroups([]);
    setBlendDescription('');
    setSaveState('idle');
    setSwapIndex(null);
    // cupsPerDay intentionally left out: changing cups keeps the blend and only rescales the day totals
  }, [ready, teaCandidates, input, flavorCands, additiveCands, inputKey]);

  useEffect(() => { setPairsOpenIndex(null); }, [items.length]);

  const regenerate = () => {
    setItems(buildBlend(teaCandidates, input, cupsPerDay, flavorCands, additiveCands));
    setEdited(false);
    setLoadedBlendId(null);
    setClonedFrom(null);
    setChoiceGroups([]);
    setBlendDescription('');
    setSwapIndex(null);
  };

  const scoredRecipes = useMemo(() => {
    return recipes
      .map((r) => {
        let match = 0;
        const why: string[] = [];
        const rs = new Set(r.recipe_body_systems.map((b) => b.body_system_id));
        if (goal === 'system' && expandedSystemIds.some((id) => rs.has(id))) { match += 2; why.push(systemName.get(systemId!) ?? 'system'); }
        if (goal === 'disorder' && disorderLinks) {
          if (r.recipe_disorders.some((d) => d.disorder_id === disorderLinks.disorderId)) { match += 3; why.push('this disorder'); }
          else if (rs.has(disorderLinks.systemId)) { match += 1; why.push(systemName.get(disorderLinks.systemId) ?? 'system'); }
        }
        if (season && r.recipe_seasons.some((s) => s.season === season)) { match += goal === 'season' ? 2 : 1; why.push(SEASON_INFO[season].label); }
        // Stock counts only real herb rows, not water, milk, sweeteners or other name-only ingredients.
        // A "choose one" group is one slot, in stock when any of its options is.
        const linked = r.recipe_herbs.filter((h) => h.herb_id != null);
        const slots = new Map<string, typeof linked>();
        linked.forEach((h, i) => {
          const key = h.choice_group ? `g:${h.choice_group}` : `h:${i}`;
          slots.set(key, [...(slots.get(key) ?? []), h]);
        });
        const slotList = [...slots.values()];
        const have = slotList.filter((opts) => opts.some((h) => stock.has(h.herb_id!))).length;
        const missing = [...new Set(slotList.filter((opts) => !opts.some((h) => stock.has(h.herb_id!)))
          .map((opts) => opts.map((h) => h.herbs?.common_name ?? h.herb_name_override ?? '').filter(Boolean).join(' or ')).filter(Boolean))];
        return { recipe: r, match, why, have, total: slotList.length, missing };
      })
      .sort((a, b) => b.match - a.match || b.have / (b.total || 1) - a.have / (a.total || 1));
  }, [ready, recipes, goal, expandedSystemIds, disorderLinks, season, stock, systemId, systemName]);
  const matchingRecipes = useMemo(() => scoredRecipes.filter((x) => x.match > 0), [scoredRecipes]);

  // Keyword / herb search across ALL recipes: every word must appear somewhere in the recipe's name, description,
  // taste, source or herbs. Recipes that match the goal/season come first; the rest are flagged as outside the filter.
  const filteredRecipes = useMemo(() => {
    const words = recipeQuery.toLowerCase().split(/\s+/).filter(Boolean);
    if (!words.length) return matchingRecipes;
    return scoredRecipes.filter(({ recipe: r }) => {
      const hay = [
        r.name, r.description, r.taste, r.source,
        ...r.recipe_herbs.flatMap((h) => [h.herbs?.common_name, h.herbs?.latin_name, ...(h.herbs?.synonyms ?? []), h.herb_name_override]),
      ].filter(Boolean).join(' ').toLowerCase();
      return words.every((w) => hay.includes(w));
    });
  }, [matchingRecipes, scoredRecipes, recipeQuery]);
  const outsideCount = filteredRecipes.filter((x) => x.match === 0).length;
  // The user's saved blends also answer the search: by name, notes, instructions or any herb (common, Latin or synonym)
  const matchingBlends = useMemo(() => {
    const words = recipeQuery.toLowerCase().split(/\s+/).filter(Boolean);
    if (!words.length || !isLoggedIn) return [];
    return savedBlends.filter((b) => {
      const hay = [
        b.name, b.tasting_notes, b.instructions,
        ...b.herbs.flatMap((h) => {
          const herb = herbById.get(h.herb_id);
          return [h.name, herb?.latin, ...(herb?.aliases ?? [])];
        }),
      ].filter(Boolean).join(' ').toLowerCase();
      return words.every((w) => hay.includes(w));
    });
  }, [recipeQuery, isLoggedIn, savedBlends, herbById]);

  const parts = items.length ? toParts(items) : [];
  const gramsPerCupTotal = items.reduce((s, i) => s + i.gramsPerCup, 0);
  const batch = batchGrams(items, cupsPerDay, batchDays);
  const GRAMS_PER_LB = 453.592;
  const batchUnpriced = batch.filter((b) => !costs.has(b.herb.id)).map((b) => b.herb.name);
  const batchPricedGrams = batch.reduce((s, b) => s + (costs.has(b.herb.id) ? b.grams : 0), 0);
  const batchCost = batch.reduce((s, b) => s + (b.grams / GRAMS_PER_LB) * (costs.get(b.herb.id) ?? 0), 0);
  const palatability = blendPalatability(items);
  const wantPal = targetPalatability(taste);
  const tilt = describeTilt(blendEnergetics(items));
  const prep = preparationFor(items);
  const notes = safetyNotes(items);
  const aromas = [...new Set(items.flatMap((i) => i.herb.aroma))];
  const colors = [...new Set(items.map((i) => i.herb.color).filter(Boolean))] as string[];
  const tspTotal = items.reduce((s, i) => s + gramsToTsp(i.gramsPerCup, herbDensity(i.herb)), 0);
  // Combination teas go out in two containers: dense parts (decoction) and light parts (infusion)
  const isLightItem = (i: { herb: TeaHerb }) => herbDensity(i.herb) === 'light';
  const splitContainers = items.some(isLightItem) && items.some((i) => !isLightItem(i));
  const containerDose = (light: boolean) => {
    const xs = items.filter((i) => isLightItem(i) === light);
    return { grams: xs.reduce((s, i) => s + i.gramsPerCup, 0), tsp: xs.reduce((s, i) => s + gramsToTsp(i.gramsPerCup, herbDensity(i.herb)), 0) };
  };
  const batchContainers = splitContainers
    ? [{ label: 'Decoction container', rows: batch.filter((b) => !isLightItem(b)) }, { label: 'Infusion container', rows: batch.filter(isLightItem) }]
    : [{ label: '', rows: batch }];
  const tasteProfile = blendTasteProfile(items);
  const tastesMissing = missingTastes(tasteProfile);
  const tastesPresent = SIX_TASTES.length - tastesMissing.length;
  // Additives (fruits, citrus, spices, bases) plus the goal's own tea herbs: salty in particular comes almost
  // only from regular herbs (nettle, oat, violet, seaweeds), never from the additive kinds.
  const tasteSuggestions = suggestAdditives([...additiveCands, ...teaCandidates.filter((c) => !c.herb.additiveKind)], items, input, tastesMissing, 8);
  // Regular (non-additive) tea herbs that add a missing taste, from ALL tea herbs; goal-relevant ones first
  const goalRelevance = new Map(candidates.map((c) => [c.herb.id, c.relevance]));
  const tasteFillers = tastesMissing.length
    ? builderHerbs
        .filter((h) => !h.additiveKind && (h.suitability === 'tea' || h.suitability === 'tea_limited')
          && h.tastes.some((t) => tastesMissing.includes(t))
          && !items.some((i) => i.herb.id === h.id)
          && (!input.stockOnly || stock.has(h.id)))
        .sort((a, b) => (goalRelevance.get(b.id) ?? 0) - (goalRelevance.get(a.id) ?? 0)
          || Number(stock.has(b.id)) - Number(stock.has(a.id))
          || b.palatability - a.palatability)
        .slice(0, 12)
    : [];
  const colorAccents = useMemo(() => {
    if (taste < 4 || !items.length) return [];
    if (items.some((i) => i.herb.color && !['green', 'brown', 'white'].includes(i.herb.color))) return [];
    const inBlend = new Set(items.map((i) => i.herb.id));
    return teaCandidates
      .concat(flavorCands)
      .filter((c) => !inBlend.has(c.herb.id) && c.herb.color && ['pink', 'red', 'purple', 'yellow', 'orange', 'blue'].includes(c.herb.color) && c.herb.palatability >= 3)
      .filter((c, i, arr) => arr.findIndex((x) => x.herb.id === c.herb.id) === i)
      .sort((a, b) => Number(b.inStock) - Number(a.inStock) || b.score - a.score)
      .slice(0, 4);
  }, [taste, items, teaCandidates, flavorCands]);

  // Classic pairs: partners worth adding for each blend herb (tea-usable, not already in the blend, respecting
  // the stock-only and TCM settings), and the same partners pooled across the whole blend for the Add panel.
  const builderHerbIds = useMemo(() => new Set(builderHerbs.map((h) => h.id)), [builderHerbs]);
  const pairPartners = (herbId: number): (PairLink & { herb: TeaHerb })[] => {
    const inBlend = new Set(items.map((i) => i.herb.id));
    return (pairsByHerb.get(herbId) ?? [])
      .map((l) => ({ ...l, herb: herbById.get(l.otherId)! }))
      .filter((l) => l.herb && !inBlend.has(l.otherId) && l.herb.suitability !== 'not_for_tea'
        && builderHerbIds.has(l.otherId) && (!input.stockOnly || stock.has(l.otherId)))
      .sort((a, b) => (goalRelevance.get(b.otherId) ?? 0) - (goalRelevance.get(a.otherId) ?? 0)
        || Number(stock.has(b.otherId)) - Number(stock.has(a.otherId))
        || Number(b.herb.suitability !== 'tincture_better') - Number(a.herb.suitability !== 'tincture_better'));
  };
  const pairSuggestions = (() => {
    const m = new Map<number, { herb: TeaHerb; links: (PairLink & { withName: string })[] }>();
    for (const it of items) {
      for (const l of pairPartners(it.herb.id)) {
        const e = m.get(l.otherId) ?? { herb: l.herb, links: [] };
        e.links.push({ ...l, withName: it.herb.name });
        m.set(l.otherId, e);
      }
    }
    return [...m.values()].sort((a, b) => b.links.length - a.links.length
      || (goalRelevance.get(b.herb.id) ?? 0) - (goalRelevance.get(a.herb.id) ?? 0)
      || Number(stock.has(b.herb.id)) - Number(stock.has(a.herb.id))
      || b.herb.palatability - a.herb.palatability);
  })();
  const pairTitle = (l: PairLink) => `Classic pair (${l.source})${l.note ? `: ${l.note}` : ''}`;

  // ─── Editing ───────────────────────────────────────────────────────────────
  const updateItems = (next: BlendItem[]) => { setItems(next); setEdited(true); setSaveState('idle'); };

  const candidateFor = (herbId: number): Candidate | { herb: TeaHerb; inStock: boolean } | null => {
    const c = candidates.find((x) => x.herb.id === herbId) ?? flavorCands.find((x) => x.herb.id === herbId) ?? additiveCands.find((x) => x.herb.id === herbId);
    if (c) return c;
    const h = herbById.get(herbId);
    return h ? { herb: h, inStock: stock.has(h.id) } : null;
  };

  const groupOf = (herbId: number) => choiceGroups.find((g) => g.options.includes(herbId));
  const choiceReason = (g: ChoiceGroup, herbId: number) => {
    const others = g.options.filter((id) => id !== herbId).map((id) => herbById.get(id)?.name.toLowerCase()).filter(Boolean);
    const label = g.label.charAt(0).toUpperCase() + g.label.slice(1);
    return `${label} choice${others.length ? ` (or ${others.join(', ')})` : ''}`;
  };

  const swapTo = (index: number, herbId: number) => {
    const c = candidateFor(herbId);
    if (!c) return;
    const old = items[index];
    const group = groupOf(old.herb.id);
    const next = makeItem(c, old.role, index, cupsPerDay, group?.options.includes(herbId) ? choiceReason(group, herbId) : undefined);
    updateItems(items.map((it, i) => (i === index ? { ...next, gramsPerCup: old.gramsPerCup } : it)));
    setSwapIndex(null);
  };

  const addHerb = (herbId: number, role: BlendRole, reason?: string) => {
    const c = candidateFor(herbId);
    if (!c) return;
    updateItems([...items, makeItem(c, role, items.length, cupsPerDay, reason)]);
    setAddOpen(false);
    setAddQuery('');
  };

  // Companion tinctures: taken alongside the tea for herbs that extract poorly in water
  const addTincture = (herbId: number) => {
    const h = herbById.get(herbId);
    if (!h || tinctures.some((t) => t.herbId === herbId)) return;
    setTinctures([...tinctures, { herbId, name: h.name, dose: mooreTinctureDose(herbId) ?? '' }]);
    setEdited(true);
    setSaveState('idle');
    setAddOpen(false);
    setAddQuery('');
  };
  // Add a pair partner: tincture-better herbs go to the companion tinctures, the rest join the tea in their likeliest role
  const addPartner = (herb: TeaHerb, withName: string, source: string) => {
    if (herb.suitability === 'tincture_better') { addTincture(herb.id); return; }
    const cand = candidates.find((c) => c.herb.id === herb.id);
    addHerb(herb.id, guessRole(herb, cand), `Pairs with ${withName} (${source})`);
    setPairsOpenIndex(null);
  };
  const updateTinctures = (next: CompanionTincture[]) => { setTinctures(next); setEdited(true); setSaveState('idle'); };

  const substitutesFor = (herbId: number): { id: number | null; name: string; inStock: boolean; note: string | null }[] =>
    substitutes
      .filter((s) => s.herb_id === herbId)
      .map((s) => {
        const h = s.substitute_herb_id ? herbById.get(s.substitute_herb_id) : null;
        return { id: s.substitute_herb_id, name: h?.name ?? s.substitute_name ?? '?', inStock: s.substitute_herb_id ? stock.has(s.substitute_herb_id) : false, note: s.note };
      });

  // ─── Saving ────────────────────────────────────────────────────────────────
  const goalText = goal === 'system'
    ? `Support the ${systemName.get(systemId ?? -1) ?? ''} system`
    : goal === 'disorder'
      ? disorders.find((d) => d.id === disorderId)?.name ?? ''
      : season ? `${SEASON_INFO[season].label} blend` : '';

  const saveBlend = async () => {
    if (!items.length) return;
    setSaveState('saving');
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { setSaveState('error'); return; }
    const row = {
      user_id: user.id,
      name: blendName.trim() || goalText || 'My tea blend',
      goal: goalText,
      params: { goal, systemId, disorderId, season, constitution, taste, cupsPerDay, tinctures, includeTcm, description: blendDescription.trim() || undefined, clonedFromRecipeId: clonedFrom?.id, choiceGroups: choiceGroups.length ? choiceGroups : undefined },
      herbs: items.map((i) => ({ herb_id: i.herb.id, name: i.herb.name, role: i.role, grams_per_cup: i.gramsPerCup })),
      instructions: [
        prep.method, ...prep.steps,
        ...(tinctures.length ? ['Companion tinctures (alongside the tea):', ...tinctures.map((t) => `${t.name}${t.dose ? `: ${t.dose}` : ''}`)] : []),
      ].join('\n'),
      tasting_notes: tastingNotes,
      updated_at: new Date().toISOString(),
    };
    const res = loadedBlendId
      ? await supabase.from('user_tea_blends').update(row).eq('id', loadedBlendId).select('id').single()
      : await supabase.from('user_tea_blends').insert(row).select('id').single();
    if (res.error) { setSaveState('error'); return; }
    setLoadedBlendId(res.data.id);
    setSaveState('saved');
    await refreshSaved();
  };

  const loadBlend = (b: SavedBlend) => {
    const p = b.params as { goal?: Goal; systemId?: number | null; disorderId?: number | null; season?: Season | null; constitution?: Constitution; taste?: number; cupsPerDay?: number; tinctures?: CompanionTincture[]; includeTcm?: boolean; description?: string; choiceGroups?: ChoiceGroup[] };
    const g = p.goal ?? goal;
    const c = p.constitution ?? constitution;
    const t = p.taste ?? taste;
    const restored: BlendItem[] = b.herbs
      .map((h) => {
        const herb = herbById.get(h.herb_id);
        return herb ? { ...makeItem({ herb, inStock: stock.has(herb.id) }, h.role, 0, p.cupsPerDay ?? 3), gramsPerCup: h.grams_per_cup } : null;
      })
      .filter((x): x is BlendItem => !!x);
    const tcm = p.includeTcm ?? false;
    const key = keyFor(g, p.systemId ?? null, p.disorderId ?? null, p.season ?? null, c, t, tcm);

    setGoal(g);
    setSystemId(p.systemId ?? null);
    setDisorderId(p.disorderId ?? null);
    setDisorderQuery(disorders.find((d) => d.id === p.disorderId)?.name ?? '');
    setSeason(p.season ?? null);
    setConstitution(c);
    setTaste(t);
    if (p.cupsPerDay) setCupsPerDay(p.cupsPerDay);
    setIncludeTcm(tcm);
    if (key === inputKey && ready) {
      setItems(restored); // inputs unchanged, so the rebuild effect won't fire
    } else {
      pendingRestore.current = { key, items: restored };
    }
    setTinctures(p.tinctures ?? []);
    setEdited(true);
    setBlendName(b.name);
    setTastingNotes(b.tasting_notes);
    setBlendDescription(p.description ?? '');
    setChoiceGroups(p.choiceGroups ?? []);
    setClonedFrom(null);
    setLoadedBlendId(b.id);
    setSaveState('idle');
  };

  // Copy a recipe into the blend editor as a new, unsaved blend ("<name> clone"). The current goal and
  // constitution stay when one is chosen; otherwise the goal comes from the recipe (disorder, body system, season).
  const cloneRecipe = (r: RecipeRow) => {
    const rows: { herb: TeaHerb; quantity: string | null; group: ChoiceGroup | null }[] = [];
    const skipped: string[] = [];
    const groups = new Map<string, ChoiceGroup>();
    for (const rh of r.recipe_herbs.slice().sort((a, b) => a.sort_order - b.sort_order)) {
      const herb = rh.herb_id != null ? herbById.get(rh.herb_id) : undefined;
      if (!herb) { if (!rh.choice_group) skipped.push(rh.herbs?.common_name ?? rh.herb_name_override ?? '?'); continue; }
      if (rh.choice_group) {
        // "Choose one" group: one option joins the blend (picked below), the rest become its swap choices
        const g = groups.get(rh.choice_group);
        if (g) { if (!g.options.includes(herb.id)) g.options.push(herb.id); continue; }
        const ng: ChoiceGroup = { label: rh.choice_group, options: [herb.id] };
        groups.set(rh.choice_group, ng);
        rows.push({ herb, quantity: rh.quantity, group: ng });
        continue;
      }
      if (rows.some((x) => x.herb.id === herb.id)) continue; // same herb listed twice: keep the first amount
      rows.push({ herb, quantity: rh.quantity, group: null });
    }
    // Each group's pick: the option that best suits the constitution (and season), then stock, then recipe order
    for (const row of rows) {
      if (!row.group) continue;
      const opts = row.group.options.map((id) => herbById.get(id)).filter((h): h is TeaHerb => !!h && !rows.some((x) => x !== row && x.herb.id === h.id));
      if (opts.length) row.herb = pickChoiceOption(opts, constitution, season, stock);
    }
    const groupList = [...groups.values()];
    const grams = recipeGrams(rows);
    const cloned: BlendItem[] = rows.map((row, i) => {
      const cand = candidates.find((c) => c.herb.id === row.herb.id);
      const role = guessRole(row.herb, cand);
      const base = cand ?? { herb: row.herb, inStock: stock.has(row.herb.id), relevantActions: [...new Set(row.herb.actions.map((a) => a.name))] };
      return { ...makeItem(base, role, i, cupsPerDay, row.group ? choiceReason(row.group, row.herb.id) : undefined), gramsPerCup: grams[i] };
    });

    if (ready) {
      setItems(cloned); // inputs unchanged, so the rebuild effect won't fire
    } else {
      const dis = r.recipe_disorders.map((d) => disorders.find((x) => x.id === d.disorder_id)).find(Boolean);
      const sysId = r.recipe_body_systems[0]?.body_system_id;
      const sysName = sysId != null ? systemName.get(sysId) : undefined;
      // Sub-systems ("Respiratory - Upper") aren't offered in the picker: use the parent
      const parentId = sysName?.includes(' - ') ? topSystems.find((s) => s.name === sysName.split(' - ')[0])?.id ?? sysId : sysId;
      const sea = r.recipe_seasons[0]?.season ?? null;
      const g: Goal = dis ? 'disorder' : parentId != null ? 'system' : 'season';
      const nextSys = g === 'system' ? parentId ?? null : systemId;
      const nextDis = g === 'disorder' ? dis!.id : disorderId;
      const nextSea = g === 'season' ? sea : season;
      setGoal(g);
      setSystemId(nextSys);
      setDisorderId(nextDis);
      if (g === 'disorder') setDisorderQuery(dis!.name);
      setSeason(nextSea);
      pendingRestore.current = { key: keyFor(g, nextSys, nextDis, nextSea, constitution, taste, includeTcm), items: cloned };
    }
    setTinctures([]);
    setEdited(true);
    setSwapIndex(null);
    setBlendName(`${r.name} clone`);
    setBlendDescription(r.description ?? '');
    setTastingNotes('');
    setClonedFrom({ id: r.id, name: r.name, skipped, tinctureBest: r.preparation_label === 'Tincture' });
    setChoiceGroups(groupList);
    setLoadedBlendId(null);
    setSaveState('idle');
    setTimeout(() => blendRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 100);
  };

  // Bookmarked recipes for the Saved panel, in recipe order
  const bookmarkedRecipes = useMemo(
    () => (bookmarkedRecipeIds?.size ? recipes.filter((r) => bookmarkedRecipeIds.has(r.id)) : []),
    [recipes, bookmarkedRecipeIds],
  );
  // With no saved blends, open the panel on the Recipes tab
  const activeSavedTab = savedTab === 'blends' && savedBlends.length === 0 ? 'recipes' : savedTab === 'recipes' && bookmarkedRecipes.length === 0 ? 'blends' : savedTab;

  // A recipe page asked to open its recipe here: clone it once the recipes have loaded
  const handledCloneRequest = useRef<number | null>(null);
  useEffect(() => {
    if (!cloneRequest || loading || handledCloneRequest.current === cloneRequest.n) return;
    const r = recipes.find((x) => x.id === cloneRequest.recipeId);
    if (!r) return;
    handledCloneRequest.current = cloneRequest.n;
    cloneRecipe(r);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [cloneRequest, loading, recipes]);

  const deleteBlend = async (id: number) => {
    if (!window.confirm('Delete this saved blend?')) return;
    await supabase.from('user_tea_blends').delete().eq('id', id);
    if (loadedBlendId === id) setLoadedBlendId(null);
    await refreshSaved();
  };

  // ─── Render ────────────────────────────────────────────────────────────────
  if (loading) return <div className="text-center py-12 text-gray-400">Loading tea herbs…</div>;
  if (loadError) return <div className="text-center py-12 text-red-600">{loadError}</div>;

  const filteredDisorders = disorderQuery.trim()
    ? disorders.filter((d) => d.name.toLowerCase().includes(disorderQuery.trim().toLowerCase()))
    : disorders;
  const addPool = (addQuery.trim()
    ? herbs.filter((h) => {
        // Search also finds tincture-better herbs (added with a warning, or as a companion tincture); never not_for_tea
        if (h.suitability === 'not_for_tea') return false;
        const q = addQuery.trim().toLowerCase();
        return [h.name, h.latin, ...(h.aliases ?? [])].some((t) => t.toLowerCase().includes(q));
      })
    : teaCandidates.map((c) => c.herb)
  ).filter((h) => !items.some((i) => i.herb.id === h.id)).slice(0, 12);

  // One herb in the Add panel: name, stock tick, taste dots, then a button per role (+ = Flavor).
  const renderAddChip = (h: TeaHerb, additive = false) => {
    const fills = h.tastes.filter((t) => tastesMissing.includes(t));
    return (
      <span
        key={h.id}
        title={h.tastes.length ? `Tastes: ${h.tastes.join(', ')}${fills.length ? ` (adds ${fills.join(', ')})` : ''}` : undefined}
        className={`inline-flex items-center rounded-full border text-sm overflow-hidden bg-white dark:bg-gray-800 ${fills.length ? 'border-amber-400 ring-1 ring-amber-300 dark:border-amber-600' : 'border-green-200 dark:border-gray-600'}`}
      >
        <span className="px-2 py-0.5 text-gray-700 dark:text-gray-200 inline-flex items-center gap-1">
          {h.name}
          {stock.has(h.id) && <CheckCircleIcon className="inline w-3.5 h-3.5 text-green-600" />}
          {h.tastes.length > 0 && (
            <span className="inline-flex gap-0.5 ml-0.5" aria-hidden="true">
              {h.tastes.map((t) => <span key={t} className={`w-1.5 h-1.5 rounded-full ${TASTE_INFO[t].bar}`} />)}
            </span>
          )}
        </span>
        {(additive ? (['flavor'] as BlendRole[]) : (['activate', 'build', 'cleanse', 'support', 'flavor'] as BlendRole[])).map((r) => (
          <button key={r} onClick={() => addHerb(h.id, r)} title={`Add to the tea as ${ROLE_INFO[r].label}${h.suitability === 'tincture_better' ? ` (weak in water${h.teaNote ? `: ${h.teaNote}` : ''})` : ''}`} className="px-1.5 py-0.5 text-xs text-gray-500 hover:bg-green-100 dark:hover:bg-gray-700 border-l border-green-100 dark:border-gray-700">
            {ROLE_INFO[r].letter}
          </button>
        ))}
        {h.suitability === 'tincture_better' && (
          <button onClick={() => addTincture(h.id)} title={`Add as a companion tincture taken alongside the tea${h.teaNote ? `. ${h.teaNote}` : ''}`} className="px-1.5 py-0.5 text-xs font-medium text-purple-700 dark:text-purple-300 bg-purple-50 dark:bg-purple-900/30 hover:bg-purple-100 border-l border-green-100 dark:border-gray-700">
            Tincture
          </button>
        )}
      </span>
    );
  };

  return (
    <div className="max-w-7xl mx-auto">
      <div className="mb-6">
        <h2 className="text-3xl font-bold text-green-800 dark:text-green-300">Tea Builder</h2>
        <p className="text-sm text-gray-600 dark:text-gray-400 mt-1 max-w-3xl">
          Pick what the tea is for, then tune it to the person and the palate. Blends follow the ABCs formula
          (Activate, Build, Cleanse, Support) from Herbal Academy&apos;s Tea Blending 101, with doses kept near the low end
          of each herb&apos;s range because blended herbs work together.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* ─── Controls ─────────────────────────────────────────────────── */}
        <div className="space-y-4">
          <section className={`${CARD} p-4`}>
            <p className={`${LABEL} mb-2`}>What is the tea for?</p>
            <Segmented
              value={goal}
              options={[{ value: 'system', label: 'Body system' }, { value: 'disorder', label: 'Disorder' }, { value: 'season', label: 'Season' }]}
              onChange={(v) => setGoal(v as Goal)}
            />
            {goal === 'system' && (
              <select
                value={systemId ?? ''}
                onChange={(e) => setSystemId(e.target.value ? Number(e.target.value) : null)}
                className="mt-3 w-full rounded-lg border border-green-300 dark:border-gray-600 bg-white dark:bg-gray-900 px-3 py-2 text-sm text-gray-800 dark:text-gray-200"
              >
                <option value="">Choose a body system…</option>
                {topSystems.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
              </select>
            )}
            {goal === 'disorder' && (
              <div className="mt-3">
                <input
                  value={disorderQuery}
                  onChange={(e) => { setDisorderQuery(e.target.value); setDisorderId(null); }}
                  placeholder="Search disorders (e.g. insomnia, cough)…"
                  className="w-full rounded-lg border border-green-300 dark:border-gray-600 bg-white dark:bg-gray-900 px-3 py-2 text-sm text-gray-800 dark:text-gray-200"
                />
                {disorderId == null && (
                  <div className="mt-1 max-h-56 overflow-y-auto rounded-lg border border-gray-100 dark:border-gray-700">
                    {filteredDisorders.slice(0, 60).map((d) => (
                      <button
                        key={d.id}
                        onClick={() => { setDisorderId(d.id); setDisorderQuery(d.name); }}
                        className="w-full text-left px-3 py-1.5 text-sm hover:bg-green-50 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-300"
                      >
                        {d.name} <span className="text-xs text-gray-400">{systemName.get(d.body_system_id)}</span>
                      </button>
                    ))}
                  </div>
                )}
                {disorderLinks && disorderLinks.actionsIndicated.length > 0 && (
                  <p className="mt-2 text-xs text-gray-500 dark:text-gray-400">
                    Actions indicated: {disorderLinks.actionsIndicated.join(', ')}
                  </p>
                )}
              </div>
            )}
          </section>

          <section className={`${CARD} p-4`}>
            <p className={`${LABEL} mb-2`}>Season {goal !== 'season' && <span className="normal-case tracking-normal font-normal">(optional)</span>}</p>
            <div className="grid grid-cols-4 gap-1">
              {SEASONS.map((s) => (
                <button
                  key={s}
                  onClick={() => setSeason(season === s ? null : s)}
                  className={`px-2 py-1.5 rounded-lg text-sm border transition-colors ${season === s ? 'bg-green-600 text-white border-green-600' : 'bg-white dark:bg-gray-900 text-green-800 dark:text-green-300 border-green-200 dark:border-gray-600 hover:bg-green-50'}`}
                >
                  {SEASON_INFO[s].label}
                </button>
              ))}
            </div>
            {season && <p className="mt-2 text-xs text-gray-500 dark:text-gray-400">{SEASON_INFO[season].blurb}</p>}
          </section>

          <section className={`${CARD} p-4 space-y-3`}>
            <p className={LABEL}>Constitution (tissue state)</p>
            <Axis label="Temperature" value={constitution.temp} options={[['hot', 'Hot'], ['cold', 'Cold']]} onChange={(v) => setConstitution({ ...constitution, temp: v as Constitution['temp'] })} />
            <Axis label="Moisture" value={constitution.moisture} options={[['damp', 'Damp'], ['dry', 'Dry']]} onChange={(v) => setConstitution({ ...constitution, moisture: v as Constitution['moisture'] })} />
            <Axis label="Tone" value={constitution.tone} options={[['tense', 'Tense'], ['lax', 'Lax']]} onChange={(v) => setConstitution({ ...constitution, tone: v as Constitution['tone'] })} />
            <p className="text-xs text-gray-500 dark:text-gray-400">Herbs that oppose the state are favored (hot gets cooling, damp gets drying, tense gets relaxing).</p>
          </section>

          <section className={`${CARD} p-4`}>
            <div className="flex items-baseline justify-between mb-2">
              <p className={LABEL}>How tasty?</p>
              <span className="text-sm font-medium text-green-800 dark:text-green-300">{TASTE_LABELS[taste]}</span>
            </div>
            <input type="range" min={1} max={5} step={1} value={taste} onChange={(e) => setTaste(Number(e.target.value))} className="w-full accent-green-600" />
            <p className="mt-1 text-xs text-gray-500 dark:text-gray-400">
              {taste <= 2 ? 'Effect first; bitter herbs are fine.' : taste >= 4 ? 'Very bitter herbs are left out and a flavor herb is added if needed.' : 'Leans toward pleasant herbs and adds a flavor herb if the blend is flat.'}
            </p>
          </section>

          <section className={`${CARD} p-4`}>
            <p className={`${LABEL} mb-2`}>My stock</p>
            {isLoggedIn ? (
              <>
                <label className="flex items-center gap-2 text-sm text-gray-700 dark:text-gray-300 cursor-pointer">
                  <input type="checkbox" checked={stockOnly} onChange={(e) => setStockOnly(e.target.checked)} className="accent-green-600" />
                  Only use herbs I have dried ({stock.size})
                </label>
                <p className="mt-1 text-xs text-gray-500 dark:text-gray-400">Counts dried-herb items in your inventory. In-stock herbs are also favored when this is off.</p>
              </>
            ) : (
              <p className="text-xs text-gray-500 dark:text-gray-400">Log in to see which herbs you have and to save blends.</p>
            )}
          </section>

          <section className={`${CARD} p-4`}>
            <p className={`${LABEL} mb-2`}>Traditions</p>
            <label className="flex items-center gap-2 text-sm text-gray-700 dark:text-gray-300 cursor-pointer">
              <input type="checkbox" checked={includeTcm} onChange={(e) => setIncludeTcm(e.target.checked)} className="accent-green-600" />
              Include TCM herbs in suggestions
            </label>
            <p className="mt-1 text-xs text-gray-500 dark:text-gray-400">
              When off, TCM materia medica herbs are left out of the auto-built blend and Best Matches (everyday ones like chrysanthemum, honeysuckle, goji and jujube stay). Search always finds them.
            </p>
          </section>

          {isLoggedIn && (savedBlends.length > 0 || bookmarkedRecipes.length > 0) && (
            <details className={`${CARD} p-4 group`}>
              <summary className={`${LABEL} cursor-pointer list-none flex items-center justify-between select-none`}>
                <span>Saved ({savedBlends.length + bookmarkedRecipes.length})</span>
                <ChevronRightIcon className="w-4 h-4 transition-transform group-open:rotate-90" />
              </summary>
              <div className="flex gap-1 mt-2 mb-2 border-b border-gray-200 dark:border-gray-700">
                {([['blends', `Blends (${savedBlends.length})`], ['recipes', `Recipes (${bookmarkedRecipes.length})`]] as const).map(([key, label]) => (
                  <button
                    key={key}
                    onClick={() => setSavedTab(key)}
                    className={`px-3 py-1 text-sm -mb-px border-b-2 ${activeSavedTab === key ? 'border-green-600 text-green-900 dark:text-green-200 font-semibold' : 'border-transparent text-gray-500 hover:text-green-800 dark:hover:text-green-300'}`}
                  >
                    {label}
                  </button>
                ))}
              </div>
              {activeSavedTab === 'blends' ? (
                savedBlends.length ? (
                  <ul className="space-y-1">
                    {savedBlends.map((b) => (
                      <li key={b.id} className="flex items-center gap-2">
                        <button onClick={() => loadBlend(b)} className={`flex-1 text-left text-sm px-2 py-1 rounded hover:bg-green-50 dark:hover:bg-gray-700 ${loadedBlendId === b.id ? 'font-semibold text-green-900 dark:text-green-200' : 'text-gray-700 dark:text-gray-300'}`}>
                          {b.name}
                          <span className="block text-xs text-gray-400">{b.herbs.map((h) => h.name).join(', ')}</span>
                        </button>
                        <button onClick={() => deleteBlend(b.id)} className="p-1 text-gray-400 hover:text-red-600" aria-label="Delete blend"><TrashIcon className="w-4 h-4" /></button>
                      </li>
                    ))}
                  </ul>
                ) : <p className="text-xs text-gray-500 dark:text-gray-400">No saved blends yet.</p>
              ) : bookmarkedRecipes.length ? (
                <ul className="space-y-1">
                  {bookmarkedRecipes.map((r) => {
                    const sysId = r.recipe_body_systems[0]?.body_system_id;
                    return (
                      <li key={r.id} className="flex items-center gap-1">
                        <button
                          onClick={() => cloneRecipe(r)}
                          title="Clone this recipe into the blend editor"
                          className={`flex-1 text-left text-sm px-2 py-1 rounded hover:bg-green-50 dark:hover:bg-gray-700 ${clonedFrom?.id === r.id ? 'font-semibold text-green-900 dark:text-green-200' : 'text-gray-700 dark:text-gray-300'}`}
                        >
                          {r.name}
                          <span className="block text-xs text-gray-400">
                            {r.recipe_herbs.slice().sort((a, b) => a.sort_order - b.sort_order).map((h) => h.herbs?.common_name ?? h.herb_name_override).filter(Boolean).join(', ')}
                          </span>
                        </button>
                        {sysId != null && (
                          <button onClick={() => onRecipeClick(r.id, sysId)} className="p-1 text-gray-400 hover:text-green-700" title="View the full recipe page" aria-label="View recipe page"><ArrowTopRightOnSquareIcon className="w-4 h-4" /></button>
                        )}
                        <button onClick={() => onToggleRecipeBookmark?.(r.id)} className="p-1 text-gray-400 hover:text-red-600" title="Remove bookmark" aria-label="Remove bookmark"><TrashIcon className="w-4 h-4" /></button>
                      </li>
                    );
                  })}
                </ul>
              ) : <p className="text-xs text-gray-500 dark:text-gray-400">No bookmarked recipes yet.</p>}
            </details>
          )}
        </div>

        {/* ─── Results ──────────────────────────────────────────────────── */}
        <div className="lg:col-span-2 space-y-6">
          {(matchingRecipes.length > 0 || recipeQuery.trim() !== '' || !ready) && (
            <section>
              <div className="flex flex-wrap items-center justify-between gap-2 mb-2">
                <h3 className="text-lg font-semibold text-green-800 dark:text-green-300">{ready ? 'Matching recipes' : 'Search recipes and saved blends'}</h3>
                <div className="relative w-full sm:w-64">
                  <input
                    type="search"
                    value={recipeQuery}
                    onChange={(e) => setRecipeQuery(e.target.value)}
                    placeholder="Filter by keyword or herb"
                    className="w-full rounded-lg border border-green-200 dark:border-gray-600 bg-white dark:bg-gray-800 px-3 py-1.5 text-sm text-gray-800 dark:text-gray-100 focus:outline-none focus:ring-2 focus:ring-green-400"
                  />
                </div>
              </div>
              {recipeQuery.trim() && (
                <p className="text-xs text-gray-500 dark:text-gray-400 mb-2">
                  {ready ? (
                    <>
                      {filteredRecipes.length - outsideCount} of {matchingRecipes.length} matching recipes contain &ldquo;{recipeQuery.trim()}&rdquo;
                      {outsideCount > 0 && <>, plus {outsideCount} from outside your selection (dashed, listed after)</>}
                    </>
                  ) : (
                    <>{filteredRecipes.length} recipe{filteredRecipes.length === 1 ? '' : 's'} contain &ldquo;{recipeQuery.trim()}&rdquo;</>
                  )}
                  {matchingBlends.length > 0 && <>; {matchingBlends.length} of your saved blend{matchingBlends.length === 1 ? '' : 's'} shown first</>}
                </p>
              )}
              {matchingBlends.length > 0 && (
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 mb-3">
                  {matchingBlends.map((b) => {
                    const have = b.herbs.filter((h) => stock.has(h.herb_id)).length;
                    return (
                      <button
                        key={`blend-${b.id}`}
                        onClick={() => loadBlend(b)}
                        className={`rounded-xl border-2 p-3 text-left transition-colors bg-indigo-50/70 dark:bg-indigo-950/30 hover:border-indigo-500 ${loadedBlendId === b.id ? 'border-indigo-500' : 'border-indigo-300 dark:border-indigo-700'}`}
                      >
                        <div className="flex items-start justify-between gap-2">
                          <span className="font-semibold text-gray-800 dark:text-gray-100">
                            <span className="mr-1.5 align-middle text-[10px] font-semibold uppercase tracking-wide rounded bg-indigo-600 text-white px-1.5 py-0.5">My blend</span>
                            {b.name}
                          </span>
                          {b.herbs.length > 0 && (
                            <StockBadge have={have} total={b.herbs.length} missing={[...new Set(b.herbs.filter((h) => !stock.has(h.herb_id)).map((h) => h.name))]} />
                          )}
                        </div>
                        <p className="text-xs text-gray-500 dark:text-gray-400 mt-1">{b.herbs.map((h) => h.name).join(', ')}</p>
                        <p className="text-[11px] text-indigo-700 dark:text-indigo-300 mt-1">
                          Click to load it in the blend editor{b.tasting_notes ? ` · ${b.tasting_notes.slice(0, 80)}${b.tasting_notes.length > 80 ? '…' : ''}` : ''}
                        </p>
                      </button>
                    );
                  })}
                </div>
              )}
              {filteredRecipes.length === 0 && matchingBlends.length === 0 && (
                <p className="text-sm text-gray-500 dark:text-gray-400">No recipes or saved blends contain that keyword or herb.</p>
              )}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {(showAllRecipes ? filteredRecipes : filteredRecipes.slice(0, 6)).map(({ recipe, why, have, total, match, missing }) => (
                  <div
                    key={recipe.id}
                    className={`relative flex flex-col ${match > 0 || !ready
                      ? `${CARD} hover:border-green-400 transition-colors`
                      : 'rounded-xl border-2 border-dashed border-amber-300 dark:border-amber-700 bg-amber-50/60 dark:bg-gray-800/60 hover:border-amber-500 transition-colors'} ${clonedFrom?.id === recipe.id ? 'ring-2 ring-green-400' : ''}`}
                  >
                  <button
                    onClick={() => onRecipeClick(recipe.id, recipe.recipe_body_systems[0]?.body_system_id ?? 0)}
                    title="Open the recipe"
                    className="flex-1 p-3 pb-2 text-left"
                  >
                    <div className="flex items-start justify-between gap-2">
                      <span className="font-semibold text-gray-800 dark:text-gray-100">{recipe.name}</span>
                      {isLoggedIn && total > 0 && <StockBadge have={have} total={total} missing={missing} />}
                    </div>
                    <p className={`text-xs text-gray-500 dark:text-gray-400 mt-1 ${isLoggedIn && onToggleRecipeBookmark ? 'pr-8' : ''}`}>
                      {recipeHerbSummary(recipe)}
                    </p>
                    {match > 0 || !ready ? (
                      <p className="text-[11px] text-gray-400 mt-1">
                        {why.length
                          ? `Matches: ${why.join(', ')}`
                          : recipe.recipe_body_systems.map((x) => systemName.get(x.body_system_id)).filter(Boolean).join(', ')}
                        {recipe.taste ? ` · ${recipe.taste}` : ''}
                      </p>
                    ) : (
                      <p className="text-[11px] text-amber-700 dark:text-amber-400 mt-1">
                        Outside your selection
                        {recipe.recipe_body_systems.length > 0 && ` · ${recipe.recipe_body_systems.map((b) => systemName.get(b.body_system_id)).filter(Boolean).join(', ')}`}
                        {recipe.taste ? ` · ${recipe.taste}` : ''}
                      </p>
                    )}
                  </button>
                  {/* Bookmark sits under the stock badge, outside the card's open-recipe button */}
                  {isLoggedIn && onToggleRecipeBookmark && (
                    <RecipeBookmarkButton
                      className="absolute right-2 top-10"
                      bookmarked={bookmarkedRecipeIds?.has(recipe.id) ?? false}
                      onToggle={() => onToggleRecipeBookmark(recipe.id)}
                    />
                  )}
                  <div className="px-3 pb-2 flex justify-end gap-2">
                    <button
                      onClick={() => cloneRecipe(recipe)}
                      title="Copy this recipe into the blend editor below to change it and save it as your own blend"
                      className="inline-flex items-center gap-1 text-xs px-2 py-0.5 rounded-md border border-green-300 dark:border-gray-600 text-green-800 dark:text-green-300 hover:bg-green-50 dark:hover:bg-gray-700"
                    >
                      <DocumentDuplicateIcon className="w-3.5 h-3.5" /> Clone to blend
                    </button>
                  </div>
                  </div>
                ))}
              </div>
              {filteredRecipes.length > 6 && (
                <button
                  onClick={() => setShowAllRecipes((v) => !v)}
                  className="mt-2 text-sm text-green-800 dark:text-green-300 underline hover:no-underline"
                >
                  {showAllRecipes ? 'Show fewer' : `Show all ${filteredRecipes.length} recipes`}
                </button>
              )}
            </section>
          )}
          {!ready ? (
            <div className={`${CARD} p-8 text-center text-gray-500 dark:text-gray-400`}>
              {goal === 'system' ? 'Choose a body system to start.' : goal === 'disorder' ? 'Search for a disorder to start.' : 'Choose a season to start.'}
            </div>
          ) : (
            <>

              <section ref={blendRef} className={`${CARD} p-4 sm:p-5 scroll-mt-4`}>
                <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
                  <div>
                    <h3 className="text-lg font-semibold text-green-800 dark:text-green-300">{clonedFrom ? (blendName.trim() || `${clonedFrom.name} clone`) : 'Suggested blend'}</h3>
                    <p className="text-xs text-gray-500 dark:text-gray-400">
                      {clonedFrom ? <>Cloned from recipe <button onClick={() => onRecipeClick(clonedFrom.id, recipes.find((x) => x.id === clonedFrom.id)?.recipe_body_systems[0]?.body_system_id ?? 0)} className="underline hover:no-underline">{clonedFrom.name}</button> · {goalText}</> : goalText}
                      {edited && !clonedFrom ? ' · edited' : ''}
                    </p>
                  </div>
                  <div className="flex gap-2">
                    <button onClick={() => setAddOpen((o) => !o)} className="px-3 py-1.5 rounded-lg text-sm border border-green-300 text-green-800 dark:text-green-300 hover:bg-green-50 dark:hover:bg-gray-700 flex items-center gap-1">
                      <PlusIcon className="w-4 h-4" /> Add herb
                    </button>
                    <button onClick={regenerate} className="px-3 py-1.5 rounded-lg text-sm border border-green-300 text-green-800 dark:text-green-300 hover:bg-green-50 dark:hover:bg-gray-700 flex items-center gap-1">
                      <ArrowPathIcon className="w-4 h-4" /> Rebuild
                    </button>
                  </div>
                </div>

                {(clonedFrom || blendDescription) && (
                  <div className="mb-3 space-y-1.5">
                    {blendDescription && <p className="text-sm text-gray-700 dark:text-gray-300 whitespace-pre-line">{blendDescription}</p>}
                    {clonedFrom && (
                      <p className="text-xs text-gray-500 dark:text-gray-400">
                        Amounts follow the recipe&apos;s proportions, scaled to about 5 g per cup; roles are the builder&apos;s best guess for each herb.
                        {choiceGroups.length > 0 && <> Where the recipe offers a choice, the option that best suits your constitution (then your stock) was picked; the others are first in that row&apos;s swap list.</>} Change anything, then save it as a new blend.
                        {clonedFrom.skipped.length > 0 && <> Not carried over (no tea data): {clonedFrom.skipped.join(', ')}.</>}
                      </p>
                    )}
                    {clonedFrom?.tinctureBest && (
                      <p className="text-xs rounded border border-purple-200 bg-purple-50 text-purple-900 dark:bg-purple-950/30 dark:border-purple-800 dark:text-purple-200 px-2 py-1">
                        The source recommends this formula as a tincture or glycerite (1-2 mL in a little water, 2-3x/day). As a tea it will be gentler; use the companion tinctures below for any herb you want at full strength.
                      </p>
                    )}
                  </div>
                )}

                <details className="mb-3 rounded-lg bg-gray-50 dark:bg-gray-900 border border-gray-100 dark:border-gray-700 px-3 py-2 text-sm">
                  <summary className="cursor-pointer text-green-800 dark:text-green-300">What do the roles mean?</summary>
                  <div className="mt-2 space-y-2 text-gray-700 dark:text-gray-300">
                    <p className="text-xs text-gray-500 dark:text-gray-400">
                      The ABCs formula (Tea Blending 101, after Steven Horne): each herb has a job in the blend.
                      The builder picks the strongest herb for each job and keeps the best three or four; a blend does not need all four.
                    </p>
                    <ul className="space-y-1.5">
                      {(Object.keys(ROLE_HELP) as BlendRole[]).map((r) => (
                        <li key={r} className="flex gap-2">
                          <span className={`shrink-0 h-fit text-xs font-semibold rounded border px-1.5 ${ROLE_INFO[r].badge}`}>{ROLE_INFO[r].label}</span>
                          <span>{ROLE_HELP[r]}</span>
                        </li>
                      ))}
                    </ul>
                    <p className="text-xs text-gray-500 dark:text-gray-400">
                      <strong>Changing a role</strong> does not change the amounts (edit the grams for that). It changes which herbs the
                      swap button (↻) offers, and it is saved with the blend so you remember why each herb is there. Many herbs fit
                      more than one role, so relabel one when its job in your blend differs from the builder&apos;s pick.
                    </p>
                  </div>
                </details>

                {addOpen && (
                  <div className="mb-3 p-3 rounded-lg bg-green-50 dark:bg-gray-900 border border-green-100 dark:border-gray-700">
                    <input
                      autoFocus
                      value={addQuery}
                      onChange={(e) => setAddQuery(e.target.value)}
                      placeholder="Search tea herbs, or pick from the best matches…"
                      className="w-full rounded-lg border border-green-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-3 py-1.5 text-sm"
                    />
                    {!addQuery.trim() && <p className="mt-2 text-[11px] font-semibold uppercase tracking-wide text-gray-500 dark:text-gray-400">Best matches for this goal</p>}
                    <div className="mt-1 flex flex-wrap gap-1.5">
                      {addPool.map((h) => renderAddChip(h))}
                      {!addPool.length && <span className="text-xs text-gray-400">No tea herbs match.</span>}
                    </div>
                    {!addQuery.trim() && pairSuggestions.length > 0 && (
                      <div className="mt-3">
                        <p className="text-[11px] font-semibold uppercase tracking-wide text-gray-500 dark:text-gray-400">
                          Classic pairings for your blend
                          <span className="normal-case font-normal tracking-normal"> - partners of herbs already in it; ★ also fits your goal</span>
                        </p>
                        <div className="mt-1 flex flex-wrap gap-1.5">
                          {(showAllPairs ? pairSuggestions : pairSuggestions.slice(0, 6)).map(({ herb: h, links }) => (
                            <button
                              key={h.id}
                              onClick={() => addPartner(h, links[0].withName, links[0].source)}
                              title={links.map((l) => `${l.withName}: ${pairTitle(l)}`).join('\n') + (h.suitability === 'tincture_better' ? '\nAdds as a companion tincture (extracts poorly in water)' : '')}
                              className="inline-flex items-center gap-1 rounded-full border border-teal-200 dark:border-teal-800 bg-white dark:bg-gray-800 px-2 py-0.5 text-sm text-gray-700 dark:text-gray-200 hover:bg-teal-50 dark:hover:bg-teal-900/30"
                            >
                              {(goalRelevance.get(h.id) ?? 0) > 0 && <span className="text-green-700 dark:text-green-400 text-xs">★</span>}
                              {h.name}
                              {stock.has(h.id) && <CheckCircleIcon className="w-3.5 h-3.5 text-green-600" />}
                              <span className="text-[11px] text-teal-700 dark:text-teal-300">pairs with {links.map((l) => l.withName.replace(/ \(.*\)$/, '')).join(' & ')}</span>
                              {h.suitability === 'tincture_better' && <span className="text-[10px] px-1 rounded bg-purple-100 text-purple-800">tincture</span>}
                            </button>
                          ))}
                        </div>
                        {pairSuggestions.length > 6 && (
                          <button onClick={() => setShowAllPairs((v) => !v)} className="mt-1 text-xs text-green-800 dark:text-green-300 underline hover:no-underline">
                            {showAllPairs ? 'Show fewer' : `Show all ${pairSuggestions.length} pairings`}
                          </button>
                        )}
                      </div>
                    )}
                    {!addQuery.trim() && (
                      <div className="mt-3 space-y-2">
                        <p className="text-[11px] font-semibold uppercase tracking-wide text-gray-500 dark:text-gray-400">
                          Additives to round out the taste
                          {tastesMissing.length > 0 && <span className="normal-case font-normal tracking-normal"> - highlighted ones add what the blend lacks ({tastesMissing.map((t) => TASTE_INFO[t].label.toLowerCase()).join(', ')})</span>}
                        </p>
                        {tasteFillers.length > 0 && (
                          <div>
                            <p className="text-xs text-gray-500 dark:text-gray-400 mb-1">
                              Herbs that add {tastesMissing.map((t) => TASTE_INFO[t].label.toLowerCase()).join(' or ')}
                              <span className="text-gray-400"> - ★ also fits your goal</span>
                            </p>
                            <div className="flex flex-wrap gap-1.5">
                              {tasteFillers.map((h) => (
                                <span key={h.id} className="inline-flex items-center gap-0.5">
                                  {(goalRelevance.get(h.id) ?? 0) > 0 && <span className="text-green-700 dark:text-green-400 text-xs" title="Also acts on your goal">★</span>}
                                  {renderAddChip(h)}
                                </span>
                              ))}
                            </div>
                          </div>
                        )}
                        {(Object.keys(ADDITIVE_KIND_LABEL) as AdditiveKind[]).map((kind) => {
                          const list = additiveCands
                            .filter((c) => c.herb.additiveKind === kind && !items.some((i) => i.herb.id === c.herb.id))
                            .sort((a, b) => b.herb.tastes.filter((t) => tastesMissing.includes(t)).length - a.herb.tastes.filter((t) => tastesMissing.includes(t)).length || b.score - a.score);
                          if (!list.length) return null;
                          return (
                            <div key={kind}>
                              <p className="text-xs text-gray-500 dark:text-gray-400 mb-1">{ADDITIVE_KIND_LABEL[kind]}</p>
                              <div className="flex flex-wrap gap-1.5">
                                {list.map((c) => renderAddChip(c.herb, true))}
                              </div>
                            </div>
                          );
                        })}
                      </div>
                    )}
                  </div>
                )}

                {items.length === 0 ? (
                  <p className="text-sm text-gray-500 dark:text-gray-400 py-6 text-center">
                    No tea herbs fit these settings{stockOnly ? ' from your stock' : ''}. Try lowering the taste setting{stockOnly ? ' or turning off stock-only' : ''}.
                  </p>
                ) : (
                  <div className="overflow-x-auto">
                    <table className="w-full text-sm">
                      <thead>
                        <tr className="text-left text-[10px] uppercase tracking-widest text-gray-400 border-b border-gray-100 dark:border-gray-700">
                          <th className="py-2 pr-2">Role</th>
                          <th className="py-2 pr-2">Herb</th>
                          <th className="py-2 pr-2 text-right">Parts</th>
                          <th className="py-2 pr-2 text-right">Per cup</th>
                          <th className="py-2 pr-2 text-right">Per day</th>
                          <th className="py-2" />
                        </tr>
                      </thead>
                      <tbody>
                        {items.map((it, idx) => {
                          const dens = herbDensity(it.herb);
                          const perDay = it.gramsPerCup * cupsPerDay;
                          const r = it.doseRange;
                          const doseFlag = r ? (perDay > r.max * 1.05 ? 'above' : perDay < r.min * 0.5 && it.role !== 'flavor' ? 'low' : null) : null;
                          const subs = !it.inStock && isLoggedIn ? substitutesFor(it.herb.id).filter((s) => s.inStock && !items.some((x) => x.herb.id === s.id)) : [];
                          const pairedInBlend = (pairsByHerb.get(it.herb.id) ?? []).filter((l) => items.some((x) => x.herb.id === l.otherId));
                          const partners = pairPartners(it.herb.id);
                          const alts = swapIndex === idx ? alternativesForRole(teaCandidates.concat(it.role === 'flavor' ? flavorCands : []), it.role, new Set(items.map((x) => x.herb.id))) : [];
                          return (
                            <tr key={`${it.herb.id}-${idx}`} className="border-b border-gray-50 dark:border-gray-700/50 align-top">
                              <td className="py-2 pr-2">
                                <select
                                  value={it.role}
                                  onChange={(e) => updateItems(items.map((x, i) => (i === idx ? { ...x, role: e.target.value as BlendRole } : x)))}
                                  title={ROLE_INFO[it.role].blurb}
                                  className={`text-xs font-semibold rounded border px-1 py-0.5 ${ROLE_INFO[it.role].badge}`}
                                >
                                  {(['activate', 'build', 'cleanse', 'support', 'flavor'] as BlendRole[]).map((r2) => <option key={r2} value={r2}>{ROLE_INFO[r2].label}</option>)}
                                </select>
                              </td>
                              <td className="py-2 pr-2">
                                <div className="flex items-center gap-1.5 flex-wrap">
                                  <button onClick={() => onHerbClick(it.herb.id)} className="font-medium text-green-800 dark:text-green-300 hover:underline text-left">{it.herb.name}</button>
                                  {isLoggedIn && (it.inStock
                                    ? <span className="text-[10px] px-1 rounded bg-green-100 text-green-800">in stock</span>
                                    : <span className="text-[10px] px-1 rounded bg-gray-100 text-gray-500">not in stock</span>)}
                                  {it.herb.suitability === 'tea_limited' && <ExclamationTriangleIcon className="w-4 h-4 text-amber-500" title={it.herb.teaNote ?? 'Use with care'} />}
                                  {it.herb.suitability === 'tincture_better' && (
                                    <span className="text-[10px] px-1 rounded bg-amber-100 text-amber-800 dark:bg-amber-900/40 dark:text-amber-300" title={it.herb.teaNote ?? 'Key constituents extract poorly in water'}>
                                      weak in water - tincture preferred
                                    </span>
                                  )}
                                  <PalDots value={it.herb.palatability} inferred={it.herb.palatabilityInferred} />
                                  {partners.length > 0 && (
                                    <button
                                      onClick={() => setPairsOpenIndex(pairsOpenIndex === idx ? null : idx)}
                                      title={`Classic partners for ${it.herb.name} from the pairing sources`}
                                      className={`text-[10px] px-1 rounded border inline-flex items-center gap-0.5 ${pairsOpenIndex === idx ? 'border-teal-500 bg-teal-50 text-teal-800 dark:bg-teal-900/40 dark:text-teal-200' : 'border-teal-200 text-teal-700 hover:bg-teal-50 dark:border-teal-800 dark:text-teal-300 dark:hover:bg-teal-900/30'}`}
                                    >
                                      <LinkIcon className="w-3 h-3" /> {partners.length} pair{partners.length === 1 ? '' : 's'}
                                    </button>
                                  )}
                                </div>
                                {pairedInBlend.length > 0 && (
                                  <div className="mt-0.5 flex flex-wrap gap-1">
                                    {pairedInBlend.map((l) => (
                                      <span key={l.otherId} title={pairTitle(l)} className="inline-flex items-center gap-0.5 text-[10px] px-1.5 rounded-full bg-teal-50 text-teal-800 border border-teal-200 dark:bg-teal-900/30 dark:text-teal-200 dark:border-teal-800 cursor-help">
                                        <LinkIcon className="w-3 h-3" /> Classic pair with {herbById.get(l.otherId)?.name ?? 'another herb'} ({l.source})
                                      </span>
                                    ))}
                                  </div>
                                )}
                                <p className="text-xs text-gray-500 dark:text-gray-400">{it.reason}</p>
                                <p className="text-[11px] text-gray-400">{[it.herb.temperature, it.herb.moisture, it.herb.tone].filter((x) => x && x !== 'neutral').join(', ') || 'neutral'}{it.herb.flavors.length ? ` · ${it.herb.flavors.slice(0, 3).join(', ')}` : ''}</p>
                                {subs.length > 0 && (
                                  <p className="text-xs text-blue-700 dark:text-blue-300 mt-0.5">
                                    Not in stock? Swap for one you have:{' '}
                                    {subs.map((s, i) => (
                                      <span key={i}>
                                        <button onClick={() => s.id && swapTo(idx, s.id)} className="underline hover:no-underline" title={`Course substitute${s.note ? `: ${s.note}` : ''}. Click to swap it in (keeps the role and amount).`}>{s.name}</button>
                                        {i < subs.length - 1 ? ', ' : ''}
                                      </span>
                                    ))}
                                  </p>
                                )}
                                {pairsOpenIndex === idx && (
                                  <ul className="mt-1.5 space-y-1 rounded-lg border border-teal-100 dark:border-teal-900 bg-teal-50/50 dark:bg-teal-950/20 p-2">
                                    {partners.map((l) => (
                                      <li key={l.otherId} className="flex items-start gap-2 text-xs">
                                        <button
                                          onClick={() => addPartner(l.herb, it.herb.name, l.source)}
                                          title={l.herb.suitability === 'tincture_better' ? 'Add as a companion tincture (extracts poorly in water)' : 'Add to the tea'}
                                          className="shrink-0 inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded border border-teal-300 text-teal-800 dark:text-teal-200 hover:bg-teal-100 dark:hover:bg-teal-900/40"
                                        >
                                          <PlusIcon className="w-3 h-3" /> {l.herb.suitability === 'tincture_better' ? 'Tincture' : 'Add'}
                                        </button>
                                        <span className="text-gray-700 dark:text-gray-300">
                                          <button onClick={() => onHerbClick(l.otherId)} className="font-medium hover:underline">{l.herb.name}</button>
                                          {stock.has(l.otherId) && <CheckCircleIcon className="inline w-3.5 h-3.5 ml-0.5 text-green-600" />}
                                          {(goalRelevance.get(l.otherId) ?? 0) > 0 && <span className="ml-0.5 text-green-700 dark:text-green-400" title="Also acts on your goal">★</span>}
                                          <span className="text-gray-400"> · {l.source}</span>
                                          {l.note && <span className="block text-gray-500 dark:text-gray-400">{l.note}</span>}
                                        </span>
                                      </li>
                                    ))}
                                  </ul>
                                )}
                                {swapIndex === idx && (() => {
                                  const g = groupOf(it.herb.id);
                                  const opts = g ? g.options.filter((id) => !items.some((x) => x.herb.id === id)) : [];
                                  if (!g || !opts.length) return null;
                                  return (
                                    <div className="mt-1.5 flex flex-wrap items-center gap-1">
                                      <span className="text-[11px] font-semibold text-amber-800 dark:text-amber-300">{g.label.charAt(0).toUpperCase() + g.label.slice(1)} options from the recipe:</span>
                                      {opts.map((id) => (
                                        <button key={id} onClick={() => swapTo(idx, id)} className="text-xs px-2 py-0.5 rounded-full border border-amber-300 dark:border-amber-700 bg-amber-50 dark:bg-amber-900/20 hover:bg-amber-100 dark:hover:bg-amber-900/40 text-gray-800 dark:text-gray-100">
                                          {herbById.get(id)?.name}{stock.has(id) && ' ✓'}
                                        </button>
                                      ))}
                                    </div>
                                  );
                                })()}
                                {swapIndex === idx && (
                                  <div className="mt-1.5 flex flex-wrap gap-1">
                                    {alts.map((a) => (
                                      <button key={a.herb.id} onClick={() => swapTo(idx, a.herb.id)} className="text-xs px-2 py-0.5 rounded-full border border-green-200 dark:border-gray-600 hover:bg-green-50 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-200">
                                        {a.herb.name}{a.inStock && ' ✓'}
                                      </button>
                                    ))}
                                    {!alts.length && <span className="text-xs text-gray-400">No other herbs for this role.</span>}
                                  </div>
                                )}
                              </td>
                              <td className="py-2 pr-2 text-right tabular-nums text-gray-700 dark:text-gray-300">{fmt(parts[idx])}</td>
                              <td className="py-2 pr-2 text-right tabular-nums whitespace-nowrap">
                                <input
                                  type="number"
                                  min={0.05}
                                  step={0.05}
                                  value={it.gramsPerCup}
                                  onChange={(e) => updateItems(items.map((x, i) => (i === idx ? rescaleItem(x, Number(e.target.value) || 0.05) : x)))}
                                  className="w-16 text-right rounded border border-gray-200 dark:border-gray-600 bg-transparent px-1 py-0.5"
                                /> g
                                <div className="text-[11px] text-gray-400">≈ {fmt(gramsToTsp(it.gramsPerCup, dens))} tsp</div>
                              </td>
                              <td className="py-2 pr-2 text-right tabular-nums whitespace-nowrap">
                                <span className={doseFlag === 'above' ? 'text-red-600' : doseFlag === 'low' ? 'text-amber-600' : 'text-gray-700 dark:text-gray-300'}>{fmt(perDay)} g</span>
                                <div className="text-[11px] text-gray-400" title={r ? `Median of ${r.sources} source${r.sources > 1 ? 's' : ''} (Moore, Hoffmann, Easley, Tilgner, Herbal Reality)` : 'No tea dose in the five sources'}>
                                  {r ? `range ${fmt(r.min)}-${fmt(r.max)}` : 'no dose data'}
                                </div>
                              </td>
                              <td className="py-2 text-right whitespace-nowrap">
                                <button onClick={() => setSwapIndex(swapIndex === idx ? null : idx)} className="p-1 text-gray-400 hover:text-green-700" title="Swap for another herb in this role"><ArrowPathIcon className="w-4 h-4" /></button>
                                <button onClick={() => updateItems(items.filter((_, i) => i !== idx))} className="p-1 text-gray-400 hover:text-red-600" title="Remove"><XMarkIcon className="w-4 h-4" /></button>
                              </td>
                            </tr>
                          );
                        })}
                      </tbody>
                    </table>
                  </div>
                )}

                {items.length > 0 && (() => {
                  // Herbs in the tea that would do better as a tincture and aren't one yet
                  const weakInTea = items.filter((i) => i.herb.suitability === 'tincture_better' && !tinctures.some((t) => t.herbId === i.herb.id));
                  if (!tinctures.length && !weakInTea.length) return null;
                  return (
                    <div className="mt-3 rounded-lg border border-purple-200 dark:border-purple-800 bg-purple-50/50 dark:bg-purple-950/20 p-3">
                      <p className="text-[11px] font-semibold uppercase tracking-wide text-purple-800 dark:text-purple-300">Companion tinctures</p>
                      <p className="text-xs text-gray-500 dark:text-gray-400 mb-2">Taken alongside the tea, for herbs whose key constituents extract poorly in water. Doses are Moore&apos;s where he gives one.</p>
                      {tinctures.length > 0 && (
                        <ul className="space-y-1.5 mb-2">
                          {tinctures.map((t, idx) => (
                            <li key={t.herbId} className="flex items-center gap-2 text-sm">
                              <button onClick={() => onHerbClick(t.herbId)} className="font-medium text-green-800 dark:text-green-300 hover:underline shrink-0">{t.name}</button>
                              <input
                                value={t.dose}
                                onChange={(e) => updateTinctures(tinctures.map((x, i) => (i === idx ? { ...x, dose: e.target.value } : x)))}
                                placeholder="Dose, e.g. 1:5, 30 drops 3x a day"
                                className="flex-1 min-w-0 rounded border border-purple-200 dark:border-gray-600 bg-white dark:bg-gray-900 px-2 py-0.5 text-xs"
                              />
                              <button onClick={() => updateTinctures(tinctures.filter((_, i) => i !== idx))} className="p-1 text-gray-400 hover:text-red-600" title="Remove"><XMarkIcon className="w-4 h-4" /></button>
                            </li>
                          ))}
                        </ul>
                      )}
                      {weakInTea.length > 0 && (
                        <p className="text-xs text-gray-600 dark:text-gray-400">
                          {weakInTea.map((i) => (
                            <button key={i.herb.id} onClick={() => addTincture(i.herb.id)} className="mr-1.5 inline-flex items-center gap-1 rounded-full border border-purple-300 dark:border-purple-700 px-2 py-0.5 hover:bg-purple-100 dark:hover:bg-gray-700">
                              <PlusIcon className="w-3 h-3" />{i.herb.name} as a tincture
                            </button>
                          ))}
                          <span className="text-gray-400">(keep it in the tea too, or remove it there)</span>
                        </p>
                      )}
                    </div>
                  );
                })()}

                {items.length > 0 && (
                  <>
                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 mt-4">
                      <Stat label="Per cup" value={`${fmt(gramsPerCupTotal)} g`} sub={`≈ ${fmt(tspTotal)} tsp (${fmt(tspTotal / 3)} tbsp)`} />
                      <Stat
                        label="Tastiness"
                        value={`${palatability.toFixed(1)} / 5`}
                        sub={wantPal != null ? (palatability >= wantPal ? 'meets your setting' : `below your ${wantPal.toFixed(1)} target`) : 'effect first'}
                        warn={wantPal != null && palatability < wantPal}
                      />
                      <Stat label="Energetics" value={tilt.join(', ')} />
                      <Stat label="Aroma / color" value={aromas.join(', ') || 'mild'} sub={colors.join(', ')} />
                    </div>

                    <div className="mt-3 rounded-lg border border-green-100 dark:border-gray-700 bg-white/70 dark:bg-gray-800/60 p-3">
                      <div className="flex flex-wrap items-baseline justify-between gap-2 mb-2">
                        <p className="text-[11px] font-semibold uppercase tracking-wide text-gray-500 dark:text-gray-400">Taste balance (six tastes)</p>
                        <p className={`text-xs ${tastesPresent >= 5 ? 'text-green-700 dark:text-green-400' : 'text-amber-700 dark:text-amber-400'}`}>
                          {tastesPresent} of 6 present{tastesPresent >= 5 ? ' - well rounded' : ''}
                        </p>
                      </div>
                      <div className="space-y-1">
                        {SIX_TASTES.map((t) => (
                          <div key={t} className="flex items-center gap-2 text-xs" title={TASTE_INFO[t].note}>
                            <span className={`w-20 shrink-0 ${tastesMissing.includes(t) ? 'text-gray-400' : 'text-gray-700 dark:text-gray-300'}`}>{TASTE_INFO[t].label}</span>
                            <div className="flex-1 h-2 rounded-full bg-gray-100 dark:bg-gray-700 overflow-hidden">
                              <div className={`h-full ${TASTE_INFO[t].bar}`} style={{ width: `${Math.round(tasteProfile[t] * 100)}%` }} />
                            </div>
                            <span className="w-9 text-right tabular-nums text-gray-500">{Math.round(tasteProfile[t] * 100)}%</span>
                          </div>
                        ))}
                      </div>
                      {tasteSuggestions.length > 0 && (
                        <div className="mt-2 text-xs text-gray-600 dark:text-gray-400">
                          <span>Round it out with: </span>
                          <span className="inline-flex flex-wrap gap-1.5 align-middle">
                            {tasteSuggestions.map(({ cand, fills }) => (
                              <button
                                key={cand.herb.id}
                                onClick={() => addHerb(cand.herb.id, cand.herb.additiveKind ? 'flavor' : 'support')}
                                title={`Add as ${cand.herb.additiveKind ? 'Flavor' : 'Support'}. Tastes: ${cand.herb.tastes.join(', ')}${cand.relevantActions.length ? `. Also fits your goal: ${cand.relevantActions.slice(0, 3).join(', ')}` : ''}`}
                                className="inline-flex items-center gap-1 rounded-full border border-amber-300 dark:border-amber-700 bg-amber-50 dark:bg-gray-800 px-2 py-0.5 hover:bg-amber-100 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-200"
                              >
                                <PlusIcon className="w-3 h-3" />
                                {cand.herb.name}
                                {cand.inStock && <CheckCircleIcon className="w-3.5 h-3.5 text-green-600" />}
                                <span className="text-gray-400">+{fills.join(', +')}</span>
                                {cand.relevance > 0 && <span className="text-green-700 dark:text-green-400" title="Also acts on your goal">★</span>}
                              </button>
                            ))}
                          </span>
                          {tastesMissing.length === 1 && tastesMissing[0] === 'salty' && <span className="text-gray-400"> (salty is optional in teas)</span>}
                        </div>
                      )}
                    </div>

                    <div className="flex flex-wrap items-center gap-3 mt-4 text-sm text-gray-700 dark:text-gray-300">
                      <label className="flex items-center gap-1.5">Cups per day
                        <input type="number" min={1} max={6} value={cupsPerDay} onChange={(e) => setCupsPerDay(Math.max(1, Math.min(6, Number(e.target.value) || 1)))} className="w-14 rounded border border-gray-200 dark:border-gray-600 bg-transparent px-1 py-0.5" />
                      </label>
                      <label className="flex items-center gap-1.5">Batch for
                        <input type="number" min={1} max={120} value={batchDays} onChange={(e) => setBatchDays(Math.max(1, Math.min(120, Number(e.target.value) || 1)))} className="w-16 rounded border border-gray-200 dark:border-gray-600 bg-transparent px-1 py-0.5" /> days
                      </label>
                    </div>

                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mt-4">
                      <div className="rounded-lg bg-gray-50 dark:bg-gray-900 p-3 border border-gray-100 dark:border-gray-700">
                        <p className={`${LABEL} mb-1`}>{prep.method}</p>
                        <ol className="list-decimal ml-4 space-y-1 text-sm text-gray-700 dark:text-gray-300">
                          {splitContainers ? (
                            <li>Per 8 fl oz cup, {cupsPerDay}x a day: {fmt(containerDose(false).grams)} g (about {fmt(containerDose(false).tsp / 3)} tbsp) from the decoction container and {fmt(containerDose(true).grams)} g (about {fmt(containerDose(true).tsp / 3)} tbsp) from the infusion container.</li>
                          ) : (
                            <li>Use {fmt(gramsPerCupTotal)} g (about {fmt(tspTotal / 3)} tbsp) of blend per 8 fl oz cup, {cupsPerDay}x a day.</li>
                          )}
                          {prep.steps.map((s, i) => <li key={i}>{s}</li>)}
                        </ol>
                      </div>
                      <div className="rounded-lg bg-gray-50 dark:bg-gray-900 p-3 border border-gray-100 dark:border-gray-700">
                        <p className={`${LABEL} mb-1`}>Batch ({batchDays} days)</p>
                        {batchContainers.map((c) => (
                          <div key={c.label} className={c.label ? 'mt-1.5 first:mt-0' : ''}>
                            {c.label && (
                              <p className="flex justify-between text-xs font-medium text-gray-500 dark:text-gray-400">
                                <span>{c.label}</span><span className="tabular-nums">{fmt(c.rows.reduce((s, b) => s + b.grams, 0))} g</span>
                              </p>
                            )}
                            <ul className="text-sm text-gray-700 dark:text-gray-300 space-y-0.5">
                              {c.rows.map((b) => (
                                <li key={b.herb.id} className="flex justify-between"><span>{b.herb.name}</span><span className="tabular-nums">{fmt(b.grams)} g</span></li>
                              ))}
                            </ul>
                          </div>
                        ))}
                        {isLoggedIn && batch.length > 0 && (
                          <div className="border-t border-gray-200 dark:border-gray-700 mt-1.5 pt-1.5">
                            {batchPricedGrams > 0 && (
                              <p className="flex justify-between text-sm font-medium text-gray-800 dark:text-gray-200">
                                <span>{batchUnpriced.length > 0 ? 'Partial cost' : 'Cost'}</span>
                                <span className="tabular-nums">${batchCost.toFixed(2)}{batchUnpriced.length === 0 && cupsPerDay * batchDays > 0 && <span className="text-xs font-normal text-gray-400"> (${(batchCost / (cupsPerDay * batchDays)).toFixed(2)}/cup)</span>}<span className="text-xs font-normal text-gray-400"> (${(batchCost / (batchPricedGrams / GRAMS_PER_LB)).toFixed(2)}/lb)</span></span>
                              </p>
                            )}
                            {batchUnpriced.length > 0 && (
                              <p className="text-xs text-gray-500 dark:text-gray-400 mt-0.5">
                                {batchPricedGrams > 0 ? 'Not included' : 'No cost yet'}: {batchUnpriced.join(', ')}. Add &quot;Cost per lb&quot; to the Obsidian note and run sync-inventory.
                              </p>
                            )}
                          </div>
                        )}
                        <p className="text-xs text-gray-400 mt-1">Grind roots, barks and seeds to about the size of the leaves so the blend stays mixed.</p>
                      </div>
                    </div>

                    {colorAccents.length > 0 && (
                      <p className="mt-3 text-sm text-gray-600 dark:text-gray-400">
                        Add a splash of color:{' '}
                        {colorAccents.map((c, i) => (
                          <span key={c.herb.id}>
                            <button onClick={() => addHerb(c.herb.id, 'flavor')} className="underline hover:no-underline text-green-800 dark:text-green-300">{c.herb.name}</button>
                            <span className="text-gray-400"> ({c.herb.color}{c.inStock ? ', in stock' : ''})</span>{i < colorAccents.length - 1 ? ', ' : ''}
                          </span>
                        ))}
                      </p>
                    )}

                    {notes.length > 0 && (
                      <div className="mt-3 rounded-lg border border-amber-200 bg-amber-50 dark:bg-amber-900/20 dark:border-amber-800 p-3">
                        <p className={`${LABEL} mb-1 text-amber-700`}>Cautions</p>
                        <ul className="list-disc ml-4 text-sm text-amber-900 dark:text-amber-200 space-y-0.5">
                          {notes.map((n, i) => <li key={i}>{n}</li>)}
                        </ul>
                      </div>
                    )}
                    <ContraindicationList items={items} onHerbClick={onHerbClick} />

                    {isLoggedIn && (
                      <div className="mt-4 pt-4 border-t border-gray-100 dark:border-gray-700 space-y-2">
                        <div className="flex flex-wrap gap-2">
                          <input value={blendName} onChange={(e) => setBlendName(e.target.value)} placeholder={goalText || 'Blend name'} className="flex-1 min-w-[12rem] rounded-lg border border-green-300 dark:border-gray-600 bg-white dark:bg-gray-900 px-3 py-1.5 text-sm" />
                          <button onClick={saveBlend} disabled={saveState === 'saving'} className="px-4 py-1.5 rounded-lg bg-green-600 hover:bg-green-700 text-white text-sm font-medium flex items-center gap-1 disabled:opacity-50">
                            <BookmarkIcon className="w-4 h-4" /> {loadedBlendId ? 'Update blend' : 'Save blend'}
                          </button>
                        </div>
                        <textarea value={blendDescription} onChange={(e) => { setBlendDescription(e.target.value); setSaveState('idle'); }} rows={2} placeholder="Description: what the blend is for…" className="w-full rounded-lg border border-green-200 dark:border-gray-600 bg-white dark:bg-gray-900 px-3 py-1.5 text-sm" />
                        <textarea value={tastingNotes} onChange={(e) => setTastingNotes(e.target.value)} rows={2} placeholder="Tasting notes: how it tasted, steep time, what to change next time…" className="w-full rounded-lg border border-green-200 dark:border-gray-600 bg-white dark:bg-gray-900 px-3 py-1.5 text-sm" />
                        {saveState === 'saved' && <p className="text-xs text-green-700">Saved.</p>}
                        {saveState === 'error' && <p className="text-xs text-red-600">Could not save the blend.</p>}
                      </div>
                    )}
                  </>
                )}
              </section>

              {tinctureSuggestions.length > 0 && (
                <section className={`${CARD} p-4`}>
                  <p className={`${LABEL} mb-1`}>Better as a tincture</p>
                  <p className="text-xs text-gray-500 dark:text-gray-400 mb-2">These fit the goal, but their key constituents extract poorly in water.</p>
                  <div className="flex flex-wrap gap-2">
                    {tinctureSuggestions.map((c) => (
                      <span key={c.herb.id} className="inline-flex items-center rounded-full overflow-hidden border border-gray-200 dark:border-gray-600 text-sm">
                        <button onClick={() => onHerbClick(c.herb.id)} title={c.herb.teaNote ?? undefined} className="px-2.5 py-0.5 bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-200 hover:bg-gray-200">
                          {c.herb.name}
                        </button>
                        {items.length > 0 && !tinctures.some((t) => t.herbId === c.herb.id) && (
                          <button onClick={() => addTincture(c.herb.id)} title="Add as a companion tincture alongside the tea" className="px-1.5 py-0.5 text-xs font-medium text-purple-700 dark:text-purple-300 bg-purple-50 dark:bg-purple-900/30 hover:bg-purple-100 border-l border-gray-200 dark:border-gray-600">
                            + Tincture
                          </button>
                        )}
                      </span>
                    ))}
                  </div>
                </section>
              )}

              <details className={`${CARD} p-4`}>
                <summary className="cursor-pointer text-sm font-medium text-green-800 dark:text-green-300">Other candidates by role ({teaCandidates.length} tea herbs fit)</summary>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mt-3">
                  {ROLES.map((role) => {
                    const list = alternativesForRole(teaCandidates, role, new Set(), 10);
                    return (
                      <div key={role}>
                        <p className={`text-xs font-semibold inline-block px-1.5 rounded border ${ROLE_INFO[role].badge}`}>{ROLE_INFO[role].label}</p>
                        <p className="text-[11px] text-gray-400 mb-1">{ROLE_INFO[role].blurb}</p>
                        <div className="flex flex-wrap gap-1">
                          {list.map((c) => (
                            <button key={c.herb.id} onClick={() => addHerb(c.herb.id, role)} title="Add to blend" className="text-xs px-2 py-0.5 rounded-full border border-gray-200 dark:border-gray-600 hover:bg-green-50 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-200">
                              {c.herb.name}{c.inStock && isLoggedIn ? ' ✓' : ''}
                            </button>
                          ))}
                          {!list.length && <span className="text-xs text-gray-400">None</span>}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </details>
            </>
          )}
        </div>
      </div>
    </div>
  );
}

// ─── Small pieces ────────────────────────────────────────────────────────────

// "x/y in stock" badge; hovering shows which herbs are missing
function StockBadge({ have, total, missing }: { have: number; total: number; missing: string[] }) {
  const complete = have === total;
  return (
    <span className={`group/stock relative shrink-0 text-xs px-1.5 py-0.5 rounded ${complete ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-600 cursor-help'}`}>
      {have}/{total} in stock
      {!complete && missing.length > 0 && (
        <span className="pointer-events-none absolute right-0 top-full mt-1 z-20 hidden group-hover/stock:block w-max max-w-[16rem] rounded-lg bg-gray-900 text-white text-xs px-2.5 py-2 shadow-lg text-left">
          <span className="block font-semibold mb-0.5">Missing</span>
          {missing.map((m) => <span key={m} className="block">{m}</span>)}
        </span>
      )}
    </span>
  );
}

function Segmented({ value, options, onChange, compact }: { value: string; options: { value: string; label: string }[]; onChange: (v: string) => void; compact?: boolean }) {
  return (
    <div className="grid gap-1 rounded-lg bg-green-50 dark:bg-gray-900 p-1" style={{ gridTemplateColumns: `repeat(${options.length}, minmax(0, 1fr))` }}>
      {options.map((o) => (
        <button
          key={o.value}
          onClick={() => onChange(o.value)}
          className={`${compact ? 'px-1 text-[13px]' : 'px-2 text-sm'} py-1.5 rounded-md whitespace-nowrap transition-colors ${value === o.value ? 'bg-white dark:bg-gray-700 shadow text-green-900 dark:text-green-200 font-semibold' : 'text-green-800 dark:text-green-400 hover:bg-white/60'}`}
        >
          {o.label}
        </button>
      ))}
    </div>
  );
}

function Axis({ label, value, options, onChange }: { label: string; value: string | null; options: [string, string][]; onChange: (v: string | null) => void }) {
  const [a, b] = options;
  return (
    <div className="flex items-center gap-2">
      <span className="w-20 shrink-0 text-sm text-gray-600 dark:text-gray-400">{label}</span>
      <div className="flex-1 min-w-0">
        <Segmented
          compact
          value={value ?? 'balanced'}
          options={[{ value: a[0], label: a[1] }, { value: 'balanced', label: 'Balanced' }, { value: b[0], label: b[1] }]}
          onChange={(v) => onChange(v === 'balanced' ? null : v)}
        />
      </div>
    </div>
  );
}

function PalDots({ value, inferred }: { value: number; inferred: boolean }) {
  return (
    <span className={`inline-flex gap-0.5 ${inferred ? 'opacity-60' : ''}`} title={`Palatability ${value}/5${inferred ? ' (inferred)' : ''}`}>
      {[1, 2, 3, 4, 5].map((n) => (
        <span key={n} className={`w-1.5 h-1.5 rounded-full ${n <= value ? 'bg-pink-500' : 'bg-gray-200 dark:bg-gray-600'}`} />
      ))}
    </span>
  );
}

function Stat({ label, value, sub, warn }: { label: string; value: string; sub?: string; warn?: boolean }) {
  return (
    <div className="rounded-lg bg-green-50/70 dark:bg-gray-900 p-2.5 border border-green-100 dark:border-gray-700">
      <p className={LABEL}>{label}</p>
      <p className={`text-sm font-semibold ${warn ? 'text-amber-700' : 'text-gray-800 dark:text-gray-100'}`}>{value}</p>
      {sub && <p className="text-[11px] text-gray-500 dark:text-gray-400">{sub}</p>}
    </div>
  );
}

function ContraindicationList({ items, onHerbClick }: { items: BlendItem[]; onHerbClick: (id: number) => void }) {
  const withCi = items.filter((i) => i.herb.contraindications);
  if (!withCi.length) return null;
  return (
    <details className="mt-3 text-sm">
      <summary className="cursor-pointer text-gray-600 dark:text-gray-400">Contraindications ({withCi.length} herb{withCi.length > 1 ? 's' : ''})</summary>
      <ul className="mt-2 space-y-2">
        {withCi.map((i) => (
          <li key={i.herb.id}>
            <button onClick={() => onHerbClick(i.herb.id)} className="font-medium text-green-800 dark:text-green-300 hover:underline">{i.herb.name}</button>
            <p className="text-gray-600 dark:text-gray-400 text-xs whitespace-pre-line">{i.herb.contraindications}</p>
          </li>
        ))}
      </ul>
    </details>
  );
}
