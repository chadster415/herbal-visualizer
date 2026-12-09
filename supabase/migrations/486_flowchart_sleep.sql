-- 486: Sleep - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets mentioning sleep/insomnia (BHC classes + Herbal Heart Health)
--   - ailment_patterns for 'sleep support' (Herbal Heart Health Week 2)
--   - Insomnia disorder (Nervous system): notes, specific remedies, prescriptions
-- Every indication carries a source tag; the tag key is the "Sources" reference section.
-- No outside sources were added.
--
-- Block 0 also adds flowcharts.family_labels (per-flowchart names for node colors).
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- Block 0: per-flowchart color family labels
-- ---------------------------------------------------------------------------
ALTER TABLE herbal.flowcharts
  ADD COLUMN IF NOT EXISTS family_labels JSONB NOT NULL DEFAULT '{}'::jsonb;

-- ---------------------------------------------------------------------------
-- Block 1: the flowchart
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  v_slug CONSTANT TEXT := 'sleep-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Sleep: Herb Selection',
    'Draft synthesized from BHC class notes, Herbal Heart Health, and BHC Nervous System materials',
    'A draft built from everything the app holds about sleep: class note snippets, the Heart Health sleep patterns, and the Insomnia entry. Tags like (C17) or (HH W2) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then ask what is driving the poor sleep. Follow the branch that fits, and use the "Could it be" comparison to tell look-alike pictures apart. Causes often overlap (for example pain plus worry), so walk every branch that fits.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Find the Cause"},
      {"key": "A",      "label": "A. Nervous System"},
      {"key": "B",      "label": "B. Physical Cause"},
      {"key": "C",      "label": "C. Life Stage"},
      {"key": "D",      "label": "D. Mood and Dreams"}
    ]'::jsonb,
    '{
      "stop": "Caution",
      "neutral": "General",
      "rhythm": "Nervous system",
      "stuck": "Physical cause",
      "damp": "Life stage",
      "cold": "Mood and dreams"
    }'::jsonb,
    20
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'C2, C3, C9'::text,
     'Read the cautions below before choosing any sedative herb.'::text, 10),
    ('cause', 'question', 'start', 'neutral', 'What is driving the poor sleep?', 'BHC Nervous',
     '- The key to treating insomnia is to find the cause and deal with it; treatment should not depend on substances alone (BHC Nervous)
- Herbs chosen for the issues compounding the sleep problem work better than simply reaching for a strong hypnotic (BHC Nervous)
- For daytime anxiety, low mood, or exhaustion, see the [[nervous-herb-selection#complaint|Nervous System flowchart]]', 20),

    -- A. Nervous system
    ('nervous', 'question', 'A', 'rhythm', 'What does the sleeplessness look like?', NULL, NULL, 100),
    ('racing_mind', 'pattern', 'A', 'rhythm', 'Racing or Circular Mind', 'C52, C68, HH W2',
     '- Passionflower is the "brake pedal" for hypervigilance, racing thoughts, and circular thinking (C52)
- Formula for restlessness before sleep: blue vervain + passionflower + skullcap (C68)
- Passionflower can work as a "sleep tonic" through the day so the person is ready for night (C68)', 110),
    ('worry', 'pattern', 'A', 'rhythm', 'Worry and Anxiety', 'C17, C52, C57',
     '- Anxiety-induced insomnia (C17)
- Lavender is a gentler entry point for people who find stronger nervines too forceful (HH W2)', 120),
    ('wound_tight', 'pattern', 'A', 'rhythm', 'Wound Tight and Irritable', 'HH W1, HH W2, C17',
     '- Small, frequent doses through the day work better than one large bedtime dose (HH W2)
- The heat and tension picture: flushed, irritable, high BP, poor sleep, rapid pulse (HH W1)', 130),
    ('threshold_temp', 'question', 'A', 'rhythm', 'Runs warm and tense, or cold and depleted?', 'HH W2',
     'For the person who simply can''t cross the threshold into sleep (HH W2).', 140),
    ('threshold_warm', 'pattern', 'A', 'rhythm', 'Threshold: Warm and Tense', 'HH W2, C72',
     '- Take 30-60 minutes before bed; often works better after several weeks of consistent use (HH W2)
- Or time sleep herbs between 5 and 7 PM (C72)', 150),
    ('threshold_cold', 'pattern', 'A', 'rhythm', 'Threshold: Cold or Depleted', 'HH W2, C22, C40',
     '- Hops is less suited here: bitter and slightly depressant (HH W2)
- Wild lettuce is very cold: not for already exhausted people (C22)
- If depletion is the real story, see Depleted', 160),
    ('night_waking', 'pattern', 'A', 'rhythm', 'Waking in the Night', 'HH W4',
     '- California poppy in the evening or on waking, with ashwagandha through the day for nervous system tone (HH W4 case)', 170),
    ('depleted', 'pattern', 'A', 'rhythm', 'Depleted: Sleep Doesn''t Restore', 'HH W2, C5, C25, C40',
     '- Nourishing tonics over weeks to months, not acute sedatives (HH W2)
- Ashwagandha milk at night: 1/2 tsp powder with cinnamon, cardamom, and nutmeg, simmered in milk (C25, C40)', 180),

    -- B. Physical cause
    ('physical', 'question', 'B', 'stuck', 'Which symptom keeps them up?', NULL, NULL, 200),
    ('pain_type', 'question', 'B', 'stuck', 'What kind of pain?', 'C17',
     'Hypnotic analgesics decrease pain and improve sleep quality, and won''t sedate an unwilling person (C17).', 210),
    ('pain_nerve', 'pattern', 'B', 'stuck', 'Nerve Pain or Spasm', 'C2, C40',
     '- Jamaican dogwood pairs with hops or skullcap for insomnia from body aches (C40)', 220),
    ('pain_injury', 'pattern', 'B', 'stuck', 'Recent Injury or Skeletal Pain', 'C22, C40',
     '- Wild lettuce, Jamaican dogwood, and corydalis make a triplet for skeletal muscle and injuries (C22)', 230),
    ('pain_flu', 'pattern', 'B', 'stuck', 'Body Aches with Flu', 'C9, C14', NULL, 240),
    ('pain_general', 'pattern', 'B', 'stuck', 'Ongoing Pain', 'C17', NULL, 250),
    ('muscle_tension', 'pattern', 'B', 'stuck', 'Muscle Tension or Restless Body', 'C1, C17, C36, C40',
     '- Restless legs: silk tassel may help (C1)', 260),
    ('digestion', 'pattern', 'B', 'stuck', 'Indigestion, Heartburn, or Gas', 'C17, C25, C57, BHC Nervous',
     '- Formula: passionflower, valerian, mugwort, lemon balm, 1 part each; 7.5 ml 30 minutes before bed, plus daytime treatment (BHC Nervous)
- A night infusion of chamomile, linden, or lemon balm may also help (BHC Nervous)
- Chamomile as a hot infusion is more sedative; a cold infusion less so (C57)', 270),
    ('palpitations', 'pattern', 'B', 'stuck', 'Palpitations', 'BHC Nervous, C28, C40',
     '- Valerian can cause palpitations in dry people: pair with California poppy (C40)', 280),
    ('night_symptoms', 'pattern', 'B', 'stop', 'Other Night Symptoms', 'BHC Nervous, C15',
     '- Shortness of breath, cough, urination, nausea, or diarrhea at night: find and treat the cause (BHC Nervous)
- Dry, spasmodic night cough: wild cherry bark is a cooling sedative for it; only for dry, unproductive coughs (C15)', 290),

    -- C. Life stage
    ('life_stage', 'question', 'C', 'damp', 'Which life stage?', NULL, NULL, 300),
    ('pregnancy', 'pattern', 'C', 'damp', 'Pregnancy and Postpartum', 'C3, C22, C65',
     '- Rotate remedies once they stop working, to avoid adaptation (C65)
- Milky oats doesn''t work as a tea: use a tincture or glycerite (C22)
- **Avoid mugwort:** severely contraindicated in pregnancy (C3)
- These come from class notes; confirm each one in your pregnancy references', 310),
    ('menopause', 'pattern', 'C', 'damp', 'Perimenopause and Menopause', 'C17, C25, C36, BHC Nervous',
     '- Formula: passionflower, valerian, motherwort, 1 part each; 5 ml 30 minutes before bed, plus daytime treatment (BHC Nervous)', 320),
    ('pms', 'pattern', 'C', 'damp', 'PMS and Menstrual Pain', 'C36, C57', NULL, 330),
    ('children', 'pattern', 'C', 'damp', 'Children and Teens', 'C1, C15, C17, C57',
     '- Use smaller doses for children (C17)', 340),

    -- D. Mood and dreams
    ('mood', 'question', 'D', 'cold', 'What is the emotional picture?', NULL, NULL, 400),
    ('depression', 'pattern', 'D', 'cold', 'Low Mood or Depression', 'BHC Nervous, C17, C25',
     '- Formula: passionflower, valerian, St. John''s wort, mugwort, 1 part each; 7.5 ml 30 minutes before bed (BHC Nervous)
- **Avoid hops in depression** (BHC Nervous)
- Check St. John''s wort drug interactions on its herb page before using it', 410),
    ('grief', 'pattern', 'D', 'cold', 'Grief and Heartbreak', 'C1, C17, C68, HH W1', NULL, 420),
    ('dreams', 'pattern', 'D', 'cold', 'Nightmares or Disturbing Dreams', 'C3, C5, C17, P&P',
     '- Mugwort is for dreamwork and brings vivid dreams; it is not the herb for nightmares (C3)', 430)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'cause', 'Checked, continue', NULL::text, 'solid', 1),

    ('cause', 'nervous', 'The nervous system itself', 'No clear physical cause: the mind, tension, or depletion', 'solid', 1),
    ('cause', 'physical', 'A physical symptom at night', 'Pain, muscle tension, digestion, palpitations, or other night symptoms', 'solid', 2),
    ('cause', 'life_stage', 'A life stage', 'Pregnancy, menopause, PMS, or a child', 'solid', 3),
    ('cause', 'mood', 'Mood or dreams', 'Low mood, grief, or nightmares', 'solid', 4),

    ('nervous', 'racing_mind', 'Racing, circular thoughts', 'Can''t switch off; hypervigilance; intrusive or circular thoughts', 'solid', 1),
    ('nervous', 'worry', 'Worry and anxiety', 'Anxiety-induced insomnia; constant worry', 'solid', 2),
    ('nervous', 'wound_tight', 'Wound tight, irritable', 'Perfectionist, overworked, flushed, too wired to wind down', 'solid', 3),
    ('nervous', 'threshold_temp', 'Can''t cross the threshold', 'Trouble falling asleep, without a racing mind', 'solid', 4),
    ('nervous', 'night_waking', 'Wakes in the night', 'Falls asleep, then wakes in the middle of the night', 'solid', 5),
    ('nervous', 'depleted', 'Depleted, sleep doesn''t restore', 'Exhausted, burnt out, "tired but wired"; wakes unrefreshed', 'solid', 6),

    ('threshold_temp', 'threshold_warm', 'Runs warm and tense', 'Warm, tense, over-thinking', 'solid', 1),
    ('threshold_temp', 'threshold_cold', 'Runs cold or depleted', 'Cold, tired, depleted', 'solid', 2),

    ('physical', 'pain_type', 'Pain', 'Pain-induced insomnia', 'solid', 1),
    ('physical', 'muscle_tension', 'Muscle tension or restless body', 'Tight muscles, jaw tension, restless legs', 'solid', 2),
    ('physical', 'digestion', 'Indigestion, heartburn, gas', 'Digestive discomfort at night', 'solid', 3),
    ('physical', 'palpitations', 'Palpitations', 'Heart palpitations with the sleeplessness', 'solid', 4),
    ('physical', 'night_symptoms', 'Cough, breathing, urination, nausea', 'Another symptom waking them at night', 'solid', 5),

    ('pain_type', 'pain_nerve', 'Nerve pain or spasm', 'Nerve pain, smooth muscle pain, insomnia with spasms', 'solid', 1),
    ('pain_type', 'pain_injury', 'Recent injury, skeletal pain', 'Recent injury, skeletal muscle pain', 'solid', 2),
    ('pain_type', 'pain_flu', 'Flu body aches', 'Bone aches with flu', 'solid', 3),
    ('pain_type', 'pain_general', 'Ongoing pain', 'General or chronic pain keeping them awake', 'solid', 4),

    ('life_stage', 'pregnancy', 'Pregnant or postpartum', NULL, 'solid', 1),
    ('life_stage', 'menopause', 'Perimenopause or menopause', 'Menopause-induced insomnia', 'solid', 2),
    ('life_stage', 'pms', 'PMS or menstrual pain', 'Insomnia with PMS or cramps', 'solid', 3),
    ('life_stage', 'children', 'A child or teen', 'Restless, nervous, or can''t sleep', 'solid', 4),

    ('mood', 'depression', 'Low mood or depression', NULL, 'solid', 1),
    ('mood', 'grief', 'Grief or heartbreak', NULL, 'solid', 2),
    ('mood', 'dreams', 'Nightmares or bad dreams', 'Nightmares, restless or disturbed sleep', 'solid', 3),

    -- Cross-links
    ('threshold_cold', 'depleted', 'See Depleted', NULL, 'dashed', 1),
    ('night_waking', 'depleted', 'Daytime support', NULL, 'dashed', 1),
    ('menopause', 'muscle_tension', 'With muscle tightness', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('racing_mind', 'Passiflora incarnata', NULL::text, 'Best for anxious rumination and intrusive thoughts (HH W2, C52)'::text, 1),
    ('racing_mind', 'Scutellaria lateriflora', NULL, 'Racing thoughts with muscle tension (HH W2)', 2),
    ('racing_mind', 'Verbena hastata', NULL, 'In the restlessness-before-sleep formula (C68)', 3),

    ('worry', 'Lavandula spp.', NULL, 'Insomnia from constant worry; "hug in a bottle" (C17, C52)', 1),
    ('worry', 'Avena sativa', 'milky oats', 'Anxiety-induced insomnia (C17)', 2),
    ('worry', 'Melissa officinalis', NULL, 'Anxiety and sleep formula (C57)', 3),
    ('worry', 'Scutellaria lateriflora', NULL, 'Anxiety-induced insomnia (C17)', 4),
    ('worry', 'Pulsatilla vulgaris', NULL, 'Anxiety-induced insomnia (C17)', 5),
    ('worry', 'Lactuca virosa', NULL, 'Sedative anxiolytic; very cold, not for exhausted people (C17, C22)', 6),

    ('wound_tight', 'Scutellaria lateriflora', NULL, 'Too wired to wind down; small frequent doses (HH W2)', 1),
    ('wound_tight', 'Verbena hastata', NULL, 'Perfectionism and overwork (HH W2)', 2),
    ('wound_tight', 'Tilia platyphyllos', NULL, 'Heat and tension with difficulty sleeping (HH W1)', 3),
    ('wound_tight', 'Humulus lupulus', NULL, 'Over-planning, over-thinking, stress-induced stomach heat (C17)', 4),
    ('wound_tight', 'Matricaria recutita', NULL, 'Tension pattern (HH W2)', 5),

    ('threshold_warm', 'Humulus lupulus', NULL, 'Best for warm, tense types (HH W2)', 1),
    ('threshold_warm', 'Valeriana officinalis', NULL, 'Sleep onset; try a drop dose first (HH W2, C9)', 2),

    ('threshold_cold', 'Valeriana officinalis', NULL, 'Warming; can cause palpitations in dry people (C40)', 1),
    ('threshold_cold', 'Eschscholzia californica', NULL, 'Pair with valerian to offset palpitations (C40)', 2),

    ('night_waking', 'Eschscholzia californica', NULL, 'Most-used for sleep quality; evenings or middle-of-night waking (HH W4)', 1),
    ('night_waking', 'Withania somnifera', NULL, 'Daytime, for nervous system tone (HH W4)', 2),

    ('depleted', 'Avena sativa', 'milky oats', 'Slow rebuilder of nervous system reserves (HH W2)', 1),
    ('depleted', 'Withania somnifera', NULL, '"Cozy bathrobe": grounding, not directly sleep-inducing (C68, HH W2)', 2),
    ('depleted', 'Ganoderma lucidum', 'mushroom', 'Burnout, "tired but wired" (C5)', 3),
    ('depleted', 'Ocimum sanctum', NULL, 'Adaptogen; calm, clear mind (C45, C57)', 4),

    ('pain_nerve', 'Piscidia spp.', 'Root bark', 'Specific for nerve pain; insomnia with spasms (C2, C40)', 1),
    ('pain_nerve', 'Eschscholzia californica', NULL, 'Pain-induced insomnia (C17)', 2),

    ('pain_injury', 'Lactuca virosa', NULL, 'With Jamaican dogwood for recent injury and insomnia; very cold (C22, C40)', 1),
    ('pain_injury', 'Piscidia spp.', 'Root bark', 'Pairs with wild lettuce or kava for recent injury (C40)', 2),
    ('pain_injury', 'Piper methysticum', NULL, 'Skeletal muscle relaxant (C40)', 3),
    ('pain_injury', 'Corydalis yanhusuo', 'tuber', 'Pain-induced insomnia (C17)', 4),

    ('pain_flu', 'Eschscholzia californica', NULL, 'Analgesic and sedative for bone aches (C9)', 1),
    ('pain_flu', 'Eupatorium perfoliatum', NULL, 'Analgesic and sedative for bone aches (C9)', 2),
    ('pain_flu', 'Lactuca virosa', NULL, 'Sedative, anodyne (C9, C14)', 3),
    ('pain_flu', 'Passiflora incarnata', NULL, 'Takes the edge off flu body aches (C14)', 4),
    ('pain_flu', 'Valeriana officinalis', NULL, 'Sedative, anodyne (C9, C14)', 5),
    ('pain_flu', 'Humulus lupulus', NULL, 'Sedative, anodyne (C14)', 6),
    ('pain_flu', 'Piper methysticum', NULL, 'Sedative, anodyne (C14)', 7),

    ('pain_general', 'Eschscholzia californica', NULL, 'Pain-induced insomnia; smaller doses for kids (C17)', 1),
    ('pain_general', 'Corydalis yanhusuo', 'tuber', 'Pain-induced insomnia (C17)', 2),
    ('pain_general', 'Lactuca virosa', NULL, 'One of the stronger herbal pain relievers; very cold (C22)', 3),
    ('pain_general', 'Valeriana officinalis', NULL, 'Pain-induced insomnia (C17)', 4),

    ('muscle_tension', 'Piper methysticum', NULL, 'Muscle tension insomnia; skeletal muscle relaxant (C17, C40)', 1),
    ('muscle_tension', 'Pedicularis densiflora', 'Aerial parts', 'Muscle tension insomnia; specific for jaw tension (C17)', 2),
    ('muscle_tension', 'Actaea racemosa', NULL, 'Extreme muscle tension; PMS with muscle pain and insomnia (C36)', 3),
    ('muscle_tension', 'Valeriana officinalis', NULL, 'Relieves body tension (C40)', 4),
    ('muscle_tension', 'Garrya fremontii', NULL, 'Smooth muscle spasm; possibly restless legs (C1)', 5),

    ('digestion', 'Matricaria recutita', NULL, 'Heartburn and indigestion insomnia (C17)', 1),
    ('digestion', 'Melissa officinalis', NULL, 'Carminative (C57); in the indigestion formula (BHC Nervous)', 2),
    ('digestion', 'Tilia platyphyllos', NULL, 'Night infusion (BHC Nervous)', 3),
    ('digestion', 'Foeniculum vulgare', NULL, 'In a chamomile, linden, fennel glycerite for sleep with gas and bloating (C25)', 4),
    ('digestion', 'Artemisia vulgaris', NULL, 'In the indigestion formula; not in pregnancy (BHC Nervous, C3)', 5),

    ('palpitations', 'Leonurus cardiaca', NULL, 'Insomnia with heart palpitations (BHC Nervous)', 1),
    ('palpitations', 'Crataegus spp.', 'leaf & flower', 'Restless, irritable, nervous from the heart (C28)', 2),

    ('night_symptoms', 'Prunus serotina', NULL, 'Dry, spasmodic night cough only (C15)', 1),

    ('pregnancy', 'Matricaria recutita', NULL, 'Insomnia in pregnancy (C22, C65)', 1),
    ('pregnancy', 'Melissa officinalis', NULL, 'Insomnia in pregnancy (C22, C65)', 2),
    ('pregnancy', 'Passiflora incarnata', NULL, 'Insomnia in pregnancy; also after (C22, C65)', 3),
    ('pregnancy', 'Avena sativa', 'milky oats', 'Insomnia in pregnancy; also after; not as tea (C22, C65)', 4),
    ('pregnancy', 'Eschscholzia californica', NULL, 'Insomnia in pregnancy; also after (C22, C65)', 5),

    ('menopause', 'Leonurus cardiaca', NULL, 'Menopause-induced insomnia (C17)', 1),
    ('menopause', 'Passiflora incarnata', NULL, 'Menopause-induced insomnia (C17)', 2),
    ('menopause', 'Humulus lupulus', NULL, 'Premenopausal insomnia; menopausal sleep disturbance (C17)', 3),
    ('menopause', 'Scutellaria lateriflora', NULL, 'Skullcap and catnip glycerite, post-menopausal case (C25)', 4),
    ('menopause', 'Nepeta cataria', NULL, 'Skullcap and catnip glycerite, post-menopausal case (C25)', 5),
    ('menopause', 'Matricaria recutita', NULL, 'With linden and fennel when gas and bloating join in (C25)', 6),
    ('menopause', 'Actaea racemosa', NULL, 'Muscle tightness with menopause; supports melatonin production (C36)', 7),
    ('menopause', 'Withania somnifera', NULL, 'In milk at night if stagnant, depressed, or sluggish (C25)', 8),

    ('pms', 'Actaea racemosa', NULL, 'PMS with muscle pain and insomnia (C36)', 1),
    ('pms', 'Melissa officinalis', NULL, 'Restlessness, insomnia, PMS (C57)', 2),
    ('pms', 'Leonurus cardiaca', NULL, 'Sedative for spasmodic dysmenorrhea (C57)', 3),

    ('children', 'Nepeta cataria', NULL, 'Restless, nervous, colicky kids (C15)', 1),
    ('children', 'Tilia platyphyllos', NULL, 'Children who can''t sleep (C1)', 2),
    ('children', 'Eschscholzia californica', NULL, 'Smaller doses for kids (C17)', 3),
    ('children', 'Melissa officinalis', NULL, 'Adolescents: restlessness and insomnia (C57)', 4),

    ('depression', 'Hypericum perforatum', NULL, 'In the depression formula; check drug interactions (BHC Nervous)', 1),
    ('depression', 'Lavandula spp.', NULL, 'GI-based depression with insomnia and headaches (C17)', 2),
    ('depression', 'Withania somnifera', NULL, 'Stagnant, depressed, sluggish, grieving (C25)', 3),
    ('depression', 'Passiflora incarnata', NULL, 'In the depression formula (BHC Nervous)', 4),
    ('depression', 'Valeriana officinalis', NULL, 'In the depression formula (BHC Nervous)', 5),

    ('grief', 'Albizia julibrissin', 'bark', 'Grief, heartbreak, bad dreams, anger (C17)', 1),
    ('grief', 'Tilia platyphyllos', NULL, 'Soothes grief (C1)', 2),
    ('grief', 'Crataegus spp.', 'berry', 'Grief, an open or heavy heart (HH W1)', 3),
    ('grief', 'Melissa officinalis', NULL, 'Stress and grief formula (C68)', 4),
    ('grief', 'Scutellaria lateriflora', NULL, 'Stress and grief formula (C68)', 5),

    ('dreams', 'Scutellaria lateriflora', NULL, 'Insomnia, nightmares, restless sleep (P&P)', 1),
    ('dreams', 'Ganoderma lucidum', 'mushroom', 'Insomnia and nightmares, long-term; shen disturbance (C5)', 2),
    ('dreams', 'Albizia julibrissin', 'bark', 'Bad dreams (C17)', 3),
    ('dreams', 'Matricaria recutita', NULL, 'With basil, sweetens dreams (C3)', 4),
    ('dreams', 'Ocimum basilicum', NULL, 'With chamomile, sweetens dreams (C3)', 5)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Find the cause first',
   'The key to treating insomnia is to find the cause and deal with it. Insomnia is especially tied to conditions that bring pain, shortness of breath, cough, urination, nausea, diarrhea, or other symptoms at night. About 7 to 7½ hours a night is right for most people, and dreaming matters for psychological health (BHC Nervous).', 20),

  (v_fc, 'safety', 'danger', 'Before giving sedative herbs',
   '- **Hypnotics: do not use with sedative medication.** Most hypnotics are also hypotensive (C3)
- Anodynes and hypnotic analgesics can be sedating: caution with driving (C2)
- **Pregnancy:** mugwort is severely contraindicated (C3); stick to the herbs in the Pregnancy branch and confirm them in your references
- **Depression:** avoid hops (BHC Nervous)
- Wild lettuce is very cold: not for already exhausted people (C22)
- Pedicularis is semi-parasitic: don''t use plants growing on Senecio or toxic legumes (MM)', 10),
  (v_fc, 'safety', 'warning', 'Valerian doesn''t suit everyone',
   '- About 1 in 10 people get a stimulating reaction: try a drop dose first (C9)
- Can wire some people instead of sedating them (C17, C52)
- Can cause palpitations in dry people: pair with California poppy (C40)
- Effects vary, so introduce slowly and watch the response (HH W4)
- Fresh and dried tinctures differ a lot (C40)', 20),

  (v_fc, 'A', 'note', 'Timing and dosing',
   '- Tension pattern: small, frequent doses through the day beat one large bedtime dose (HH W2)
- Threshold herbs: 30-60 minutes before bed (HH W2), or time sleep herbs between 5 and 7 PM (C72)
- Passionflower: usually given in the hours before bed (C3), but can also work as a daytime "sleep tonic" (C68)
- Tonics for depletion: weeks to months (HH W2)
- Chamomile: hot infusion is more sedative, cold infusion less (C57); fresh cold infusion is the least sedative (C8)
- Rotate remedies once they stop working (C65)
- Milky oats: tincture or glycerite, not tea (C22)
- Good-quality kava makes the mouth tingle and go numb; add chamomile or spearmint to balance its bitterness (C68)', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'herbs-at-a-glance', 'Sleep Herbs at a Glance', 'Lookup',
   'Energetics are from each herb''s profile in the app. Tap a pattern to jump there.',
   NULL,
   '{"columns": ["Herb", "Energetics", "Best for"], "rows": [
     {"cells": ["Passionflower", "cooling, drying, relaxing", "Racing or circular mind; worry; menopause"], "node_keys": ["racing_mind", "worry", "menopause"]},
     {"cells": ["Skullcap", "cooling, drying, relaxing", "Wired and tense; nightmares and restless sleep"], "node_keys": ["wound_tight", "racing_mind", "dreams"]},
     {"cells": ["Lavender", "cooling, drying, relaxing", "Constant worry; low mood with insomnia"], "node_keys": ["worry", "depression"]},
     {"cells": ["Lemon balm", "cooling, drying, relaxing", "Worry; digestion; children and teens"], "node_keys": ["worry", "digestion", "children"]},
     {"cells": ["Milky oats", "neutral, moistening, relaxing", "Depletion; anxiety; pregnancy"], "node_keys": ["depleted", "worry", "pregnancy"]},
     {"cells": ["Ashwagandha", "warming, moistening, toning", "Depletion; daytime support for night waking"], "node_keys": ["depleted", "night_waking"]},
     {"cells": ["Valerian", "warming, drying, relaxing", "Can''t cross the threshold; try a drop dose first"], "node_keys": ["threshold_warm", "threshold_cold"]},
     {"cells": ["Hops", "cooling, drying, relaxing", "Warm, tense, over-thinking; menopause. Not in depression"], "node_keys": ["threshold_warm", "menopause"]},
     {"cells": ["California poppy", "cooling, drying, relaxing", "Night waking; pain; children (smaller doses)"], "node_keys": ["night_waking", "pain_general", "children"]},
     {"cells": ["Chamomile", "warming, drying, relaxing", "Indigestion and heartburn; pregnancy"], "node_keys": ["digestion", "pregnancy"]},
     {"cells": ["Wild lettuce", "cooling, moistening, relaxing", "Pain, injury; very cold, not for the exhausted"], "node_keys": ["pain_injury", "pain_general"]},
     {"cells": ["Jamaican dogwood", "neutral, drying", "Nerve pain, spasm, recent injury"], "node_keys": ["pain_nerve", "pain_injury"]},
     {"cells": ["Kava", "warming, drying, relaxing", "Muscle tension insomnia"], "node_keys": ["muscle_tension"]},
     {"cells": ["Motherwort", "cooling, drying, relaxing", "Palpitations; menopause"], "node_keys": ["palpitations", "menopause"]},
     {"cells": ["Linden", "cooling, moistening, relaxing", "Heat and tension; children; grief"], "node_keys": ["wound_tight", "children", "grief"]},
     {"cells": ["Catnip", "cooling, drying, relaxing", "Restless children; menopause glycerite"], "node_keys": ["children", "menopause"]},
     {"cells": ["Blue vervain", "cooling (inferred)", "Perfectionist, overworked"], "node_keys": ["wound_tight", "racing_mind"]},
     {"cells": ["Reishi", "neutral, toning", "Burnout, tired but wired; nightmares"], "node_keys": ["depleted", "dreams"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'formulas', 'Sleep Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Passionflower, valerian (1 part each)", "General insomnia; 5 ml tincture 30 min before bed", "BHC Nervous"]},
     {"cells": ["Passionflower, valerian, motherwort (1 part each)", "Insomnia with menopause; 5 ml 30 min before bed, plus daytime treatment", "BHC Nervous"], "node_keys": ["menopause"]},
     {"cells": ["Passionflower, valerian, mugwort, lemon balm (1 part each)", "Insomnia with indigestion; 7.5 ml 30 min before bed; chamomile, linden, or lemon balm infusion at night", "BHC Nervous"], "node_keys": ["digestion"]},
     {"cells": ["Passionflower, valerian, St. John''s wort, mugwort (1 part each)", "Insomnia with depression; 7.5 ml 30 min before bed; avoid hops", "BHC Nervous"], "node_keys": ["depression"]},
     {"cells": ["Blue vervain, passionflower, skullcap", "Restlessness before sleep", "C68"], "node_keys": ["racing_mind"]},
     {"cells": ["Lavender, passionflower, skullcap, lemon balm", "Sleep tincture", "C68"]},
     {"cells": ["Passionflower, ashwagandha", "Sleep and anxiety", "C68"], "node_keys": ["depleted"]},
     {"cells": ["Kava, passionflower (+ chamomile or spearmint for taste)", "Insomnia", "C68"], "node_keys": ["muscle_tension"]},
     {"cells": ["Pedicularis, Jamaican dogwood, catnip glycerite", "Patient case sleep tincture", "C68"], "node_keys": ["muscle_tension"]},
     {"cells": ["Skullcap and catnip glycerite", "Post-menopausal poor sleep and restlessness", "C25"], "node_keys": ["menopause"]},
     {"cells": ["Chamomile, linden, fennel glycerite", "Post-menopausal poor sleep with gas and bloating", "C25"], "node_keys": ["menopause", "digestion"]},
     {"cells": ["2 parts valerian, 1 part California poppy, 1/2 part each hawthorn leaf and flower, tulsi, marshmallow, cinnamon", "Patient case sleep tincture", "C28"]},
     {"cells": ["Ashwagandha milk: 1/2 tsp ashwagandha powder, cinnamon, cardamom, nutmeg, simmered in milk", "At night for sleep", "C25, C40"], "node_keys": ["depleted"]},
     {"cells": ["\"Sleepy Horsey\" tea: chamomile, tulsi, lavender, horsetail", "Calm, clear mind; tranquilizing sleep", "C45"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'aromatherapy', 'Aromatherapy', 'Reference', '(BHC Nervous, C68)',
   '- Lavender is the primary essential oil for inducing sleep; a drop before bed helps the nervous system shift gears (BHC Nervous, C68)
- **Relaxing antidepressant oil** (massage or bath): lavender 3, neroli 3, clary sage 2, ylang ylang 2, chamomile 1, marjoram 2 drops. Dilute 10-12 drops per ounce of carrier oil (2%); for baths, up to 5 drops in warm water
- **Diffuser blend:** lavender 25, sweet orange 10, chamomile 8, ylang ylang 6, marjoram 8 drops',
   NULL, NULL, 30),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Nervous", "BHC Nervous System materials: Insomnia notes and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies for insomnia)"]},
     {"cells": ["MM", "Michael Moore (herb contraindication note)"]},
     {"cells": ["HH W1, W2, W4", "Herbal Heart Health (Rosalee de la Foret), Weeks 1, 2, 4"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C2, C3", "BHC Classes 2-3 - Herbal Actions I and II"]},
     {"cells": ["C5", "BHC Class 5 - Digestion I"]},
     {"cells": ["C8, C9", "BHC Classes 8-9 - Immune System I and II"]},
     {"cells": ["C14", "BHC Class 14 - Respiratory 2"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2"]},
     {"cells": ["C22", "BHC Class 22 - Seaview Trail Herb Walk and Repro 2"]},
     {"cells": ["C25", "BHC Class 25 - Seaweed and Menopause"]},
     {"cells": ["C28", "BHC Class 28 - Urinary 2"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C40", "BHC Class 40 - Musculoskeletal I and II"]},
     {"cells": ["C45", "BHC Class 45 - Liver Detox Pathways"]},
     {"cells": ["C52", "BHC Class 52 - Nervous System III"]},
     {"cells": ["C57", "BHC Class 57 - Repro III"]},
     {"cells": ["C65", "BHC Class 65 - Fertility and Pregnancy"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]},
     {"cells": ["C72", "BHC Class 72 - Stroke"]}
   ]}'::jsonb,
   NULL, 40);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('passionflower', 'Passiflora incarnata', NULL::text),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('ashwagandha', 'Withania somnifera', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('wild lettuce', 'Lactuca virosa', NULL),
    ('Jamaican dogwood', 'Piscidia spp.', 'Root bark'),
    ('kava', 'Piper methysticum', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('linden', 'Tilia platyphyllos', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('blue vervain', 'Verbena hastata', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('pasqueflower', 'Pulsatilla vulgaris', NULL),
    ('corydalis', 'Corydalis yanhusuo', 'tuber'),
    ('pedicularis', 'Pedicularis densiflora', 'Aerial parts'),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('silk tassel', 'Garrya fremontii', NULL),
    ('fennel', 'Foeniculum vulgare', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('silk tree', 'Albizia julibrissin', 'bark'),
    ('basil', 'Ocimum basilicum', NULL),
    ('boneset', 'Eupatorium perfoliatum', NULL),
    ('wild cherry bark', 'Prunus serotina', NULL),
    ('nutmeg', 'Myristica fragrans', 'seed'),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('horsetail', 'Equisetum arvense', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '486: loaded flowchart %', v_slug;
END $$;
