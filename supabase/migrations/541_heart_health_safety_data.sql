-- Migration 541: Herbal Heart Health - Supplemental - Safety - Data
-- Source: ~/Obsidian/Obsidian Vault/Classes/Herbs with Rosalee/Herbal Heart Health/Supplemental - Safety.md
-- class_name: 'Herbal Heart Health - Supplemental - Safety'
--
-- Parsed the "# Summary" sections (the slide sections below them repeat the same content).
-- Two slide-only details were merged into source_blocks with bold labels:
--   warfarin / vitamin K (Anticoagulant section) and grapefruit / statins + CCBs (Framework section).
--
-- Herb normalizations applied:
-- "Hawthorn (Crataegus spp.)" -> Hawthorn berry (id=73), consistent with Weeks 1-4
-- "Linden (Tilia spp.)" -> Linden (id=90)
-- "Ginseng (Panax spp.)" -> Ginseng (id=14, Panax ginseng)
-- "St. John's Wort (Hypericum perforatum)" -> St. John's Wort (id=81)
-- "Grapefruit" -> Grapefruit Peel (id=2768, Citrus paradisi) - only grapefruit entry; the
--   CYP3A4-inhibiting furanocoumarins (bergamottin) are concentrated in the peel
-- "Bitter orange (Citrus aurantium)" -> Bitter Orange Fruit (id=1639)
-- "Lily of the Valley (Convallaria majalis)" -> Lily Of The Valley (id=163)
-- "Rauwolfia (Rauvolfia serpentina)" -> Rauwolfia (id=2758)
-- "Yohimbe (Pausinystalia johimbe)" -> Yohimbe (id=2243)
-- Supplements: Vitamin K (id=13), Potassium (id=22)
--
-- Skipped:
-- Foxglove (Digitalis spp.): not in DB
-- "Stimulant laxatives", "caffeine-rich herbs": category words, not specific herbs
-- Red flags, Green/Yellow/Red case framework, Working With the Medical Team: no herb or
--   supplement named, so nothing to attach a snippet to (entity check requires one)
--
-- No herb pairs, no ailment patterns.
-- No new ailment keywords (hypertension, stress, vascular health, arrhythmia already exist),
--   so no ailment_search_terms rows.
-- New 'general' safety keywords: anticoagulant interaction, CYP3A4 induction,
--   CYP450 inhibition, cardiac glycosides, narrow therapeutic margin,
--   raises blood pressure, potassium depletion

SET search_path TO herbal, public;

DO $$
DECLARE
  c_class CONSTANT text := 'Herbal Heart Health - Supplemental - Safety';

  sb_scope text := $q$## Scope of Practice - 3 Rules
- **Rule 1 - Never delay medical care:** when a red flag appears, medical evaluation comes first; herbal work pauses
- **Rule 2 - Medication changes happen with the prescriber only:** never advise reducing, stopping, or adjusting cardiac medications; we can encourage the client to have that conversation with their doctor
- **Rule 3 - Be honest about what we can and can't assess:** herbalists cannot auscultate, run labs, or read an EKG; transparency about our limits protects clients from delayed care
- Use energetic framing to stay in scope: not "treating hypertension with hawthorn" but "this person presents with heat and tension, suggesting cooling, relaxing herbs that traditionally support cardiovascular health"$q$;

  sb_framework text := $q$## Herb-Drug Interaction Framework (4 Questions)
1. **Therapeutic index:** how narrow is the gap between effective and harmful dose? Warfarin and digoxin have narrow windows - even small shifts matter. Hawthorn has a wide margin; Lily of the Valley has a narrow one.
2. **Mechanism of action:** does the herb add to the drug's effect, oppose it, or have nothing to do with it? Licorice opposes antihypertensives by raising BP and promoting fluid retention.
3. **Metabolism and clearance:** many cardiac drugs are CYP450-processed. Grapefruit inhibits CYP450 (raises drug levels). St. John's Wort induces CYP3A4 (lowers drug levels) - affects warfarin, digoxin, and many other cardiac drugs.
4. **Consequences if interaction occurs:** statin + herb = slow cholesterol nudge over months (low stakes, monitorable). Anticoagulant + herb = serious bleed or clot within days (high stakes, potentially fatal).

**Grapefruit: CYP450 Inhibition Example:**
- Grapefruit is the classic CYP450 inhibitor - it slows the breakdown of many drugs, raising their blood levels
- Many cardiac medications (statins, calcium channel blockers) are on the grapefruit interaction list$q$;

  sb_anticoag text := $q$## Anticoagulant and Antiplatelet Medications
- Blood thinners are the highest-stakes interaction category; prescribed after MI/stroke, with stents, in AFib
- **Warfarin** has a narrow therapeutic index; doses monitored by INR; tiny changes matter
- Extreme caution with ALL herbs in someone on warfarin; communicate any herbal changes to their prescriber
- **Herbs that increase bleeding risk alongside anticoagulants:** garlic (*Allium sativum*), ginkgo (*Ginkgo biloba*), ginseng (*Panax* spp.), dong quai (*Angelica sinensis*), dan shen (*Salvia miltiorrhiza*) - these herbs are not inherently dangerous, but context changes the risk entirely
- **St. John's Wort** (*Hypericum perforatum*) speeds up liver enzymes that break down warfarin - lowers drug levels, leaving the client less protected against clots

**Warfarin: Narrow Therapeutic Index Drug:**
- Warfarin has a narrow therapeutic index - tiny shifts in blood levels matter
- Dosing is monitored with regular INR tests; even dietary changes (like vitamin K) can shift levels$q$;

  sb_bp text := $q$## Blood Pressure Medications
- Primary concern: additive hypotension - adding strong hypotensive herbs to someone already on medication can lower BP too much, causing dizziness, fainting, or fatigue
- **Hawthorn** (*Crataegus* spp.): supports cardiovascular tone and vessel health; not a harsh hypotensive; can be used thoughtfully alongside antihypertensives with BP monitoring
- **Linden** (*Tilia* spp.): eases vascular tension related to stress; gentle, nervous system-oriented; generally well tolerated alongside medications
- Encourage clients on BP medications to track readings at home, especially when starting something new$q$;

  sb_caution text := $q$## Herbs That Call for Extra Caution

**Cardioactive herbs with narrow margin - not for general practice:**
- **Foxglove** (*Digitalis* spp.): contains cardiac glycosides (same compound family as the drug digoxin); toxic at doses close to therapeutic
- **Lily of the Valley** (*Convallaria majalis*): also contains cardiac glycosides; dangerous alongside digoxin; significant risk without deep expertise
- **Rauwolfia** (*Rauvolfia serpentina*): original source of reserpine (potent BP medication); can also cause depression; not appropriate for general herbal practice

**Herbs that raise blood pressure or heart rate:**
- **Licorice** (*Glycyrrhiza glabra*): raises BP and promotes fluid retention especially at high doses or long-term use; caution with hypertension, heart failure, or clients on diuretics; also depletes potassium (see below)
- **Bitter orange** (*Citrus aurantium*): contains synephrine which raises HR and BP; frequently found in weight loss and energy supplements - worth asking about with every cardiac client
- **Yohimbe** (*Pausinystalia johimbe*): raises BP and HR; can bring on anxiety; common in men's health and athletic performance supplements
- **Caffeine-rich herbs:** generally fine for most people; large amounts or concentrated supplements require attention in someone with arrhythmias or hard-to-control BP

**Herbs that lower potassium:**
- **Licorice** (long-term) and **stimulant laxatives** (long-term) can lower potassium
- Low potassium raises arrhythmia risk and makes digoxin more likely to cause toxicity
- Especially dangerous in someone also taking a diuretic$q$;
BEGIN
  IF EXISTS (SELECT 1 FROM herbal.class_note_snippets WHERE class_name = c_class) THEN
    RAISE NOTICE 'Heart Health Safety snippets already loaded, skipping';
    RETURN;
  END IF;

  -- === HERB SNIPPETS ===
  INSERT INTO herbal.class_note_snippets
    (herb_id, snippet_text, class_name, note_type, section_header, sort_order, source_block)
  VALUES
  -- Scope of Practice
  (73, $q$Energetic framing keeps cardiac work in scope: not "treating hypertension with hawthorn" but "this person presents with heat and tension, and I'm suggesting cooling, relaxing herbs that traditionally support cardiovascular health."$q$,
   c_class, 'generated', 'Scope of Practice', 10, sb_scope),

  -- Herb-Drug Interaction Framework
  (73, $q$Therapeutic index: Hawthorn (Crataegus spp.) has a wide safety margin - gentle, food-like, broadly tolerated - in contrast to narrow-window drugs like warfarin and digoxin and narrow-margin herbs like Lily of the Valley.$q$,
   c_class, 'generated', 'Herb-Drug Interaction Framework', 20, sb_framework),
  (163, $q$Therapeutic index: Lily of the Valley (Convallaria majalis) has a narrow margin - it contains cardiac glycosides and is not for general herbal use.$q$,
   c_class, 'generated', 'Herb-Drug Interaction Framework', 30, sb_framework),
  (78, $q$Mechanism of action: Licorice (Glycyrrhiza glabra) raises blood pressure and promotes fluid retention at higher doses, directly opposing the mechanism of antihypertensive medication.$q$,
   c_class, 'generated', 'Herb-Drug Interaction Framework', 40, sb_framework),
  (2768, $q$Metabolism and clearance: Grapefruit is the classic CYP450 inhibitor - it slows the breakdown of many drugs and raises their blood levels. Many cardiac medications (statins, calcium channel blockers) are on the grapefruit interaction list.$q$,
   c_class, 'generated', 'Herb-Drug Interaction Framework', 50, sb_framework),
  (81, $q$Metabolism and clearance: St. John's Wort (Hypericum perforatum) induces CYP3A4, speeding up the liver enzymes that clear warfarin, digoxin, and many other cardiac drugs - lowering drug levels and leaving the client less protected against what the drug was managing.$q$,
   c_class, 'generated', 'Herb-Drug Interaction Framework', 60, sb_framework),

  -- Anticoagulant and Antiplatelet Medications
  (21, $q$Garlic (Allium sativum) influences platelet function or clotting pathways and may increase bleeding risk alongside anticoagulant medications such as warfarin. Not inherently dangerous - context changes the risk entirely.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 70, sb_anticoag),
  (165, $q$Ginkgo (Ginkgo biloba) influences platelet function or clotting pathways and may increase bleeding risk alongside anticoagulant medications such as warfarin. Not inherently dangerous - context changes the risk entirely.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 80, sb_anticoag),
  (14, $q$Ginseng (Panax spp.) influences platelet function or clotting pathways and may increase bleeding risk alongside anticoagulant medications such as warfarin. Not inherently dangerous - context changes the risk entirely.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 90, sb_anticoag),
  (1009, $q$Dong quai (Angelica sinensis) influences platelet function or clotting pathways and may increase bleeding risk alongside anticoagulant medications such as warfarin. Not inherently dangerous - context changes the risk entirely.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 100, sb_anticoag),
  (956, $q$Dan shen (Salvia miltiorrhiza) influences platelet function or clotting pathways and may increase bleeding risk alongside anticoagulant medications such as warfarin. Not inherently dangerous - context changes the risk entirely.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 110, sb_anticoag),
  (81, $q$St. John's Wort (Hypericum perforatum) speeds up the liver enzymes that break down warfarin, lowering drug levels and leaving the client less protected against clots. Blood thinners are the highest-stakes interaction category in cardiac herbalism.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 120, sb_anticoag),

  -- Blood Pressure Medications
  (73, $q$Hawthorn (Crataegus spp.) supports cardiovascular tone and vessel health without acting as a harsh hypotensive; it can be used thoughtfully alongside antihypertensive medications, with blood pressure monitoring.$q$,
   c_class, 'generated', 'Blood Pressure Medications', 130, sb_bp),
  (90, $q$Linden (Tilia spp.) eases vascular tension related to stress - a gentle, nervous system-oriented approach to blood pressure support that is generally well tolerated alongside medications.$q$,
   c_class, 'generated', 'Blood Pressure Medications', 140, sb_bp),

  -- Herbs That Call for Extra Caution
  (163, $q$Lily of the Valley (Convallaria majalis) contains cardiac glycosides, the same compound family as the drug digoxin. Dangerous alongside digoxin and a significant risk without deep expertise - not for general herbal practice.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 150, sb_caution),
  (2758, $q$Rauwolfia (Rauvolfia serpentina) is the original source of reserpine, a potent blood pressure medication, and can also bring on depression - not appropriate for general herbal practice.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 160, sb_caution),
  (78, $q$Licorice (Glycyrrhiza glabra) raises blood pressure and promotes fluid retention, especially at high doses or with long-term use - caution with hypertension, heart failure, or clients on diuretics. Long-term use also lowers potassium, which raises arrhythmia risk and makes digoxin toxicity more likely; especially dangerous alongside a diuretic.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 170, sb_caution),
  (1639, $q$Bitter orange (Citrus aurantium) contains synephrine, which raises heart rate and blood pressure. Frequently found in weight loss and energy supplements - worth asking about with every cardiac client.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 180, sb_caution),
  (2243, $q$Yohimbe (Pausinystalia johimbe) raises blood pressure and heart rate and can bring on anxiety. Common in supplements marketed for men's health and athletic performance.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 190, sb_caution);

  -- === SUPPLEMENT SNIPPETS ===
  INSERT INTO herbal.class_note_snippets
    (supplement_id, snippet_text, class_name, note_type, section_header, sort_order, source_block)
  VALUES
  (13, $q$Warfarin has a narrow therapeutic index and is monitored with regular INR tests; even dietary changes such as vitamin K intake can shift its levels.$q$,
   c_class, 'generated', 'Anticoagulant and Antiplatelet Medications', 200, sb_anticoag),
  (22, $q$Low potassium raises the risk of arrhythmia and makes digoxin more likely to cause toxicity. Licorice and long-term stimulant laxative use can lower potassium - most dangerous in someone also taking a diuretic.$q$,
   c_class, 'generated', 'Herbs That Call for Extra Caution', 210, sb_caution);
END $$;

-- === KEYWORDS (herbs) ===
INSERT INTO herbal.herb_keywords (herb_id, keyword, category) VALUES
  -- Anticoagulant interaction
  (21,   'anticoagulant interaction', 'general'),
  (165,  'anticoagulant interaction', 'general'),
  (14,   'anticoagulant interaction', 'general'),
  (1009, 'anticoagulant interaction', 'general'),
  (956,  'anticoagulant interaction', 'general'),
  (81,   'anticoagulant interaction', 'general'),
  -- Drug metabolism
  (81,   'CYP3A4 induction',          'general'),
  (2768, 'CYP450 inhibition',         'general'),
  -- Blood pressure support alongside medication
  (73,   'hypertension',              'ailment'),
  (73,   'vascular health',           'ailment'),
  (90,   'hypertension',              'ailment'),
  (90,   'stress',                    'ailment'),
  -- Narrow-margin cardioactive herbs
  (163,  'cardiac glycosides',        'general'),
  (163,  'narrow therapeutic margin', 'general'),
  (2758, 'narrow therapeutic margin', 'general'),
  -- Raise BP / HR
  (78,   'raises blood pressure',     'general'),
  (78,   'potassium depletion',       'general'),
  (1639, 'raises blood pressure',     'general'),
  (2243, 'raises blood pressure',     'general')
ON CONFLICT (herb_id, keyword) DO NOTHING;

-- === KEYWORDS (supplements) ===
INSERT INTO herbal.herb_keywords (supplement_id, keyword, category) VALUES
  (13, 'anticoagulant interaction', 'general'),
  (22, 'arrhythmia',                'ailment'),
  (22, 'potassium depletion',       'general')
ON CONFLICT (supplement_id, keyword) WHERE supplement_id IS NOT NULL DO NOTHING;
