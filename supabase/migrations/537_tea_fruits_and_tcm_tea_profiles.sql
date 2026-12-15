-- 537: Tea fruits and food-grade TCM herbs for the Tea Builder
-- 1. Tea profiles for the TCM herbs that are commonly brewed as everyday teas (goji, jujube,
--    citrus peels, chrysanthemum, honeysuckle and similar). 533 skipped all TCM rows, so these
--    were missing from the "Add herb" search and from blends.
-- 2. A new Apple (dried fruit) herb row with a tea profile. Apple is a food, not in MM, Stockley's,
--    Easley, Hoffmann or Tilgner; energetics follow the common TCM food reading (cool, sweet,
--    moistening) and are marked inferred. herbs.taste holds a single value, so the sour note
--    lives in the tea profile's flavor_notes.
-- All profiles here are first-pass judgments (palatability_inferred = true); edit freely.
SET search_path TO herbal, public;

-- ── Apple ───────────────────────────────────────────────────────────────────
INSERT INTO herbal.herbs
  (common_name, latin_name, plant_part, temperature, moisture, tone, taste,
   temperature_inferred, moisture_inferred, tone_inferred, taste_inferred, synonyms)
SELECT 'Apple', 'Malus domestica', 'fruit', 'cooling', 'moistening', 'neutral', 'sweet',
       true, true, true, true, '{"Dried Apple","Apple Pieces","Malus pumila"}'
WHERE NOT EXISTS (SELECT 1 FROM herbal.herbs WHERE latin_name = 'Malus domestica');

-- ── Tea profiles ────────────────────────────────────────────────────────────
INSERT INTO herbal.herb_tea_profiles
  (herb_id, tea_suitability, palatability, palatability_inferred, flavor_notes, aroma, color, seasons, tea_note, source)
SELECT v.id, v.suit, v.pal, true, v.flavors::text[], v.aroma::text[], v.color, v.seasons::text[], v.note,
       'Inferred (Claude), review welcome'
FROM (VALUES
  ((SELECT id FROM herbal.herbs WHERE latin_name = 'Malus domestica' LIMIT 1),
         'tea', 5, '{sweet,fruity,mildly tart}', '{fruity}', 'amber', '{autumn,winter}',
         'Dried apple pieces sweeten a blend without sugar; chop small and steep 10 min or simmer with spices.'),
  (1548, 'tea', 4, '{sweet,fruity,slightly tart}', '{}', 'red', '{autumn,winter}',
         'Goji. Steep or simmer 10+ min; the plumped berries can be eaten. Stockley''s reports raised INR with warfarin.'),
  (1528, 'tea', 5, '{sweet,caramel,date-like}', '{}', 'amber', '{autumn,winter}',
         'Tear or slice the dates open and simmer 15-20 min for full sweetness. Very damp-forming in large amounts.'),
  (1521, 'tea', 4, '{citrus,bittersweet,pungent}', '{citrusy}', 'orange', '{autumn,winter}',
         'Chen Pi (aged tangerine peel). Steep covered; a small amount brightens and settles digestion.'),
  (1571, 'tea', 3, '{citrus,bitter,pungent}', '{citrusy}', 'orange', '{autumn,winter}',
         'Red tangerine peel; sharper and drier than Chen Pi.'),
  (1594, 'tea_limited', 2, '{sharp citrus,bitter}', '{citrusy}', 'orange', '{spring}',
         'Unripe tangerine peel; strongly moving and drying. Use sparingly.'),
  (1572, 'tea', 4, '{floral,sweet,slightly bitter}', '{floral}', 'yellow', '{summer,autumn}',
         'Ju Hua. Classic with goji for tired eyes. Asteraceae sensitivity.'),
  (1568, 'tea', 4, '{floral,sweet}', '{floral,honey}', 'yellow', '{summer}',
         'Jin Yin Hua. Cooling summer tea; pairs with chrysanthemum.'),
  (1602, 'tea', 3, '{grassy,mild,slightly bitter}', '{herby}', 'green', '{autumn}',
         'Sang Ye. Mild green flavor; often combined with chrysanthemum.'),
  (1644, 'tea', 3, '{grassy,mild,sweet}', '{herby}', 'green', '{summer}',
         'Zhu Ye. Light, cooling summer tea.'),
  (1646, 'tea', 4, '{minty,spicy,aromatic}', '{minty,spicy}', 'green', '{autumn,winter}',
         'Zi Su (perilla). Steep covered and briefly; the aroma is the medicine.'),
  (1564, 'tea', 3, '{minty,anise,earthy}', '{minty}', 'green', '{summer}',
         'Huo Xiang. Steep covered and briefly; for summer-damp digestive upset.'),
  (1547, 'tea', 3, '{sweet,starchy,mild}', '{earthy}', 'yellow', '{summer}',
         'Ge Gen. Decoct 15-20 min.'),
  (1569, 'tea', 3, '{sour,sweet,fruity}', '{}', 'red', '{autumn}',
         'Jin Ying Zi. Astringent rose hip relative; strain well (hairs).'),
  (1586, 'tea', 2, '{bittersweet,earthy}', '{}', 'purple', '{winter}',
         'Nu Zhen Zi. Crush and decoct; pairs with goji as a yin tonic.'),
  (1579, 'tea', 3, '{sweet,slightly bitter,mild}', '{}', 'yellow', '{autumn}',
         'Mai Men Dong. Moistening; decoct 20 min. Avoid with loose stools.'),
  (1546, 'tea', 3, '{pungent,hot,peppery}', '{spicy}', 'yellow', '{winter}',
         'Galangal. Slice thin and decoct; a little goes a long way.'),
  (1604, 'tea', 3, '{pungent,aromatic,cooling-spicy}', '{spicy}', 'brown', '{autumn,winter}',
         'Sha Ren. Crush and add near the end of brewing to keep the aroma.')
) AS v(id, suit, pal, flavors, aroma, color, seasons, note)
WHERE v.id IS NOT NULL
ON CONFLICT (herb_id) DO NOTHING;
