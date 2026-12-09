-- 496: Men's Health Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on male reproductive health (mainly C60 AMAB Health,
--     C38 AMAB Repro II, C36 Constitution I, plus C1, C22, C24, C27, C65, C71)
--   - Disorders: Benign Prostatic Hypertrophy, Prostatitis, Spermatorrhoea
--     (notes, specific remedies, prescriptions)
-- Prostate urinary symptoms are covered in more depth in the Urinary flowchart (491);
-- this chart keeps a short prostate branch and points there.
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'mens-health-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Men''s Health Issues: Herb Selection',
    'Draft synthesized from BHC class notes (AMAB Health, AMAB Repro II, Constitution I)',
    'A draft built from everything the app holds about male reproductive health: class note snippets (mainly AMAB Health and AMAB Repro II) and the prostate and reproductive disorder entries. Tags like (C60) or (BHC Uri) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main concern. Many of the same herbs (nettle root, saw palmetto, the adaptogens) show up in several branches for different reasons, so read the notes on each herb to see why it is there.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Concern"},
      {"key": "A",      "label": "A. Prostate"},
      {"key": "B",      "label": "B. Erections and Libido"},
      {"key": "C",      "label": "C. Hormones"},
      {"key": "D",      "label": "D. Fertility"}
    ]'::jsonb,
    '{
      "stop": "Caution",
      "neutral": "General",
      "damp": "Prostate",
      "heat": "Erections and libido",
      "rhythm": "Hormones",
      "empty_heat": "Fertility"
    }'::jsonb,
    120
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Uri, C60, C24'::text,
     'Read the cautions below, especially for anyone with heart, blood pressure, or urinary retention issues.'::text, 10),
    ('concern', 'question', 'start', 'neutral', 'What is the main concern?', 'C50, C60',
     '- Zinc is the key mineral for reproductive and prostate health, and it is depleted through semen. Food sources: pumpkin seeds, seaweeds, eggs, shellfish, oysters (C60, C50)', 20),

    -- A. Prostate
    ('prostate_q', 'question', 'A', 'damp', 'Enlargement or inflammation?', 'BHC Uri',
     '- Prostate congestion and overgrowth is almost universal in men over 60 (BHC Uri)
- For urinary symptoms (retention, night waking, weak stream), the [[urinary-herb-selection#prostate_q|Urinary flowchart]] goes deeper', 100),
    ('bph', 'pattern', 'A', 'damp', 'Enlarged Prostate (BPH)', 'BHC Uri, C38, C60, P&P',
     '- DHT drives the enlargement; blocking 5-alpha reductase reduces it. Herbs that do this: saw palmetto, green tea, nettle root (super gentle), turmeric, reishi, Panax ginseng (BHC Uri, C60)
- Nettle root: 1-3 ml 3x/day; at least 6 months for prevention. The leaf and seed can be used alongside as nutritives (C38)
- Saw palmetto: preventative 2 capsules a day; strong taste, better in capsules (C38, C60)
- Anti-inflammatory diet and lifestyle; pumpkin seed oil in the formula (C60)
- BPH case: milk thistle capsules for liver support, turmeric, marshmallow root to soothe (C60)', 110),
    ('prostatitis', 'pattern', 'A', 'damp', 'Inflamed Prostate (Prostatitis)', 'BHC Uri, C60, P&P',
     '- Anti-inflammatories for prostate inflammation: saw palmetto, nettle root, hydrangea root, white sage (C60)
- Antimicrobials: bearberry, buchu, couch grass (BHC Uri)
- Formula: bearberry, buchu, echinacea, saw palmetto, corn silk, 1 part each; up to 5 ml 3x/day, with an infusion of corn silk and yarrow through the day (BHC Uri)
- Supplements: vitamin E, calcium-magnesium, zinc picolinate 20-50 mg (BHC Uri)', 120),

    -- B. Erections and libido
    ('ed_q', 'question', 'B', 'heat', 'What is behind it?', 'C38, C60',
     '- Class grouped erectile dysfunction herbs four ways: cardiovascular tonics, aphrodisiacs, hormone balancers, and nervine support (C38)
- Diet: zinc from pumpkin seeds; avoid processed food, refined grains, alcohol, sugar, and caffeine (C60)', 200),
    ('ed_circ', 'pattern', 'B', 'heat', 'Circulation', 'C38, C60',
     '- Cardiovascular tonics: ginkgo, red ginseng, hawthorn (C38)
- Ginkgo tea has no benefit here; use an alcohol-based remedy (C38)
- Hawthorn is not good for a low heart rate (C60)', 210),
    ('ed_desire', 'pattern', 'B', 'heat', 'Low Desire', 'C38, C27, P&P',
     '- Aphrodisiacs: damiana, maca, rose (C38)
- Maca is a warming libido enhancer (C27)', 220),
    ('ed_anxiety', 'pattern', 'B', 'heat', 'Stress and Performance Anxiety', 'C38, C60',
     '- Nervine support: motherwort, passionflower (C38)
- Ashwagandha helps with stress; lowering cortisol frees up testosterone (C60)', 230),
    ('ed_hormone', 'pattern', 'B', 'heat', 'Hormone Imbalance', 'C38',
     '- Hormone balancers: nettle root, saw palmetto (C38)
- See the Hormones branch to decide whether testosterone is low or androgens are in excess', 240),

    -- C. Hormones
    ('horm_q', 'question', 'C', 'rhythm', 'Low, or in excess?', 'C36',
     '- Constitution I splits male reproductive patterns into deficiency (improve hormone use, pelvic circulation, and the HPA axis) and excess (oiliness from too much testosterone) (C36)', 300),
    ('low_t', 'pattern', 'C', 'rhythm', 'Low Testosterone and Andropause', 'C60, C36, C38, C24',
     '- Adaptogens for sex hormone regulation: ashwagandha (the yang tonic), ginsengs, maca; cycle them every 1-3 months (C60)
- Andropause: milky oats and neurorestoratives, alongside stress reduction, adaptogens, and circulatory stimulants (C60)
- Deficiency: dong quai, licorice, white peony, and ginsengs improve hormone use, pelvic circulation, and the HPA axis (C36)
- Circulatory stimulants from C36 also include wild ginger, ocotillo, and a little poke or black cohosh (C36)
- Sarsaparilla combines well with saw palmetto (C38)', 310),
    ('excess', 'pattern', 'C', 'rhythm', 'Excess Androgens or Estrogen', 'C36, C38, C60, C1, C71',
     '- Saw palmetto anytime there are excess androgens, including certain balding patterns (C38)
- Nettle root helps modulate androgens and any abnormal testosterone levels (C1, C38)
- Alteratives clear excess androgens from the blood: burdock, figwort, sarsaparilla, yellow dock. Burdock and sarsaparilla also clear excess estrogen (C60)
- Excess with oiliness: wild yam, yellow pond lily, trillium, the viburnums (C36)
- Reishi may reduce 5-alpha reductase in hormone-related hair loss (C71)', 320),

    -- D. Fertility
    ('fert_q', 'question', 'D', 'empty_heat', 'What needs support?', 'C38, C36',
     '- Many adaptogens are also reproductive tonics; they "help rewrite the story" (C38)
- Beer can influence sperm count (C36)', 400),
    ('sperm', 'pattern', 'D', 'empty_heat', 'Sperm Count and Motility', 'C38, C22, C65, C24, C60',
     '- Tribulus supports infertility, motility, and count; it has to be taken consistently to see results (C38)
- Fertility legume tea with astragalus for sperm motility and semen quality (C22, C65)
- Pumpkin seeds for zinc (C60)', 410),
    ('fert_circ', 'pattern', 'D', 'empty_heat', 'Circulation to the Pelvis', 'C38, C36',
     '- Circulatory herbs for infertility: ginger, ginkgo, hawthorn, stoneroot (C38)
- Dong quai for pelvic circulation (C36)', 420),
    ('fert_stress', 'pattern', 'D', 'empty_heat', 'Stress and Depletion', 'C38, C60, C24',
     '- Stress is linked to infertility; adaptogens reduce it (C38)
- Panax ginseng can overdo it: if already running on empty, it can burn the person out (C24)', 430),
    ('emissions', 'pattern', 'D', 'empty_heat', 'Involuntary Emissions (Spermatorrhoea)', 'P&P',
     '- Specific remedies from Priest & Priest (P&P)', 440)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'concern', 'Checked, continue', NULL::text, 'solid', 1),
    ('concern', 'prostate_q', 'Prostate', 'Urinary changes, pelvic discomfort', 'solid', 1),
    ('concern', 'ed_q', 'Erections or libido', NULL, 'solid', 2),
    ('concern', 'horm_q', 'Hormones', 'Low testosterone, andropause, excess androgens', 'solid', 3),
    ('concern', 'fert_q', 'Fertility', 'Sperm count, motility', 'solid', 4),

    ('prostate_q', 'bph', 'Enlarged', 'Over 60, slow stream, night urination', 'solid', 1),
    ('prostate_q', 'prostatitis', 'Inflamed or infected', 'Pain, burning, pelvic discomfort', 'solid', 2),

    ('ed_q', 'ed_circ', 'Circulation', 'Heart or vascular issues, cold extremities', 'solid', 1),
    ('ed_q', 'ed_desire', 'Low desire', NULL, 'solid', 2),
    ('ed_q', 'ed_anxiety', 'Stress, performance anxiety', NULL, 'solid', 3),
    ('ed_q', 'ed_hormone', 'Hormone imbalance', NULL, 'solid', 4),

    ('horm_q', 'low_t', 'Low testosterone, andropause', 'Fatigue, low drive, depleted', 'solid', 1),
    ('horm_q', 'excess', 'Excess androgens or estrogen', 'Oily skin, balding pattern', 'solid', 2),

    ('fert_q', 'sperm', 'Sperm count and motility', NULL, 'solid', 1),
    ('fert_q', 'fert_circ', 'Pelvic circulation', NULL, 'solid', 2),
    ('fert_q', 'fert_stress', 'Stress and depletion', NULL, 'solid', 3),
    ('fert_q', 'emissions', 'Involuntary emissions', NULL, 'solid', 4),

    ('ed_hormone', 'low_t', 'Testosterone low', NULL, 'dashed', 1),
    ('ed_hormone', 'excess', 'Androgens high', NULL, 'dashed', 2),
    ('bph', 'excess', 'Same 5-alpha reductase herbs', NULL, 'dashed', 1),
    ('ed_circ', 'fert_circ', 'Fertility too', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('bph', 'Serenoa repens', NULL::text, 'Blocks 5-alpha reductase; capsules (BHC Uri, C38, C60)'::text, 1),
    ('bph', 'Urtica dioica', 'root', '1-3 ml 3x/day, 6 months minimum (C38, C60)', 2),
    ('bph', 'Camellia sinensis', NULL, 'Green tea: down-regulates 5-alpha reductase (C60)', 3),
    ('bph', 'Curcuma longa', NULL, 'Turmeric: anti-inflammatory; 5-alpha reductase (C60)', 4),
    ('bph', 'Ganoderma lucidum', 'mushroom', 'Reishi: 5-alpha reductase (C60)', 5),
    ('bph', 'Cucurbita pepo', NULL, 'Pumpkin seed oil and seeds for zinc (C60)', 6),
    ('bph', 'Silybum marianum', 'seed', 'Liver support in the BPH case (C60)', 7),
    ('bph', 'Althaea officinalis', NULL, 'Soothing (C60)', 8),
    ('bph', 'Zea mays', NULL, 'Corn silk: enlarged prostate with urine retention (P&P)', 9),
    ('bph', 'Equisetum arvense', NULL, 'Enlarged or inflamed prostate; astringent (P&P, C60)', 10),
    ('bph', 'Hydrangea arborescens', NULL, 'Prostate tonic (BHC Uri)', 11),

    ('prostatitis', 'Serenoa repens', NULL, 'Anti-inflammatory; prostatic tonic (C60, BHC Uri)', 1),
    ('prostatitis', 'Urtica dioica', 'root', 'Anti-inflammatory (C60)', 2),
    ('prostatitis', 'Hydrangea arborescens', NULL, 'Hydrangea root: anti-inflammatory (C60, BHC Uri)', 3),
    ('prostatitis', 'Arctostaphylos uva-ursi', NULL, 'Antimicrobial (BHC Uri)', 4),
    ('prostatitis', 'Agathosma betulina', NULL, 'Buchu: antimicrobial (BHC Uri)', 5),
    ('prostatitis', 'Elymus repens', NULL, 'Couch grass: antimicrobial (BHC Uri)', 6),
    ('prostatitis', 'Echinacea spp.', NULL, 'In the formula (BHC Uri)', 7),
    ('prostatitis', 'Zea mays', NULL, 'In the formula and infusion (BHC Uri)', 8),
    ('prostatitis', 'Achillea millefolium', NULL, 'Yarrow: in the infusion (BHC Uri)', 9),
    ('prostatitis', 'Nymphaea odorata', 'rhizome', 'White pond lily: prostatitis (P&P)', 10),
    ('prostatitis', 'Salix spp.', NULL, 'Willow: prostatitis (P&P)', 11),

    ('ed_circ', 'Ginkgo biloba', NULL, 'Alcohol-based only; tea has no benefit (C38)', 1),
    ('ed_circ', 'Panax ginseng', NULL, 'Red ginseng (C38)', 2),
    ('ed_circ', 'Crataegus spp.', 'berry', 'Not with a low heart rate (C38, C60)', 3),

    ('ed_desire', 'Turnera diffusa', NULL, 'Damiana: impotence, senile decline (C38, P&P)', 1),
    ('ed_desire', 'Lepidium meyenii', NULL, 'Maca: warming libido enhancer (C38, C27)', 2),
    ('ed_desire', 'Rosa spp.', 'petal', 'Aphrodisiac (C38)', 3),
    ('ed_desire', 'Serenoa repens', NULL, 'Impotence, wasting of testes (P&P)', 4),

    ('ed_anxiety', 'Leonurus cardiaca', NULL, 'Nervine support (C38)', 1),
    ('ed_anxiety', 'Passiflora incarnata', NULL, 'Anxiety and nervine support (C38)', 2),
    ('ed_anxiety', 'Withania somnifera', NULL, 'Stress; lowers cortisol (C60)', 3),

    ('ed_hormone', 'Urtica dioica', 'root', 'Hormone balancer (C38)', 1),
    ('ed_hormone', 'Serenoa repens', NULL, 'Hormone balancer (C38)', 2),

    ('low_t', 'Withania somnifera', NULL, 'Yang tonic; lowers cortisol, raises testosterone (C60)', 1),
    ('low_t', 'Panax ginseng', NULL, 'Depressed testosterone; only if well nourished (C24, C36, C60)', 2),
    ('low_t', 'Lepidium meyenii', NULL, 'Maca: sex hormone adaptogen (C60)', 3),
    ('low_t', 'Avena sativa', 'milky oats', 'Neurorestorative for andropause (C60)', 4),
    ('low_t', 'Angelica sinensis', NULL, 'Dong quai: hormone use, pelvic circulation (C36)', 5),
    ('low_t', 'Glycyrrhiza glabra', NULL, 'Hormone use, HPA axis; not with high blood pressure (C36)', 6),
    ('low_t', 'Paeonia lactiflora', 'root', 'White peony: hormone use (C36)', 7),
    ('low_t', 'Smilax spp.', NULL, 'Sarsaparilla: with saw palmetto (C38)', 8),
    ('low_t', 'Fouquieria splendens', NULL, 'Ocotillo: circulatory stimulant (C36)', 9),

    ('excess', 'Serenoa repens', NULL, 'Excess androgens; balding patterns (C38, C22)', 1),
    ('excess', 'Urtica dioica', 'root', 'Modulates androgens (C1, C38)', 2),
    ('excess', 'Arctium lappa', NULL, 'Burdock: clears excess androgens and estrogen (C60)', 3),
    ('excess', 'Smilax spp.', NULL, 'Sarsaparilla: clears excess androgens and estrogen (C60)', 4),
    ('excess', 'Scrophularia nodosa', NULL, 'Figwort: clears excess androgens (C60)', 5),
    ('excess', 'Rumex crispus', NULL, 'Yellow dock: clears excess androgens (C60)', 6),
    ('excess', 'Dioscorea villosa', NULL, 'Wild yam: excess with oiliness (C36)', 7),
    ('excess', 'Viburnum opulus', NULL, 'Cramp bark: excess (C36)', 8),
    ('excess', 'Viburnum prunifolium', NULL, 'Black haw: excess (C36)', 9),
    ('excess', 'Ganoderma lucidum', 'mushroom', 'Hormone-related hair loss (C71)', 10),

    ('sperm', 'Fructus Tribuli Terrestris', NULL, 'Tribulus: count and motility; take consistently (C38)', 1),
    ('sperm', 'Withania somnifera', NULL, 'Sperm motility; lowers stress hormones (C38)', 2),
    ('sperm', 'Astragalus membranaceus', NULL, 'Motility and semen quality (C22, C65)', 3),
    ('sperm', 'Panax ginseng', NULL, 'Low sperm count (C24)', 4),
    ('sperm', 'Fructus Lycii Chinensis', NULL, 'Goji: supports jing, life essence (C38)', 5),
    ('sperm', 'Polygonum multiflorum', 'root', 'Fo-ti: adaptogen and repro tonic; see profile cautions (C38, herb profile)', 6),
    ('sperm', 'Cucurbita pepo', NULL, 'Pumpkin seeds for zinc (C60)', 7),

    ('fert_circ', 'Zingiber officinale', NULL, 'Circulatory herb for infertility (C38)', 1),
    ('fert_circ', 'Ginkgo biloba', NULL, 'Circulatory herb for infertility (C38)', 2),
    ('fert_circ', 'Crataegus spp.', 'berry', 'Circulatory herb; not with low heart rate (C38, C60)', 3),
    ('fert_circ', 'Collinsonia canadensis', NULL, 'Stoneroot: circulation for sperm health (C38)', 4),
    ('fert_circ', 'Angelica sinensis', NULL, 'Pelvic circulation (C36)', 5),

    ('fert_stress', 'Schisandra chinensis', NULL, 'Great adaptogen; stress linked to infertility (C38)', 1),
    ('fert_stress', 'Withania somnifera', NULL, 'Reduces stress hormones (C38, C60)', 2),
    ('fert_stress', 'Panax ginseng', NULL, 'Can burn out someone running on empty (C24)', 3),

    ('emissions', 'Mitchella repens', NULL, 'Partridgeberry: spermatorrhoea (P&P)', 1),
    ('emissions', 'Salix spp.', NULL, 'Willow: spermatorrhoea (P&P)', 2),
    ('emissions', 'Serenoa repens', NULL, 'Wasting of testes, impotence (P&P)', 3),
    ('emissions', 'Turnera diffusa', NULL, 'Damiana: impotence, senile decline (P&P)', 4)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **Urinary retention:** an enlarged prostate can trap urine, which can become infected and back up into the kidneys (BHC Uri)
- **Hawthorn:** not good for a low heart rate (bradycardia) (C60)
- **Panax ginseng:** can overdo it; if the person is already running on empty, it can burn them out (C24)
- **Licorice:** not with high blood pressure (HH W4, C45)
- **Poke and black cohosh:** only "a little" as circulatory stimulants (C36)
- **Fo-ti:** not with diarrhea, weak digestion, or heavy mucus; possible liver concerns (herb profile)
- **St. John''s wort,** if used for mood alongside, has many drug interactions (C40)', 10),
  (v_fc, 'C', 'tip', 'Same herb, different reasons',
   'Nettle root and saw palmetto appear in the prostate, erection, and hormone branches because they modulate androgens and block 5-alpha reductase (C38, C60). Ashwagandha appears in hormones, fertility, and anxiety because it lowers cortisol (C60).', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'constitution', 'Male Reproductive Excess vs Deficiency', 'Lookup',
   'From Constitution I (C36). Herbs marked "a little" in the notes are low-dose here.', NULL,
   '{"columns": ["Pattern", "Strategy", "Herbs", "Source"], "rows": [
     {"cells": ["Deficiency", "Improve hormone use, pelvic circulation, HPA axis", "Dong quai, licorice, white peony, ginsengs", "C36"], "node_keys": ["low_t"]},
     {"cells": ["Deficiency", "Circulatory stimulants", "Wild ginger, ocotillo, a little poke, a little black cohosh", "C36"], "node_keys": ["low_t"]},
     {"cells": ["Excess", "Oiliness from excess testosterone", "Wild yam, yellow pond lily, trillium, cramp bark, black haw", "C36"], "node_keys": ["excess"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'ed', 'Erectile Dysfunction Herb Groups', 'Lookup',
   'The four groups from AMAB Repro II (C38).', NULL,
   '{"columns": ["Group", "Herbs", "Source"], "rows": [
     {"cells": ["Cardiovascular tonics", "Ginkgo (alcohol-based only), red ginseng, hawthorn", "C38"], "node_keys": ["ed_circ"]},
     {"cells": ["Aphrodisiacs", "Damiana, maca, rose", "C38"], "node_keys": ["ed_desire"]},
     {"cells": ["Hormone balancers", "Nettle root, saw palmetto", "C38"], "node_keys": ["ed_hormone"]},
     {"cells": ["Nervine support", "Motherwort, passionflower", "C38"], "node_keys": ["ed_anxiety"]}
   ]}'::jsonb,
   NULL, 20),
  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Saw palmetto 2, hydrangea 2, sarsaparilla 1, corn silk 1, bearberry 1", "BPH; up to 5 ml 3x/day", "BHC Uri"], "node_keys": ["bph"]},
     {"cells": ["Horsetail, couch grass, bearberry (1 part each)", "BPH sitz bath; 2 oz per pint of boiling water", "BHC Uri"], "node_keys": ["bph"]},
     {"cells": ["Saw palmetto, nettle root, green tea", "BPH support (Gaia Herbs formula suggested)", "C60"], "node_keys": ["bph"]},
     {"cells": ["Bearberry, buchu, echinacea, saw palmetto, corn silk (1 part each)", "Prostatitis; up to 5 ml 3x/day, with corn silk and yarrow infusion", "BHC Uri"], "node_keys": ["prostatitis"]},
     {"cells": ["Ashwagandha, ginsengs, maca", "Sex hormone adaptogens; cycle every 1-3 months", "C60"], "node_keys": ["low_t"]},
     {"cells": ["Burdock, figwort, sarsaparilla, yellow dock", "Alteratives to clear excess androgens", "C60"], "node_keys": ["excess"]},
     {"cells": ["Sarsaparilla with saw palmetto", "Low testosterone", "C38"], "node_keys": ["low_t"]}
   ]}'::jsonb,
   NULL, 30),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Uri", "BHC Urinary and Reproductive materials: prostate disorder notes, remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1", "BHC Class 1 - Ashley Claire"]},
     {"cells": ["C22, C65", "BHC Classes 22 and 65 - Repro 2, Fertility and Pregnancy"]},
     {"cells": ["C24", "BHC Class 24 - Healthy Aging"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C38", "BHC Class 38 - AMAB Repro II Diseases and Perfumes"]},
     {"cells": ["C40, C45, C50", "BHC Classes 40, 45, 50 - Musculoskeletal, Liver, Supplements"]},
     {"cells": ["C60", "BHC Class 60 - AMAB Health and Lotions"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["HH W4", "Herbal Heart Health (Rosalee), Week 4"]}
   ]}'::jsonb,
   NULL, 40);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('saw palmetto', 'Serenoa repens', NULL::text),
    ('nettle root', 'Urtica dioica', 'root'),
    ('green tea', 'Camellia sinensis', NULL),
    ('turmeric', 'Curcuma longa', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('Panax ginseng', 'Panax ginseng', NULL),
    ('red ginseng', 'Panax ginseng', NULL),
    ('ginsengs', 'Panax ginseng', NULL),
    ('pumpkin seed', 'Cucurbita pepo', NULL),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('corn silk', 'Zea mays', NULL),
    ('horsetail', 'Equisetum arvense', NULL),
    ('hydrangea', 'Hydrangea arborescens', NULL),
    ('bearberry', 'Arctostaphylos uva-ursi', NULL),
    ('buchu', 'Agathosma betulina', NULL),
    ('couch grass', 'Elymus repens', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('damiana', 'Turnera diffusa', NULL),
    ('maca', 'Lepidium meyenii', NULL),
    ('rose', 'Rosa spp.', 'petal'),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('ashwagandha', 'Withania somnifera', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('dong quai', 'Angelica sinensis', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('white peony', 'Paeonia lactiflora', 'root'),
    ('sarsaparilla', 'Smilax spp.', NULL),
    ('ocotillo', 'Fouquieria splendens', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('figwort', 'Scrophularia nodosa', NULL),
    ('yellow dock', 'Rumex crispus', NULL),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('yellow pond lily', 'Nuphar lutea', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('black haw', 'Viburnum prunifolium', NULL),
    ('tribulus', 'Fructus Tribuli Terrestris', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('goji', 'Fructus Lycii Chinensis', NULL),
    ('fo-ti', 'Polygonum multiflorum', 'root'),
    ('ginger', 'Zingiber officinale', NULL),
    ('stoneroot', 'Collinsonia canadensis', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('partridgeberry', 'Mitchella repens', NULL),
    ('willow', 'Salix spp.', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('poke', 'Phytolacca americana', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '496: loaded flowchart %', v_slug;
END $$;
