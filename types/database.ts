export type StrengthLevel = 'mild' | 'strong' | 'very_strong';

export type SunRequirement = 'full_sun' | 'full_sun_to_partial_shade' | 'partial_shade' | 'partial_shade_to_shade' | 'shade';
export type WaterNeed = 'dry' | 'dry_to_moderate' | 'moderate' | 'moderate_to_moist' | 'moist';
export type SoilFertility = 'low' | 'low_to_moderate' | 'moderate' | 'moderate_to_rich' | 'rich';

export type TemperatureEnergetic = 'warming' | 'cooling' | 'neutral';
export type MoistureEnergetic = 'moistening' | 'drying' | 'neutral';
export type ToneEnergetic = 'toning' | 'relaxing' | 'neutral';
export type TasteEnergetic = 'sweet' | 'bitter' | 'pungent' | 'salty' | 'sour';

export interface Herb {
  id: number;
  latin_name: string;
  common_name: string;
  plant_part?: string | null;
  created_at: string;
  temperature?: TemperatureEnergetic;
  moisture?: MoistureEnergetic;
  tone?: ToneEnergetic;
  taste?: TasteEnergetic | null;
  temperature_inferred?: boolean;
  moisture_inferred?: boolean;
  tone_inferred?: boolean;
  taste_inferred?: boolean;
  monograph_url?: string | null;
  pinyin_name?: string | null;
  is_tcm?: boolean;
  contraindications?: string | null;
  contraindications_source?: string | null;
  synonyms?: string[];
  sun_requirement?: SunRequirement | null;
  water_need?: WaterNeed | null;
  soil_fertility?: SoilFertility | null;
  ups_status?: 'critical' | 'at_risk' | 'in_review' | null;
  ups_url?: string | null;
  class_notes_synopsis?: string | null;
}

export interface PrimaryAction {
  id: number;
  name: string;
  description?: string;
  created_at: string;
}

export interface SecondaryAction {
  id: number;
  name: string;
  created_at: string;
}

export interface BodySystem {
  id: number;
  name: string;
  created_at: string;
}

export interface HerbPrimaryAction {
  id: number;
  herb_id: number;
  primary_action_id: number;
  body_system_id: number;
  body_system_note?: string;
  relative_strength?: StrengthLevel;
  created_at: string;
}

export interface HerbSecondaryAction {
  id: number;
  herb_id: number;
  secondary_action_id: number;
  created_at: string;
}

// View types for queries
export interface HerbWithDetails extends Herb {
  primary_actions?: Array<{
    action: PrimaryAction;
    body_system: BodySystem;
    body_system_note?: string;
    relative_strength?: StrengthLevel;
  }>;
  secondary_actions?: SecondaryAction[];
}

export interface PrimaryActionWithHerbs extends PrimaryAction {
  herbs?: Array<{
    herb: Herb;
    body_system: BodySystem;
    relative_strength?: StrengthLevel;
  }>;
}

// Disorder types
export interface Disorder {
  id: number;
  name: string;
  body_system_id: number;
  sort_order: number;
  is_case_study: boolean;
  created_at: string;
}

export interface DisorderNote {
  id: number;
  disorder_id: number;
  note_text: string;
  sort_order: number;
  section: string;
  heading?: string | null;
  source_id?: number | null;
  created_at: string;
}

export interface DisorderActionIndicated {
  id: number;
  disorder_id: number;
  primary_action_id: number;
  description: string;
  sort_order: number;
  created_at: string;
}

export interface DisorderActionHerb {
  id: number;
  disorder_id: number;
  herb_id: number;
  primary_action_id: number;
  note?: string;
  sort_order: number;
  created_at: string;
}

export interface DisorderSpecificRemedy {
  id: number;
  disorder_id: number;
  herb_id: number;
  description: string;
  sort_order: number;
  created_at: string;
}

export interface DisorderPrescription {
  id: number;
  disorder_id: number;
  title?: string;
  instructions: string;
  sort_order: number;
  source_id?: number | null;
  created_at: string;
}

// A herb a source places in the 4-tier formula for a disorder (Bellebuono, An Herbalist's Guide to Formulary).
// tiers: 1 tonic, 2 specific, 3 corollary, 4 vehicle; empty when the book names the herb without a tier.
export interface DisorderFormularyHerb {
  id: number;
  primary_action_id: number | null;
  tiers: number[];
  group_label: string | null;
  description: string | null;
  is_mention: boolean;
  sort_order: number;
  source_id: number;
}

export interface Source {
  id: number;
  short_name: string;
  display_name: string;
  full_title: string | null;
  authors: string | null;
  year: number | null;
}

export interface PrescriptionHerb {
  id: number;
  prescription_id: number;
  herb_id: number;
  parts: string;
  note?: string;
  sort_order: number;
  created_at: string;
}

export interface PrescriptionHerbAction {
  id: number;
  prescription_herb_id: number;
  primary_action_id: number;
  created_at: string;
}

// View types for disorder queries
export interface DisorderWithDetails extends Disorder {
  body_system?: BodySystem;
  notes?: DisorderNote[];
  actions_indicated?: Array<{
    action: PrimaryAction;
    description: string;
    sort_order: number;
  }>;
  action_herbs?: Array<{
    action: PrimaryAction;
    herbs: Array<{
      herb: Herb;
      note?: string;
      sort_order: number;
    }>;
  }>;
  specific_remedies?: Array<{
    herb: Herb;
    description: string;
    sort_order: number;
  }>;
  prescriptions?: Array<{
    id: number;
    title?: string;
    instructions: string;
    sort_order: number;
    herbs: Array<{
      herb: Herb;
      parts: string;
      note?: string;
      actions?: PrimaryAction[];
      sort_order: number;
    }>;
  }>;
}

export interface HerbWithDisorders extends Herb {
  disorders?: Array<{
    disorder: Disorder;
    body_system: BodySystem;
    actions: PrimaryAction[];
  }>;
}

export type ConcentrationLevel = 'trace' | 'minor' | 'moderate' | 'major' | 'primary';

export interface Constituent {
  id: number;
  name: string;
  category: string;
  description?: string | null;
  created_at: string;
}

export interface HerbConstituent {
  id: number;
  herb_id: number;
  constituent_id: number;
  concentration_level: ConcentrationLevel;
  notes?: string | null;
  needs_review: boolean;
  sort_order: number;
  created_at: string;
  constituents: Constituent;
}

export interface HerbMonographLink {
  id: number;
  herb_id: number;
  url: string;
  label?: string | null;
  sort_order: number;
  created_at: string;
}

export interface HerbMenstruum {
  herb_id: number;
  alcohol_pct_min?: number | null;
  alcohol_pct_max?: number | null;
  glycerin_pct?: number | null;
  vinegar_pct?: number | null;
  water_effective: boolean;
  powder_effective: boolean;
  oil_effective: boolean;
  primary_label: string;
  notes?: string | null;
  needs_review: boolean;
  created_at: string;
}

export interface ConstituentWithHerbs extends Constituent {
  herb_constituents: Array<{
    herb_id: number;
    concentration_level: ConcentrationLevel;
    herbs: Pick<Herb, 'id' | 'common_name' | 'latin_name'>;
  }>;
}

export interface Supplement {
  id: number;
  name: string;
  category: string;        // 'Vitamin' | 'Mineral' | 'Amino Acid' | 'Enzyme' | 'Other'
  subcategory: string | null;
  solubility: string | null;
  description: string | null;
  dose_range: string | null;
  dose_notes: string | null;
  deficiency_signs: string | null;
  dietary_sources: string | null;
  absorption_notes: string | null;
  drug_depletors: string | null;
  temperature: string | null;   // explicit override; null = use category default
  sort_order: number;
  created_at: string;
}

export interface PrescriptionSupplement {
  id: number;
  prescription_id: number;
  supplement_id: number;
  dose: string | null;
  note: string | null;
  sort_order: number;
  created_at: string;
}

// Recipe types

export interface Recipe {
  id: number;
  name: string;
  description?: string | null;
  preparation_label?: string | null;
  instructions: Array<{ label: string; text: string }>;
  taste?: string | null;
  herbal_actions?: string[] | null;
  source?: string | null;
  sort_order: number;
  created_at: string;
}

export interface RecipeHerb {
  id: number;
  recipe_id: number;
  herb_id?: number | null;
  herb_name_override?: string | null;
  quantity: string;
  sort_order: number;
  /** Rows sharing a group are alternatives: pick one (e.g. the Tea Blending Wheel's 'balance' / 'boost'). */
  choice_group?: string | null;
  created_at: string;
}

export interface RecipeBodySystem {
  recipe_id: number;
  body_system_id: number;
}

export interface RecipeImage {
  id: number;
  recipe_id: number;
  image_key: string;
  created_at: string;
}

export interface RecipeWithDetails extends Recipe {
  recipe_herbs: Array<RecipeHerb & { herbs: Pick<Herb, 'id' | 'common_name' | 'latin_name' | 'plant_part'> | null }>;
  recipe_body_systems: Array<{ body_system_id: number; body_systems: Pick<BodySystem, 'id' | 'name'> }>;
}

// Flower Essence tables (Part One = soul conditions, Part Two = plant profiles)

export interface FlowerEssencePlant {
  id: number;
  name: string;
  latin_name: string | null;
  color: string | null;
  kit: string | null;
  positive_qualities: string | null;
  patterns_of_imbalance: string | null;
  description: string | null;
  cross_references: string[] | null;
  created_at: string;
}

export interface FlowerEssenceConditionEntry {
  id: number;
  category: string;
  plant_name: string;
  plant_id: number | null;
  description: string | null;
}

export interface FlowerEssenceSeeAlso {
  from_category: string;
  to_category: string;
}

export interface FlowerEssenceCategory {
  category: string;
  search_keywords: string[];
}

export interface FlowerEssenceCategoryWithEntries extends FlowerEssenceCategory {
  entries: FlowerEssenceConditionEntry[];
  see_also_from: string[];
  see_also_to: string[];
}

export interface UserTag {
  id: number;
  user_id: string;
  tag_text: string;
  created_at: string;
  updated_at: string;
}

export interface UserHerbTagAssignment {
  id: number;
  user_id: string;
  herb_id: number;
  tag_id: number;
  created_at: string;
}
