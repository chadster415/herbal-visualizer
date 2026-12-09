-- 487: Menstrual Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on menstruation, cycles, PMS, endometriosis, fibroids, PCOS/PMOS
--   - Reproductive - Female disorders: Amenorrhea, Dysmenorrhea, PMS, Menorrhagia,
--     Uterine Fibroids, Endometriosis (notes, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Pennyroyal and life root (listed by the older
-- sources) were left out on purpose; see the review notes.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'menstrual-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Menstrual Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Reproductive System materials',
    'A draft built from everything the app holds about the menstrual cycle: class note snippets and the Reproductive - Female disorder entries. Tags like (C57) or (BHC Repro) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. Follow the branch that fits and use the "Could it be" comparison to tell look-alike pictures apart. Complaints often travel together (heavy and painful periods with fibroids, for example), so walk every branch that fits.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Painful Periods"},
      {"key": "B",      "label": "B. Heavy Bleeding"},
      {"key": "C",      "label": "C. Missing, Late, or Scanty"},
      {"key": "D",      "label": "D. Cycle Length"},
      {"key": "E",      "label": "E. Before the Period (PMS)"},
      {"key": "F",      "label": "F. Diagnosed Conditions"}
    ]'::jsonb,
    '{
      "stop": "Caution / get checked",
      "neutral": "General",
      "stuck": "Pain",
      "heat": "Heavy bleeding",
      "cold": "Missing or scanty",
      "rhythm": "Cycle length",
      "empty_heat": "PMS",
      "damp": "Diagnosed conditions"
    }'::jsonb,
    30
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Repro, C3, C46, C61'::text,
     'Read the cautions below before choosing herbs, especially before using emmenagogues.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main menstrual complaint?', NULL, NULL, 20),

    -- A. Painful periods
    ('pain_q', 'question', 'A', 'stuck', 'What is the pain like?', 'BHC Repro',
     '- **Primary dysmenorrhea:** starts with the first ovulatory cycles, usually before age 20; felt over the midline; eases once good flow begins (BHC Repro)
- **Secondary dysmenorrhea:** comes from pelvic lesions; often one-sided; starts later in life (BHC Repro)', 100),
    ('pain_spasm', 'pattern', 'A', 'stuck', 'Spasmodic Cramping', 'BHC Repro, C22, C40, C57, P&P',
     '- Formula: black haw, skullcap, black cohosh, 1 part each; 5 ml tincture as needed (BHC Repro)
- Cramp bark: cold infusion or decoction 3-4 oz up to 4x/day, or tincture 30-90 drops (C57)
- Black haw and cramp bark are used interchangeably; choose black haw if blood pressure is high (C22, C65)', 110),
    ('pain_ache', 'pattern', 'A', 'stuck', 'Dull, Aching, Squeezing Pain', 'C36, C40, C57',
     '- Black cohosh: tincture 10-25 drops, or 1-2 #00 capsules up to 3x/day (C57)', 120),
    ('pain_cold', 'pattern', 'A', 'stuck', 'Cold, Sluggish, Congested', 'C5, C20, C57, P&P',
     '- Ginger "stirs the pot with heat": circulatory, digestive, and life stagnation (C20)', 130),
    ('pain_nervous', 'pattern', 'A', 'stuck', 'Pain with Tension or Irritability', 'BHC Repro, C20, C57, P&P',
     '- Psychological issues can be fundamental; low tolerance to the sensation of uterine contraction may be learned (BHC Repro)
- Calcium deficiency is linked to more painful cycles: lemon balm is calcium-rich and modulates pain perception (C57)', 140),
    ('pain_secondary', 'pattern', 'A', 'stop', 'One-Sided or Later-Onset Pain', 'BHC Repro',
     '- **Get a diagnosis:** this points to secondary dysmenorrhea from a pelvic lesion (BHC Repro)
- Formula: black haw, wild yam, black cohosh, 1 part each; 5 ml 3x/day. Wild yam makes the antispasmodic action more reliable when a physical problem is present (BHC Repro)
- This supports, but does not replace, treatment of the underlying problem (BHC Repro)', 150),

    -- B. Heavy bleeding
    ('heavy_q', 'question', 'B', 'heat', 'What kind of heavy bleeding?', 'BHC Repro, C46',
     '- Typical flow lasts 5 ± 2 days, about 30 ml, heaviest on day 2 (BHC Repro)
- Take dong quai out of any formula when bleeding is heavy; shift that dose to white peony (C46)', 200),
    ('heavy_acute', 'pattern', 'B', 'heat', 'Very Heavy Right Now', 'C1, C20, C48, C57, C61, HH W3, P&P',
     '- Shepherd''s purse is an acute remedy, not a tonic: so effective it can clot up the uterus, so reserve it for very heavy bleeding (C48, C61)
- Watch for anemia with ongoing heavy loss (BHC Repro)', 210),
    ('heavy_cycles', 'pattern', 'B', 'heat', 'Heavy Every Cycle', 'C20, C27, C46, C57, P&P',
     '- Yarrow with nettle and raspberry leaf for the 2 weeks before menses nourishes the uterine structures first; it takes a few cycles (C20)
- Raspberry leaf helps more when taken all cycle long than acutely (C27)
- Vitex confirms ovulation; 30-60 drops once in the morning (C57)', 220),
    ('heavy_teen', 'pattern', 'B', 'heat', 'Heavy Periods in a Teen', 'C57',
     '- Raspberry leaf with nettle for heavy bleeding in teens (C57)', 230),

    -- C. Missing, late, or scanty
    ('absent_q', 'question', 'C', 'cold', 'Missing, late, or scanty: what is the picture?', 'BHC Repro',
     '- Treatment starts with tonic support for the reproductive system; add actions for the rest of the picture: nervines for stress, antispasmodics for cramps (BHC Repro)
- **Rule out pregnancy before using emmenagogues** (see Safety)', 300),
    ('absent_cold', 'pattern', 'C', 'cold', 'Cold, Atonic, Scanty', 'C46, C57, P&P',
     '- Cinnamon: standard infusion, or tincture 20-50 drops up to 4x/day (C57)
- Dong quai is specifically indicated for light or scant menses (C46)', 310),
    ('absent_stress', 'pattern', 'C', 'cold', 'Missing with Stress', 'BHC Repro, P&P',
     '- Formula: black cohosh 2, vervain 2, chasteberry 1; 2.5 ml 3x/day until the period starts (BHC Repro)', 320),
    ('absent_hormonal', 'pattern', 'C', 'cold', 'Missing with Hormonal Imbalance', 'BHC Repro, C22, C57, C65, C71',
     '- Formula: blue cohosh 2, mugwort 2, chasteberry 1; 2 ml 3x/day until the period starts (BHC Repro)
- Bi-phasic cycle: dong quai for 2 weeks, then vitex for 2 weeks (C57, C65)', 330),
    ('absent_nudge', 'pattern', 'C', 'cold', 'Flow Is on Its Way: a Gentle Nudge', 'C1, C3, C5, BHC Repro',
     '- Yarrow stimulates menstruation if it is already on the way (C1)
- Mugwort promotes menstruation by slightly irritating the uterine lining; **severely contraindicated in pregnancy** (C3)', 340),
    ('absent_puberty', 'pattern', 'C', 'cold', 'Establishing Cycles at Puberty', 'C57, P&P', NULL, 350),

    -- D. Cycle length
    ('cycle_q', 'question', 'D', 'rhythm', 'How is the cycle off?', 'BHC Repro',
     '- Normal: 28 ± 3 days for most women, with a range of 18 to 40; once established, it varies by no more than 5 days (BHC Repro)', 400),
    ('cycle_short', 'pattern', 'D', 'rhythm', 'Short Cycles (under 24 days)', 'C20, C36',
     '- Your notes take two angles: treat it as reproductive excess and cool the system (C36), or give follicular support with dong quai (C20)', 410),
    ('cycle_long', 'pattern', 'D', 'rhythm', 'Long Cycles or Fewer Per Year', 'C20, C25',
     '- Vitex gives luteal support when cycles run long or become fewer per year, a PCOS pattern (C20)
- "Vitex will give life to that luteal phase as long as the body has capacity for it" (C25)
- Tincture is preferred over tea because of the intense flavor (C20)', 420),
    ('repro_deficiency', 'pattern', 'D', 'rhythm', 'Underactive Reproductive Function', 'C36',
     '- Three kinds of support: anabolic stimulants, herbs that stimulate the HPA axis, and circulatory stimulants (C36)', 430),

    -- E. PMS
    ('pms_q', 'question', 'E', 'empty_heat', 'What dominates before the period?', 'BHC Repro',
     '- PMS symptoms come and go with the cycle: there is always a symptom-free window just after menses begins or ends (BHC Repro)
- Estrogen is a CNS stimulant; progesterone is a CNS depressant (BHC Repro)
- "Always treat the human being, not the theory about the condition" (BHC Repro)', 500),
    ('pms_nervous', 'pattern', 'E', 'empty_heat', 'Irritability, Tension, Anxiety', 'BHC Repro, C17, C20, C57, P&P',
     '- Formula for acute symptoms: skullcap 2, valerian 1, dandelion leaf 1; 5 ml as needed, increasing until relief (BHC Repro)
- **Severe premenstrual mood changes need attention:** suicide and violence peak in the premenstrual period (BHC Repro)', 510),
    ('pms_liver', 'pattern', 'E', 'empty_heat', 'Frustration and Feeling Stuck', 'C20, C46, C61, C68',
     '- Liver Qi stagnation: depression, frustration, pain in the sides, PMS, trouble making decisions, hormonal dysregulation (C46)
- When reproductive symptoms stack up, focus on the liver first: it makes and clears hormones (C20)', 520),
    ('pms_cramps', 'pattern', 'E', 'empty_heat', 'Cramps and Muscle Pain', 'C36', NULL, 530),
    ('pms_fluid', 'pattern', 'E', 'empty_heat', 'Bloating and Water Retention', 'BHC Repro, C26',
     '- Diuretics are among the actions indicated for PMS (BHC Repro)
- Estrogen, aldosterone, and cortisol encourage the kidneys to hold sodium and water (C26)', 540),
    ('pms_skin', 'pattern', 'E', 'empty_heat', 'Breakouts Before the Period', 'BHC Repro',
     '- Formula: skullcap 2, pasqueflower 1, cleavers 1, dandelion leaf 1; 5 ml as needed, alongside the rebalancing formula (BHC Repro)', 550),
    ('pms_rebalance', 'pattern', 'E', 'empty_heat', 'Rebalance Over Several Cycles', 'BHC Repro, C71',
     '- Formula: chasteberry 2, black cohosh 1; 5 ml once a day throughout the cycle, with a symptom formula as needed (BHC Repro)
- Vitex may take 6 months to a year to work; it may interact with dopamine antagonists (C71)', 560),

    -- F. Diagnosed conditions
    ('condition_q', 'question', 'F', 'damp', 'Which diagnosis?', NULL, NULL, 600),
    ('endometriosis', 'pattern', 'F', 'damp', 'Endometriosis', 'BHC Repro, C23, C57, C65, C68',
     '- No traditional specifics exist for endometriosis (BHC Repro)
- Formula: chasteberry 2, black cohosh 1, wild yam 1, skullcap 1; 5 ml 3x/day (BHC Repro)
- Turmeric replaces cinnamon here to cool the inflammation (C57)
- **Avoid estrogenic herbs:** hops and red clover (C65, C68)', 610),
    ('fibroids', 'pattern', 'F', 'damp', 'Uterine Fibroids', 'BHC Repro, C20, C57, C61, P&P',
     '- Fibroids can make periods painful and heavy, possibly leading to anemia (BHC Repro)
- Formula: blue cohosh 2, periwinkle 2, chasteberry 1, black cohosh 1, wild yam 1, cleavers 1; 2.5 ml 3x/day. Make it stronger with more antispasmodic or astringent herbs (BHC Repro)
- **Avoid dong quai:** a tissue builder that can aggravate heavy bleeding; black cohosh is the alternative (C61)
- Red clover: C57 lists it as helpful (blood mover for stasis), but C65 says to avoid its phytoestrogens with fibroids. Your notes conflict here', 620),
    ('pcos_q', 'question', 'F', 'damp', 'Which part of the PCOS picture leads?', 'C20, C71',
     '- PCOS formula: Oregon grape 30 ml, licorice 10 ml, white peony 30 ml, cinnamon 20 ml, gotu kola 30 ml; 4 ml 2x/day (C71)
- Support the liver early with milk thistle (C71)
- 4-week protocol: dong quai in the follicular stage, then vitex (C71)
- For blood sugar and insulin in more depth, see the [[endocrine-herb-selection#sugar_q|Endocrine flowchart]]', 630),
    ('pcos_androgen', 'pattern', 'F', 'damp', 'PCOS: High Androgens', 'C22, C65, C71',
     '- Signs: facial hair, hormone-related hair loss, elevated testosterone (C71)', 640),
    ('pcos_sugar', 'pattern', 'F', 'damp', 'PCOS: Blood Sugar and Insulin', 'C57, C71, C73',
     '- Inositol-rich tea: astragalus, licorice, red clover, alfalfa, kudzu (C71)
- Bitter melon is an abortifacient and emmenagogue; monitor blood sugar closely (C73)', 650),
    ('pcos_ovulation', 'pattern', 'F', 'damp', 'PCOS: Ovulation and Prolactin', 'C22, C65, C71', NULL, 660),
    ('pcos_inflammation', 'pattern', 'F', 'damp', 'PCOS: Inflammation, Gut, and Pain', 'C71',
     '- Flax seed: 1-2 tablespoons daily, for short-chain fatty acids and fiber (C71)', 670)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),

    ('complaint', 'pain_q', 'Painful periods', 'Cramping or pain with menses', 'solid', 1),
    ('complaint', 'heavy_q', 'Heavy bleeding', 'Flow too heavy or too long', 'solid', 2),
    ('complaint', 'absent_q', 'Missing, late, or scanty', 'Period absent, delayed, or very light', 'solid', 3),
    ('complaint', 'cycle_q', 'Cycle length is off', 'Cycles too short, too long, or underactive', 'solid', 4),
    ('complaint', 'pms_q', 'Symptoms before the period', 'Cyclic symptoms that clear after menses starts', 'solid', 5),
    ('complaint', 'condition_q', 'A diagnosed condition', 'Endometriosis, fibroids, or PCOS', 'solid', 6),

    ('pain_q', 'pain_spasm', 'Spasmodic cramping', 'Cramping, spasmodic pain over the midline', 'solid', 1),
    ('pain_q', 'pain_ache', 'Dull, aching, squeezing', 'Dull aching muscular pain; tight squeezing cramps', 'solid', 2),
    ('pain_q', 'pain_cold', 'Cold, sluggish', 'Cold, congested, sluggish; scanty or delayed flow', 'solid', 3),
    ('pain_q', 'pain_nervous', 'With tension or irritability', 'Pain with anxiety, irritability, heat, or anger', 'solid', 4),
    ('pain_q', 'pain_secondary', 'One-sided or later onset', 'Lateralized pain, starting later in life', 'solid', 5),

    ('heavy_q', 'heavy_acute', 'Very heavy right now', 'Acute, very heavy bleeding', 'solid', 1),
    ('heavy_q', 'heavy_cycles', 'Heavy every cycle', 'Ongoing heavy periods, cycle after cycle', 'solid', 2),
    ('heavy_q', 'heavy_teen', 'A teen with heavy periods', NULL, 'solid', 3),
    ('heavy_q', 'fibroids', 'Heavy with fibroids', 'Known or suspected fibroids', 'solid', 4),

    ('absent_q', 'absent_cold', 'Cold, atonic, scanty', 'Cold, pale, sluggish; scanty and delayed', 'solid', 1),
    ('absent_q', 'absent_stress', 'With stress', 'Period stopped during stress', 'solid', 2),
    ('absent_q', 'absent_hormonal', 'Hormonal imbalance', 'Irregular ovulation or hormone signs', 'solid', 3),
    ('absent_q', 'absent_nudge', 'Late, but on its way', 'Signs the period is coming but slow to start', 'solid', 4),
    ('absent_q', 'absent_puberty', 'Establishing cycles at puberty', NULL, 'solid', 5),

    ('cycle_q', 'cycle_short', 'Short cycles (under 24 days)', 'Reproductive excess picture', 'solid', 1),
    ('cycle_q', 'cycle_long', 'Long cycles, fewer per year', 'Long or infrequent cycles', 'solid', 2),
    ('cycle_q', 'repro_deficiency', 'Underactive, deficient', 'Reproductive deficiency picture', 'solid', 3),

    ('pms_q', 'pms_nervous', 'Irritability, tension, anxiety', NULL, 'solid', 1),
    ('pms_q', 'pms_liver', 'Frustration, feeling stuck', 'Frustration, low mood, side pain, indecision', 'solid', 2),
    ('pms_q', 'pms_cramps', 'Cramps and muscle pain', 'Tight squeezing cramps, muscle pain, insomnia', 'solid', 3),
    ('pms_q', 'pms_fluid', 'Bloating, water retention', NULL, 'solid', 4),
    ('pms_q', 'pms_skin', 'Breakouts', 'Skin flares before the period', 'solid', 5),
    ('pms_q', 'pms_rebalance', 'Same every cycle: rebalance', 'Long-term hormonal support', 'solid', 6),

    ('condition_q', 'endometriosis', 'Endometriosis', NULL, 'solid', 1),
    ('condition_q', 'fibroids', 'Uterine fibroids', NULL, 'solid', 2),
    ('condition_q', 'pcos_q', 'PCOS / PMOS', NULL, 'solid', 3),

    ('pcos_q', 'pcos_androgen', 'High androgens', 'Facial hair, hair loss, elevated testosterone', 'solid', 1),
    ('pcos_q', 'pcos_sugar', 'Blood sugar and insulin', 'Insulin resistance, blood sugar, lipids', 'solid', 2),
    ('pcos_q', 'pcos_ovulation', 'Ovulation and prolactin', 'Anovulation, elevated prolactin, short luteal phase', 'solid', 3),
    ('pcos_q', 'pcos_inflammation', 'Inflammation, gut, pain', 'Body pain, inflammation, gut health', 'solid', 4),

    -- Cross-links
    ('pain_secondary', 'endometriosis', 'Endometriosis', NULL, 'dashed', 1),
    ('pain_secondary', 'fibroids', 'Fibroids', NULL, 'dashed', 2),
    ('cycle_long', 'pcos_q', 'PCOS pattern', NULL, 'dashed', 1),
    ('pms_cramps', 'pain_spasm', 'See Spasmodic Cramping', NULL, 'dashed', 1),
    ('pms_rebalance', 'cycle_long', 'Luteal support', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('pain_spasm', 'Viburnum opulus', NULL::text, 'Smooth muscle antispasmodic for spasmodic dysmenorrhea (C57)'::text, 1),
    ('pain_spasm', 'Viburnum prunifolium', NULL, 'Smooth muscle relaxant for painful cycles (C22)', 2),
    ('pain_spasm', 'Dioscorea villosa', NULL, 'Dysmenorrhea, uterine pains (P&P)', 3),
    ('pain_spasm', 'Leonurus cardiaca', NULL, 'Sedative for spasmodic dysmenorrhea; 30-60 drops up to 4x/day (C57)', 4),
    ('pain_spasm', 'Scutellaria lateriflora', NULL, 'In the dysmenorrhea formula (BHC Repro)', 5),
    ('pain_spasm', 'Eschscholzia californica', NULL, 'Menstrual cramps; smooth and skeletal muscle (C40)', 6),
    ('pain_spasm', 'Matricaria recutita', NULL, 'Spasmodic dysmenorrhea with premenstrual irritability (P&P)', 7),
    ('pain_spasm', 'Garrya fremontii', NULL, 'Smooth muscle spasm, vaginal cramps (C1)', 8),

    ('pain_ache', 'Actaea racemosa', NULL, 'Dull, aching muscular pain; severe dysmenorrhea; tight squeezing cramps (C36, C40, C57)', 1),
    ('pain_ache', 'Piper methysticum', NULL, 'Antispasmodic for muscle cramps (C40)', 2),

    ('pain_cold', 'Zingiber officinale', NULL, 'Warming; eases cramps and stimulates delayed menses (C5, C20)', 1),
    ('pain_cold', 'Cinnamomum spp.', NULL, 'Warms circulation in the uterus (C20)', 2),
    ('pain_cold', 'Viburnum opulus', NULL, 'Uterine pain in a cold, atonic picture (C57)', 3),
    ('pain_cold', 'Actaea racemosa', NULL, 'Atonic uterus, dysmenorrhea (P&P)', 4),
    ('pain_cold', 'Juniperus communis', NULL, 'Dysmenorrhea from sluggish conditions (P&P)', 5),

    ('pain_nervous', 'Leonurus cardiaca', NULL, 'Menstrual cycle with heat, anger, inflammation; "big bear hug" (C20)', 1),
    ('pain_nervous', 'Matricaria recutita', NULL, 'Premenstrual irritability and spasmodic dysmenorrhea (P&P)', 2),
    ('pain_nervous', 'Avena sativa', 'milky oats', 'Irritation and depression with dysmenorrhea (P&P)', 3),
    ('pain_nervous', 'Melissa officinalis', NULL, 'Calcium-rich; modulates pain perception (C57)', 4),
    ('pain_nervous', 'Scutellaria lateriflora', NULL, 'Specific remedy for dysmenorrhea (BHC Repro)', 5),
    ('pain_nervous', 'Pulsatilla vulgaris', NULL, 'Vasomotor instability, dysmenorrhea (P&P)', 6),

    ('pain_secondary', 'Viburnum prunifolium', NULL, 'In the pelvic lesion formula (BHC Repro)', 1),
    ('pain_secondary', 'Dioscorea villosa', NULL, 'More reliable antispasmodic when a physical problem is present (BHC Repro)', 2),
    ('pain_secondary', 'Actaea racemosa', NULL, 'In the pelvic lesion formula (BHC Repro)', 3),

    ('heavy_acute', 'Capsella bursa-pastoris', NULL, 'Very heavy bleeding only; can clot the uterus (C48, C61)', 1),
    ('heavy_acute', 'Achillea millefolium', NULL, 'Hemostatic, styptic; tincture 10-40 drops, infusion 2-4 oz (C1, C57)', 2),
    ('heavy_acute', 'Geranium maculatum', NULL, 'Menorrhagia, metrorrhagia (P&P)', 3),
    ('heavy_acute', 'Radix Pseudoginseng', NULL, 'Moves blood and also stops heavy menstrual bleeding (HH W3)', 4),
    ('heavy_acute', 'Cinnamomum spp.', NULL, 'Hemostatic for heavy bleeding (C20, C48)', 5),

    ('heavy_cycles', 'Urtica dioica', 'leaf', 'Reduces flow and nourishes; hemostatic; iron (C20, C57)', 1),
    ('heavy_cycles', 'Rubus idaeus', 'leaf', 'Tonic astringent; best taken all cycle long (C20, C27)', 2),
    ('heavy_cycles', 'Achillea millefolium', NULL, 'Hemostatic; pair with nettle (C57)', 3),
    ('heavy_cycles', 'Vitex agnus-castus', NULL, 'Hormone regulator for menorrhagia; confirms ovulation (C57)', 4),
    ('heavy_cycles', 'Paeonia lactiflora', 'root', 'Takes over the dong quai dose when bleeding is heavy (C46)', 5),
    ('heavy_cycles', 'Cinnamomum spp.', NULL, 'Tonifying, astringent, hemostatic (C20)', 6),
    ('heavy_cycles', 'Mitchella repens', NULL, 'Uterine bleeding from weakness (P&P)', 7),

    ('heavy_teen', 'Rubus idaeus', 'leaf', 'With nettle for heavy bleeding in teens (C57)', 1),
    ('heavy_teen', 'Urtica dioica', 'leaf', 'Infusion and food; hemostatic (C57)', 2),
    ('heavy_teen', 'Melissa officinalis', NULL, 'Menarche support (C57)', 3),

    ('absent_cold', 'Zingiber officinale', NULL, 'Warming for cold atonic amenorrhea; fresh or dry (C57)', 1),
    ('absent_cold', 'Cinnamomum spp.', NULL, 'Pelvic circulation and uterine tone (C57)', 2),
    ('absent_cold', 'Viburnum opulus', NULL, 'Menses scanty and delayed; cold atonic condition (C57, P&P)', 3),
    ('absent_cold', 'Viburnum prunifolium', NULL, 'Atonic, passive amenorrhea (P&P)', 4),
    ('absent_cold', 'Angelica sinensis', NULL, 'Light or scant menses; follicular support (C22, C46)', 5),
    ('absent_cold', 'Juniperus communis', NULL, 'Atonic amenorrhea (P&P)', 6),

    ('absent_stress', 'Verbena officinalis', NULL, 'Amenorrhea and difficult menstruation (P&P); in the stress formula (BHC Repro)', 1),
    ('absent_stress', 'Actaea racemosa', NULL, 'In the stress formula (BHC Repro)', 2),
    ('absent_stress', 'Vitex agnus-castus', NULL, 'In the stress formula (BHC Repro)', 3),
    ('absent_stress', 'Leonurus cardiaca', NULL, 'Congestive amenorrhea, premenstrual tension (P&P)', 4),

    ('absent_hormonal', 'Vitex agnus-castus', NULL, 'Hormone regulation; establishes a bi-phasic cycle; 30-60 drops each morning (C57)', 1),
    ('absent_hormonal', 'Angelica sinensis', NULL, 'First 2 weeks of the bi-phasic cycle (C57, C65)', 2),
    ('absent_hormonal', 'Caulophyllum thalictroides', NULL, 'In the hormonal imbalance formula (BHC Repro)', 3),
    ('absent_hormonal', 'Artemisia vulgaris', NULL, 'In the hormonal imbalance formula; not in pregnancy (BHC Repro, C3)', 4),
    ('absent_hormonal', 'Glycyrrhiza glabra', NULL, 'Can restore menses (C22, C71)', 5),
    ('absent_hormonal', 'Rubus idaeus', 'leaf', 'Tones while nourishing (C57)', 6),

    ('absent_nudge', 'Achillea millefolium', NULL, 'Stimulates menstruation if already on the way (C1)', 1),
    ('absent_nudge', 'Artemisia vulgaris', NULL, 'Emmenagogue; severely contraindicated in pregnancy (C1, C3)', 2),
    ('absent_nudge', 'Zingiber officinale', NULL, 'Stimulates delayed menstruation (C5)', 3),

    ('absent_puberty', 'Turnera diffusa', NULL, 'To establish normal menstruation at puberty (P&P)', 1),
    ('absent_puberty', 'Melissa officinalis', NULL, 'Menarche support (C57)', 2),
    ('absent_puberty', 'Urtica dioica', 'leaf', 'Supports the menstrual cycle; nourishing (C57)', 3),
    ('absent_puberty', 'Rubus idaeus', 'leaf', 'Uterine tonic; alone or with nettle (C57)', 4),

    ('cycle_short', 'Dioscorea villosa', NULL, 'Cools reproductive excess (C36)', 1),
    ('cycle_short', 'Viburnum prunifolium', NULL, 'Cools reproductive excess (C36)', 2),
    ('cycle_short', 'Viburnum opulus', NULL, 'Cools reproductive excess (C36)', 3),
    ('cycle_short', 'Nuphar lutea', NULL, 'Cools reproductive excess (C36)', 4),
    ('cycle_short', 'Trillium spp.', NULL, 'Cools reproductive excess (C36)', 5),
    ('cycle_short', 'Vitex agnus-castus', NULL, 'Anabolic cooler (C36)', 6),
    ('cycle_short', 'Angelica sinensis', NULL, 'Follicular support when cycles are short (C20)', 7),

    ('cycle_long', 'Vitex agnus-castus', NULL, 'Luteal support for long or infrequent cycles (C20, C25)', 1),

    ('repro_deficiency', 'Angelica sinensis', NULL, 'Anabolic stimulant (C36)', 1),
    ('repro_deficiency', 'Caulophyllum thalictroides', NULL, 'Anabolic stimulant (C36)', 2),
    ('repro_deficiency', 'Glycyrrhiza glabra', NULL, 'Anabolic stimulant (C36)', 3),
    ('repro_deficiency', 'Paeonia lactiflora', 'root', 'Anabolic stimulant (C36)', 4),
    ('repro_deficiency', 'Panax ginseng', NULL, 'Anabolic stimulant (C36)', 5),
    ('repro_deficiency', 'Vitex agnus-castus', NULL, 'Stimulates the HPA axis (C36)', 6),
    ('repro_deficiency', 'Turnera diffusa', NULL, 'Stimulates the HPA axis (C36)', 7),
    ('repro_deficiency', 'Leonurus cardiaca', NULL, 'Stimulates the HPA axis (C36)', 8),
    ('repro_deficiency', 'Pulsatilla vulgaris', NULL, 'Stimulates the HPA axis (C36)', 9),
    ('repro_deficiency', 'Asarum canadense', NULL, 'Circulatory stimulant (C36)', 10),
    ('repro_deficiency', 'Fouquieria splendens', NULL, 'Circulatory stimulant (C36)', 11),
    ('repro_deficiency', 'Actaea racemosa', NULL, 'Circulatory stimulant (C36)', 12),
    ('repro_deficiency', 'Phytolacca americana', NULL, 'Circulatory stimulant; "little poke" only (C36)', 13),

    ('pms_nervous', 'Scutellaria lateriflora', NULL, 'Closest thing to a specific for short-term symptom relief (BHC Repro)', 1),
    ('pms_nervous', 'Leonurus cardiaca', NULL, 'Premenstrual tension; heat and anger (C20, P&P)', 2),
    ('pms_nervous', 'Matricaria recutita', NULL, 'Premenstrual irritability (P&P)', 3),
    ('pms_nervous', 'Verbena hastata', NULL, 'PMS anxiety, with milky oats (C17)', 4),
    ('pms_nervous', 'Avena sativa', 'milky oats', 'PMS anxiety, with blue vervain (C17)', 5),
    ('pms_nervous', 'Melissa officinalis', NULL, 'Restlessness, insomnia, PMS (C57)', 6),
    ('pms_nervous', 'Valeriana officinalis', NULL, 'In the acute PMS formula (BHC Repro)', 7),

    ('pms_liver', 'Bupleurum falcatum', NULL, 'Primary herb for Liver Qi stagnation (C46)', 1),
    ('pms_liver', 'Taraxacum officinale', 'root', 'Liver first: it makes and clears hormones (C20)', 2),
    ('pms_liver', 'Silybum marianum', 'seed', 'Helps hormones be processed and eliminated (C61)', 3),
    ('pms_liver', 'Melissa officinalis', NULL, 'Liver connection; feeling stuck, decision-making (C68)', 4),

    ('pms_cramps', 'Actaea racemosa', NULL, 'PMS with tight squeezing cramps, muscle pain, insomnia (C36)', 1),

    ('pms_fluid', 'Taraxacum officinale', 'leaf', 'In the acute PMS formula (BHC Repro)', 1),
    ('pms_fluid', 'Taraxacum officinale', 'root', 'Balances sodium with potassium when hormones drive retention (C26)', 2),

    ('pms_skin', 'Scutellaria lateriflora', NULL, 'In the skin formula (BHC Repro)', 1),
    ('pms_skin', 'Pulsatilla vulgaris', NULL, 'In the skin formula (BHC Repro)', 2),
    ('pms_skin', 'Galium aparine', NULL, 'In the skin formula (BHC Repro)', 3),
    ('pms_skin', 'Taraxacum officinale', 'leaf', 'In the skin formula (BHC Repro)', 4),

    ('pms_rebalance', 'Vitex agnus-castus', NULL, 'A longer-term, hormonally focused specific (BHC Repro)', 1),
    ('pms_rebalance', 'Actaea racemosa', NULL, 'In the rebalancing formula (BHC Repro)', 2),

    ('endometriosis', 'Vitex agnus-castus', NULL, 'Most appropriate for the underlying processes (BHC Repro)', 1),
    ('endometriosis', 'Dioscorea villosa', NULL, 'Almost specific for the pain, though not very strong (BHC Repro)', 2),
    ('endometriosis', 'Viburnum opulus', NULL, 'Pain relief (C57)', 3),
    ('endometriosis', 'Piscidia spp.', 'Root bark', 'Pain relief (C57)', 4),
    ('endometriosis', 'Harpagophytum procumbens', NULL, 'Anti-inflammatory pain relief (C57)', 5),
    ('endometriosis', 'Zingiber officinale', NULL, 'Pain relief (C57)', 6),
    ('endometriosis', 'Curcuma longa', NULL, 'Cooling anti-inflammatory; replaces cinnamon (C23, C57)', 7),
    ('endometriosis', 'Centella asiatica', 'aerial parts', 'Scar tissue and extracellular matrix support (C57)', 8),
    ('endometriosis', 'Arctium lappa', NULL, 'Cooling herb indicated for endometriosis (C23)', 9),

    ('fibroids', 'Vitex agnus-castus', NULL, 'Estrogen balance (C57)', 1),
    ('fibroids', 'Actaea racemosa', NULL, 'Helpful for fibroids; the alternative to dong quai (C57, C61)', 2),
    ('fibroids', 'Paeonia lactiflora', 'root', 'With turmeric for fibroid treatment (C57, C61)', 3),
    ('fibroids', 'Curcuma longa', NULL, 'With white peony for fibroid treatment (C61)', 4),
    ('fibroids', 'Rubus idaeus', 'leaf', 'For fibroids causing heavy bleeding (C20)', 5),
    ('fibroids', 'Achillea millefolium', NULL, 'Reduces blood flow (C57)', 6),
    ('fibroids', 'Cinnamomum spp.', NULL, 'Helpful for fibroids (C57)', 7),
    ('fibroids', 'Glycyrrhiza glabra', NULL, 'Estrogen modulation (C57)', 8),
    ('fibroids', 'Melissa officinalis', NULL, 'Rosmarinic acid for methylation and estrogen metabolism (C57)', 9),
    ('fibroids', 'Rosmarinus officinalis', NULL, 'Rosmarinic acid for methylation and estrogen metabolism (C57)', 10),
    ('fibroids', 'Ocimum sanctum', NULL, 'Rosmarinic acid for methylation and estrogen metabolism (C57)', 11),
    ('fibroids', 'Iris versicolor', NULL, 'Uterine fibroids (P&P)', 12),

    ('pcos_androgen', 'Mentha spicata', 'Aerial parts', 'Daily infusion for 30 days lowers testosterone and reduces facial hair (C71)', 1),
    ('pcos_androgen', 'Serenoa repens', NULL, 'Elevated testosterone (C22, C65)', 2),
    ('pcos_androgen', 'Urtica dioica', 'leaf', 'Reduces elevated testosterone; food, vinegar, or tea (C22, C65)', 3),
    ('pcos_androgen', 'Ganoderma lucidum', 'mushroom', 'Reduces 5-alpha-reductase; hormone-related hair loss (C71)', 4),
    ('pcos_androgen', 'Glycyrrhiza glabra', NULL, 'With white peony, normalizes testosterone (C71)', 5),
    ('pcos_androgen', 'Paeonia lactiflora', 'root', 'With licorice, normalizes testosterone (C71)', 6),

    ('pcos_sugar', 'Cinnamomum spp.', NULL, 'Hypoglycemic, hypolipidemic (C71, C73)', 1),
    ('pcos_sugar', 'Mahonia aquifolium', 'root', 'Berberine: lowers blood sugar and lipids (C71)', 2),
    ('pcos_sugar', 'Glycyrrhiza glabra', NULL, 'Reduces insulin resistance (C71)', 3),
    ('pcos_sugar', 'Ocimum sanctum', NULL, 'Adaptogen; improves blood sugar (C71)', 4),
    ('pcos_sugar', 'Trigonella foenum-graecum', NULL, 'Blood sugar regulation (C57)', 5),
    ('pcos_sugar', 'Momordica charantia', NULL, 'Blood sugar regulation; abortifacient (C57, C73)', 6),

    ('pcos_ovulation', 'Vitex agnus-castus', NULL, 'Lowers prolactin, lengthens the luteal phase, raises progesterone (C71)', 1),
    ('pcos_ovulation', 'Grifola frondosa', 'fruiting body', 'Indicated to induce ovulation (C71)', 2),
    ('pcos_ovulation', 'Salvia officinalis', NULL, 'Suppresses prolactin (C22, C65)', 3),
    ('pcos_ovulation', 'Angelica sinensis', NULL, 'Follicular stage of the 4-week protocol (C71)', 4),
    ('pcos_ovulation', 'Urtica dioica', 'leaf', 'Suspected anovulatory issues (C65)', 5),
    ('pcos_ovulation', 'Glycyrrhiza glabra', NULL, 'Reduces prolactin; restores menses (C65)', 6),

    ('pcos_inflammation', 'Curcuma longa', NULL, 'Reduces inflammation, with ginger (C71)', 1),
    ('pcos_inflammation', 'Zingiber officinale', NULL, 'Reduces inflammation, with turmeric (C71)', 2),
    ('pcos_inflammation', 'Hypericum perforatum', NULL, 'Nerve pain; check drug interactions (C71)', 3),
    ('pcos_inflammation', 'Filipendula ulmaria', NULL, 'General body pain (C71)', 4),
    ('pcos_inflammation', 'Actaea racemosa', NULL, 'Pain (C71)', 5),
    ('pcos_inflammation', 'Silybum marianum', 'seed', 'Liver function, a key step (C71)', 6),
    ('pcos_inflammation', 'Arctium lappa', NULL, 'Pre- and probiotic gut support (C71)', 7),
    ('pcos_inflammation', 'Linum usitatissimum', NULL, '1-2 tablespoons daily (C71)', 8)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Look at the liver when symptoms stack up',
   'The liver produces hormones and metabolizes and clears the excess, so when reproductive symptoms pile up, focus on the liver first (C20). Milk thistle helps hormones be processed and eliminated (C61, C65).', 20),

  (v_fc, 'safety', 'danger', 'Get it checked first',
   '- **Pain that is one-sided or starts later in life** points to secondary dysmenorrhea from a pelvic lesion: get a diagnosis; herbs support but don''t replace treatment (BHC Repro)
- **Endometriosis** is hard to diagnose; a conclusive diagnosis often needs laparoscopy, and severe cases may need surgery (BHC Repro)
- **Heavy bleeding** from fibroids can lead to anemia (BHC Repro)
- **Severe premenstrual mood changes:** suicide and violence peak in the premenstrual period; take them seriously (BHC Repro)
- **A missed period:** make sure pregnancy isn''t the reason before using emmenagogues. Mugwort is severely contraindicated in pregnancy (C3); cotton root is an abortifacient (herb profile); bitter melon is an abortifacient (C73)', 10),
  (v_fc, 'safety', 'warning', 'Herb cautions',
   '- **Dong quai:** avoid with heavy bleeding, fibroids, blood thinners, and pregnancy; it is a tissue builder (C46, C61, C68)
- **Hops and red clover** are estrogenic: avoid in endometriosis, fibroids, endometrial hyperplasia, and estrogen-responsive cancers (C65, C68)
- **Raspberry leaf:** avoid in the first trimester and in miscarriage-prone patients, since its astringency can tighten the uterus (C22, C65)
- **Shepherd''s purse:** acute, very heavy bleeding only; it can clot up the uterus (C48, C61)
- **Vitex:** may interact with dopamine antagonists (C71)
- **Licorice:** whole licorice is out with hypertension (HH W4)
- **St. John''s wort:** check drug interactions on its herb page', 20),

  (v_fc, 'A', 'note', 'What lowers the pain threshold',
   '- Constitutional factors that worsen period pain: anemia, obesity, chronic illness, overwork, stress, diabetes, and poor nutrition (BHC Repro)
- Calcium deficiency is linked to more painful cycles (C57)', 10),

  (v_fc, 'B', 'note', 'Choosing a bleeding herb',
   '- Acute remedies (shepherd''s purse) are for heavy bleeding right now; tonics (nettle, raspberry leaf, yarrow) rebuild over several cycles (C20, C48)
- Tienchi and cinnamon both move blood and stop bleeding: a two-way action (HH W3)', 10),

  (v_fc, 'D', 'note', 'The bi-phasic cycle protocol',
   '- Dong quai in the follicular phase (first 2 weeks) to build and stimulate circulation, then vitex in the luteal phase (weeks 3-4) (C20, C57, C65, C71)
- Vitex: 30-60 drops once in the morning (C57); a dopamine agonist working through the pituitary, not on the uterus directly (C61, C65)
- Vitex may take 6 months to a year to work (C71)', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'herbs-at-a-glance', 'Key Herbs at a Glance', 'Lookup',
   'Energetics are from each herb''s profile in the app. Tap a pattern to jump there.',
   NULL,
   '{"columns": ["Herb", "Energetics", "Best for"], "rows": [
     {"cells": ["Vitex (chasteberry)", "neutral, drying, toning", "Hormone regulation; luteal support; PMS long term; endometriosis; PCOS"], "node_keys": ["pms_rebalance", "cycle_long", "absent_hormonal", "endometriosis", "pcos_ovulation"]},
     {"cells": ["Cramp bark", "neutral, relaxing", "Spasmodic cramps; cold atonic pain; endometriosis pain"], "node_keys": ["pain_spasm", "pain_cold", "endometriosis"]},
     {"cells": ["Black haw", "neutral, relaxing", "Spasmodic cramps; choose it if blood pressure is high"], "node_keys": ["pain_spasm", "pain_secondary"]},
     {"cells": ["Black cohosh", "cooling, drying, relaxing", "Dull aching or squeezing pain; PMS cramps; fibroids"], "node_keys": ["pain_ache", "pms_cramps", "fibroids"]},
     {"cells": ["Wild yam", "warming, relaxing", "Uterine pain; endometriosis pain; short cycles"], "node_keys": ["pain_spasm", "endometriosis", "cycle_short"]},
     {"cells": ["Motherwort", "cooling, drying, relaxing", "Pain or PMS with heat, anger, tension"], "node_keys": ["pain_nervous", "pms_nervous"]},
     {"cells": ["Skullcap", "cooling, drying, relaxing", "PMS symptom relief; tension with cramps"], "node_keys": ["pms_nervous", "pain_nervous"]},
     {"cells": ["Dong quai", "warming", "Light or scant menses; follicular phase. Not with heavy bleeding or fibroids"], "node_keys": ["absent_cold", "absent_hormonal", "cycle_short"]},
     {"cells": ["Ginger", "warming, drying, relaxing", "Cold, sluggish pain; delayed menses; inflammation"], "node_keys": ["pain_cold", "absent_cold", "pcos_inflammation"]},
     {"cells": ["Cinnamon", "warming, drying, toning", "Uterine tone; heavy bleeding; blood sugar in PCOS"], "node_keys": ["heavy_cycles", "absent_cold", "pcos_sugar"]},
     {"cells": ["Nettle leaf", "neutral, drying, toning", "Heavy bleeding; teens; elevated testosterone"], "node_keys": ["heavy_cycles", "heavy_teen", "pcos_androgen"]},
     {"cells": ["Raspberry leaf", "cooling, drying, toning", "Uterine tonic all cycle; heavy bleeding; fibroids"], "node_keys": ["heavy_cycles", "fibroids", "absent_hormonal"]},
     {"cells": ["Yarrow", "warming, drying, toning", "Hemostatic for heavy flow; nudges a period that is on its way"], "node_keys": ["heavy_acute", "heavy_cycles", "absent_nudge"]},
     {"cells": ["Shepherd''s purse", "cooling, drying, toning", "Acute, very heavy bleeding only"], "node_keys": ["heavy_acute"]},
     {"cells": ["White peony", "neutral", "Heavy bleeding (in place of dong quai); fibroids; PCOS"], "node_keys": ["heavy_cycles", "fibroids", "pcos_androgen"]},
     {"cells": ["Licorice", "cooling, moistening, relaxing", "Restores menses; insulin, testosterone, prolactin in PCOS"], "node_keys": ["absent_hormonal", "pcos_sugar", "pcos_androgen"]},
     {"cells": ["Turmeric", "warming, drying", "Endometriosis; fibroids; PCOS inflammation"], "node_keys": ["endometriosis", "fibroids", "pcos_inflammation"]},
     {"cells": ["Spearmint", "neutral", "Elevated testosterone and facial hair in PCOS"], "node_keys": ["pcos_androgen"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Black haw, skullcap, black cohosh (1 part each)", "Dysmenorrhea; 5 ml as needed", "BHC Repro"], "node_keys": ["pain_spasm"]},
     {"cells": ["Black haw, wild yam, black cohosh (1 part each)", "Dysmenorrhea with pelvic lesions; 5 ml 3x/day", "BHC Repro"], "node_keys": ["pain_secondary"]},
     {"cells": ["Black cohosh 2, vervain 2, chasteberry 1", "Amenorrhea with stress; 2.5 ml 3x/day until the period starts", "BHC Repro"], "node_keys": ["absent_stress"]},
     {"cells": ["Blue cohosh 2, mugwort 2, chasteberry 1", "Amenorrhea with hormonal imbalance; 2 ml 3x/day until the period starts", "BHC Repro"], "node_keys": ["absent_hormonal"]},
     {"cells": ["Skullcap 2, valerian 1, dandelion leaf 1", "Acute PMS; 5 ml as needed", "BHC Repro"], "node_keys": ["pms_nervous"]},
     {"cells": ["Chasteberry 2, black cohosh 1", "Normalize hormones; 5 ml once a day all cycle", "BHC Repro"], "node_keys": ["pms_rebalance"]},
     {"cells": ["Skullcap 2, pasqueflower 1, cleavers 1, dandelion leaf 1", "PMS with skin flares; 5 ml as needed", "BHC Repro"], "node_keys": ["pms_skin"]},
     {"cells": ["Blue cohosh 2, periwinkle 2, chasteberry 1, black cohosh 1, wild yam 1, cleavers 1", "Fibroids; 2.5 ml 3x/day", "BHC Repro"], "node_keys": ["fibroids"]},
     {"cells": ["Chasteberry 2, black cohosh 1, wild yam 1, skullcap 1", "Endometriosis; 5 ml 3x/day", "BHC Repro"], "node_keys": ["endometriosis"]},
     {"cells": ["Oregon grape 30 ml, licorice 10 ml, white peony 30 ml, cinnamon 20 ml, gotu kola 30 ml", "PCOS; 4 ml 2x/day", "C71"], "node_keys": ["pcos_q"]},
     {"cells": ["Inositol tea: astragalus, licorice, red clover, alfalfa, kudzu", "PCOS blood sugar and fertility support", "C71"], "node_keys": ["pcos_sugar"]},
     {"cells": ["\"Temple of Devotion\": bacopa, bitter melon, dong quai, fenugreek, schisandra; tea of hawthorn berry, tulsi, linden", "PCOS", "C57"], "node_keys": ["pcos_q"]},
     {"cells": ["Yarrow, nettle, raspberry leaf", "Heavy bleeding; 2 weeks before menses, over several cycles", "C20"], "node_keys": ["heavy_cycles"]},
     {"cells": ["Blue cohosh, periwinkle, black cohosh", "Traditional uterine tonic and astringent", "C61"], "node_keys": ["fibroids"]},
     {"cells": ["Turmeric and white peony", "Fibroids", "C61"], "node_keys": ["fibroids"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Repro", "BHC Reproductive System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["HH W3, W4", "Herbal Heart Health (Rosalee de la Foret), Weeks 3 and 4"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C3", "BHC Class 3 - Herbal Actions II"]},
     {"cells": ["C5", "BHC Class 5 - Digestion I"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1"]},
     {"cells": ["C22", "BHC Class 22 - Seaview Trail Herb Walk and Repro 2"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C25", "BHC Class 25 - Seaweed and Menopause"]},
     {"cells": ["C26", "BHC Class 26 - Urinary I and Glycerites"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C40", "BHC Class 40 - Musculoskeletal I and II"]},
     {"cells": ["C46", "BHC Class 46 - Digestive System IV and Tongue Diagnosis"]},
     {"cells": ["C48", "BHC Class 48 - Immune System II and Percolation"]},
     {"cells": ["C57", "BHC Class 57 - Repro III"]},
     {"cells": ["C61", "BHC Class 61 - Repro IV Hormonal Matrix"]},
     {"cells": ["C65", "BHC Class 65 - Fertility and Pregnancy"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["C73", "BHC Class 73 - Blood Sugar and Stroke Case Studies"]}
   ]}'::jsonb,
   NULL, 30);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('vitex', 'Vitex agnus-castus', NULL::text),
    ('chasteberry', 'Vitex agnus-castus', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('black haw', 'Viburnum prunifolium', NULL),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('blue cohosh', 'Caulophyllum thalictroides', NULL),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('raspberry leaf', 'Rubus idaeus', 'leaf'),
    ('yarrow', 'Achillea millefolium', NULL),
    ('shepherd''s purse', 'Capsella bursa-pastoris', NULL),
    ('white peony', 'Paeonia lactiflora', 'root'),
    ('peony', 'Paeonia lactiflora', 'root'),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('turmeric', 'Curcuma longa', NULL),
    ('spearmint', 'Mentha spicata', 'Aerial parts'),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('tienchi', 'Radix Pseudoginseng', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('blue vervain', 'Verbena hastata', NULL),
    ('vervain', 'Verbena officinalis', NULL),
    ('pasqueflower', 'Pulsatilla vulgaris', NULL),
    ('cleavers', 'Galium aparine', NULL),
    ('dandelion leaf', 'Taraxacum officinale', 'leaf'),
    ('dandelion root', 'Taraxacum officinale', 'root'),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('bupleurum', 'Bupleurum falcatum', NULL),
    ('periwinkle', 'Vinca major', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('red clover', 'Trifolium pratense', NULL),
    ('alfalfa', 'Medicago sativa', NULL),
    ('kudzu', 'Radix Puerariae', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('bitter melon', 'Momordica charantia', NULL),
    ('cotton root', 'Gossypium herbaceum', 'root bark'),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('flax seed', 'Linum usitatissimum', NULL),
    ('bacopa', 'Bacopa monnieri', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('hawthorn berry', 'Crataegus spp.', 'berry'),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('linden', 'Tilia platyphyllos', NULL),
    ('saw palmetto', 'Serenoa repens', NULL),
    ('maitake', 'Grifola frondosa', 'fruiting body'),
    ('sage', 'Salvia officinalis', NULL),
    ('juniper', 'Juniperus communis', NULL),
    ('damiana', 'Turnera diffusa', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '487: loaded flowchart %', v_slug;
END $$;
