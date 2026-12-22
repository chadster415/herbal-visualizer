// Tea Builder engine: rule-based tea formulation following the ABCs method
// (Activate, Build, Cleanse, Support) taught in Herbal Academy's Tea Blending 101,
// after Steven Horne. Pure functions only; data loading lives in TeaBuilderView.
//
// Pipeline: candidates (by body system, disorder or season) -> score (relevance x
// energetic fit with constitution and season x palatability x stock) -> pick one
// herb per ABC role -> add a flavor herb if the blend is less tasty than asked ->
// dose each herb from the literature tea doses (lib/*-tea-doses.ts), toward the low
// end as the course does, since blended herbs act together.

import { MM_TEA_DOSES } from './mm-tea-doses';
import { DH_TEA_DOSES } from './dh-tea-doses';
import { TE_TEA_DOSES } from './te-tea-doses';
import { HOTE_TEA_DOSES } from './hote-tea-doses';
import { HR_TEA_DOSES } from './hr-tea-doses';
import { MM_HERBAL_TINCTURES } from './mm-herbal-tinctures';
import { G_PER_TSP, sourceGramsRange, type HerbDensity } from './tea-dosing';

// ─── Types ───────────────────────────────────────────────────────────────────

export type Season = 'spring' | 'summer' | 'autumn' | 'winter';
export const SEASONS: Season[] = ['spring', 'summer', 'autumn', 'winter'];

export type Role = 'activate' | 'build' | 'cleanse' | 'support';
export const ROLES: Role[] = ['activate', 'build', 'cleanse', 'support'];
export type BlendRole = Role | 'flavor';

export type Suitability = 'tea' | 'tea_limited' | 'tincture_better' | 'not_for_tea';
export type Goal = 'system' | 'disorder' | 'season';

export interface Constitution {
  temp: 'hot' | 'cold' | null;
  moisture: 'damp' | 'dry' | null;
  tone: 'tense' | 'lax' | null;
}

export interface TeaHerb {
  id: number;
  name: string;
  latin: string;
  /** Synonyms and pinyin, for search only (e.g. Goji for Wolfberry Fruit). */
  aliases?: string[];
  /** Ayurvedic six tastes this herb brings, dominant first (herb_tea_profiles.tastes). */
  tastes: Taste[];
  /** Set for fruits, citrus peels, spices and tea bases offered to round out a blend's taste. */
  additiveKind: AdditiveKind | null;
  part: string | null;
  temperature: string | null;
  moisture: string | null;
  tone: string | null;
  contraindications: string | null;
  suitability: Suitability;
  palatability: number;
  palatabilityInferred: boolean;
  flavors: string[];
  aroma: string[];
  color: string | null;
  seasons: string[];
  teaNote: string | null;
  /** TCM materia medica herb (herbs.is_tcm); hidden from automatic suggestions unless the user includes TCM. */
  isTcm?: boolean;
  /** Everyday TCM tea (herb_tea_profiles.everyday_tcm): suggested even when TCM herbs are excluded. */
  everydayTcm?: boolean;
  /** All primary actions, with the body system they were recorded under. */
  actions: { name: string; systemId: number }[];
}

export interface DisorderLinks {
  disorderId: number;
  systemId: number;
  /** herb_id -> action names from disorder_action_herbs */
  actionHerbs: Map<number, string[]>;
  specificRemedies: Set<number>;
  prescriptionHerbs: Set<number>;
  actionsIndicated: string[];
}

export interface BuilderInput {
  goal: Goal;
  /** Expanded list (e.g. Respiratory includes Upper and Lower). */
  systemIds: number[];
  disorder: DisorderLinks | null;
  season: Season | null;
  constitution: Constitution;
  /** 1 = medicine first .. 5 = delicious */
  taste: number;
  stockOnly: boolean;
  stock: Set<number>;
}

export interface Candidate {
  herb: TeaHerb;
  relevance: number;
  fit: number;
  score: number;
  roleStrength: Record<Role, number>;
  relevantActions: string[];
  inStock: boolean;
}

export interface BlendItem {
  herb: TeaHerb;
  role: BlendRole;
  /** Why this herb is in the blend. */
  reason: string;
  gramsPerCup: number;
  inStock: boolean;
  doseRange: { min: number; max: number; sources: number } | null;
}

// ─── ABC role mapping (course definitions, mapped onto this DB's action names) ─

const ROLE_ACTIONS: Record<Role, string[]> = {
  // Direct, noticeable action that moves energy: astringents, carminatives,
  // circulatory stimulants, nervines, spasmolytics, vulneraries
  activate: [
    'Astringent', 'Carminative', 'Circulatory Stimulant', 'Nervine Relaxant', 'Nervine Stimulant',
    'Antispasmodic', 'Vulnerary', 'Rubefacient', 'Peripheral Vasodilator', 'Sialogogue',
    'Pectoral Relaxant', 'Uterine Astringent', 'Styptic', 'Sedative', 'Hypnotic', 'Antiemetic', 'Analgesic',
  ],
  // Nourishing, toning, strengthening: adaptogens and system tonics
  build: [
    'Adaptogen', 'Tonic', 'Nutritive', 'Nervine Tonic', 'Digestive Tonic', 'Liver Tonic', 'Kidney Tonic',
    'Lymphatic Tonic', 'Pulmonary Tonic', 'Uterine Tonic', 'Urinary System Tonic', 'Prostate Tonic',
    'Cardiotonic', 'Bitter Tonic', 'Immunomodulator', 'Immune Amphoteric', 'Hormonal Normalizer',
    'Hormonal Regulator', 'Nootropic', 'Antioxidant',
  ],
  // Opens the channels of elimination: alteratives, diaphoretics, diuretics, expectorants, laxatives
  cleanse: [
    'Alterative', 'Diaphoretic', 'Diuretic', 'Expectorant', 'Stimulating Expectorant', 'Relaxing Expectorant',
    'Amphoteric Expectorant', 'Laxative', 'Aperient', 'Cholagogue', 'Lymphagogue', 'Detoxifying', 'Hepatic',
    'Bitter', 'Antilithic', 'Anticatarrhal',
  ],
  // Nourishes and maintains the target tissues: alteratives, astringents, demulcents, nervines, tonics
  support: [
    'Demulcent', 'Emollient', 'Soothing', 'Uterine Demulcent', 'Alterative', 'Astringent', 'Anti-Inflammatory',
    'Antimicrobial', 'Antibacterial', 'Antiviral', 'Antifungal', 'Immune Stimulant', 'Immunostimulant',
    'Antitussive', 'Anti-allergic', 'Antihistamine', 'Hypotensive', 'Antirheumatic', 'Antipyretic',
    'Organ Affinity', 'Antihepatotoxic', 'Antacid', 'Antipruritic', 'Hypoglycemic', 'Hypolipidemic',
    'Nervine Tonic', 'Tonic',
  ],
};

const ACTION_ROLES = new Map<string, Role[]>();
for (const role of ROLES) {
  for (const a of ROLE_ACTIONS[role]) ACTION_ROLES.set(a, [...(ACTION_ROLES.get(a) ?? []), role]);
}

export function rolesForAction(action: string): Role[] {
  return ACTION_ROLES.get(action) ?? [];
}

export const ROLE_INFO: Record<BlendRole, { label: string; letter: string; blurb: string; badge: string }> = {
  activate: { label: 'Activate', letter: 'A', blurb: 'Moves energy with a direct, felt action (aromatics, carminatives, stimulants, nervines, spasmolytics)', badge: 'bg-orange-100 text-orange-800 border-orange-200 dark:bg-orange-900/30 dark:text-orange-300 dark:border-orange-800' },
  build: { label: 'Build', letter: 'B', blurb: 'Nourishes, tones and strengthens (adaptogens, nutritives, system tonics)', badge: 'bg-emerald-100 text-emerald-800 border-emerald-200 dark:bg-emerald-900/30 dark:text-emerald-300 dark:border-emerald-800' },
  cleanse: { label: 'Cleanse', letter: 'C', blurb: 'Opens the channels of elimination (alteratives, diaphoretics, diuretics, expectorants)', badge: 'bg-sky-100 text-sky-800 border-sky-200 dark:bg-sky-900/30 dark:text-sky-300 dark:border-sky-800' },
  support: { label: 'Support', letter: 'S', blurb: 'Maintains the target tissues (demulcents, astringents, nervines, tonics with organ affinity)', badge: 'bg-violet-100 text-violet-800 border-violet-200 dark:bg-violet-900/30 dark:text-violet-300 dark:border-violet-800' },
  flavor: { label: 'Flavor', letter: '+', blurb: 'Added for taste and aroma, in a small amount', badge: 'bg-pink-100 text-pink-800 border-pink-200 dark:bg-pink-900/30 dark:text-pink-300 dark:border-pink-800' },
};

// ─── Energetics ──────────────────────────────────────────────────────────────

/** Desired direction per axis: + warming / moistening / toning, - cooling / drying / relaxing. */
export interface EnergeticTarget { temp: number; moisture: number; tone: number }

export const SEASON_INFO: Record<Season, { label: string; target: EnergeticTarget; blurb: string }> = {
  spring: { label: 'Spring', target: { temp: 0, moisture: -0.5, tone: 0 }, blurb: 'Damp and waking up: lean light and drying, favor cleansing greens.' },
  summer: { label: 'Summer', target: { temp: -1, moisture: 0, tone: 0 }, blurb: 'Hot: lean cooling and refreshing, good iced.' },
  autumn: { label: 'Autumn', target: { temp: 0.5, moisture: 1, tone: 0 }, blurb: 'Dry and cooling down: lean moistening and gently warming.' },
  winter: { label: 'Winter', target: { temp: 1, moisture: 0, tone: 0 }, blurb: 'Cold: lean warming and stimulating, like chai.' },
};

export function energeticTarget(c: Constitution, season: Season | null): EnergeticTarget {
  const t: EnergeticTarget = { temp: 0, moisture: 0, tone: 0 };
  // Constitution counts double: it is about the person, the season is about the weather.
  if (c.temp === 'hot') t.temp -= 2;
  if (c.temp === 'cold') t.temp += 2;
  if (c.moisture === 'damp') t.moisture -= 2;
  if (c.moisture === 'dry') t.moisture += 2;
  if (c.tone === 'tense') t.tone -= 2;
  if (c.tone === 'lax') t.tone += 2;
  if (season) {
    const s = SEASON_INFO[season].target;
    t.temp += s.temp;
    t.moisture += s.moisture;
    t.tone += s.tone;
  }
  return t;
}

export function herbEnergeticVector(h: Pick<TeaHerb, 'temperature' | 'moisture' | 'tone'>): EnergeticTarget {
  return {
    temp: h.temperature === 'warming' ? 1 : h.temperature === 'cooling' ? -1 : 0,
    moisture: h.moisture === 'moistening' ? 1 : h.moisture === 'drying' ? -1 : 0,
    tone: h.tone === 'toning' ? 1 : h.tone === 'relaxing' ? -1 : 0,
  };
}

function energeticFit(h: TeaHerb, target: EnergeticTarget): number {
  const v = herbEnergeticVector(h);
  return v.temp * target.temp + v.moisture * target.moisture + v.tone * target.tone;
}

/** Weighted energetic tilt of a blend, each axis in -1..1. */
export function blendEnergetics(items: BlendItem[]): EnergeticTarget {
  const total = items.reduce((s, i) => s + i.gramsPerCup, 0) || 1;
  const out = { temp: 0, moisture: 0, tone: 0 };
  for (const i of items) {
    const v = herbEnergeticVector(i.herb);
    const w = i.gramsPerCup / total;
    out.temp += v.temp * w;
    out.moisture += v.moisture * w;
    out.tone += v.tone * w;
  }
  return out;
}

export function describeTilt(e: EnergeticTarget): string[] {
  const out: string[] = [];
  const word = (v: number, pos: string, neg: string) =>
    Math.abs(v) < 0.2 ? null : `${Math.abs(v) >= 0.6 ? '' : 'slightly '}${v > 0 ? pos : neg}`;
  for (const w of [word(e.temp, 'warming', 'cooling'), word(e.moisture, 'moistening', 'drying'), word(e.tone, 'toning', 'relaxing')]) {
    if (w) out.push(w);
  }
  return out.length ? out : ['balanced'];
}

// ─── Plant part density and doses ────────────────────────────────────────────

// Herbs whose plant_part is NULL in the DB but are used as a dense part in tea.
const DENSE_IDS = new Set([167, 1083, 225, 22, 40, 9, 11, 2754, 15, 14, 93, 94, 10, 2646, 2407, 982, 1252, 2479, 852,
  2632, 2633, 2634, 226, 1009, 65, 54, 104, 123, 291, 74, 37, 203, 20, 33, 145, 2227, 179, 2236, 851, 2238, 2285,
  1594, 1571, 1521]); // TCM tangerine peels (decocted; other peels stay infused)
const SEED_IDS = new Set([111, 108, 98, 100, 66, 2498, 2747, 1595, 17, 1212, 1160, 73, 1651, 849, 127, 76, 91, 125, 103]);
// Mucilage is best extracted cool or with a long steep (course, Lesson 2).
const MUCILAGE_IDS = new Set([45, 92, 83, 198, 90, 85, 1650, 60, 200, 49, 2240]);
// Course: tannin-rich herbs can reduce mineral absorption from nutritive herbs.
const TANNIN_IDS = new Set([149, 155, 850, 84, 156, 153, 2241, 52, 147, 1014, 2233]);
const MINERAL_IDS = new Set([43, 2287, 178, 1648, 885, 42, 151, 88, 118, 2248, 2249]);

export function herbDensity(h: Pick<TeaHerb, 'id' | 'part'>): HerbDensity {
  if (DENSE_IDS.has(h.id)) return 'dense';
  if (SEED_IDS.has(h.id)) return 'seed';
  const p = (h.part ?? '').toLowerCase();
  if (/root|rhizome|bark|tuber|stem|twig|wood|sclerotium|mushroom|fruiting/.test(p)) return 'dense';
  if (/seed|berry|fruit|hip|pod|calyx/.test(p)) return p.includes('calyx') ? 'light' : 'seed';
  return 'light';
}

const DOSE_SOURCES = [MM_TEA_DOSES, DH_TEA_DOSES, TE_TEA_DOSES, HOTE_TEA_DOSES, HR_TEA_DOSES];

function median(xs: number[]): number {
  const s = [...xs].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
}

/** Consensus grams/day range across the five tea-dose sources (median of mins and maxes). */
export function herbDoseRange(herbId: number): { min: number; max: number; sources: number } | null {
  const ranges = DOSE_SOURCES.map((src) => sourceGramsRange(src[herbId])).filter((r): r is { min: number; max: number } => !!r);
  if (!ranges.length) return null;
  return { min: median(ranges.map((r) => r.min)), max: median(ranges.map((r) => r.max)), sources: ranges.length };
}

/**
 * Moore's tincture strength and dose (Herbal Tinctures in Clinical Practice), e.g.
 * "Tincture [1:5, 60% alcohol] 20-60 drops", or null when his entry has no simple dose line.
 */
export function mooreTinctureDose(herbId: number): string | null {
  const text = MM_HERBAL_TINCTURES[herbId];
  if (!text) return null;
  const m = text.replace(/\s+/g, ' ').match(/Tincture\s*\[[^\]]*\][^.]{0,80}?drops(?:[^.]{0,30}?a day)?/i);
  return m ? m[0].trim() : null;
}

/** A tincture taken alongside the tea, for an herb whose key constituents extract poorly in water. */
export interface CompanionTincture {
  herbId: number;
  name: string;
  /** Free text, prefilled from Moore when available. */
  dose: string;
}

export function gramsToTsp(grams: number, density: HerbDensity): number {
  return grams / G_PER_TSP[density];
}

// ─── Candidates and scoring ──────────────────────────────────────────────────

const ROLE_WEIGHTS: Record<Goal, Record<Role, number>> = {
  // Course: blends that restore a body system lean on Build and Cleanse;
  // seasonal blends lean on Activate.
  system: { activate: 0.9, build: 1.2, cleanse: 1.1, support: 1.0 },
  disorder: { activate: 1.0, build: 1.1, cleanse: 1.1, support: 1.1 },
  season: { activate: 1.3, build: 0.9, cleanse: 0.8, support: 0.9 },
};

export function roleWeights(goal: Goal, season: Season | null): Record<Role, number> {
  const w = { ...ROLE_WEIGHTS[goal] };
  if (season === 'spring') w.cleanse += 0.3;
  if (season === 'autumn') w.build += 0.2;
  return w;
}

function minPalatability(taste: number): number {
  return taste >= 4 ? 2 : 1;
}

function palatabilityFactor(pal: number, taste: number): number {
  // taste 1: palatability ignored; taste 5: (pal/3)^2 so a 5 is ~2.8x a 3
  return Math.pow(pal / 3, (taste - 1) / 2);
}

export function scoreCandidates(herbs: TeaHerb[], input: BuilderInput, opts?: { includeTincture?: boolean }): Candidate[] {
  const target = energeticTarget(input.constitution, input.season);
  const out: Candidate[] = [];
  const systemSet = new Set(input.systemIds);
  const d = input.disorder;

  for (const h of herbs) {
    const usable = h.suitability === 'tea' || h.suitability === 'tea_limited';
    if (!usable && !(opts?.includeTincture && h.suitability === 'tincture_better')) continue;
    if (usable && h.palatability < minPalatability(input.taste)) continue;
    const inStock = input.stock.has(h.id);
    if (input.stockOnly && usable && !inStock) continue;

    let relevance = 0;
    let relevantActions: string[] = [];
    if (input.goal === 'system') {
      relevantActions = [...new Set(h.actions.filter((a) => systemSet.has(a.systemId)).map((a) => a.name))];
      relevance = Math.min(relevantActions.length, 4);
    } else if (input.goal === 'disorder' && d) {
      const linked = d.actionHerbs.get(h.id) ?? [];
      const systemActions = [...new Set(h.actions.filter((a) => a.systemId === d.systemId).map((a) => a.name))];
      // Herbs in the disorder's system that have one of its indicated actions (weaker than direct links)
      const indicated = new Set(d.actionsIndicated);
      const indicatedHits = systemActions.filter((a) => indicated.has(a));
      relevance = 2 * Math.min(linked.length, 3) + (d.specificRemedies.has(h.id) ? 3 : 0) + (d.prescriptionHerbs.has(h.id) ? 2 : 0)
        + Math.min(indicatedHits.length, 2);
      // Disorders with no herb links or indicated actions: fall back to the body system at half weight
      const noLinks = !d.actionHerbs.size && !d.specificRemedies.size && !d.prescriptionHerbs.size && !indicated.size;
      if (noLinks) relevance = Math.min(systemActions.length, 4) * 0.5;
      relevantActions = linked.length ? linked : indicatedHits.length ? indicatedHits : systemActions;
      if (!relevantActions.length && relevance > 0) relevantActions = [...new Set(h.actions.map((a) => a.name))];
    } else if (input.goal === 'season' && input.season) {
      relevantActions = [...new Set(h.actions.map((a) => a.name))];
      relevance = (h.seasons.includes(input.season) ? 2 : 0) + (relevantActions.length ? 1 : 0);
    }
    if (relevance <= 0) continue;

    const fit = energeticFit(h, target);
    let score = relevance * Math.max(0.1, 1 + 0.3 * fit);
    score *= palatabilityFactor(h.palatability, input.taste);
    if (h.suitability === 'tea_limited') score *= 0.8;
    if (input.season && h.seasons.includes(input.season)) score *= 1.15;
    if (inStock) score *= 1.25;

    const roleStrength: Record<Role, number> = { activate: 0, build: 0, cleanse: 0, support: 0 };
    for (const a of relevantActions) for (const r of rolesForAction(a)) roleStrength[r] += 1;
    // Seasonal goal with an aromatic herb: aromatics are the classic "activate" herbs
    if (input.goal === 'season' && h.aroma.length && roleStrength.activate === 0 && relevantActions.length === 0) {
      roleStrength.activate = 0.5;
    }

    out.push({ herb: h, relevance, fit, score, roleStrength, relevantActions, inStock });
  }
  return out.sort((a, b) => b.score - a.score);
}

/** Best alternatives for one role (in-stock first when not limited to stock). */
export function alternativesForRole(cands: Candidate[], role: BlendRole, exclude: Set<number>, limit = 8): Candidate[] {
  const pool = cands.filter((c) => !exclude.has(c.herb.id) && (c.herb.suitability === 'tea' || c.herb.suitability === 'tea_limited'));
  const ranked = role === 'flavor'
    ? pool.filter((c) => c.herb.palatability >= 4).sort((a, b) => b.herb.palatability - a.herb.palatability || b.score - a.score)
    : pool.filter((c) => c.roleStrength[role] > 0).sort((a, b) => b.score * (1 + 0.2 * b.roleStrength[role]) - a.score * (1 + 0.2 * a.roleStrength[role]));
  return [...ranked.filter((c) => c.inStock), ...ranked.filter((c) => !c.inStock)].slice(0, limit);
}

// ─── Building the blend ──────────────────────────────────────────────────────

export function targetPalatability(taste: number): number | null {
  if (taste <= 2) return null;
  return 2.5 + 0.5 * (taste - 2); // 3 -> 3.0, 4 -> 3.5, 5 -> 4.0
}

export function blendPalatability(items: BlendItem[]): number {
  const total = items.reduce((s, i) => s + i.gramsPerCup, 0);
  if (!total) return 0;
  return items.reduce((s, i) => s + i.herb.palatability * i.gramsPerCup, 0) / total;
}

/** Course: aim near the low end of each herb's daily dose; the lead herb gets the most. */
function gramsPerCupFor(herb: TeaHerb, rank: number, role: BlendRole, cupsPerDay: number): number {
  const range = herbDoseRange(herb.id);
  const density = herbDensity(herb);
  const roleScale = role === 'flavor' ? 0.4 : rank === 0 ? 1 : 0.6;
  let perCup: number;
  if (range) {
    const daily = range.min + 0.25 * (range.max - range.min);
    perCup = (daily / cupsPerDay) * roleScale;
  } else {
    perCup = (density === 'light' ? 2 : 1.2) * roleScale;
  }
  // keep single herbs in a sane per-cup window
  return Math.min(Math.max(perCup, 0.2), density === 'light' ? 4 : 3);
}

/** Course: 2-8 g of blend per cup. Scale the whole blend into that window. */
function normalizeCup(items: BlendItem[]): BlendItem[] {
  const total = items.reduce((s, i) => s + i.gramsPerCup, 0);
  if (!total) return items;
  const scale = total > 6 ? 6 / total : total < 2 ? 2 / total : 1;
  return items.map((i) => ({ ...i, gramsPerCup: Math.round(i.gramsPerCup * scale * 20) / 20 }));
}

export function makeItem(c: Candidate | { herb: TeaHerb; inStock: boolean; relevantActions?: string[] }, role: BlendRole, rank: number, cupsPerDay: number, reason?: string): BlendItem {
  const actions = ('relevantActions' in c && c.relevantActions) ? c.relevantActions : [];
  const roleActions = role === 'flavor' ? [] : actions.filter((a) => rolesForAction(a).includes(role));
  return {
    herb: c.herb,
    role,
    reason: reason ?? (role === 'flavor'
      ? `Flavor: ${c.herb.flavors.slice(0, 3).join(', ') || 'pleasant'}`
      : roleActions.length ? roleActions.slice(0, 3).join(', ') : actions.slice(0, 3).join(', ')),
    gramsPerCup: gramsPerCupFor(c.herb, rank, role, cupsPerDay),
    inStock: c.inStock,
    doseRange: herbDoseRange(c.herb.id),
  };
}

export function buildBlend(cands: Candidate[], input: BuilderInput, cupsPerDay = 3, flavorCands: Candidate[] = [], additiveCands: Candidate[] = []): BlendItem[] {
  const usable = cands.filter((c) => c.herb.suitability === 'tea' || c.herb.suitability === 'tea_limited');
  if (!usable.length) return [];
  const weights = roleWeights(input.goal, input.season);

  // Best herb for each role, then keep the strongest 3 (a 4th if it's close), distinct herbs.
  type Pick = { role: Role; cand: Candidate; value: number };
  const used = new Set<number>();
  const picks: Pick[] = [];
  const order = [...ROLES].sort((a, b) => weights[b] - weights[a]);
  const remaining = new Set<Role>(order);
  while (remaining.size) {
    let best: Pick | null = null;
    for (const role of remaining) {
      for (const c of usable) {
        if (used.has(c.herb.id) || c.roleStrength[role] <= 0) continue;
        const value = c.score * weights[role] * (1 + 0.15 * Math.min(c.roleStrength[role], 3));
        if (!best || value > best.value) best = { role, cand: c, value };
        break; // usable is sorted by score; the first eligible is near-best for this role
      }
    }
    if (!best) break;
    picks.push(best);
    used.add(best.cand.herb.id);
    remaining.delete(best.role);
  }
  picks.sort((a, b) => b.value - a.value);
  const top = picks.length ? picks[0].value : 0;
  const chosen = picks.filter((p, i) => i < 3 || (i === 3 && p.value >= 0.7 * top));

  // Nothing mapped to a role (e.g. herbs with no recorded actions): fall back to top scorers.
  if (!chosen.length) {
    usable.slice(0, 3).forEach((c, i) => chosen.push({ role: ROLES[i], cand: c, value: c.score }));
  }

  let items = chosen.map((p, rank) => makeItem(p.cand, p.role, rank, cupsPerDay));
  items = normalizeCup(items);

  // Flavor: add one tasty herb when the blend falls short of the requested taste.
  const want = targetPalatability(input.taste);
  if (want != null && blendPalatability(items) < want) {
    const flavor = pickFlavorHerb(usable, items, input) ?? pickFlavorHerb(flavorCands, items, input);
    if (flavor) {
      items = normalizeCup([...items, makeItem(flavor, 'flavor', items.length, cupsPerDay)]);
      if (input.taste >= 5 && blendPalatability(items) < want) {
        items = items.map((i) => (i.role === 'flavor' ? { ...i, gramsPerCup: i.gramsPerCup * 2 } : i));
        items = normalizeCup(items);
      }
    }
  }

  // Six-taste roundness: when two or more of the five core tastes are missing, add the one additive
  // (fruit, citrus, spice or tea base) that fills the most of them.
  if (want != null && additiveCands.length) {
    const missing = missingTastes(blendTasteProfile(items)).filter((t) => t !== 'salty');
    if (missing.length >= 2) {
      const pick = suggestAdditives(additiveCands, items, input, missing, 1)[0];
      if (pick) items = normalizeCup([...items, makeItem(pick.cand, 'flavor', items.length, cupsPerDay, `Rounds out taste: adds ${pick.fills.join(', ')}`)]);
    }
  }
  return items;
}

// ─── Six tastes (Ayurveda) ───────────────────────────────────────────────────

export type Taste = 'sweet' | 'sour' | 'salty' | 'pungent' | 'bitter' | 'astringent';
export type AdditiveKind = 'fruit' | 'citrus' | 'spice' | 'base';
export const SIX_TASTES: Taste[] = ['sweet', 'sour', 'salty', 'pungent', 'bitter', 'astringent'];

export const TASTE_INFO: Record<Taste, { label: string; bar: string; chip: string; note: string }> = {
  sweet: { label: 'Sweet', bar: 'bg-pink-400', chip: 'bg-pink-50 text-pink-800 border-pink-200 dark:bg-pink-900/30 dark:text-pink-300 dark:border-pink-800', note: 'Nourishing, grounding, moistening (licorice, fruit, rooibos)' },
  sour: { label: 'Sour', bar: 'bg-yellow-400', chip: 'bg-yellow-50 text-yellow-800 border-yellow-200 dark:bg-yellow-900/30 dark:text-yellow-300 dark:border-yellow-800', note: 'Brightens and wakes the appetite (hibiscus, rose hip, citrus, berries)' },
  salty: { label: 'Salty', bar: 'bg-cyan-400', chip: 'bg-cyan-50 text-cyan-800 border-cyan-200 dark:bg-cyan-900/30 dark:text-cyan-300 dark:border-cyan-800', note: 'Mineral depth (nettle, oatstraw, seaweeds); rare in teas and optional' },
  pungent: { label: 'Pungent', bar: 'bg-orange-500', chip: 'bg-orange-50 text-orange-800 border-orange-200 dark:bg-orange-900/30 dark:text-orange-300 dark:border-orange-800', note: 'Warming, moving, aromatic (ginger, cinnamon, mint, spices)' },
  bitter: { label: 'Bitter', bar: 'bg-emerald-600', chip: 'bg-emerald-50 text-emerald-800 border-emerald-200 dark:bg-emerald-900/30 dark:text-emerald-300 dark:border-emerald-800', note: 'Cooling, clearing, digestive (dandelion, chamomile, citrus peel)' },
  astringent: { label: 'Astringent', bar: 'bg-violet-500', chip: 'bg-violet-50 text-violet-800 border-violet-200 dark:bg-violet-900/30 dark:text-violet-300 dark:border-violet-800', note: 'Toning, drying, gives body (rose, raspberry leaf, tea, rooibos)' },
};

export const ADDITIVE_KIND_LABEL: Record<AdditiveKind, string> = {
  fruit: 'Fruits & berries',
  citrus: 'Citrus peels',
  spice: 'Spices',
  base: 'Tea bases',
};

/** Share (0-1) of each taste in the blend, weighting each herb by grams and its dominant taste double. */
export function blendTasteProfile(items: BlendItem[]): Record<Taste, number> {
  const out = Object.fromEntries(SIX_TASTES.map((t) => [t, 0])) as Record<Taste, number>;
  let total = 0;
  for (const it of items) {
    const ts = it.herb.tastes;
    if (!ts.length || it.gramsPerCup <= 0) continue;
    const parts = ts.length + 1; // dominant taste counts twice
    ts.forEach((t, i) => { out[t] += (it.gramsPerCup * (i === 0 ? 2 : 1)) / parts; });
    total += it.gramsPerCup;
  }
  if (total) for (const t of SIX_TASTES) out[t] /= total;
  return out;
}

/** Tastes the blend barely has (under 5% of the taste weight). */
export function missingTastes(profile: Record<Taste, number>, threshold = 0.05): Taste[] {
  return SIX_TASTES.filter((t) => profile[t] < threshold);
}

/**
 * Additive candidates (fruits, citrus, spices, bases) scored for the season and constitution.
 * goalCands (the scored candidates for the current system/disorder/season) lend their relevance, so an
 * additive that also acts on the goal (e.g. cardamom for Digestive) ranks above one that only tastes right.
 */
export function additivePool(herbs: TeaHerb[], input: BuilderInput, goalCands: Candidate[] = []): Candidate[] {
  const target = energeticTarget(input.constitution, input.season);
  const goal = new Map(goalCands.map((c) => [c.herb.id, c]));
  return herbs
    .filter((h) => h.additiveKind && (h.suitability === 'tea' || h.suitability === 'tea_limited'))
    .filter((h) => !input.stockOnly || input.stock.has(h.id))
    .map((h) => {
      const fit = energeticFit(h, target);
      const roleStrength: Record<Role, number> = { activate: 0, build: 0, cleanse: 0, support: 0 };
      const g = goal.get(h.id);
      const relevance = g?.relevance ?? 0;
      return { herb: h, relevance, fit, score: h.palatability + fit * 0.5 + (input.stock.has(h.id) ? 1 : 0) + Math.min(relevance, 4) * 0.5, roleStrength, relevantActions: g?.relevantActions ?? [], inStock: input.stock.has(h.id) };
    })
    .sort((a, b) => b.score - a.score);
}

/**
 * Best additives for the missing tastes. Each result says which missing tastes it fills; ranked by how
 * many it fills (dominant taste counts more), then relevance to the goal (system, disorder or season
 * actions), stock, palatability, season and energetic fit.
 */
export function suggestAdditives(
  pool: Candidate[], items: BlendItem[], input: BuilderInput, missing: Taste[], limit = 6,
): { cand: Candidate; fills: Taste[] }[] {
  if (!missing.length) return [];
  const inBlend = new Set(items.map((i) => i.herb.id));
  const target = energeticTarget(input.constitution, input.season);
  return pool
    .filter((c) => !inBlend.has(c.herb.id))
    .map((c) => {
      const fills = c.herb.tastes.filter((t) => missing.includes(t));
      const dominant = fills.includes(c.herb.tastes[0]) ? 1 : 0;
      const v = fills.length * 3 + dominant * 2 + Math.min(c.relevance, 4) * 1.5 + (c.inStock ? 2 : 0) + c.herb.palatability
        + (input.season && c.herb.seasons.includes(input.season) ? 1 : 0) + energeticFit(c.herb, target) * 0.5;
      return { cand: c, fills, v };
    })
    .filter((x) => x.fills.length > 0 && energeticFit(x.cand.herb, target) >= -1)
    .sort((a, b) => b.v - a.v)
    .slice(0, limit)
    .map(({ cand, fills }) => ({ cand, fills }));
}

// Course pairing ideas: orange + spices, lavender + vanilla, mint medley, floral + minty, sweet + salty.
const AROMA_PAIRS: Record<string, string[]> = {
  minty: ['minty', 'herby', 'floral', 'citrusy'],
  spicy: ['spicy', 'citrusy', 'woodsy', 'earthy'],
  citrusy: ['citrusy', 'spicy', 'minty', 'floral', 'herby'],
  floral: ['floral', 'minty', 'citrusy'],
  herby: ['herby', 'minty', 'citrusy'],
  earthy: ['spicy', 'earthy', 'woodsy', 'citrusy'],
  woodsy: ['spicy', 'woodsy', 'citrusy'],
};

function pickFlavorHerb(usable: Candidate[], items: BlendItem[], input: BuilderInput): Candidate | null {
  const inBlend = new Set(items.map((i) => i.herb.id));
  const blendAromas = new Set(items.flatMap((i) => i.herb.aroma));
  const target = energeticTarget(input.constitution, input.season);
  let best: { c: Candidate; v: number } | null = null;
  const consider = (c: Candidate) => {
    if (inBlend.has(c.herb.id) || c.herb.palatability < 4) return;
    if (energeticFit(c.herb, target) < -1) return;
    const pairs = c.herb.aroma.some((a) => [...blendAromas].some((b) => (AROMA_PAIRS[b] ?? []).includes(a)));
    const v = c.herb.palatability * 2 + (pairs || !blendAromas.size ? 2 : 0) + (c.inStock ? 2 : 0) + Math.min(c.relevance, 3) * 0.5
      + (input.season && c.herb.seasons.includes(input.season) ? 1 : 0) + energeticFit(c.herb, target) * 0.5;
    if (!best || v > best.v) best = { c, v };
  };
  usable.forEach(consider);
  return best ? (best as { c: Candidate; v: number }).c : null;
}

/** Flavor-only pool when no relevant flavor herb exists: all tea herbs scored for the season/constitution. */
export function flavorPool(herbs: TeaHerb[], input: BuilderInput): Candidate[] {
  const target = energeticTarget(input.constitution, input.season);
  return herbs
    .filter((h) => (h.suitability === 'tea' || h.suitability === 'tea_limited') && h.palatability >= 4)
    .filter((h) => !input.stockOnly || input.stock.has(h.id))
    .map((h) => {
      const fit = energeticFit(h, target);
      const roleStrength: Record<Role, number> = { activate: 0, build: 0, cleanse: 0, support: 0 };
      return { herb: h, relevance: 0, fit, score: h.palatability + fit * 0.5 + (input.stock.has(h.id) ? 1 : 0), roleStrength, relevantActions: [], inStock: input.stock.has(h.id) };
    })
    .sort((a, b) => b.score - a.score);
}

export function rescaleItem(item: BlendItem, gramsPerCup: number): BlendItem {
  return { ...item, gramsPerCup: Math.max(0.05, Math.round(gramsPerCup * 20) / 20) };
}

/** Parts relative to the smallest herb, rounded to the nearest half part. */
export function toParts(items: BlendItem[]): number[] {
  const min = Math.min(...items.map((i) => i.gramsPerCup).filter((g) => g > 0));
  return items.map((i) => Math.max(0.5, Math.round((i.gramsPerCup / min) * 2) / 2));
}

// ─── Preparation and safety notes ────────────────────────────────────────────

export function preparationFor(items: BlendItem[]): { method: string; steps: string[] } {
  const dense = items.filter((i) => herbDensity(i.herb) !== 'light');
  const light = items.filter((i) => herbDensity(i.herb) === 'light');
  const mucilage = items.filter((i) => MUCILAGE_IDS.has(i.herb.id));
  const minerals = items.filter((i) => MINERAL_IDS.has(i.herb.id));
  const chamomile = items.some((i) => i.herb.id === 84 || i.herb.id === 213);
  const names = (xs: BlendItem[]) => xs.map((i) => i.herb.name.toLowerCase()).join(', ');
  const steps: string[] = [];
  let method: string;

  if (dense.length && light.length) {
    method = 'Infusion-decoction combination';
    steps.push(`Simmer the decoction blend (${names(dense)}) covered on low heat for 15-20 minutes.`);
    steps.push(`Turn off the heat, add the infusion blend (${names(light)}), cover and steep ${chamomile ? '5' : '10-15'} minutes.`);
  } else if (dense.length) {
    method = 'Decoction';
    steps.push('Simmer covered on low heat for 20 minutes or more, then strain. Hard parts can be decocted a second time.');
  } else if (minerals.length >= 2) {
    method = 'Long infusion';
    steps.push('Pour boiled water over the herbs, cover and steep 4 hours to overnight to pull out the minerals.');
  } else {
    method = 'Infusion';
    steps.push(`Pour boiled water over the herbs, cover and steep ${chamomile ? '5 minutes (chamomile turns bitter if steeped longer)' : '5-10 minutes'}.`);
  }
  const weak = items.filter((i) => i.herb.suitability === 'tincture_better');
  if (weak.length) {
    steps.push(`The ${names(weak)} extract${weak.length === 1 ? 's' : ''} poorly in water, so expect a milder effect in the tea; a companion tincture gives the fuller action.`);
  }
  if (mucilage.length) {
    steps.push(`The ${names(mucilage)} give more mucilage in cool water or with a long steep (1 hour or more), so a separate cold infusion mixed in works well.`);
  }
  steps.push('Keep the cup or pot covered so the volatile oils (flavor and aroma) stay in the tea. Strain and sweeten as desired.');
  steps.push('Infusions keep 24 hours refrigerated, decoctions 48 hours.');
  return { method, steps };
}

export function safetyNotes(items: BlendItem[]): string[] {
  const notes: string[] = [];
  const ids = new Set(items.map((i) => i.herb.id));
  if ([...ids].some((id) => TANNIN_IDS.has(id)) && [...ids].some((id) => MINERAL_IDS.has(id))) {
    const t = items.filter((i) => TANNIN_IDS.has(i.herb.id)).map((i) => i.herb.name).join(', ');
    notes.push(`Tannins in ${t} can reduce mineral absorption from the nutritive herbs; leave it out if minerals are the goal.`);
  }
  for (const i of items) {
    if (i.herb.suitability === 'tea_limited' && i.herb.teaNote) notes.push(`${i.herb.name}: ${i.herb.teaNote}`);
  }
  return notes;
}

/** Days of blend a batch makes and its per-herb grams. */
export function batchGrams(items: BlendItem[], cupsPerDay: number, days: number): { herb: TeaHerb; grams: number }[] {
  return items.map((i) => ({ herb: i.herb, grams: Math.round(i.gramsPerCup * cupsPerDay * days * 10) / 10 }));
}

// ─── Cloning a recipe into the editor ────────────────────────────────────────

type QtyKind = 'part' | 'volume' | 'mass';

// Volume units are in teaspoons; mass and count units are approximate grams of dried herb
// (fresh ginger slices and pieces as their dried equivalent).
const QTY_UNITS: [RegExp, QtyKind, number][] = [
  [/^parts?\b/, 'part', 1],
  [/^(cups?)\b/, 'volume', 48],
  [/^(tbsps?|tablespoons?)\b/, 'volume', 3],
  [/^(tsps?|teaspoons?)\b/, 'volume', 1],
  [/^(ounces?|oz)\b/, 'mass', 28.35],
  [/^(grams?|g)\b/, 'mass', 1],
  [/^peppercorns?\b/, 'mass', 0.05],
  [/^pods?\b/, 'mass', 0.15], // cardamom
  [/^sticks?\b/, 'mass', 3], // cinnamon, about 3 inches
  [/^slices?\b/, 'mass', 1], // fresh ginger, about 4 g fresh
  [/^inch\b/, 'mass', 2.5], // fresh ginger, about 10 g fresh
  [/^threads?\b/, 'mass', 0.002], // saffron
];

// Amounts given as words, in teaspoons
const QTY_WORDS: [RegExp, number][] = [
  [/^tiny pinch\b/, 1 / 32],
  [/^pinch\b/, 1 / 16],
  [/^a few\b/, 1 / 8], // "a few" cloves, crushed
];

/** A recipe quantity ("1.5 parts", "1/2 cup", "1 1/2 tbsp", "6 peppercorns", "2 sticks") as an amount and unit kind; null when it has no usable amount. */
export function parseRecipeQuantity(q: string | null): { amount: number; kind: QtyKind } | null {
  if (!q) return null;
  const text = q.trim().toLowerCase();
  if (/\bper (pound|lb)\b/.test(text)) return null;
  const word = QTY_WORDS.find(([re]) => re.test(text));
  if (word) return { amount: word[1], kind: 'volume' };
  const m = text.match(/^(\d+(?:\.\d+)?)(?:\s+(\d+)\/(\d+)|\/(\d+))?(?:\s*(?:-|to)\s*\d+(?:\.\d+)?(?:\/\d+)?)?[\s-]+(.*)$/);
  if (!m) return null;
  let amount = Number(m[1]);
  if (m[2] && m[3]) amount += Number(m[2]) / Number(m[3]);
  else if (m[4]) amount /= Number(m[4]);
  if (!amount) return null;
  const unit = QTY_UNITS.find(([re]) => re.test(m[5]));
  return unit ? { amount: amount * unit[2], kind: unit[1] } : null;
}

/** The role a herb most likely plays: its strongest role for the current goal, else from all its actions, else Flavor or Support. */
export function guessRole(herb: TeaHerb, cand?: Candidate): BlendRole {
  if (cand) {
    const best = ROLES.reduce((a, b) => (cand.roleStrength[b] > cand.roleStrength[a] ? b : a));
    if (cand.roleStrength[best] > 0) return best;
  }
  const counts = new Map<Role, number>();
  for (const a of herb.actions) for (const r of rolesForAction(a.name)) counts.set(r, (counts.get(r) ?? 0) + 1);
  const top = [...counts].sort((a, b) => b[1] - a[1])[0];
  if (top) return top[0];
  return herb.additiveKind || herb.palatability >= 4 ? 'flavor' : 'support';
}

/**
 * Grams per cup for each recipe herb, keeping the recipe's proportions. Parts and volumes are by volume,
 * so light herbs (flowers, leaves) weigh less per part than dense roots and seeds; counts ("6 peppercorns",
 * "2 sticks") and weights are converted to grams. The blend is scaled to 5 g per cup (inside the course's
 * 2-8 g window). Unreadable amounts get the median share.
 */
export function recipeGrams(rows: { herb: TeaHerb; quantity: string | null }[], gramsPerCupTotal = 5): number[] {
  const parsed = rows.map((r) => parseRecipeQuantity(r.quantity));
  // Grams for each row. Parts are by weight (the herbalist convention), so 1 part root and 1 part leaf
  // weigh the same; spoon and cup measures are converted using the herb's density.
  const grams = parsed.map((p, i) => (p ? (p.kind === 'volume' ? p.amount * G_PER_TSP[herbDensity(rows[i].herb)] : p.amount) : null));
  const hasParts = parsed.some((p) => p?.kind === 'part');
  const hasAbsolute = parsed.some((p) => p && p.kind !== 'part');
  // Parts can't be compared with spoon, cup or count measures: treat a mixed recipe as equal parts by weight
  const usable = hasParts && hasAbsolute ? rows.map(() => 1) : grams;
  const known = (hasParts && hasAbsolute ? [] : grams).filter((x): x is number => x != null).sort((a, b) => a - b);
  const fallback = known.length ? known[Math.floor(known.length / 2)] : null;
  const raw = rows.map((_, i) => usable[i] ?? fallback ?? 1);
  const sum = raw.reduce((s, x) => s + x, 0) || 1;
  return raw.map((x) => Math.max(0.05, Math.round((x / sum) * gramsPerCupTotal * 20) / 20));
}

/**
 * Pick one option from a recipe's "choose one" group: the herb whose energetics best answer the person's
 * constitution (and season), then one in stock, then the recipe's own order. With nothing set, the first
 * in-stock option wins, else the recipe's first choice.
 */
export function pickChoiceOption(options: TeaHerb[], c: Constitution, season: Season | null, stock: Set<number>): TeaHerb {
  const target = energeticTarget(c, season);
  let best = options[0];
  let bestKey = [-Infinity, -1];
  for (const h of options) {
    const key = [energeticFit(h, target), stock.has(h.id) ? 1 : 0];
    if (key[0] > bestKey[0] || (key[0] === bestKey[0] && key[1] > bestKey[1])) { best = h; bestKey = key; }
  }
  return best;
}
