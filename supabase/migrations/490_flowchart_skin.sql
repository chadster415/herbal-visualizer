-- 490: Skin Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on the skin (mainly C68 Integumentary III, C20 Herbal First Aid,
--     C33 Skin 1 and Food Sensitivities, C36 Constitution, C17 Herbal Oils)
--   - Skin disorders: Eczema, Psoriasis, Acne, Skin Eruptions; plus Boils and Fungal Skin
--     Infections (Immune) and Shingles (Nervous) (notes, actions, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Comfrey appears for topical use only, as the notes describe.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'skin-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Skin Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Skin System materials',
    'A draft built from everything the app holds about the skin: class note snippets (mainly Integumentary III, Herbal First Aid, and Skin 1) and the Skin disorder entries, plus boils, fungal infections, and shingles. Tags like (C68) or (BHC Skin) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. Chronic skin conditions are treated from the inside: healing must be based on internal medicine, with topicals as support (BHC Skin). For any chronic picture, also walk the Skin Terrain branch.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Eczema and Dermatitis"},
      {"key": "B",      "label": "B. Psoriasis"},
      {"key": "C",      "label": "C. Acne and Skin Infections"},
      {"key": "D",      "label": "D. Wounds and First Aid"},
      {"key": "E",      "label": "E. Skin Terrain"}
    ]'::jsonb,
    '{
      "stop": "Caution",
      "neutral": "General",
      "empty_heat": "Eczema and dermatitis",
      "stuck": "Psoriasis",
      "heat": "Acne and infections",
      "damp": "Wounds and first aid",
      "cold": "Skin terrain"
    }'::jsonb,
    60
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'C15, C33, BHC Skin'::text,
     'Read the cautions below before choosing herbs, especially for open wounds.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main complaint?', NULL, NULL, 20),

    -- A. Eczema and dermatitis
    ('eczema_q', 'question', 'A', 'empty_heat', 'What kind of eczema picture?', 'BHC Skin',
     '- Eczema and dermatitis both mean superficial inflammation of the skin. The key distinction is an internal cause versus a contact (external) cause (BHC Skin)
- Common aggravators: stress, mechanical irritation, heat, and diet; milk products are the most common trigger, especially in children (BHC Skin)', 100),
    ('eczema_leafy', 'pattern', 'A', 'empty_heat', 'Start Here: the Leafy Alteratives', 'BHC Skin, C8, P&P',
     '- For internal treatment, the leafy alteratives are the closest thing to specifics; they are also diuretic and lymphatic (BHC Skin)
- Formula: cleavers, nettle, red clover, 1 part each; up to 5 ml 3x/day, plus fresh nettle or cleavers infusion 2-3x/day (BHC Skin)', 110),
    ('eczema_stubborn', 'pattern', 'A', 'empty_heat', 'Persistent Eczema', 'BHC Skin, C67, C68',
     '- Rooty alteratives are hepatic and often too strong for eczema, aggravating it instead of healing. Save them for stubborn cases that didn''t respond to the leafy ones (BHC Skin)
- Formula: cleavers, burdock, figwort, 1 part each; start at 2.5 ml 3x/day, build to 5 ml, plus nettle infusion 2-3x/day (BHC Skin)
- **Figwort can produce the opposite of the desired result:** if the skin flares, cut down the figwort and try again. This is not a healing crisis (BHC Skin)
- Poke root as a lymphatic: 1 drop, then 2, up to 5; low and slow to avoid a flare (C68)', 120),
    ('eczema_allergic', 'pattern', 'A', 'empty_heat', 'Allergic Eczema (with Asthma or Itch)', 'BHC Skin, C68',
     '- Mast cell stabilizers reduce the allergic response in the skin: Baikal skullcap, mimosa, white peony (C68)
- Atopic eczema with asthma: nettle 2, red clover 2, plus 1 part of the dyspnea formula; up to 5 ml 3x/day, with nettle or cleavers infusion (BHC Skin)', 130),
    ('dermatitis_dry', 'pattern', 'A', 'empty_heat', 'Dry, Scaly Dermatitis', 'C68',
     '- Dermatitis formula: calendula, licorice, dong quai, gotu kola (C68)
- Gotu kola is specific for dry, scaly eruptions (C68)', 140),
    ('eczema_topical', 'pattern', 'A', 'empty_heat', 'Soothing Flares Topically', 'BHC Skin, C1, C17, C68',
     '- Healing must be based on internal medicine, not salves; choose topicals by the actions the person needs (BHC Skin)
- Licorice decoction as a wash during flares; rotate it in and out. Internally, licorice can flare eczema (worse before better) (C68)
- Carrier oils for eczema: jojoba, sesame, olive (C68)
- Chickweed works best as an infused oil or salve: alcohol tinctures dry the skin (C1)', 150),

    -- B. Psoriasis
    ('psoriasis_q', 'question', 'B', 'stuck', 'What else is going on with the psoriasis?', 'BHC Skin',
     '- Psoriasis cells turn over in 3-4 days instead of about 28; plaques are sharply edged, red, raised, and silvery-scaled, and don''t usually itch (BHC Skin)
- It follows a course of remission and recurrence; flares often follow infections, especially of the upper respiratory tract (BHC Skin)
- There are probably no true specifics: psoriasis needs a holistic approach (BHC Skin)', 200),
    ('psoriasis_core', 'pattern', 'B', 'stuck', 'Psoriasis: the Core Approach', 'BHC Skin, C68',
     '- The woody, hepatic alteratives come closest to specifics (BHC Skin)
- Formula: burdock, yellow dock, cleavers, skullcap, 1 part each; up to 5 ml 3x/day, plus fresh nettle or cleavers infusion 2-3x/day (BHC Skin)
- David Hoffmann formula: burdock, yellow dock, Baikal skullcap (C68)
- With a liver picture, go straight to milk thistle (C68)', 210),
    ('psoriasis_anxiety', 'pattern', 'B', 'stuck', 'Psoriasis with Anxiety and Tension', 'BHC Skin, C68',
     '- Formula: burdock, yellow dock, cleavers, valerian, vervain, 1 part each; up to 5 ml 3x/day, with chamomile infusion as desired (BHC Skin)', 220),
    ('psoriasis_htn', 'pattern', 'B', 'stuck', 'Psoriasis with High Blood Pressure', 'BHC Skin',
     '- Formula: burdock 2, yellow dock 2, cleavers 2, valerian 1, hawthorn 1, linden 1, yarrow 1; 5 ml 3x/day. Drink chamomile, linden, or red clover infusion; add garlic, 1 fresh clove or 200-300 mg extract 3x/day (BHC Skin)', 230),
    ('psoriasis_stubborn', 'pattern', 'B', 'stuck', 'Stubborn, Unresponsive Psoriasis', 'BHC Skin, C68',
     '- Formula: burdock 2, yellow dock 2, sarsaparilla 2, poke root 1, valerian 1; 5 ml 3x/day. **Not for children** because of the poke root (BHC Skin)
- If the tissue doesn''t change, add poke root starting at 1 drop and increasing, with sarsaparilla to buffer it (C68)', 240),
    ('psoriasis_topical', 'pattern', 'B', 'stuck', 'Psoriasis Topicals', 'BHC Skin, C68',
     '- The choice of topical depends on the person''s preference, so experiment (BHC Skin)
- Juniper as a shampoo for scalp psoriasis (C68)', 250),

    -- C. Acne and skin infections
    ('infection_q', 'question', 'C', 'heat', 'Which kind of eruption or infection?', NULL, NULL, 300),
    ('acne', 'pattern', 'C', 'heat', 'Acne', 'BHC Skin, C23, C45, C73, P&P',
     '- Family history is the strongest single factor; androgens at puberty stimulate the sebaceous glands. The main herbal approach is the hepatic alteratives (BHC Skin)
- Formula: blue flag, burdock, echinacea, cleavers, 1 part each; up to 5 ml 3x/day, plus nettle infusion 2-3x/day. Wash with calendula infusion mixed with distilled witch hazel (BHC Skin)
- Tea tree oil topically at 5-15% dilution, 3-4 times a day (BHC Skin)
- Don''t squeeze; keep hair off the face; washing obsessively can make it worse (BHC Skin)', 310),
    ('boils', 'pattern', 'C', 'heat', 'Boils and Abscesses', 'BHC Skin, C20, P&P',
     '- Boils are localized abscesses starting in the hair follicles; clusters are carbuncles (BHC Skin)
- The stronger hepatic alteratives are the specifics, so take care with dosage; echinacea is strongly indicated (BHC Skin)
- Formula: echinacea 3, cleavers 2, yellow dock 1, poke root 1; up to 5 ml 3x/day, plus fresh nettle infusion twice a day (BHC Skin)', 320),
    ('fungal', 'pattern', 'C', 'heat', 'Fungal Infections (Athlete''s Foot, Nail)', 'BHC Skin, C2, C8, C71',
     '- Athlete''s foot: equal parts lavender and myrrh essential oils, dissolved in rubbing alcohol for the first few days until the skin is no longer weepy; then a cream with 3-5% essential oil until clear. Calendula oil if the skin is deeply cracked (BHC Skin)
- **Avoid astragalus with fungal conditions:** its polysaccharides feed yeast. Use echinacea or reishi instead (C71)', 330),
    ('shingles', 'pattern', 'C', 'heat', 'Shingles', 'BHC Skin',
     '- Formula: milky oats, St. John''s wort, echinacea, skullcap, 1 part each; up to 5 ml 4x/day (BHC Skin)
- Peppermint oil topically may numb the pain (not on very sensitive skin); dust colloidal oatmeal on the skin to ease clothing contact (BHC Skin)', 340),

    -- D. Wounds and first aid
    ('firstaid_q', 'question', 'D', 'damp', 'What kind of injury?', 'C20, C33', NULL, 400),
    ('cuts', 'pattern', 'D', 'damp', 'Cuts, Scrapes, and Abrasions', 'C3, C20, C33',
     '- Wound wash: steep the herbs 45-60 minutes, strain well, keep in a thermos (C33)
- Salves are better for minor cuts and shine on abrasions; a wound that needs to dry out should not be kept moist (C20, C33)
- Comfrey is incredible for scrapes and abrasions: "herbal stitches" (C20, C33)
- For profuse bleeding, yarrow or cayenne as a styptic (C20)', 410),
    ('deep_wound', 'pattern', 'D', 'stop', 'Deep or Infected Wounds', 'C20, C33, C68',
     '- **No comfrey, no aloe, and no oils or salves in deep wounds**: they heal over the top and seal the problem underneath (C33)
- Wound wash has three roles: astringents tone tissue and stimulate immunity; antimicrobials clear infection; vulneraries heal (C33). Yarrow covers all three (C33)
- Echinacea externally and internally for infected wounds (C20)
- Only after the antimicrobial phase: a comfrey and helichrysum salve for skin healing (C20)
- Wounds into the dermal layer with poor circulation: ginkgo; poorly healing stasis wounds: calendula (C68)', 420),
    ('burns', 'pattern', 'D', 'damp', 'Burns and Sunburn', 'C15, C17, C20, C38',
     '- Lavender or peppermint essential oil, 1-2 drops in 1 tbsp honey, for minor and severe burns (C15)
- Sunburn: lavender essential oil diluted in a light oil such as grapeseed or almond (C20); chickweed oil (C17); lavender hydrosol (C38)
- **Never put aloe on a staph infection**: it can seal in the bacteria (C15)', 430),
    ('bites', 'pattern', 'D', 'damp', 'Bites, Stings, Splinters, Ticks', 'C1, C17, C20, C27',
     '- Plantain pulls out bee stings and splinters (C1)
- Ticks: remove carefully without squishing (massage around it with a q-tip or use a tick tool), then apply thuja essential oil to the site (C20)
- After tick exposure: andrographis with astragalus for immune support (C20)', 440),
    ('itchy_rash', 'pattern', 'D', 'damp', 'Itchy Rash and Poison Oak', 'C1, C15, C17, C20, C68', NULL, 450),
    ('bruises_scars', 'pattern', 'D', 'damp', 'Bruises, Sprains, and Scars', 'C17, C68, C69',
     '- Gotu kola oil for scar tissue: use with a gua sha tool to break up the tissue (C17)
- Frankincense and arnica salve for topical inflammation (C68)', 460),

    -- E. Skin terrain
    ('terrain_q', 'question', 'E', 'cold', 'What is the skin''s underlying terrain?', 'C23, C36', NULL, 500),
    ('skin_dry', 'pattern', 'E', 'cold', 'Dry Skin', 'C2, C23, C68, HH W1', NULL, 510),
    ('skin_oily', 'pattern', 'E', 'cold', 'Oily Skin', 'C23, C45', NULL, 520),
    ('skin_excess', 'pattern', 'E', 'cold', 'Skin Excess: Heat and Toxin Buildup', 'C36',
     '- Cool the liver, and cool the nerves to calm liver excitability (C36)', 530),
    ('skin_deficient', 'pattern', 'E', 'cold', 'Skin Deficiency: Poor Circulation, Sluggish Liver', 'C36, C68',
     '- Skin deficiency is liver deficiency: stimulate circulation and the liver (C36)', 540)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),

    ('complaint', 'eczema_q', 'Eczema or dermatitis', 'Inflamed, itchy, weepy or dry skin', 'solid', 1),
    ('complaint', 'psoriasis_q', 'Psoriasis', 'Red, raised plaques with silvery scale', 'solid', 2),
    ('complaint', 'infection_q', 'Acne or skin infection', 'Acne, boils, fungus, shingles', 'solid', 3),
    ('complaint', 'firstaid_q', 'A wound or injury', 'Cuts, burns, bites, rashes, bruises', 'solid', 4),
    ('complaint', 'terrain_q', 'The skin''s overall terrain', 'Dry, oily, hot, or poorly nourished skin', 'solid', 5),

    ('eczema_q', 'eczema_leafy', 'Starting treatment', 'Most eczema; begin gently', 'solid', 1),
    ('eczema_q', 'eczema_stubborn', 'Persistent, not responding', 'Didn''t respond to the leafy alteratives', 'solid', 2),
    ('eczema_q', 'eczema_allergic', 'Allergic, with asthma or itch', 'Atopic picture, allergic reactivity', 'solid', 3),
    ('eczema_q', 'dermatitis_dry', 'Dry, scaly dermatitis', NULL, 'solid', 4),
    ('eczema_q', 'eczema_topical', 'Soothing a flare', 'Topical relief alongside internal treatment', 'solid', 5),

    ('psoriasis_q', 'psoriasis_core', 'Psoriasis on its own', NULL, 'solid', 1),
    ('psoriasis_q', 'psoriasis_anxiety', 'With anxiety or tension', NULL, 'solid', 2),
    ('psoriasis_q', 'psoriasis_htn', 'With high blood pressure', NULL, 'solid', 3),
    ('psoriasis_q', 'psoriasis_stubborn', 'Stubborn, not responding', NULL, 'solid', 4),
    ('psoriasis_q', 'psoriasis_topical', 'Topical care', NULL, 'solid', 5),

    ('infection_q', 'acne', 'Acne', 'Pimples, blackheads, comedones', 'solid', 1),
    ('infection_q', 'boils', 'Boils or abscesses', 'Painful, pus-filled lumps', 'solid', 2),
    ('infection_q', 'fungal', 'Fungal infection', 'Athlete''s foot, nail fungus, ringworm', 'solid', 3),
    ('infection_q', 'shingles', 'Shingles', 'Painful blistering rash along a nerve', 'solid', 4),

    ('firstaid_q', 'cuts', 'Cuts, scrapes, abrasions', 'Shallow, clean wounds', 'solid', 1),
    ('firstaid_q', 'deep_wound', 'Deep or infected wound', 'Puncture, animal bite, red, hot, or oozing', 'solid', 2),
    ('firstaid_q', 'burns', 'Burns or sunburn', NULL, 'solid', 3),
    ('firstaid_q', 'bites', 'Bites, stings, splinters, ticks', NULL, 'solid', 4),
    ('firstaid_q', 'itchy_rash', 'Itchy rash, poison oak', 'Hot, itchy, oozing skin reaction', 'solid', 5),
    ('firstaid_q', 'bruises_scars', 'Bruises, sprains, scars', NULL, 'solid', 6),

    ('terrain_q', 'skin_dry', 'Dry', 'Dry, scaly, rough', 'solid', 1),
    ('terrain_q', 'skin_oily', 'Oily', 'Oily skin, comedones', 'solid', 2),
    ('terrain_q', 'skin_excess', 'Hot, reactive, toxic buildup', 'Excess picture: heat, irritability, eruptions', 'solid', 3),
    ('terrain_q', 'skin_deficient', 'Poor circulation, slow healing', 'Deficiency picture: pale, sluggish, slow to heal', 'solid', 4),

    -- Cross-links
    ('eczema_stubborn', 'skin_excess', 'Look at the terrain', NULL, 'dashed', 1),
    ('psoriasis_core', 'skin_excess', 'Liver picture', NULL, 'dashed', 1),
    ('acne', 'skin_oily', 'Oily terrain', NULL, 'dashed', 1),
    ('dermatitis_dry', 'skin_dry', 'Dry terrain', NULL, 'dashed', 1),
    ('boils', 'deep_wound', 'Wound care', NULL, 'dashed', 1),
    ('itchy_rash', 'eczema_topical', 'Chronic itch', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('eczema_leafy', 'Galium aparine', NULL::text, 'Leafy alterative; lymphatic, diuretic (BHC Skin, C8)'::text, 1),
    ('eczema_leafy', 'Urtica dioica', 'leaf', 'Leafy alterative; fresh infusion (BHC Skin)', 2),
    ('eczema_leafy', 'Trifolium pratense', NULL, 'Leafy alterative; blood-cleanse tradition for eczema (BHC Skin, C8)', 3),
    ('eczema_leafy', 'Viola tricolor', NULL, 'Heartsease: leafy alterative (BHC Skin)', 4),
    ('eczema_leafy', 'Fumaria officinalis', NULL, 'Leafy alterative (BHC Skin)', 5),
    ('eczema_leafy', 'Sambucus nigra', 'flower', 'Eruptions from metabolic disturbance, eczema, dermatitis (P&P)', 6),

    ('eczema_stubborn', 'Arctium lappa', NULL, 'Rooty alterative for stubborn cases (BHC Skin)', 1),
    ('eczema_stubborn', 'Scrophularia nodosa', NULL, 'Figwort: start low; can flare some people (BHC Skin)', 2),
    ('eczema_stubborn', 'Mahonia aquifolium', 'root', 'Rooty hepatic alterative (BHC Skin, P&P)', 3),
    ('eczema_stubborn', 'Hydrastis canadensis', NULL, 'Rooty hepatic alterative (BHC Skin)', 4),
    ('eczema_stubborn', 'Phytolacca americana', NULL, 'Lymphatic; 1 drop building to 5 (C68)', 5),
    ('eczema_stubborn', 'Iris versicolor', NULL, 'Eczema with poor fat assimilation; 10-30 drops (C67)', 6),
    ('eczema_stubborn', 'Apium graveolens', NULL, 'Helps eliminate waste through the bowel (C68)', 7),

    ('eczema_allergic', 'Scutellaria baicalensis', NULL, 'Mast cell stabilizer (C68)', 1),
    ('eczema_allergic', 'Albizia julibrissin', 'bark', 'Mimosa: mast cell stabilizer (C68)', 2),
    ('eczema_allergic', 'Paeonia lactiflora', 'root', 'White peony: mast cell stabilizer (C68)', 3),
    ('eczema_allergic', 'Urtica dioica', 'leaf', 'In the atopic eczema formula (BHC Skin)', 4),
    ('eczema_allergic', 'Trifolium pratense', NULL, 'In the atopic eczema formula (BHC Skin)', 5),
    ('eczema_allergic', 'Tanacetum parthenium', NULL, 'Feverfew: in the eczema materia medica (C68)', 6),

    ('dermatitis_dry', 'Centella asiatica', 'aerial parts', 'Specific for dry, scaly eruptions; 15-40 drops up to 4x/day; not in pregnancy (C68)', 1),
    ('dermatitis_dry', 'Calendula officinalis', NULL, 'Moistening; improves the skin barrier (C23, C68)', 2),
    ('dermatitis_dry', 'Glycyrrhiza glabra', NULL, 'In the dermatitis formula (C68)', 3),
    ('dermatitis_dry', 'Angelica sinensis', NULL, 'In the dermatitis formula; increases photosensitivity topically (C68)', 4),

    ('eczema_topical', 'Stellaria media', NULL, 'Chickweed: itchy skin; best as oil or salve (BHC Skin, C1, C17)', 1),
    ('eczema_topical', 'Calendula officinalis', NULL, 'Topical (BHC Skin)', 2),
    ('eczema_topical', 'Plantago major', NULL, 'Topical (BHC Skin)', 3),
    ('eczema_topical', 'Symphytum officinale', 'leaf', 'Wash or oil for the "itch that rashes" phase (C68)', 4),
    ('eczema_topical', 'Glycyrrhiza glabra', NULL, 'Decoction wash during flares (C68)', 5),
    ('eczema_topical', 'Simmondsia chinensis', 'Leaf', 'Jojoba: carrier oil (C68)', 6),

    ('psoriasis_core', 'Arctium lappa', NULL, 'Woody hepatic alterative (BHC Skin, C68)', 1),
    ('psoriasis_core', 'Rumex crispus', NULL, 'Woody hepatic alterative (BHC Skin, C68)', 2),
    ('psoriasis_core', 'Mahonia aquifolium', 'root', 'Woody hepatic alterative (BHC Skin)', 3),
    ('psoriasis_core', 'Smilax spp.', NULL, 'Sarsaparilla: woody hepatic alterative (BHC Skin, C68)', 4),
    ('psoriasis_core', 'Scutellaria baicalensis', NULL, 'In the Hoffmann psoriasis formula (C68)', 5),
    ('psoriasis_core', 'Silybum marianum', 'seed', 'With a liver picture (C68)', 6),
    ('psoriasis_core', 'Curcuma longa', NULL, 'Anti-inflammatory support (C68)', 7),
    ('psoriasis_core', 'Ganoderma lucidum', 'mushroom', 'Immune adaptogen; calms the skin''s immune response (C68)', 8),
    ('psoriasis_core', 'Galium aparine', NULL, 'Alterative that may suit some people (BHC Skin)', 9),

    ('psoriasis_anxiety', 'Valeriana officinalis', NULL, 'In the anxiety formula (BHC Skin)', 1),
    ('psoriasis_anxiety', 'Verbena officinalis', NULL, 'Add when anxiety is present (BHC Skin, C68)', 2),
    ('psoriasis_anxiety', 'Matricaria recutita', NULL, 'Infusion as desired (BHC Skin)', 3),
    ('psoriasis_anxiety', 'Scutellaria lateriflora', NULL, 'In the core psoriasis formula (BHC Skin)', 4),

    ('psoriasis_htn', 'Crataegus spp.', 'berry', 'In the hypertension formula (BHC Skin)', 1),
    ('psoriasis_htn', 'Tilia platyphyllos', NULL, 'In the formula; also as infusion (BHC Skin)', 2),
    ('psoriasis_htn', 'Achillea millefolium', NULL, 'In the hypertension formula (BHC Skin)', 3),
    ('psoriasis_htn', 'Allium sativum', NULL, 'Fresh clove or extract 3x/day (BHC Skin)', 4),

    ('psoriasis_stubborn', 'Phytolacca americana', NULL, 'Start at 1 drop and increase; not for children (BHC Skin, C68)', 1),
    ('psoriasis_stubborn', 'Smilax spp.', NULL, 'Buffers poke root and supports the liver (C68)', 2),
    ('psoriasis_stubborn', 'Larrea tridentata', NULL, 'Chaparral: antioxidant for chronic skin; hard on the liver (BHC Skin, C68)', 3),

    ('psoriasis_topical', 'Plantago major', NULL, 'Topical (BHC Skin)', 1),
    ('psoriasis_topical', 'Populus candicans', NULL, 'Balm of Gilead: topical (BHC Skin)', 2),
    ('psoriasis_topical', 'Calendula officinalis', NULL, 'Topical (BHC Skin)', 3),
    ('psoriasis_topical', 'Stellaria media', NULL, 'Topical (BHC Skin)', 4),
    ('psoriasis_topical', 'Thuja occidentalis', NULL, 'Topical (BHC Skin)', 5),
    ('psoriasis_topical', 'Juniperus communis', NULL, 'Shampoo for scalp psoriasis (C68)', 6),

    ('acne', 'Iris versicolor', NULL, 'In the acne formula (BHC Skin)', 1),
    ('acne', 'Arctium lappa', NULL, 'Chronic acne and skin disorders (BHC Skin, C45)', 2),
    ('acne', 'Mahonia aquifolium', 'root', 'Comedones; oily skin; acne with coated tongue (C23, C45, C73, P&P)', 3),
    ('acne', 'Melaleuca spp.', NULL, 'Tea tree: 5-15% dilution topically (BHC Skin)', 4),
    ('acne', 'Calendula officinalis', NULL, 'Wash, with witch hazel (BHC Skin)', 5),
    ('acne', 'Hamamelis virginiana', NULL, 'Distilled, in the calendula wash (BHC Skin)', 6),
    ('acne', 'Vitex agnus-castus', NULL, 'Sometimes helps adolescent girls (BHC Skin)', 7),

    ('boils', 'Echinacea spp.', NULL, 'Strongly indicated (BHC Skin)', 1),
    ('boils', 'Arctium lappa', NULL, 'Boils, carbuncles, styes (P&P)', 2),
    ('boils', 'Hydrastis canadensis', NULL, 'Heals infection inside an abscess, with Oregon grape (C20)', 3),
    ('boils', 'Mahonia aquifolium', 'root', 'Specific for abscess, with goldenseal (C20)', 4),
    ('boils', 'Ulmus rubra', NULL, 'Abscesses, boils, inflamed wounds (P&P)', 5),
    ('boils', 'Althaea officinalis', NULL, 'Abscesses, boils (P&P)', 6),
    ('boils', 'Phytolacca americana', NULL, 'In the boils formula; small doses (BHC Skin)', 7),

    ('fungal', 'Lavandula spp.', NULL, 'Essential oil with myrrh (BHC Skin)', 1),
    ('fungal', 'Commiphora molmol', NULL, 'Fungicidal essential oil (BHC Skin)', 2),
    ('fungal', 'Melaleuca spp.', NULL, 'Tea tree oil (BHC Skin)', 3),
    ('fungal', 'Juglans nigra', NULL, 'Athlete''s foot and toenail fungus (C2)', 4),
    ('fungal', 'Calendula officinalis', NULL, 'Antifungal; oil for cracked skin (C2, BHC Skin)', 5),
    ('fungal', 'Hydrastis canadensis', NULL, 'Athlete''s foot, nail infection (C2, C8)', 6),
    ('fungal', 'Allium sativum', NULL, 'Antifungal (BHC Skin)', 7),

    ('shingles', 'Avena sativa', 'milky oats', 'In the shingles formula (BHC Skin)', 1),
    ('shingles', 'Hypericum perforatum', NULL, 'In the shingles formula; check drug interactions (BHC Skin)', 2),
    ('shingles', 'Echinacea spp.', NULL, 'In the shingles formula (BHC Skin)', 3),
    ('shingles', 'Scutellaria lateriflora', NULL, 'In the shingles formula (BHC Skin)', 4),
    ('shingles', 'Mentha piperita', NULL, 'Oil topically to numb pain (BHC Skin)', 5),
    ('shingles', 'Avena sativa', 'colloidal', 'Dust on the skin (BHC Skin)', 6),

    ('cuts', 'Calendula officinalis', NULL, 'Vulnerary, antimicrobial; tincture, poultice, compress, salve (C3, C20)', 1),
    ('cuts', 'Symphytum officinale', 'root', 'Scrapes and abrasions only; never deep wounds (C20, C33)', 2),
    ('cuts', 'Achillea millefolium', NULL, 'Styptic; astringent, antimicrobial, vulnerary (C20, C33)', 3),
    ('cuts', 'Plantago major', NULL, 'Vulnerary in wound wash (C33)', 4),
    ('cuts', 'Lavandula spp.', NULL, 'Essential oil on minor wounds after cleaning (C20)', 5),
    ('cuts', 'Prunella vulgaris', NULL, 'Self heal: vulnerary in wound wash (C33)', 6),
    ('cuts', 'Capsicum annuum', NULL, 'Styptic for profuse bleeding (C20)', 7),

    ('deep_wound', 'Achillea millefolium', NULL, 'Astringent, antimicrobial, and vulnerary (C33)', 1),
    ('deep_wound', 'Mahonia aquifolium', 'root', 'Stops decay and zaps infection; inside and out (C20, C33)', 2),
    ('deep_wound', 'Commiphora molmol', NULL, 'Antimicrobial, astringent (C20, C33)', 3),
    ('deep_wound', 'Larrea tridentata', NULL, 'Chaparral: infected wounds and animal bites; hard on the liver (C20, C68)', 4),
    ('deep_wound', 'Echinacea spp.', NULL, 'External and internal for infected wounds (C20)', 5),
    ('deep_wound', 'Usnea spp.', NULL, 'Antimicrobial, antifungal (C20)', 6),
    ('deep_wound', 'Ceanothus americanus', NULL, 'Red root leaf: astringent (C33)', 7),
    ('deep_wound', 'Hamamelis virginiana', NULL, 'Astringent, anti-inflammatory (C20)', 8),
    ('deep_wound', 'Ginkgo biloba', NULL, 'Lesions into the dermis with poor circulation (C68)', 9),

    ('burns', 'Aloe vera', NULL, 'Fresh gel: cooling and healing; never on staph (C15, C20)', 1),
    ('burns', 'Opuntia spp.', 'pad, fruit, flower', 'Prickly pear: substitute for aloe (C20)', 2),
    ('burns', 'Lavandula spp.', NULL, 'Essential oil in honey; hydrosol (C15, C38)', 3),
    ('burns', 'Calendula officinalis', NULL, 'Anti-inflammatory, emollient (C20)', 4),
    ('burns', 'Hypericum perforatum', NULL, 'Anti-inflammatory, topically (C20)', 5),
    ('burns', 'Stellaria media', NULL, 'Chickweed oil for sunburn (C17)', 6),
    ('burns', 'Achillea millefolium', NULL, 'Anti-inflammatory, emollient (C20)', 7),

    ('bites', 'Plantago major', NULL, 'Pulls out stings and splinters; oil for bites (C1, C17, C20)', 1),
    ('bites', 'Achillea millefolium', NULL, 'Salve after cleaning, compress, or liniment (C20)', 2),
    ('bites', 'Prunus persica', 'leaf', 'Peach leaf topically for stings and bug bites (C27)', 3),
    ('bites', 'Lavandula spp.', NULL, 'Oil for bites (C17)', 4),
    ('bites', 'Thuja occidentalis', NULL, 'Essential oil on a tick site (C20)', 5),
    ('bites', 'Andrographis paniculata', NULL, 'After tick exposure; not in pregnancy (C20, herb profile)', 6),
    ('bites', 'Astragalus membranaceus', NULL, 'Immune support after tick exposure (C20)', 7),

    ('itchy_rash', 'Oenothera biennis', NULL, 'Evening primrose oil internally for poison oak (C20)', 1),
    ('itchy_rash', 'Stellaria media', NULL, 'Cooling, antipruritic; rash (C1, C17)', 2),
    ('itchy_rash', 'Plantago major', NULL, 'Oil for rashes and stings (C17)', 3),
    ('itchy_rash', 'Aloe vera', NULL, 'Cooling on rash (C15)', 4),
    ('itchy_rash', 'Symphytum officinale', 'leaf', 'The "itch that rashes" (C68)', 5),

    ('bruises_scars', 'Arnica montana', NULL, 'Oil for strains, sprains, bruises (C17)', 1),
    ('bruises_scars', 'Boswellia sacra', NULL, 'Frankincense salve with arnica (C68)', 2),
    ('bruises_scars', 'Centella asiatica', 'aerial parts', 'Scar tissue; prevents keloids (C17, C68)', 3),
    ('bruises_scars', 'Hamamelis virginiana', NULL, 'Breaks up scar tissue (C69)', 4),

    ('skin_dry', 'Calendula officinalis', NULL, 'Moistening for dry skin (C23)', 1),
    ('skin_dry', 'Centella asiatica', 'aerial parts', 'Moistening; cold infusion for skin (C23, C50)', 2),
    ('skin_dry', 'Rosa spp.', 'hips', 'Rosehip oil holds the skin''s pH (C68)', 3),
    ('skin_dry', 'Equisetum arvense', NULL, 'Silica for hair, skin, nails (C2, C8)', 4),
    ('skin_dry', 'Urtica dioica', 'leaf', 'Dry skin of blood deficiency (HH W1)', 5),

    ('skin_oily', 'Mahonia aquifolium', 'root', 'Drying; berberines act on the liver (C23)', 1),
    ('skin_oily', 'Arctium lappa', NULL, 'Chronic acne and skin disorders (C45)', 2),

    ('skin_excess', 'Taraxacum officinale', 'root', 'Liver cooling (C36)', 1),
    ('skin_excess', 'Arctium lappa', NULL, 'Liver cooling (C36)', 2),
    ('skin_excess', 'Urtica dioica', 'leaf', 'Nerve cooling; calms liver excitability (C36)', 3),
    ('skin_excess', 'Euphrasia spp.', NULL, 'Nerve cooling; calms liver excitability (C36)', 4),

    ('skin_deficient', 'Calendula officinalis', NULL, 'Stimulates circulation; poorly healing stasis wounds (C36, C68)', 1),
    ('skin_deficient', 'Zanthoxylum americanum', NULL, 'Prickly ash: stimulates circulation (C36)', 2),
    ('skin_deficient', 'Stillingia sylvatica', NULL, 'Queen''s delight: stimulates circulation (C36)', 3),
    ('skin_deficient', 'Hydrastis canadensis', NULL, 'Stimulates circulation (C36)', 4),
    ('skin_deficient', 'Panax ginseng', NULL, 'Stimulates the liver (C36)', 5),
    ('skin_deficient', 'Mahonia aquifolium', 'root', 'Stimulates the liver (C36)', 6),
    ('skin_deficient', 'Ginkgo biloba', NULL, 'Lesions from circulatory insufficiency (C68)', 7)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Leafy versus rooty alteratives',
   'The leafy alteratives (cleavers, nettle, red clover, heartsease) are gentle, lymphatic, and diuretic: the place to start with eczema. The rooty, woody alteratives (burdock, yellow dock, Oregon grape, sarsaparilla) are hepatic and stronger: closest to specifics for psoriasis, but often too strong for eczema (BHC Skin).', 20),

  (v_fc, 'safety', 'danger', 'Wound care rules',
   '- **Deep wounds: no comfrey** (it closes up the wound and leaves the problem underneath), **no aloe** in the wound wash (it heals too fast), and **no oils or salves** into open tissue (C33)
- **Never put aloe on a staph infection**: it can seal in the bacteria (C15)
- Clean a wound before applying a salve (C20)', 10),
  (v_fc, 'safety', 'warning', 'Herb cautions',
   '- **Figwort** can produce the opposite of the desired result in some people: cut back if the skin flares (BHC Skin)
- **Rooty alteratives** can aggravate eczema instead of healing it (BHC Skin)
- **Poke root:** start at 1 drop and build slowly; it can bring out rashes as waste moves; not for children in the psoriasis formula (BHC Skin, C67, C68)
- **Licorice** internally can flare eczema before it improves (C68)
- **Chaparral** is hard on the liver (C68)
- **Strong hepatic alteratives** for boils: take care with dosage (BHC Skin)
- **Astragalus** aggravates damp and fungal conditions (C71)
- **Essential oils:** lavender is the only one safe to apply neat; cinnamon and clove irritate the skin (C2, C38)
- **Dong quai** applied topically increases photosensitivity; not with blood thinners, pregnancy, or heavy bleeding (C68)
- **Gotu kola:** not in pregnancy (C68)
- **Andrographis:** not in pregnancy or lactation (herb profile)', 20),

  (v_fc, 'D', 'note', 'The wound wash',
   '- **Astringents** (tone tissue, stimulate immunity): yarrow, red root leaf, witch hazel, oak, green tea, bearberry (C33, C68)
- **Antimicrobials**: tea tree, rosemary, thyme, oregano, yarrow, Oregon grape, myrrh, chaparral, goldenseal, usnea, bee balm, neem (C33, C68)
- **Vulneraries**: plantain, calendula, lavender, chamomile, self heal, chickweed, St. John''s wort, marshmallow, helichrysum (C33, C68)
- Steep 45-60 minutes, strain well, and keep in a thermos (C33)', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'skin-oils', 'Infused Oils and Topicals', 'Lookup',
   'Herbal oils and topicals from your notes. Tap a pattern to jump there.',
   NULL,
   '{"columns": ["Herb", "Use", "Source"], "rows": [
     {"cells": ["Calendula oil", "Vulnerary, emollient, cools inflammation; skin pH", "C17, C68"], "node_keys": ["cuts", "eczema_topical"]},
     {"cells": ["Chickweed oil", "Cooling, antipruritic; rash and sunburn. Wilt a day, use half-dry", "C1, C17"], "node_keys": ["itchy_rash", "burns"]},
     {"cells": ["Plantain oil", "Drawing, anti-inflammatory; bites, rashes, stings", "C17"], "node_keys": ["bites"]},
     {"cells": ["Lavender oil", "Cooling, antiseptic; bites and burns", "C17"], "node_keys": ["burns", "bites"]},
     {"cells": ["Arnica oil", "Strains, sprains, bruises", "C17"], "node_keys": ["bruises_scars"]},
     {"cells": ["Gotu kola oil", "Scar tissue, with gua sha", "C17"], "node_keys": ["bruises_scars"]},
     {"cells": ["Rosehip oil", "Holds the skin''s acid mantle (pH 4.0-4.2)", "C68"], "node_keys": ["skin_dry"]},
     {"cells": ["Jojoba, sesame, olive", "Carrier oils for eczema", "C68"], "node_keys": ["eczema_topical"]},
     {"cells": ["Comfrey (leaf) wash or oil", "The \"itch that rashes\" phase of eczema", "C68"], "node_keys": ["eczema_topical"]},
     {"cells": ["Comfrey and helichrysum salve", "Skin healing after the antimicrobial phase", "C20"], "node_keys": ["deep_wound"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'constitution', 'Skin Excess and Deficiency', 'Lookup',
   'From Constitution I (C36).',
   NULL,
   '{"columns": ["Picture", "Approach", "Herbs"], "rows": [
     {"cells": ["Excess: toxin buildup", "Cool the liver", "dandelion root, burdock root"], "node_keys": ["skin_excess"]},
     {"cells": ["Excess: reactive nerves", "Cool the nerves; decrease liver excitability", "nettle, eyebright"], "node_keys": ["skin_excess"]},
     {"cells": ["Deficiency: poor circulation", "Stimulate circulation", "calendula, prickly ash, Queen''s delight, goldenseal root"], "node_keys": ["skin_deficient"]},
     {"cells": ["Deficiency: sluggish liver", "Stimulate the liver", "Panax ginseng, Oregon grape root"], "node_keys": ["skin_deficient"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Cleavers, nettle, red clover (1 part each)", "Eczema; up to 5 ml 3x/day plus nettle or cleavers infusion", "BHC Skin"], "node_keys": ["eczema_leafy"]},
     {"cells": ["Cleavers, burdock, figwort (1 part each)", "Persistent eczema; 2.5 ml building to 5 ml 3x/day", "BHC Skin"], "node_keys": ["eczema_stubborn"]},
     {"cells": ["Nettle 2, red clover 2 + 1 part dyspnea formula", "Atopic eczema with asthma; up to 5 ml 3x/day", "BHC Skin"], "node_keys": ["eczema_allergic"]},
     {"cells": ["Calendula, licorice, dong quai, gotu kola", "Dermatitis", "C68"], "node_keys": ["dermatitis_dry"]},
     {"cells": ["Burdock, yellow dock, cleavers, skullcap (1 part each)", "Psoriasis; up to 5 ml 3x/day plus nettle or cleavers infusion", "BHC Skin"], "node_keys": ["psoriasis_core"]},
     {"cells": ["Burdock, yellow dock, Baikal skullcap", "Psoriasis (David Hoffmann); add vervain with anxiety", "C68"], "node_keys": ["psoriasis_core"]},
     {"cells": ["Burdock, yellow dock, cleavers, valerian, vervain (1 part each)", "Psoriasis with anxiety and tension", "BHC Skin"], "node_keys": ["psoriasis_anxiety"]},
     {"cells": ["Burdock 2, yellow dock 2, cleavers 2, valerian 1, hawthorn 1, linden 1, yarrow 1", "Psoriasis with hypertension; plus garlic", "BHC Skin"], "node_keys": ["psoriasis_htn"]},
     {"cells": ["Burdock 2, yellow dock 2, sarsaparilla 2, poke root 1, valerian 1", "Stubborn psoriasis; not for children", "BHC Skin"], "node_keys": ["psoriasis_stubborn"]},
     {"cells": ["Blue flag, burdock, echinacea, cleavers (1 part each)", "Acne; plus nettle infusion and a calendula-witch hazel wash", "BHC Skin"], "node_keys": ["acne"]},
     {"cells": ["Echinacea 3, cleavers 2, yellow dock 1, poke root 1", "Boils; plus fresh nettle infusion twice a day", "BHC Skin"], "node_keys": ["boils"]},
     {"cells": ["Lavender and myrrh essential oils (equal parts)", "Athlete''s foot; in rubbing alcohol, then a 3-5% cream", "BHC Skin"], "node_keys": ["fungal"]},
     {"cells": ["Milky oats, St. John''s wort, echinacea, skullcap (1 part each)", "Shingles; up to 5 ml 4x/day", "BHC Skin"], "node_keys": ["shingles"]}
   ]}'::jsonb,
   NULL, 30),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Skin", "BHC Skin, Immune, and Nervous System materials: disorder notes, specific remedies, and prescriptions for eczema, psoriasis, acne, skin eruptions, boils, fungal infections, and shingles"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["HH W1", "Herbal Heart Health (Rosalee de la Foret), Week 1"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C2, C3", "BHC Classes 2-3 - Herbal Actions I and II"]},
     {"cells": ["C8", "BHC Class 8 - Immune System I"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2 and Herbal Oils"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1 and Herbal First Aid"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C33", "BHC Class 33 - Skin 1 and Food Sensitivities"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C38", "BHC Class 38 - Repro II and Perfumes"]},
     {"cells": ["C45", "BHC Class 45 - Liver Detox Pathways"]},
     {"cells": ["C50", "BHC Class 50 - Respiratory IV and Supplements"]},
     {"cells": ["C67", "BHC Class 67 - Thyroid"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]},
     {"cells": ["C69", "BHC Class 69 - Holistic Cancer Support"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["C73", "BHC Class 73 - Blood Sugar and Stroke Case Studies"]}
   ]}'::jsonb,
   NULL, 40);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('cleavers', 'Galium aparine', NULL::text),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('red clover', 'Trifolium pratense', NULL),
    ('heartsease', 'Viola tricolor', NULL),
    ('fumitory', 'Fumaria officinalis', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('burdock root', 'Arctium lappa', NULL),
    ('figwort', 'Scrophularia nodosa', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('goldenseal root', 'Hydrastis canadensis', NULL),
    ('poke root', 'Phytolacca americana', NULL),
    ('blue flag', 'Iris versicolor', NULL),
    ('Baikal skullcap', 'Scutellaria baicalensis', NULL),
    ('mimosa', 'Albizia julibrissin', 'bark'),
    ('white peony', 'Paeonia lactiflora', 'root'),
    ('feverfew', 'Tanacetum parthenium', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('calendula', 'Calendula officinalis', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('chickweed', 'Stellaria media', NULL),
    ('plantain', 'Plantago major', NULL),
    ('comfrey', 'Symphytum officinale', 'root'),
    ('jojoba', 'Simmondsia chinensis', 'Leaf'),
    ('yellow dock', 'Rumex crispus', NULL),
    ('sarsaparilla', 'Smilax spp.', NULL),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('turmeric', 'Curcuma longa', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('vervain', 'Verbena officinalis', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('linden', 'Tilia platyphyllos', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('chaparral', 'Larrea tridentata', NULL),
    ('juniper', 'Juniperus communis', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('tea tree', 'Melaleuca spp.', NULL),
    ('witch hazel', 'Hamamelis virginiana', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('colloidal oatmeal', 'Avena sativa', 'colloidal'),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('peppermint', 'Mentha piperita', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('self heal', 'Prunella vulgaris', NULL),
    ('helichrysum', 'Helichrysum italicum', NULL),
    ('red root', 'Ceanothus americanus', NULL),
    ('oak', 'Quercus spp.', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('thyme', 'Thymus vulgaris', 'leaf'),
    ('oregano', 'Origanum vulgare', NULL),
    ('usnea', 'Usnea spp.', NULL),
    ('bee balm', 'Monarda fistulosa', 'Flowering herb'),
    ('neem', 'Azadirachta indica', 'Leaf'),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('aloe', 'Aloe vera', NULL),
    ('prickly pear', 'Opuntia spp.', 'pad, fruit, flower'),
    ('peach leaf', 'Prunus persica', 'leaf'),
    ('thuja', 'Thuja occidentalis', NULL),
    ('andrographis', 'Andrographis paniculata', NULL),
    ('evening primrose', 'Oenothera biennis', NULL),
    ('arnica', 'Arnica montana', NULL),
    ('frankincense', 'Boswellia sacra', NULL),
    ('rosehip', 'Rosa spp.', 'hips'),
    ('horsetail', 'Equisetum arvense', NULL),
    ('dandelion root', 'Taraxacum officinale', 'root'),
    ('eyebright', 'Euphrasia spp.', NULL),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('Queen''s delight', 'Stillingia sylvatica', NULL),
    ('vitex', 'Vitex agnus-castus', NULL),
    ('black walnut', 'Juglans nigra', NULL),
    ('celery seed', 'Apium graveolens', NULL),
    ('balm of Gilead', 'Populus candicans', NULL),
    ('green tea', 'Camellia sinensis', NULL),
    ('bearberry', 'Arctostaphylos uva-ursi', NULL),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('clove', 'Syzygium aromaticum', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '490: loaded flowchart %', v_slug;
END $$;
