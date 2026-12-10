// Shared types + unit conversions for dry-herb tea / decoction dosing.
//
// All source doses are normalized to GRAMS OF DRIED HERB PER DAY.
//
// Preparation ratios come from Thomas Easley, "The Modern Herbal Dispensatory"
// (Infusions and Decoctions section). Per the user's decision, Michael Moore's
// "Standard Infusion" etc. are assumed to use the same ratios as Easley.
//
// Teaspoon-based doses (Hoffmann, Tilgner) are converted with approximate
// grams-per-teaspoon values by plant-part density.

export type TeaPrep =
  | 'weak_infusion'
  | 'standard_infusion'
  | 'strong_infusion'
  | 'cold_infusion'
  | 'weak_decoction'
  | 'standard_decoction'
  | 'strong_decoction'
  | 'southern_decoction';

export type TeaMethod = 'infusion' | 'cold_infusion' | 'decoction';

export type HerbDensity = 'light' | 'seed' | 'dense';

export interface TeaDose {
  prep: TeaPrep;
  /** Fluid ounces of finished tea per dose (Easley / Moore style). */
  ozMin?: number;
  ozMax?: number;
  /** Level teaspoons of dried herb per cup of water (Hoffmann / Tilgner style). Heaping/tablespoon already converted. */
  tspMin?: number;
  tspMax?: number;
  density?: HerbDensity;
  /** Grams of dried herb per dose, when the author states grams directly. */
  gMin?: number;
  gMax?: number;
  /** Doses (cups) per day. */
  freqMin: number;
  freqMax: number;
  /** True when the author gave no frequency and 3x daily was assumed. */
  freqAssumed?: boolean;
  /** Original wording from the source. */
  text: string;
}

/** A source entry that mentions tea but gives no convertible amount (e.g. "Standard Infusion, as needed"). */
export interface TeaNote {
  text: string;
}

export const ML_PER_FL_OZ = 29.5735;
export const ML_PER_CUP = 236.588;
export const DEFAULT_FREQ = 3;

export interface PrepInfo {
  label: string;
  method: TeaMethod;
  /** Grams of herb per liter of FINISHED tea. */
  gPerL: number;
  /** Starting water as a multiple of the finished volume (reductions boil down). */
  waterMultiplier: number;
  instructions: string;
}

// Easley ratios:
//   Weak infusion      15 g / L, steep (leaves 1 h, flowers 30 min, crushed seeds 15 min, bark/roots 4 h)
//   Standard infusion  30 g / L hot water, steep 30-60 min
//   Strong infusion    30 g / L, steep 8 h
//   Cold infusion      15 g / L cold water, soak 8-12 h
//   Standard decoction 30 g / L, low simmer 10-20 min covered, then steep 1 h
//   Strong decoction   30 g in 1 L, simmer until reduced by half  -> 60 g / L finished
//   Southern decoction 30 g in 2 L, simmer 4+ h down to ~500 mL    -> 60 g / L finished
//   Weak decoction     (Easley/Moore use the term without defining it; half of standard) 15 g / L
export const PREP_INFO: Record<TeaPrep, PrepInfo> = {
  weak_infusion: {
    label: 'Weak Infusion',
    method: 'infusion',
    gPerL: 15,
    waterMultiplier: 1,
    instructions:
      'Pour hot water over the herbs and steep covered: leaves 1 hour, flowers 30 minutes, crushed seeds 15 minutes, bark and roots 4 hours. Strain well, pressing the herb.',
  },
  standard_infusion: {
    label: 'Standard Infusion',
    method: 'infusion',
    gPerL: 30,
    waterMultiplier: 1,
    instructions:
      'Pour hot water over the herbs and steep covered for 30-60 minutes. Strain well, pressing out as much liquid as possible. Use within a day.',
  },
  strong_infusion: {
    label: 'Strong Infusion',
    method: 'infusion',
    gPerL: 30,
    waterMultiplier: 1,
    instructions:
      'Make as a standard infusion (hot water, covered) but steep for 8 hours. Strain well, pressing the herb. Use within a day.',
  },
  cold_infusion: {
    label: 'Cold Infusion',
    method: 'cold_infusion',
    gPerL: 15,
    waterMultiplier: 1,
    instructions:
      'Soak the herbs in cold water for 8-12 hours. Strain and drink. Make fresh daily. Best for volatile or heat-sensitive constituents and mucilage.',
  },
  weak_decoction: {
    label: 'Weak Decoction',
    method: 'decoction',
    gPerL: 15,
    waterMultiplier: 1,
    instructions:
      'Cover and bring to a low simmer for 10-20 minutes, then turn off the heat and steep for 1 hour. Strain. Keeps up to 3 days refrigerated.',
  },
  standard_decoction: {
    label: 'Standard Decoction',
    method: 'decoction',
    gPerL: 30,
    waterMultiplier: 1,
    instructions:
      'Cover and bring to a low simmer for 10-20 minutes, then turn off the heat and steep for an additional hour. Strain. Keeps up to 3 days refrigerated.',
  },
  strong_decoction: {
    label: 'Strong Decoction',
    method: 'decoction',
    gPerL: 60,
    waterMultiplier: 2,
    instructions:
      'Cover and bring to a low simmer until the water is reduced by half. Strain. Keeps up to 3 days refrigerated.',
  },
  southern_decoction: {
    label: 'Southern Decoction',
    method: 'decoction',
    gPerL: 60,
    waterMultiplier: 4,
    instructions:
      'Bring to a low simmer for 4 or more hours until about one quarter of the water remains. Drives off volatile oils and extracts more mineral salts. Keeps up to 3 days refrigerated.',
  },
};

/** Approximate grams of dried herb per LEVEL teaspoon. */
export const G_PER_TSP: Record<HerbDensity, number> = {
  light: 1, // leaf, flower, aerial parts
  seed: 2.5, // seeds, berries, crushed fruit
  dense: 3, // cut root, rhizome, bark
};

export const DENSITY_LABEL: Record<HerbDensity, string> = {
  light: 'leaf/flower',
  seed: 'seed/berry',
  dense: 'root/bark',
};

/** Grams of dried herb per ounce of finished tea for a preparation. */
export function gramsPerOz(prep: TeaPrep): number {
  return (PREP_INFO[prep].gPerL * ML_PER_FL_OZ) / 1000;
}

/** Convert one source dose to a grams-per-day range. */
export function doseToGramsPerDay(d: TeaDose): { min: number; max: number } | null {
  let perDoseMin: number;
  let perDoseMax: number;
  if (d.gMin != null) {
    perDoseMin = d.gMin;
    perDoseMax = d.gMax ?? d.gMin;
  } else if (d.ozMin != null) {
    const gpo = gramsPerOz(d.prep);
    perDoseMin = d.ozMin * gpo;
    perDoseMax = (d.ozMax ?? d.ozMin) * gpo;
  } else if (d.tspMin != null) {
    const gpt = G_PER_TSP[d.density ?? 'light'];
    perDoseMin = d.tspMin * gpt;
    perDoseMax = (d.tspMax ?? d.tspMin) * gpt;
  } else {
    return null;
  }
  return { min: perDoseMin * d.freqMin, max: perDoseMax * d.freqMax };
}

/** Combined grams/day range across all of one author's doses for an herb. */
export function sourceGramsRange(doses: TeaDose[] | undefined): { min: number; max: number } | null {
  if (!doses?.length) return null;
  const ranges = doses.map(doseToGramsPerDay).filter((r): r is { min: number; max: number } => r != null);
  if (!ranges.length) return null;
  return {
    min: Math.min(...ranges.map((r) => r.min)),
    max: Math.max(...ranges.map((r) => r.max)),
  };
}

/** Short human-readable explanation of how a dose was converted. */
export function describeConversion(d: TeaDose): string {
  const r = doseToGramsPerDay(d);
  const freq =
    d.freqMin === d.freqMax ? `${fmt(d.freqMin)}x/day` : `${fmt(d.freqMin)}-${fmt(d.freqMax)}x/day`;
  const freqNote = d.freqAssumed ? ' (frequency not stated, 3x assumed)' : '';
  let basis = '';
  if (d.gMin != null) {
    basis = `${range(d.gMin, d.gMax)} g per dose`;
  } else if (d.ozMin != null) {
    basis = `${range(d.ozMin, d.ozMax)} oz ${PREP_INFO[d.prep].label} @ ${PREP_INFO[d.prep].gPerL} g/L`;
  } else if (d.tspMin != null) {
    const dens = d.density ?? 'light';
    basis = `${range(d.tspMin, d.tspMax)} tsp/cup @ ~${G_PER_TSP[dens]} g/tsp (${DENSITY_LABEL[dens]})`;
  }
  const out = r ? ` = ${fmt(r.min)}-${fmt(r.max)} g/day` : '';
  return `${basis}, ${freq}${freqNote}${out}`;
}

function range(a: number, b?: number): string {
  return b == null || b === a ? fmt(a) : `${fmt(a)}-${fmt(b)}`;
}

export function fmt(n: number): string {
  if (Number.isInteger(n)) return String(n);
  return n < 10 ? n.toFixed(1).replace(/\.0$/, '') : String(Math.round(n));
}

/** Preferred extraction method for an herb across all sources (majority vote). */
export function preferredMethod(all: TeaDose[]): TeaMethod | null {
  if (!all.length) return null;
  const counts: Record<TeaMethod, number> = { infusion: 0, cold_infusion: 0, decoction: 0 };
  for (const d of all) counts[PREP_INFO[d.prep].method]++;
  const best = (Object.entries(counts) as [TeaMethod, number][]).sort((a, b) => b[1] - a[1])[0];
  return best[1] > 0 ? best[0] : null;
}
