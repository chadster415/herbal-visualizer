// Herbal Academy Menstrual Cycle Formula Wheel, as printed on the wheel.
// The 12 goals are also in the DB as "Cycle Wheel: <Phase> - <Goal>" recipes
// (migration 556). Herb order here matches recipe_herbs.sort_order there
// (base 1, base 2, balance 1, balance 2, boost 1, boost 2), so the wheel view
// links each herb by position. Energetics are the wheel's own icons, which
// differ from the DB for a few herbs.

export type WheelEnergetic = 'warming' | 'cooling' | 'moistening' | 'drying';
export type WheelRole = 'base' | 'balance' | 'boost';

export interface WheelHerb {
  label: string;
  energetics: WheelEnergetic[];
}

export interface WheelGoal {
  phase: CyclePhaseKey;
  goal: string;
  purpose: string;
  base: [WheelHerb, WheelHerb];
  balance: [WheelHerb, WheelHerb];
  boost: [WheelHerb, WheelHerb];
  bestPrep: string;
  timing?: string;
}

export type CyclePhaseKey = 'menstruation' | 'follicular' | 'ovulation' | 'luteal';

export interface CyclePhase {
  key: CyclePhaseKey;
  name: string;
  days: string;
  color: string; // strong
  tint: string; // light fill
  mid: string; // hover fill
}

export const CYCLE_PHASES: CyclePhase[] = [
  { key: 'menstruation', name: 'Menstruation', days: 'Days 1-7', color: '#be123c', tint: '#ffe4e6', mid: '#fecdd3' },
  { key: 'follicular', name: 'Follicular', days: 'Days 1-13', color: '#047857', tint: '#d1fae5', mid: '#a7f3d0' },
  { key: 'ovulation', name: 'Ovulation', days: 'Days 13-16', color: '#b45309', tint: '#fef3c7', mid: '#fde68a' },
  { key: 'luteal', name: 'Luteal', days: 'Days 16-28', color: '#6d28d9', tint: '#ede9fe', mid: '#ddd6fe' },
];

export const ROLE_PARTS: Record<WheelRole, number> = { base: 3, balance: 2, boost: 1 };

const h = (label: string, ...energetics: WheelEnergetic[]): WheelHerb => ({ label, energetics });

export const CYCLE_WHEEL_GOALS: WheelGoal[] = [
  {
    phase: 'menstruation', goal: 'Soothe Pain',
    purpose: 'Antispasmodics for uterine cramping, low back pain, and diarrhea',
    base: [h('Cramp bark', 'cooling', 'drying'), h('Wild yam', 'warming')],
    balance: [h('Catnip'), h('Chamomile', 'cooling', 'drying')],
    boost: [h('Ginger', 'warming', 'drying'), h('Cinnamon', 'warming')],
    bestPrep: 'Infusion/decoction or tincture/glycerite',
  },
  {
    phase: 'menstruation', goal: 'Encourage Sleep',
    purpose: 'Sedatives for restorative sleep',
    base: [h('Passionflower', 'cooling', 'drying'), h('Valerian', 'warming')],
    balance: [h('California poppy', 'cooling'), h('Linden', 'cooling', 'moistening')],
    boost: [h('Lavender', 'cooling', 'drying'), h('Nutmeg', 'warming', 'drying')],
    bestPrep: 'Tincture/glycerite', timing: 'Evening use',
  },
  {
    phase: 'menstruation', goal: 'Boost Energy',
    purpose: 'Adaptogens for a sustainable boost when energy is low',
    base: [h('Tulsi', 'warming', 'drying'), h('Shatavari', 'cooling', 'moistening')],
    balance: [h('Nettle', 'cooling', 'drying'), h('Lemon balm', 'cooling', 'drying')],
    boost: [h('Peppermint', 'cooling', 'drying'), h('Schisandra', 'warming')],
    bestPrep: 'Infusion/decoction, tincture/glycerite, or powder', timing: 'Daytime use',
  },
  {
    phase: 'menstruation', goal: 'Center Mood',
    purpose: 'Nervines to center the mood',
    base: [h('Lemon balm', 'cooling', 'drying'), h('Hawthorn', 'cooling', 'drying')],
    balance: [h('Linden', 'cooling', 'moistening'), h('Milky oat', 'moistening')],
    boost: [h('Peppermint', 'cooling', 'drying'), h('Tulsi', 'warming', 'drying')],
    bestPrep: 'Infusion/decoction or tincture/glycerite',
  },
  {
    phase: 'follicular', goal: 'Nourish',
    purpose: 'Nutritives for rebuilding after menstruation',
    base: [h('Nettle', 'cooling', 'drying'), h('Oat straw')],
    balance: [h('Chickweed', 'cooling', 'moistening'), h('Fenugreek', 'warming', 'moistening')],
    boost: [h('Rose hip', 'cooling', 'drying'), h('Goji', 'warming', 'moistening')],
    bestPrep: 'Infusion/decoction',
  },
  {
    phase: 'follicular', goal: 'Build Reserves',
    purpose: 'Replenish the nervous system and boost emotional resilience',
    base: [h('Shatavari', 'cooling', 'moistening'), h('Milky oat', 'moistening')],
    balance: [h('Tulsi', 'warming', 'drying'), h('Ashwagandha', 'warming')],
    boost: [h('Cardamom', 'warming', 'drying'), h('Fennel', 'warming', 'drying')],
    bestPrep: 'Infusion/decoction, tincture/glycerite, or powder',
  },
  {
    phase: 'ovulation', goal: 'Ground & Connect',
    purpose: 'Keep emotions stable and connect with loved ones',
    base: [h('Ashwagandha', 'warming'), h('Shatavari', 'cooling', 'moistening')],
    balance: [h('White peony', 'cooling'), h('Maca', 'warming')],
    boost: [h('Rose', 'cooling', 'drying'), h('Ginger', 'warming', 'drying')],
    bestPrep: 'Infusion/decoction, tincture/glycerite, or powder',
  },
  {
    phase: 'ovulation', goal: 'Tone',
    purpose: 'Gentle tonics to soothe bloating and breast tenderness',
    base: [h('Red clover', 'cooling'), h('Raspberry leaf', 'cooling', 'drying')],
    balance: [h('Rose', 'cooling', 'drying'), h('Violet', 'cooling', 'moistening')],
    boost: [h('Fennel', 'warming', 'drying'), h('Fenugreek', 'warming', 'moistening')],
    bestPrep: 'Infusion/decoction',
  },
  {
    phase: 'luteal', goal: 'Release',
    purpose: 'Help clear metabolic waste for hormone, digestive, and skin balance',
    base: [h('Artichoke', 'cooling'), h('Dandelion root', 'cooling')],
    balance: [h('Reishi', 'drying'), h('Burdock', 'cooling')],
    boost: [h('Orange peel', 'warming', 'drying'), h('Angelica', 'warming')],
    bestPrep: 'Tincture/glycerite',
  },
  {
    phase: 'luteal', goal: 'Uplift',
    purpose: 'Uplift the mood when there is premenstrual depression or irritability',
    base: [h('Lemon balm', 'cooling', 'drying'), h('Hawthorn', 'cooling', 'drying')],
    balance: [h('Linden', 'cooling', 'moistening'), h('Tulsi', 'warming', 'drying')],
    boost: [h('Peppermint', 'cooling', 'drying'), h('Rose', 'cooling', 'drying')],
    bestPrep: 'Infusion/decoction',
  },
  {
    phase: 'luteal', goal: 'Stabilize',
    purpose: 'Stabilize shifting moods',
    base: [h('Skullcap', 'cooling', 'drying'), h('Milky oat', 'moistening')],
    balance: [h('Wood betony', 'drying'), h('Motherwort', 'cooling', 'drying')],
    boost: [h('Blue vervain', 'cooling', 'drying'), h('Lavender', 'cooling', 'drying')],
    bestPrep: 'Tincture/glycerite',
  },
  {
    phase: 'luteal', goal: 'Focus',
    purpose: 'Clear the mind and improve energy',
    base: [h('Gotu kola', 'cooling'), h("Lion's mane", 'moistening')],
    balance: [h('Tulsi', 'warming', 'drying'), h('Schisandra', 'warming')],
    boost: [h('Peppermint', 'cooling', 'drying'), h('Rosemary', 'warming', 'drying')],
    bestPrep: 'Infusion/decoction or tincture/glycerite', timing: 'Daytime use',
  },
];

export function cycleWheelRecipeName(g: WheelGoal): string {
  const phase = CYCLE_PHASES.find((p) => p.key === g.phase)!;
  return `Cycle Wheel: ${phase.name} - ${g.goal}`;
}

/** The six herbs of a goal in recipe sort order, tagged with role. */
export function goalHerbs(g: WheelGoal): Array<{ role: WheelRole; herb: WheelHerb }> {
  return (['base', 'balance', 'boost'] as const).flatMap((role) =>
    g[role].map((herb) => ({ role, herb }))
  );
}

export const ENERGETIC_EMOJI: Record<WheelEnergetic, string> = {
  warming: '🔥',
  cooling: '❄️',
  moistening: '💧',
  drying: '🌵',
};

export const ENERGETIC_GUIDE: Record<WheelEnergetic, string> = {
  warming: 'if you run cold, have dull or throbbing pain, or are lethargic',
  cooling: 'if you run hot, have sharp cramping or pain, or are irritable',
  moistening: 'if you have dry skin or constipation, or are tense',
  drying: 'if you have clammy skin, excess mucus, or fluid retention',
};

export const WHEEL_DOSING =
  'Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Tea: 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz 1x/day. Infuse 5-20 minutes covered (overnight for a nutritive infusion); decoct 20-30 minutes covered. Tincture or glycerite: 1-2 mL in a little water 2-3x/day. Powder: 1-2 tsp/day in hot water or food.';
