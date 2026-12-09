-- 493: Nervous System Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on the nervous system (mainly C17 Nervous System 2, C52 Nervous III)
--   - Nervous disorders: Acute and Ongoing Stress, Depression, Withdrawal from Benzodiazepines,
--     Headache, Migraine, Neuritis, Neuralgia, Neurasthenia, Tinnitus, Motion Sickness, Vertigo
--     (notes, specific remedies, prescriptions)
-- Sleep has its own flowchart (486) and is not repeated here.
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'nervous-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Nervous System Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Nervous System materials',
    'A draft built from everything the app holds about the nervous system: class note snippets (mainly Nervous System 2 and 3) and the Nervous disorder entries. Sleep has its own flowchart: [[sleep-herb-selection#cause|Sleep]]. Tags like (C17) or (BHC Nerv) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. Your notes choose nervines by the person''s picture (the "nervine differentials"), so read the signs on each answer closely and use the "Could it be" comparison. For trouble sleeping, open the [[sleep-herb-selection#cause|Sleep flowchart]].',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Anxiety and Stress"},
      {"key": "B",      "label": "B. Depression and Low Mood"},
      {"key": "C",      "label": "C. Exhaustion and Withdrawal"},
      {"key": "D",      "label": "D. Headache and Migraine"},
      {"key": "E",      "label": "E. Nerves, Ears, and Balance"}
    ]'::jsonb,
    '{
      "stop": "Caution",
      "neutral": "General",
      "heat": "Anxiety and stress",
      "cold": "Depression and low mood",
      "empty_heat": "Exhaustion and withdrawal",
      "stuck": "Headache and migraine",
      "rhythm": "Nerves, ears, balance"
    }'::jsonb,
    90
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Nerv, C52'::text,
     'Read the cautions below, especially before combining herbs with medications.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main complaint?', NULL, NULL, 20),

    -- A. Anxiety and stress
    ('anx_q', 'question', 'A', 'heat', 'What does the anxiety look like?', 'BHC Nerv',
     '- The stress response is cyclical: different times of day are harder for each person, so time the doses to match (BHC Nerv)', 100),
    ('anx_mind', 'pattern', 'A', 'heat', 'Racing, Circular Thoughts', 'C17, C52',
     '- Passionflower helps the mind disconnect from circular thinking, "like a radio playing in your head"; the primary "brake pedal" (C17, C52)
- Blue vervain calms the "choppy waters" of the mind; works better at higher doses (C52)', 110),
    ('anx_heart', 'pattern', 'A', 'heat', 'Anxiety in the Heart and Chest', 'C17, C52',
     '- Motherwort with hawthorn for heart and chest anxiety or tightness (C17)
- Linden: nerves causing cardiovascular heat and palpitations; white coat hypertension (C17, C52)
- Fear of death: night-blooming cereus with blue vervain (C17)', 120),
    ('anx_overwhelm', 'pattern', 'A', 'heat', 'Overwhelmed by Lights, Noise, Stimulants', 'C17, C52',
     '- Skullcap: lights, noises, and smells overwhelm; acute anxiety, anger, tremors, tics; too much caffeine; recovery from mental breakdown or stimulant drugs (C17, C52)
- Skullcap works best as a fresh tincture or tea; dried tincture is weak (C17)', 130),
    ('anx_acute', 'pattern', 'A', 'heat', 'Acute Stress Reaction', 'BHC Nerv, C17',
     '- Formula: skullcap and valerian, 1 part each; up to 5 ml as needed (BHC Nerv)
- With muscle tension or digestive upset: skullcap 2, valerian 2, motherwort 1, chamomile 1, mugwort 1; or skullcap and kava (BHC Nerv)
- Hot chamomile compresses relax painful, tense muscles (BHC Nerv)
- Kava smooths social anxiety; good for fast-paced city dwellers (C17)', 140),
    ('anx_worry', 'pattern', 'A', 'heat', 'Worry, Fussiness, Over-reacting', 'C17, C52',
     '- Lavender: headaches, anxiety, and insomnia from constant worry; "hug in a bottle" (C52)
- Chamomile for irritable, fussy, over-reactive "babies of all ages" (C52)
- Catnip is good for worry and great for children (C17)', 150),
    ('anx_shock', 'pattern', 'A', 'heat', 'Shock and Trauma', 'C17',
     '- Pasqueflower is a drop-dose plant for shock and trauma and acute anxiety (C17)', 160),

    -- B. Depression
    ('dep_q', 'question', 'B', 'cold', 'What kind of depression?', 'BHC Nerv, C17',
     '- Depression can be a disorder in its own right or a symptom of another mental or physical disorder (BHC Nerv)
- Reactive depression follows a loss or separation; endogenous depression has no apparent cause and is usually more severe (BHC Nerv)
- Attention to the liver and digestion is usually a good idea (BHC Nerv)
- Moderate depression formula: St. John''s wort 2, oat 1, mugwort 1; up to 5 ml 3x/day for at least a month (BHC Nerv)', 200),
    ('dep_gut', 'pattern', 'B', 'cold', 'Gut-Based Depression', 'C17, C52',
     '- The enteric brain and serotonin: depression with gut dysbiosis, sour stomach, a "sour attitude" (C17, C52)
- Saffron as a tea, 2-3 sepals (C52)', 210),
    ('dep_stagnant', 'pattern', 'B', 'cold', 'Stagnant Depression and Grief', 'C17',
     '- Mimosa (silk tree) is "the tree of joy": PTSD and chronic, unrelenting grief (C17)
- Linden for moving through grief; pair with lemon balm and mimosa flowers (C17)', 220),
    ('dep_hormonal', 'pattern', 'B', 'cold', 'Hormonal "Black Cloud" Depression', 'C17, C52',
     '- Black cohosh for black cloud depression, especially with menopause (C17, C52)', 230),
    ('dep_thyroid', 'pattern', 'B', 'cold', 'Depression with Low Thyroid', 'C17, C52',
     '- Thyroid-induced depression from hypothyroidism (C17)
- Avoid tulsi in severe hypothyroidism: it is cooling to the thyroid (C52)', 240),
    ('dep_light', 'pattern', 'B', 'cold', 'Seasonal or Low-Light Depression', 'C17, C52',
     '- Light-bearing plants for winter and low-light depression (C17, C52)', 250),
    ('dep_motivation', 'pattern', 'B', 'cold', 'Low Motivation, Brain Fog', 'C17, C52',
     '- Velvet bean boosts dopamine: low motivation, poor concentration, trouble starting tasks, reduced pleasure (C52)
- Rosemary for brain fog and memory with depression (C17)', 260),

    -- C. Exhaustion and withdrawal
    ('exhaust_q', 'question', 'C', 'empty_heat', 'Depleted, chronically stressed, or withdrawing?', NULL, NULL, 300),
    ('exhaust_frayed', 'pattern', 'C', 'empty_heat', 'Frayed, Burnt-Out Nerves', 'C17, C52, P&P',
     '- Milky oats: food for the nervous system; long-term exhaustion and depletion; supports the myelin sheath (C17, C52)', 310),
    ('exhaust_stress', 'pattern', 'C', 'empty_heat', 'Chronic Stress: Matching an Adaptogen', 'BHC Nerv, C17',
     '- Ongoing stress calls for adaptogens (BHC Nerv); match one to the person (C17)', 320),
    ('withdrawal', 'pattern', 'C', 'empty_heat', 'Withdrawal from Benzodiazepines or Stimulants', 'BHC Nerv, C17',
     '- Minor tranquilizers can be safely replaced by herbs when used in a broadly holistic context (BHC Nerv)
- Formula: oat 2, skullcap 2, valerian 2, motherwort 1, eleuthero 1; 2.5-5 ml 3x/day (BHC Nerv)', 330),

    -- D. Headache
    ('head_q', 'question', 'D', 'stuck', 'What kind of headache?', 'BHC Nerv',
     '- Most headaches, even severe ones, have no underlying disease: they come from fatigue, emotional strain, or allergies (BHC Nerv)
- Tension headaches come from muscle spasm; vascular headaches from dilated blood vessels (BHC Nerv)', 400),
    ('head_tension', 'pattern', 'D', 'stuck', 'Tension Headache', 'BHC Nerv, C17',
     '- Formula: skullcap 2, valerian 2, oat 1; 2.5 ml 3x/day (BHC Nerv)
- Supportive nervines as needed: mugwort, oat, chamomile, lemon balm, kava, skullcap, linden, vervain. Relaxation exercises are invaluable (BHC Nerv)
- Essential oils: lavender, rosemary, peppermint (BHC Nerv)', 410),
    ('head_digestive', 'pattern', 'D', 'stuck', 'Headache with Indigestion or Liver', 'BHC Nerv, P&P',
     '- Formula: skullcap 2, valerian 2, motherwort 1, chamomile 1, mugwort 1; 5 ml 3x/day (BHC Nerv)', 420),
    ('migraine', 'pattern', 'D', 'stuck', 'Migraine', 'BHC Nerv, C17',
     '- Triggers don''t cause the pain; they activate an existing mechanism, and the more triggers at once, the more likely an attack (BHC Nerv)
- Prevention: feverfew, 125 mg dried herb once daily; lavender oil massaged into the temples at the first sign (BHC Nerv)
- With stress: hawthorn, linden, skullcap, cramp bark, wood betony, 1 part each; 2.5 ml 3x/day (BHC Nerv)
- Cooling compress: 2 drops peppermint, 1 ginger, 1 marjoram oil in a quart of ice water (BHC Nerv)', 430),

    -- E. Nerves, ears, balance
    ('nerve_q', 'question', 'E', 'rhythm', 'What is affected?', NULL, NULL, 500),
    ('neuritis', 'pattern', 'E', 'rhythm', 'Neuritis: Numbness, Tingling, Touch Pain', 'BHC Nerv, C17, C52, P&P',
     '- Internal: St. John''s wort, skullcap, oat, eleuthero, 1 part each; 5 ml 3x/day (BHC Nerv)
- External: gentle peppermint oil (cooling, locally numbing), St. John''s wort oil, colloidal oatmeal (BHC Nerv)
- Pain massage oil: helichrysum 5, chamomile 3, lavender 2, marjoram 2 drops (BHC Nerv)', 510),
    ('neuralgia', 'pattern', 'E', 'rhythm', 'Neuralgia: Face and Head Pain', 'C17, P&P', NULL, 520),
    ('tinnitus', 'pattern', 'E', 'rhythm', 'Tinnitus', 'BHC Nerv',
     '- Formula: black cohosh, goldenseal, ginkgo, 1 part each; up to 5 ml 3x/day (BHC Nerv)
- With depression, St. John''s wort is the main herb; ginkgo helps inner-ear problems from poor blood supply (BHC Nerv)', 530),
    ('motion', 'pattern', 'E', 'rhythm', 'Motion Sickness and Vertigo', 'BHC Nerv, P&P',
     '- Ginger can usually be relied on: more effective than Dramamine in a Lancet study (BHC Nerv)
- Formula: black horehound and peppermint, 1 part each; 5 ml 20 minutes before travel, plus a piece of candied ginger (BHC Nerv)', 540)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),
    ('complaint', 'anx_q', 'Anxiety or stress', NULL, 'solid', 1),
    ('complaint', 'dep_q', 'Depression or low mood', NULL, 'solid', 2),
    ('complaint', 'exhaust_q', 'Exhaustion or withdrawal', 'Burnout, chronic stress, coming off medication', 'solid', 3),
    ('complaint', 'head_q', 'Headache or migraine', NULL, 'solid', 4),
    ('complaint', 'nerve_q', 'Nerve pain, ears, or balance', 'Neuritis, neuralgia, tinnitus, motion sickness', 'solid', 5),

    ('anx_q', 'anx_mind', 'Racing, circular thoughts', 'Can''t switch off; hypervigilance', 'solid', 1),
    ('anx_q', 'anx_heart', 'In the heart and chest', 'Chest tightness, palpitations, heat', 'solid', 2),
    ('anx_q', 'anx_overwhelm', 'Overwhelmed by input', 'Lights, noise, smells, caffeine; tremors, tics', 'solid', 3),
    ('anx_q', 'anx_acute', 'Acute stress reaction', 'Sudden, situational, social anxiety', 'solid', 4),
    ('anx_q', 'anx_worry', 'Worry, fussiness', 'Constant worry; irritable, over-reactive', 'solid', 5),
    ('anx_q', 'anx_shock', 'Shock or trauma', NULL, 'solid', 6),

    ('dep_q', 'dep_gut', 'With digestive trouble', 'Sour stomach, dysbiosis, sour outlook', 'solid', 1),
    ('dep_q', 'dep_stagnant', 'Stagnant, grieving', 'Stuck, heavy, after loss, PTSD', 'solid', 2),
    ('dep_q', 'dep_hormonal', 'Hormonal, "black cloud"', 'With menopause or the cycle', 'solid', 3),
    ('dep_q', 'dep_thyroid', 'With low thyroid', 'Sluggish, cold, hypothyroid', 'solid', 4),
    ('dep_q', 'dep_light', 'Seasonal, low light', 'Worse in winter', 'solid', 5),
    ('dep_q', 'dep_motivation', 'Low motivation, brain fog', 'Can''t start tasks, poor concentration', 'solid', 6),

    ('exhaust_q', 'exhaust_frayed', 'Frayed, burnt out', 'Long-term depletion, emotional instability', 'solid', 1),
    ('exhaust_q', 'exhaust_stress', 'Chronic stress', 'High cortisol, running on willpower', 'solid', 2),
    ('exhaust_q', 'withdrawal', 'Coming off medication or stimulants', NULL, 'solid', 3),

    ('head_q', 'head_tension', 'Tension headache', 'Tight neck and shoulders, band-like', 'solid', 1),
    ('head_q', 'head_digestive', 'With indigestion or liver', 'Bilious, gastric headache', 'solid', 2),
    ('head_q', 'migraine', 'Migraine', 'Throbbing, aura, triggers', 'solid', 3),

    ('nerve_q', 'neuritis', 'Numbness, tingling', 'Peripheral nerve inflammation', 'solid', 1),
    ('nerve_q', 'neuralgia', 'Face and head nerve pain', NULL, 'solid', 2),
    ('nerve_q', 'tinnitus', 'Ringing in the ears', NULL, 'solid', 3),
    ('nerve_q', 'motion', 'Motion sickness, vertigo', NULL, 'solid', 4),

    ('anx_overwhelm', 'withdrawal', 'Stimulant recovery', NULL, 'dashed', 1),
    ('exhaust_frayed', 'neuritis', 'Nerve repair', NULL, 'dashed', 1),
    ('dep_stagnant', 'anx_heart', 'Grief in the heart', NULL, 'dashed', 1),
    ('head_tension', 'anx_acute', 'Stress-driven', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('anx_mind', 'Passiflora incarnata', NULL::text, 'Circular thinking; the "brake pedal" (C17, C52)'::text, 1),
    ('anx_mind', 'Verbena hastata', NULL, 'Choppy waters of the mind; high cortisol; jaw tension (C17, C52)', 2),
    ('anx_mind', 'Melissa officinalis', NULL, 'GABA support; for the person who can''t stop going (C52)', 3),
    ('anx_mind', 'Valeriana officinalis', NULL, 'GABA support; strong sedative; some react with wiring (C52)', 4),

    ('anx_heart', 'Leonurus cardiaca', NULL, 'Fried and frazzled with palpitations; hormonal stress (C17, C52)', 1),
    ('anx_heart', 'Crataegus spp.', 'berry', 'With motherwort for chest tightness (C17)', 2),
    ('anx_heart', 'Tilia platyphyllos', NULL, 'Cardiovascular heat, palpitations, white coat hypertension (C17, C52)', 3),
    ('anx_heart', 'Selenicereus grandiflorus', 'stem', 'With blue vervain for fear of death (C17)', 4),

    ('anx_overwhelm', 'Scutellaria lateriflora', NULL, 'Sensory overwhelm; tremors, tics; too much caffeine (C17, C52)', 1),
    ('anx_overwhelm', 'Avena sativa', 'milky oats', 'Frayed nerves underneath (C17)', 2),

    ('anx_acute', 'Scutellaria lateriflora', NULL, 'In every acute stress formula (BHC Nerv)', 1),
    ('anx_acute', 'Valeriana officinalis', NULL, 'In the acute stress formulas (BHC Nerv)', 2),
    ('anx_acute', 'Piper methysticum', NULL, 'Kava: social anxiety; heart-opening (BHC Nerv, C17)', 3),
    ('anx_acute', 'Leonurus cardiaca', NULL, 'Supports the other nervines (BHC Nerv)', 4),
    ('anx_acute', 'Matricaria recutita', NULL, 'In the formula; hot compress for tense muscles (BHC Nerv)', 5),
    ('anx_acute', 'Lactuca virosa', NULL, 'Wild lettuce: sedative anxiolytic (BHC Nerv, C17)', 6),
    ('anx_acute', 'Turnera diffusa', NULL, 'Damiana: anxiety neurosis (BHC Nerv, C17)', 7),

    ('anx_worry', 'Lavandula spp.', NULL, 'Constant worry; "hug in a bottle" (C52)', 1),
    ('anx_worry', 'Matricaria recutita', NULL, 'Irritable, fussy, over-reactive (C52)', 2),
    ('anx_worry', 'Nepeta cataria', NULL, 'Worry; great for children; stress-induced GI symptoms (C17)', 3),
    ('anx_worry', 'Humulus lupulus', NULL, 'Over-planner, over-thinker with stomach heat (C17, C52)', 4),

    ('anx_shock', 'Pulsatilla vulgaris', NULL, 'Pasqueflower: drop dose; shock trauma (C17)', 1),
    ('anx_shock', 'Borago officinalis', NULL, 'Borage: courage (C17)', 2),

    ('dep_gut', 'Hypericum perforatum', NULL, 'Specific for gut-based depression; check drug interactions (C17, C52)', 1),
    ('dep_gut', 'Melissa officinalis', NULL, 'Moody, lethargic; uplifting nervine (C52)', 2),
    ('dep_gut', 'Matricaria recutita', NULL, 'Depression with a digestive component (C52)', 3),
    ('dep_gut', 'Nepeta cataria', NULL, 'Calming digestive nervine (C52)', 4),
    ('dep_gut', 'Crocus sativus', NULL, 'Saffron tea; never with SSRIs (C52, herb profile)', 5),
    ('dep_gut', 'Artemisia absinthium', NULL, 'Wormwood: bitter for stagnation, "underworld" deep work (C52)', 6),

    ('dep_stagnant', 'Albizia julibrissin', 'bark', 'Mimosa: tree of joy; PTSD, unrelenting grief (C17)', 1),
    ('dep_stagnant', 'Ocimum sanctum', NULL, 'Tulsi: stagnant depression; fresh tincture (C17, C52)', 2),
    ('dep_stagnant', 'Turnera diffusa', NULL, 'Damiana: embodiment; stagnant depression (C17, C52)', 3),
    ('dep_stagnant', 'Rosa spp.', 'petal', 'Loss, scattered depression, lack of boundaries (C17)', 4),
    ('dep_stagnant', 'Tilia platyphyllos', NULL, 'Grief remedy; tree of joy and sorrow (C17)', 5),
    ('dep_stagnant', 'Crataegus spp.', 'berry', 'Depression from heartbreak or grief (C17)', 6),
    ('dep_stagnant', 'Rosmarinus officinalis', NULL, 'For remembrance, "the part that you lost" (C17)', 7),

    ('dep_hormonal', 'Actaea racemosa', NULL, 'Black cloud depression with menopause (C17, C52)', 1),
    ('dep_hormonal', 'Turnera diffusa', NULL, 'Hormonal connection to mood (C52)', 2),
    ('dep_hormonal', 'Leonurus cardiaca', NULL, 'Hormonal-induced stress (C52)', 3),

    ('dep_thyroid', 'Withania somnifera', NULL, 'Ashwagandha: thyroid-induced depression (C17)', 1),
    ('dep_thyroid', 'Bacopa monnieri', NULL, 'With memory support (C17)', 2),
    ('dep_thyroid', 'Fucus vesiculosus', NULL, 'Kelp; can be dried into capsules (C17)', 3),
    ('dep_thyroid', 'Turnera diffusa', NULL, 'Thyroid-induced depression (C17)', 4),
    ('dep_thyroid', 'Panax ginseng', NULL, 'Red ginseng (C17)', 5),

    ('dep_light', 'Hypericum perforatum', NULL, 'Light-bearing; blooms at summer solstice (C17)', 1),
    ('dep_light', 'Melissa officinalis', NULL, 'Light-bearing, uplifting (C17, C52)', 2),
    ('dep_light', 'Calendula officinalis', NULL, 'Light-bearing; follows the sun (C17, C52)', 3),

    ('dep_motivation', 'Mucuna pruriens', NULL, 'Velvet bean: dopamine; caution with dopaminergic drugs (C52, herb profile)', 1),
    ('dep_motivation', 'Rosmarinus officinalis', NULL, 'Brain fog, memory; warming, stimulating (C17)', 2),
    ('dep_motivation', 'Ocimum sanctum', NULL, 'Depression with blood sugar swings, brain fog (C52)', 3),

    ('exhaust_frayed', 'Avena sativa', 'milky oats', 'Food for the nervous system; myelin support (C17, C52)', 1),
    ('exhaust_frayed', 'Avena sativa', 'straw', 'Oat straw tea for minerals (C17)', 2),
    ('exhaust_frayed', 'Scutellaria lateriflora', NULL, 'Nervous exhaustion, post-fever weakness (P&P)', 3),
    ('exhaust_frayed', 'Stachys officinalis', NULL, 'Wood betony: poor concentration, forgetfulness (P&P)', 4),
    ('exhaust_frayed', 'Verbena officinalis', NULL, 'Nervous depression and weakness, convalescence (P&P)', 5),

    ('exhaust_stress', 'Withania somnifera', NULL, 'Warming; anxiety from chronic stress (C17)', 1),
    ('exhaust_stress', 'Eleutherococcus senticosus', NULL, 'Eleuthero: "the White Rabbit, running late"; makes space in the day (C17)', 2),
    ('exhaust_stress', 'Rhodiola rosea', NULL, 'More stimulating; very drying, add a little glycerin (C17)', 3),
    ('exhaust_stress', 'Schisandra chinensis', NULL, 'Energy and focus (C17)', 4),
    ('exhaust_stress', 'Ocimum sanctum', NULL, 'Tulsi: adaptogen (C17)', 5),
    ('exhaust_stress', 'Panax quinquefolius', NULL, 'American ginseng: less stimulating than Panax (C17)', 6),
    ('exhaust_stress', 'Verbena hastata', NULL, 'Chronic high-cortisol anxiety (C17)', 7),

    ('withdrawal', 'Avena sativa', 'milky oats', 'Primary tonic nervine for withdrawal (BHC Nerv, C17)', 1),
    ('withdrawal', 'Scutellaria lateriflora', NULL, 'Primary nervine for withdrawal; recovery from stimulant drugs (BHC Nerv, C17)', 2),
    ('withdrawal', 'Valeriana officinalis', NULL, 'Primary relaxing nervine for withdrawal (BHC Nerv)', 3),
    ('withdrawal', 'Passiflora incarnata', NULL, 'Primary relaxing nervine for withdrawal (BHC Nerv)', 4),
    ('withdrawal', 'Leonurus cardiaca', NULL, 'In the withdrawal formula (BHC Nerv)', 5),
    ('withdrawal', 'Eleutherococcus senticosus', NULL, 'In the withdrawal formula (BHC Nerv)', 6),

    ('head_tension', 'Scutellaria lateriflora', NULL, 'In the tension headache formula (BHC Nerv)', 1),
    ('head_tension', 'Valeriana officinalis', NULL, 'In the tension headache formula (BHC Nerv)', 2),
    ('head_tension', 'Avena sativa', 'milky oats', 'In the tension headache formula (BHC Nerv)', 3),
    ('head_tension', 'Lavandula spp.', NULL, 'Essential oil; headaches from worry (BHC Nerv, C52)', 4),
    ('head_tension', 'Mentha piperita', NULL, 'Essential oil for headache (BHC Nerv)', 5),
    ('head_tension', 'Rosmarinus officinalis', NULL, 'Essential oil; eases headaches (BHC Nerv, C17)', 6),
    ('head_tension', 'Stachys officinalis', NULL, 'Wood betony: head pain (C17)', 7),

    ('head_digestive', 'Rosmarinus officinalis', NULL, 'Gastric headache (P&P)', 1),
    ('head_digestive', 'Mahonia aquifolium', 'root', 'Bilious headache, hepatic torpor (P&P)', 2),
    ('head_digestive', 'Matricaria recutita', NULL, 'In the formula (BHC Nerv)', 3),
    ('head_digestive', 'Artemisia vulgaris', NULL, 'Mugwort: bitter nervine in the formula (BHC Nerv)', 4),

    ('migraine', 'Tanacetum parthenium', NULL, 'Feverfew: the most important herb for prevention (BHC Nerv)', 1),
    ('migraine', 'Stachys officinalis', NULL, 'Wood betony: stress-induced migraines (C17, BHC Nerv)', 2),
    ('migraine', 'Lavandula spp.', NULL, 'Oil on the temples at the first sign (BHC Nerv)', 3),
    ('migraine', 'Crataegus spp.', 'berry', 'In the stress migraine formula (BHC Nerv)', 4),
    ('migraine', 'Tilia platyphyllos', NULL, 'In the stress migraine formula (BHC Nerv)', 5),
    ('migraine', 'Viburnum opulus', NULL, 'Cramp bark: in the stress migraine formula (BHC Nerv)', 6),

    ('neuritis', 'Hypericum perforatum', NULL, 'Nerve damage and pain; oil topically (C17, BHC Nerv)', 1),
    ('neuritis', 'Scutellaria lateriflora', NULL, 'Nerve tonic for neuritis (C17)', 2),
    ('neuritis', 'Avena sativa', 'milky oats', 'Nerve tonic; re-myelination, best fresh (C17, C52)', 3),
    ('neuritis', 'Eleutherococcus senticosus', NULL, 'In the neuritis formula (BHC Nerv)', 4),
    ('neuritis', 'Zanthoxylum americanum', NULL, 'Prickly ash: loss of sensation in injured nerves (P&P)', 5),
    ('neuritis', 'Avena sativa', 'colloidal', 'Colloidal oatmeal externally (BHC Nerv)', 6),

    ('neuralgia', 'Hypericum perforatum', NULL, 'Facial neuralgia after dental work (P&P)', 1),
    ('neuralgia', 'Humulus lupulus', NULL, 'Facial and arm neuralgia (P&P)', 2),
    ('neuralgia', 'Pulsatilla vulgaris', NULL, 'Head neuralgia; drop dose (P&P)', 3),
    ('neuralgia', 'Stachys officinalis', NULL, 'Pains in the head and face (P&P)', 4),
    ('neuralgia', 'Piscidia spp.', 'Root bark', 'Jamaican dogwood: hypnotic analgesic (C17)', 5),
    ('neuralgia', 'Actaea racemosa', NULL, 'Neuralgia (P&P)', 6),

    ('tinnitus', 'Actaea racemosa', NULL, 'Specific, especially noise-induced (BHC Nerv)', 1),
    ('tinnitus', 'Hydrastis canadensis', NULL, 'Specific remedy (BHC Nerv)', 2),
    ('tinnitus', 'Ginkgo biloba', NULL, 'Inner ear blood supply (BHC Nerv)', 3),
    ('tinnitus', 'Hypericum perforatum', NULL, 'With depression (BHC Nerv)', 4),

    ('motion', 'Zingiber officinale', NULL, 'The primary specific (BHC Nerv)', 1),
    ('motion', 'Ballota nigra', NULL, 'Black horehound: reduces travel nausea (BHC Nerv)', 2),
    ('motion', 'Mentha piperita', NULL, 'In the travel formula (BHC Nerv)', 3),
    ('motion', 'Crataegus spp.', 'berry', 'Vertigo with palpitation (P&P)', 4)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Four kinds of nervine',
   '- **Relaxants** calm: chamomile, lavender, lemon balm, linden, passionflower, skullcap, motherwort (C17)
- **Tonics** rebuild: milky oats, skullcap, St. John''s wort (C17)
- **Stimulants** lift: rosemary, Panax ginseng, rhodiola, kola nut (C17)
- **Adaptogens** steady the stress response: ashwagandha, eleuthero, rhodiola, schisandra, tulsi (C17)', 20),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **St. John''s wort:** serotonin syndrome risk with SSRIs or ayahuasca; check drug interactions on its herb page (C52)
- **Saffron:** never with SSRIs; not in pregnancy; caution with anticoagulants (C52, herb profile)
- **Velvet bean:** caution with levodopa and MAO inhibitors (herb profile)
- **Valerian:** about 1 in 10 people get a stimulating reaction; try a drop dose first (C17, C52)
- **Pasqueflower:** drop dose only (C17)
- **Tulsi:** avoid in severe hypothyroidism (C52)
- **Coming off benzodiazepines:** herbs can replace them only within a broadly holistic plan (BHC Nerv)
- **Depression** can be a symptom of another mental or physical disorder (BHC Nerv)', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'differentials', 'Nervine Differentials', 'Lookup',
   'Who each nervine is for, from Nervous System 2 and 3 (C17, C52). Tap a pattern to jump there.',
   NULL,
   '{"columns": ["Herb", "The person", "Source"], "rows": [
     {"cells": ["Passionflower", "Circular thinking; mind like a radio that won''t turn off", "C17, C52"], "node_keys": ["anx_mind"]},
     {"cells": ["Blue vervain", "Choppy waters of the mind; hyper-focus; jaw tension", "C17, C52"], "node_keys": ["anx_mind"]},
     {"cells": ["Skullcap", "Lights, noises, smells overwhelm; recovering from stimulants", "C17, C52"], "node_keys": ["anx_overwhelm"]},
     {"cells": ["Motherwort", "Fried and frazzled with palpitations; hormonal stress", "C17, C52"], "node_keys": ["anx_heart"]},
     {"cells": ["Linden", "Nerves causing cardiovascular heat and palpitations", "C17, C52"], "node_keys": ["anx_heart"]},
     {"cells": ["Lavender", "Headaches, anxiety, insomnia from constant worry", "C17, C52"], "node_keys": ["anx_worry"]},
     {"cells": ["Chamomile", "Whiny, fussy, over-reactive \"babies of all ages\"", "C52"], "node_keys": ["anx_worry"]},
     {"cells": ["Lemon balm", "Uplifting but relaxing; can''t stop going", "C17, C52"], "node_keys": ["anx_mind", "dep_light"]},
     {"cells": ["Hops", "Over-planner, over-thinker with stomach heat", "C17, C52"], "node_keys": ["anx_worry"]},
     {"cells": ["Milky oats", "Frayed nervous system; long-term depletion", "C17, C52"], "node_keys": ["exhaust_frayed"]},
     {"cells": ["Valerian", "Palliative sedative, the \"knocker outer\"; may wire some people", "C17, C52"], "node_keys": ["anx_acute"]},
     {"cells": ["Kava", "Fast-paced city dweller; social anxiety", "C17"], "node_keys": ["anx_acute"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Skullcap, valerian (1 part each)", "Acute stress; up to 5 ml as needed", "BHC Nerv"], "node_keys": ["anx_acute"]},
     {"cells": ["Skullcap 2, valerian 2, motherwort 1, chamomile 1, mugwort 1", "Acute stress or tension headache with indigestion", "BHC Nerv"], "node_keys": ["anx_acute", "head_digestive"]},
     {"cells": ["Skullcap, kava (1 part each)", "Acute stress reaction", "BHC Nerv"], "node_keys": ["anx_acute"]},
     {"cells": ["St. John''s wort 2, oat 1, mugwort 1", "Moderate depression; up to 5 ml 3x/day for a month or more", "BHC Nerv"], "node_keys": ["dep_q"]},
     {"cells": ["Oat 2, skullcap 2, valerian 2, motherwort 1, eleuthero 1", "Benzodiazepine withdrawal; 2.5-5 ml 3x/day", "BHC Nerv"], "node_keys": ["withdrawal"]},
     {"cells": ["Skullcap 2, valerian 2, oat 1", "Tension headache; 2.5 ml 3x/day", "BHC Nerv"], "node_keys": ["head_tension"]},
     {"cells": ["Feverfew 125 mg dried herb daily + lavender oil on the temples", "Migraine prevention", "BHC Nerv"], "node_keys": ["migraine"]},
     {"cells": ["Hawthorn, linden, skullcap, cramp bark, wood betony (1 part each)", "Migraine with stress; 2.5 ml 3x/day", "BHC Nerv"], "node_keys": ["migraine"]},
     {"cells": ["St. John''s wort, skullcap, oat, eleuthero (1 part each)", "Neuritis; 5 ml 3x/day", "BHC Nerv"], "node_keys": ["neuritis"]},
     {"cells": ["Black cohosh, goldenseal, ginkgo (1 part each)", "Tinnitus; up to 5 ml 3x/day", "BHC Nerv"], "node_keys": ["tinnitus"]},
     {"cells": ["Black horehound, peppermint (1 part each)", "Motion sickness; 5 ml 20 minutes before travel", "BHC Nerv"], "node_keys": ["motion"]},
     {"cells": ["Lemon balm, linden, mimosa flowers", "Depression with grief", "C17"], "node_keys": ["dep_stagnant"]}
   ]}'::jsonb,
   NULL, 20),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Nerv", "BHC Nervous System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2 and Herbal Oils"]},
     {"cells": ["C52", "BHC Class 52 - Nervous System III and Plant Chemistry"]}
   ]}'::jsonb,
   NULL, 30);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('passionflower', 'Passiflora incarnata', NULL::text),
    ('blue vervain', 'Verbena hastata', NULL),
    ('vervain', 'Verbena officinalis', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('linden', 'Tilia platyphyllos', NULL),
    ('night-blooming cereus', 'Selenicereus grandiflorus', 'stem'),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('oat', 'Avena sativa', 'milky oats'),
    ('colloidal oatmeal', 'Avena sativa', 'colloidal'),
    ('kava', 'Piper methysticum', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('wild lettuce', 'Lactuca virosa', NULL),
    ('damiana', 'Turnera diffusa', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('pasqueflower', 'Pulsatilla vulgaris', NULL),
    ('borage', 'Borago officinalis', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('saffron', 'Crocus sativus', NULL),
    ('wormwood', 'Artemisia absinthium', NULL),
    ('mimosa', 'Albizia julibrissin', 'bark'),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('rose', 'Rosa spp.', 'petal'),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('ashwagandha', 'Withania somnifera', NULL),
    ('bacopa', 'Bacopa monnieri', NULL),
    ('kelp', 'Fucus vesiculosus', NULL),
    ('Panax ginseng', 'Panax ginseng', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('velvet bean', 'Mucuna pruriens', NULL),
    ('wood betony', 'Stachys officinalis', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('rhodiola', 'Rhodiola rosea', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('American ginseng', 'Panax quinquefolius', NULL),
    ('kola nut', 'Cola vera', NULL),
    ('peppermint', 'Mentha piperita', NULL),
    ('feverfew', 'Tanacetum parthenium', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('Jamaican dogwood', 'Piscidia spp.', 'Root bark'),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('black horehound', 'Ballota nigra', NULL),
    ('helichrysum', 'Helichrysum italicum', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '493: loaded flowchart %', v_slug;
END $$;
