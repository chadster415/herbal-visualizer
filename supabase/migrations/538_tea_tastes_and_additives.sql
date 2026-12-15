-- 538: Six-taste balancing and tea additives for the Tea Builder
-- 1. herb_tea_profiles.tastes: the Ayurvedic six tastes (sweet, sour, salty, pungent, bitter, astringent)
--    each herb brings, dominant taste first. herbs.taste holds only one value, so this list is the one
--    the builder uses for balance. First pass derived from herbs.taste, the flavor notes and an
--    Astringent action, with hand corrections for well-known fruits and teas; edit freely.
-- 2. herb_tea_profiles.additive_kind: fruit, citrus, spice or base. These are the herbs offered to round
--    out a blend's taste.
-- 3. Sixteen new additive herbs (dried fruits, citrus peels, spices and two caffeine-free tea bases).
--    Five-source check: MM has Star Anise (Illicium), Allspice (Pimenta), Strawberry (Fragaria leaf) and
--    Vaccinium leaf; Easley pairs blueberry with bilberry; Stockley's has Rooibos, Honeybush and
--    Grapefruit monographs. Pear, Fig, Date, Raisin, Tart Cherry, Mulberry Fruit, Lime, Vanilla and
--    Cumin are not in any of the five. Energetics are inferred from common food-therapy readings.
SET search_path TO herbal, public;

ALTER TABLE herbal.herb_tea_profiles
  ADD COLUMN IF NOT EXISTS tastes text[] NOT NULL DEFAULT '{}'
    CHECK (tastes <@ ARRAY['sweet','sour','salty','pungent','bitter','astringent']::text[]),
  ADD COLUMN IF NOT EXISTS additive_kind text
    CHECK (additive_kind IN ('fruit','citrus','spice','base'));

-- New additive herbs
INSERT INTO herbal.herbs
  (common_name, latin_name, plant_part, temperature, moisture, tone, taste,
   temperature_inferred, moisture_inferred, tone_inferred, taste_inferred, synonyms, contraindications, contraindications_source)
SELECT v.name, v.latin, v.part, v.temp::herbal.temperature_energetic, v.moist::herbal.moisture_energetic,
       v.tone::herbal.tone_energetic, v.taste::herbal.taste_energetic, true, true, true, true, v.syn::text[], v.contra,
       CASE WHEN v.contra IS NULL THEN NULL ELSE v.csrc END
FROM (VALUES
  ('Pear', 'Pyrus communis', 'fruit', 'cooling', 'moistening', 'neutral', 'sweet', '{"Dried Pear","Asian Pear"}', NULL, 'Common spice-safety guidance'),
  ('Fig', 'Ficus carica', 'fruit', 'neutral', 'moistening', 'neutral', 'sweet', '{"Dried Fig"}', NULL, 'Common spice-safety guidance'),
  ('Date', 'Phoenix dactylifera', 'fruit', 'warming', 'moistening', 'neutral', 'sweet', '{"Dried Date","Medjool Date"}', NULL, 'Common spice-safety guidance'),
  ('Raisin', 'Vitis vinifera', 'fruit', 'neutral', 'moistening', 'neutral', 'sweet', '{Raisins,Sultana,"Dried Grape"}', NULL, 'Common spice-safety guidance'),
  ('Tart Cherry', 'Prunus cerasus', 'fruit', 'neutral', 'neutral', 'toning', 'sour', '{"Dried Cherry","Sour Cherry","Montmorency Cherry"}', NULL, 'Common spice-safety guidance'),
  ('Blueberry', 'Vaccinium corymbosum', 'fruit', 'cooling', 'drying', 'toning', 'sweet', '{"Dried Blueberry","Highbush Blueberry"}', NULL, 'Common spice-safety guidance'),
  ('Strawberry', 'Fragaria x ananassa', 'fruit', 'cooling', 'moistening', 'neutral', 'sweet', '{"Dried Strawberry"}', NULL, 'Common spice-safety guidance'),
  ('Mulberry Fruit', 'Morus alba', 'fruit', 'cooling', 'moistening', 'neutral', 'sweet', '{"Dried Mulberry","White Mulberry","Sang Shen"}', NULL, 'Common spice-safety guidance'),
  ('Grapefruit Peel', 'Citrus paradisi', 'peel', 'cooling', 'drying', 'neutral', 'bitter', '{Grapefruit}', 'Grapefruit peel carries the same furanocoumarins as the juice. Avoid with drugs that interact with grapefruit (Stockley''s: ciclosporin, felodipine, lovastatin, simvastatin, tacrolimus and others).', 'Stockley''s Herbal Medicines Interactions'),
  ('Lime', 'Citrus aurantiifolia', 'peel', 'cooling', 'drying', 'neutral', 'sour', '{"Lime Peel","Key Lime"}', NULL, 'Common spice-safety guidance'),
  ('Star Anise', 'Illicium verum', 'fruit', 'warming', 'drying', 'neutral', 'sweet', '{"Chinese Star Anise","Ba Jiao"}', 'Buy from a trusted spice source: Japanese star anise (Illicium anisatum) is toxic and has turned up as an adulterant. Not for infants.', 'Common spice-safety guidance'),
  ('Vanilla', 'Vanilla planifolia', 'bean', 'warming', 'moistening', 'neutral', 'sweet', '{"Vanilla Bean","Vanilla Pod"}', NULL, 'Common spice-safety guidance'),
  ('Allspice', 'Pimenta dioica', 'berry', 'warming', 'drying', 'neutral', 'pungent', '{Pimento,"Jamaica Pepper"}', NULL, 'Common spice-safety guidance'),
  ('Cumin', 'Cuminum cyminum', 'seed', 'warming', 'drying', 'neutral', 'pungent', '{Jeera,"Cumin Seed"}', NULL, 'Common spice-safety guidance'),
  ('Rooibos', 'Aspalathus linearis', 'leaf', 'cooling', 'neutral', 'neutral', 'sweet', '{"Red Bush","Redbush Tea"}', NULL, 'Common spice-safety guidance'),
  ('Honeybush', 'Cyclopia intermedia', 'leaf', 'cooling', 'neutral', 'neutral', 'sweet', '{Bergtee,Heuningbos}', NULL, 'Common spice-safety guidance')
) AS v(name, latin, part, temp, moist, tone, taste, syn, contra, csrc)
WHERE NOT EXISTS (SELECT 1 FROM herbal.herbs h WHERE h.common_name = v.name AND h.is_tcm = false);

-- Tea profiles for the new herbs
INSERT INTO herbal.herb_tea_profiles
  (herb_id, tea_suitability, palatability, palatability_inferred, flavor_notes, aroma, color, seasons, tea_note, source, tastes, additive_kind)
SELECT h.id, v.suit, v.pal, true, v.flavors::text[], v.aroma::text[], v.color, v.seasons::text[], v.note,
       'Inferred (Claude), review welcome', v.tastes::text[], v.kind
FROM (VALUES
  ('Pear', 'tea', 5, '{sweet,mellow,honeyed}', '{fruity}', 'amber', '{autumn}', 'Dried pear. Moistening; a Chinese food-therapy classic for dry autumn coughs, often simmered with goji or ginger.', '{sweet,astringent}', 'fruit'),
  ('Fig', 'tea', 5, '{sweet,jammy,honey}', '{fruity}', 'amber', '{autumn,winter}', 'Chop dried figs and simmer 10-15 min. Gently laxative in quantity.', '{sweet}', 'fruit'),
  ('Date', 'tea', 5, '{"very sweet",caramel}', '{}', 'amber', '{autumn,winter}', 'Chop and simmer. Very sweet; one date sweetens a whole pot.', '{sweet}', 'fruit'),
  ('Raisin', 'tea', 5, '{sweet,fruity,"slightly tart"}', '{}', 'amber', '{}', 'Dried grape. Simmer or steep 10 min; plump raisins can be eaten.', '{sweet,sour}', 'fruit'),
  ('Tart Cherry', 'tea', 5, '{tart,sweet,fruity}', '{fruity}', 'red', '{summer}', 'Dried tart cherries, the fruit (not Wild Cherry Bark). Steep 10 min.', '{sour,sweet,astringent}', 'fruit'),
  ('Blueberry', 'tea', 5, '{sweet,fruity,"slightly tart"}', '{fruity}', 'purple', '{summer}', 'Dried blueberries. Easley treats blueberry and bilberry as interchangeable; MM lists Vaccinium leaf as a tea.', '{sweet,sour,astringent}', 'fruit'),
  ('Strawberry', 'tea', 5, '{sweet,fruity,tart}', '{fruity}', 'red', '{summer}', 'Dried or freeze-dried strawberry pieces. MM lists the leaf (Fragaria herb) as a standard infusion.', '{sweet,sour}', 'fruit'),
  ('Mulberry Fruit', 'tea', 5, '{sweet,"fig-like","slightly tart"}', '{}', 'purple', '{summer}', 'Dried mulberries (Sang Shen). Sweet and moistening; pairs with goji.', '{sweet,sour}', 'fruit'),
  ('Grapefruit Peel', 'tea_limited', 3, '{bitter,citrus,tart}', '{citrusy}', 'yellow', '{winter}', 'Bright and bitter in small amounts. Check medications first.', '{bitter,sour,pungent}', 'citrus'),
  ('Lime', 'tea', 4, '{sour,citrus,"slightly bitter"}', '{citrusy}', 'green', '{summer}', 'Dried lime peel, or a squeeze of fresh lime after steeping. Not the same as lime blossom (Linden).', '{sour,bitter}', 'citrus'),
  ('Star Anise', 'tea', 5, '{sweet,"licorice-like",warm}', '{spicy}', 'brown', '{autumn,winter}', 'MM: seeds, used like cardamom; standard infusion. Half a pod per pot is plenty.', '{sweet,pungent}', 'spice'),
  ('Vanilla', 'tea', 5, '{sweet,creamy,vanilla}', '{sweet}', 'brown', '{winter}', 'Split and scrape a short piece of bean; steep with the blend.', '{sweet}', 'spice'),
  ('Allspice', 'tea', 4, '{spicy,"clove-like",sweet}', '{spicy}', 'brown', '{autumn,winter}', 'MM: seed, as a simple infusion. Crush 2-3 berries per pot.', '{pungent,sweet,bitter}', 'spice'),
  ('Cumin', 'tea', 3, '{earthy,warm,savory}', '{spicy}', 'yellow', '{autumn,winter}', 'Part of Ayurvedic CCF tea (cumin, coriander, fennel). Lightly crush before steeping.', '{pungent,bitter}', 'spice'),
  ('Rooibos', 'tea', 5, '{sweet,nutty,honey,"mildly astringent"}', '{woodsy}', 'red', '{}', 'Caffeine-free base. Steep 5-10 min; does not turn bitter. Stockley''s: no clinical interactions, and unlike black tea it does not reduce iron absorption.', '{sweet,astringent}', 'base'),
  ('Honeybush', 'tea', 5, '{sweet,honey,fruity}', '{floral}', 'amber', '{}', 'Caffeine-free base, sweeter and lighter than rooibos. Stockley''s: no interactions found.', '{sweet}', 'base')
) AS v(name, suit, pal, flavors, aroma, color, seasons, note, tastes, kind)
JOIN herbal.herbs h ON h.common_name = v.name AND h.is_tcm = false
ON CONFLICT (herb_id) DO NOTHING;

-- Six tastes for every existing tea profile
UPDATE herbal.herb_tea_profiles p
SET tastes = v.tastes::text[]
FROM (VALUES
  (8, '{bitter,pungent}'), -- Asian Devil’s Club
  (9, '{bitter,sweet}'), -- Siberian Ginseng
  (10, '{bitter}'), -- Hardy Rubber Tree
  (11, '{sweet,bitter}'), -- Reishi Mushroom
  (13, '{pungent}'), -- Holy Basil
  (14, '{sweet,bitter}'), -- Ginseng
  (15, '{sweet,bitter}'), -- American Ginseng
  (16, '{bitter,astringent}'), -- Rhodiola
  (17, '{sour,sweet,salty,pungent,bitter}'), -- Schizandra
  (18, '{bitter}'), -- Guduchi
  (20, '{sweet,bitter}'), -- Ashwagandha
  (21, '{pungent,salty}'), -- Garlic
  (22, '{bitter,sweet}'), -- Burdock
  (23, '{bitter,pungent}'), -- Wild Indigo
  (24, '{bitter}'), -- Fringetree
  (25, '{bitter}'), -- Black Cohosh
  (26, '{pungent,bitter}'), -- Echinacea
  (27, '{bitter}'), -- Fumitory
  (28, '{salty}'), -- Cleavers
  (29, '{}'), -- Guaiacum
  (30, '{bitter,astringent}'), -- Goldenseal
  (31, '{bitter,pungent}'), -- Blue Flag
  (32, '{}'), -- Chaparral
  (33, '{bitter}'), -- Oregon Grape
  (34, '{bitter}'), -- Bogbean
  (35, '{}'), -- Poke Root
  (36, '{pungent,bitter}'), -- Pasqueflower
  (37, '{bitter}'), -- Yellow Dock
  (38, '{bitter}'), -- Bloodroot
  (39, '{bitter}'), -- Figwort
  (40, '{sweet}'), -- Sarsaparilla
  (41, '{}'), -- Queen’s Delight
  (42, '{salty,sweet}'), -- Red Clover
  (43, '{salty,bitter,astringent}'), -- Nettle
  (44, '{bitter,pungent,astringent}'), -- Yarrow
  (45, '{sweet}'), -- Marshmallow
  (46, '{sour,astringent}'), -- Bearberry
  (47, '{pungent}'), -- Cayenne
  (48, '{bitter,sweet}'), -- Iceland Moss
  (49, '{salty}'), -- Irish Moss
  (50, '{bitter}'), -- Boneset
  (51, '{bitter,astringent}'), -- Eyebright
  (52, '{bitter,astringent}'), -- Cranesbill
  (53, '{pungent,bitter}'), -- Hyssop
  (54, '{bitter,pungent,astringent}'), -- Elecampane
  (55, '{pungent}'), -- Peppermint
  (56, '{pungent,astringent}'), -- Sage
  (57, '{bitter,sweet}'), -- Elder
  (58, '{bitter,pungent,astringent}'), -- Goldenrod
  (59, '{pungent}'), -- Thyme
  (60, '{sweet}'), -- Coltsfoot
  (61, '{sweet,astringent}'), -- Mullein
  (62, '{bitter,astringent}'), -- Horse Chestnut
  (64, '{pungent,sweet}'), -- Dill
  (65, '{bitter,pungent,salty}'), -- Angelica
  (66, '{pungent,salty}'), -- Celery Seed
  (67, '{bitter}'), -- Pleurisy Root
  (68, '{bitter,pungent}'), -- Birch
  (69, '{sweet,salty}'), -- Borage
  (70, '{bitter,pungent,astringent}'), -- Calendula
  (71, '{salty,astringent}'), -- Shepherd’s Purse
  (72, '{bitter}'), -- Blue Cohosh
  (73, '{sour,sweet,astringent}'), -- Hawthorn
  (74, '{bitter,pungent}'), -- Wild Yam
  (75, '{sweet,pungent,astringent}'), -- Meadowsweet
  (76, '{pungent,sweet}'), -- Fennel
  (77, '{pungent}'), -- Wintergreen
  (78, '{sweet,bitter}'), -- Licorice
  (79, '{bitter,astringent}'), -- Witch Hazel
  (80, '{bitter}'), -- Devil’s Claw
  (81, '{bitter,pungent}'), -- St. John’s Wort
  (82, '{pungent,bitter}'), -- Lavender
  (83, '{sweet}'), -- Mallow
  (84, '{bitter,sweet}'), -- Chamomile
  (85, '{bitter,sweet,astringent}'), -- Plantain
  (86, '{bitter,astringent}'), -- Aspen
  (87, '{bitter,astringent}'), -- Willow
  (88, '{salty}'), -- Chickweed
  (89, '{sweet,astringent}'), -- Comfrey
  (90, '{sweet}'), -- Linden
  (91, '{bitter,sweet}'), -- Fenugreek
  (92, '{sweet}'), -- Slippery Elm
  (93, '{bitter,astringent}'), -- Cramp Bark
  (94, '{bitter,astringent}'), -- Black Haw
  (95, '{sweet}'), -- Corn Silk
  (96, '{pungent,bitter}'), -- Southernwood
  (97, '{bitter}'), -- Wormwood
  (98, '{pungent,sweet}'), -- Caraway
  (99, '{pungent}'), -- Myrrh
  (100, '{pungent,sour}'), -- Coriander
  (101, '{pungent}'), -- Eucalyptus
  (102, '{bitter}'), -- Gentian
  (103, '{pungent,sweet,bitter}'), -- Juniper
  (104, '{pungent,salty,bitter}'), -- Osha
  (105, '{pungent}'), -- Balsam Of Peru
  (106, '{bitter,astringent}'), -- Olive
  (107, '{pungent,sweet}'), -- Marjoram
  (108, '{sweet}'), -- Aniseed
  (109, '{pungent,astringent}'), -- Rosemary
  (110, '{bitter}'), -- Rue
  (111, '{pungent}'), -- Clove
  (112, '{bitter}'), -- Usnea
  (113, '{pungent}'), -- Horseradish
  (114, '{pungent}'), -- Arnica
  (115, '{bitter,pungent}'), -- Mugwort
  (116, '{}'), -- Mustard
  (117, '{bitter}'), -- Gravel Root
  (118, '{salty}'), -- Bladderwrack
  (119, '{sour,astringent,pungent}'), -- Bayberry
  (120, '{pungent}'), -- Parsley
  (121, '{bitter}'), -- Feverfew
  (122, '{bitter,sweet}'), -- Dandelion
  (123, '{bitter,pungent}'), -- Prickly Ash
  (124, '{pungent,sour}'), -- Ginger
  (125, '{pungent,sweet}'), -- Wild Carrot
  (126, '{bitter}'), -- Sundew
  (127, '{pungent,sweet,sour}'), -- Cardamom
  (128, '{bitter}'), -- California Poppy
  (129, '{bitter}'), -- Hops
  (130, '{bitter}'), -- Wild Lettuce
  (131, '{bitter}'), -- Motherwort
  (132, '{pungent,bitter}'), -- Lobelia
  (133, '{bitter,pungent,astringent}'), -- Bugleweed
  (134, '{sour,pungent,sweet}'), -- Lemon Balm
  (135, '{}'), -- Pennyroyal
  (136, '{bitter,pungent,astringent}'), -- Catnip
  (137, '{bitter}'), -- Passionflower
  (138, '{salty,pungent}'), -- Kava
  (140, '{bitter,sweet,astringent}'), -- Wild Cherry Bark
  (142, '{bitter}'), -- Skullcap
  (143, '{bitter}'), -- Skunk Cabbage
  (144, '{pungent,bitter}'), -- Damiana
  (145, '{bitter,pungent}'), -- Valerian
  (146, '{bitter}'), -- Vervain
  (147, '{bitter,astringent}'), -- Black Catechu
  (148, '{bitter,astringent}'), -- Agrimony
  (149, '{bitter,astringent,sweet}'), -- Tea
  (150, '{bitter,astringent}'), -- Kola
  (151, '{salty,astringent}'), -- Horsetail
  (152, '{astringent}'), -- Bistort
  (153, '{sour,astringent}'), -- Oak
  (154, '{bitter,astringent}'), -- Rhubarb
  (155, '{bitter,astringent}'), -- Raspberry
  (156, '{bitter,astringent}'), -- Blackberry
  (157, '{bitter,astringent}'), -- Periwinkle
  (158, '{bitter}'), -- Barberry
  (159, '{bitter}'), -- Centaury
  (160, '{bitter}'), -- Horehound
  (161, '{pungent}'), -- Tansy
  (162, '{bitter}'), -- Coleus
  (163, '{bitter}'), -- Lily Of The Valley
  (164, '{bitter,astringent}'), -- Scotch Broom
  (165, '{sweet,bitter}'), -- Ginkgo
  (166, '{bitter}'), -- Squill
  (167, '{pungent,sweet}'), -- Cinnamon
  (170, '{bitter}'), -- Celandine
  (171, '{bitter}'), -- Balmony
  (172, '{bitter}'), -- Artichoke
  (173, '{bitter}'), -- Wahoo
  (174, '{bitter}'), -- Butternut
  (175, '{bitter}'), -- Black Root
  (176, '{bitter,pungent}'), -- Boldo
  (178, '{salty,sweet}'), -- Oat
  (179, '{sweet}'), -- Couch Grass
  (181, '{pungent,sour}'), -- Buchu
  (182, '{pungent,bitter,astringent}'), -- Stoneroot
  (183, '{}'), -- Pumpkin
  (185, '{bitter}'), -- Pellitory of the Wall
  (186, '{sweet}'), -- Saw Palmetto
  (187, '{bitter}'), -- Condurango
  (188, '{bitter,astringent}'), -- Partridgeberry
  (189, '{pungent}'), -- Nasturtium
  (190, '{bitter,pungent}'), -- Chasteberry
  (191, '{bitter}'), -- English Daisy
  (192, '{bitter}'), -- Ipecac
  (194, '{pungent}'), -- Tolu Balsam
  (195, '{pungent,bitter}'), -- Seneca Snakeroot
  (196, '{}'), -- Balm Of Gilead
  (197, '{sweet,bitter}'), -- Cowslip
  (198, '{salty,sweet}'), -- Violet
  (199, '{pungent,bitter}'), -- Gumweed
  (200, '{sweet}'), -- Lungwort
  (201, '{pungent}'), -- Thuja
  (202, '{sweet}'), -- Aloe
  (203, '{pungent}'), -- Turmeric
  (204, '{bitter}'), -- Buckthorn
  (205, '{bitter}'), -- Cascara Sagrada
  (206, '{bitter,sweet}'), -- Milk Thistle
  (207, '{bitter,astringent}'), -- Wood Betony
  (208, '{}'), -- Onion
  (211, '{bitter}'), -- Mistletoe
  (212, '{bitter}'), -- Black Horehound
  (213, '{bitter}'), -- Roman Chamomile
  (216, '{bitter}'), -- Senna
  (217, '{bitter}'), -- Coffee
  (218, '{bitter}'), -- Guarana
  (220, '{astringent}'), -- Rhatany
  (221, '{pungent}'), -- Narrow-Leaf Echinacea
  (222, '{bitter}'), -- Stonebreaker
  (223, '{sweet}'), -- Rehmannia
  (224, '{bitter}'), -- Bupleurum
  (225, '{sweet}'), -- Astragalus
  (226, '{salty}'), -- Shiitake
  (227, '{bitter}'), -- Kutki
  (228, '{}'), -- Pilewort
  (274, '{bitter,sweet}'), -- Privet
  (288, '{pungent,bitter,astringent}'), -- Black Walnut
  (291, '{bitter}'), -- Pau D'arco
  (296, '{bitter,pungent}'), -- Hydrangea
  (302, '{pungent}'), -- Tea Tree
  (309, '{pungent}'), -- Yerba Mansa
  (313, '{pungent}'), -- Sassafras
  (320, '{sweet}'), -- Peach
  (338, '{}'), -- Pill-Bearing Spurge
  (340, '{bitter}'), -- Poppy
  (406, '{pungent}'), -- Oregano
  (407, '{pungent,sour}'), -- Bergamot
  (410, '{pungent}'), -- Asian Mint
  (412, '{pungent,sour}'), -- Dwarf Pine
  (413, '{bitter}'), -- Sandalwood
  (414, '{}'), -- Benzoin
  (420, '{pungent,sweet}'), -- Basil
  (448, '{bitter}'), -- Ma Huang
  (450, '{}'), -- Khella
  (469, '{pungent,sour}'), -- Scots Pine
  (535, '{sour,bitter}'), -- Lemon
  (570, '{}'), -- Cypress
  (579, '{sweet,pungent}'), -- California Spikenard
  (586, '{bitter}'), -- Western Coltsfoot
  (590, '{pungent,sweet,bitter}'), -- Yerba Santa
  (591, '{bitter,pungent}'), -- Devil's Club
  (615, '{bitter,astringent}'), -- Kola Nut
  (617, '{bitter}'), -- Yerba Mate
  (645, '{bitter}'), -- Yellow Jasmine
  (742, '{pungent}'), -- Neroli
  (743, '{pungent}'), -- Clary Sage
  (745, '{pungent}'), -- Ylang Ylang
  (748, '{sweet,bitter,pungent}'), -- Sweet Orange
  (831, '{sweet,pungent}'), -- Helichrysum
  (849, '{sour,sweet,astringent}'), -- Rose
  (850, '{sweet,astringent}'), -- Rose
  (851, '{sweet}'), -- Maca
  (852, '{sweet,bitter}'), -- Shatavari
  (853, '{bitter}'), -- Silk Tassel
  (877, '{pungent}'), -- Guggul
  (882, '{sour,astringent,sweet,bitter,pungent}'), -- Indian Gooseberry
  (885, '{salty}'), -- Alfalfa
  (956, '{bitter}'), -- Dan Shen
  (980, '{pungent,bitter}'), -- Lomatium
  (981, '{bitter,astringent}'), -- Red Root
  (982, '{sweet}'), -- Prince Seng
  (983, '{bitter}'), -- Blue Vervain
  (1009, '{sweet,salty,pungent}'), -- Dong Quai
  (1014, '{bitter,astringent}'), -- Lady's Mantle
  (1058, '{bitter}'), -- Life Root
  (1083, '{sweet,pungent}'), -- Cinnamon Bark
  (1102, '{sour}'), -- Sorrel
  (1122, '{bitter}'), -- Goat's Rue
  (1124, '{bitter}'), -- Blessed Thistle
  (1139, '{}'), -- Evening Primrose
  (1160, '{sweet,sour,astringent}'), -- Bilberry
  (1212, '{sour,astringent,sweet}'), -- Cranberry
  (1240, '{salty}'), -- Heartsease
  (1248, '{}'), -- Ocotillo
  (1252, '{sweet}'), -- Solomon's Seal
  (1253, '{astringent}'), -- Manzanita
  (1402, '{astringent,bitter}'), -- Parsley Piert
  (1521, '{sour,sweet,bitter,pungent}'), -- Tangerine Peel
  (1528, '{sweet}'), -- Jujube / Chinese Red Date
  (1546, '{pungent}'), -- Galangal Rhizome
  (1547, '{sweet}'), -- Kudzu Root
  (1548, '{sweet,sour}'), -- Wolfberry Fruit
  (1564, '{pungent,sweet}'), -- Agastache / Patchouli
  (1568, '{sweet}'), -- Honeysuckle Flower
  (1569, '{sour,sweet}'), -- Cherokee Rose Fruit
  (1571, '{sour,bitter,pungent}'), -- Red Tangerine Peel
  (1572, '{sweet,bitter}'), -- Chrysanthemum Flower
  (1579, '{sweet,bitter}'), -- Ophiopogon Tuber
  (1586, '{sweet,bitter}'), -- Ligustrum Fruit
  (1594, '{sour,bitter}'), -- Green Tangerine Peel (Unripe)
  (1595, '{pungent,sweet}'), -- Nutmeg
  (1597, '{bitter}'), -- Frankincense
  (1602, '{bitter}'), -- Mulberry Leaf
  (1604, '{pungent}'), -- Cardamom Fruit
  (1644, '{sweet}'), -- Bamboo Leaf
  (1646, '{pungent}'), -- Perilla Leaf and Stem
  (1648, '{bitter}'), -- Dandelion
  (1649, '{salty}'), -- Nettle
  (1650, '{sweet}'), -- Comfrey
  (1651, '{sour,sweet,astringent}'), -- Elder
  (1652, '{sour,astringent}'), -- Hawthorn
  (1855, '{bitter}'), -- Ragwort
  (1860, '{}'), -- Black Mustard
  (1861, '{}'), -- White Mustard
  (2226, '{bitter,pungent}'), -- Asian Devil's Club
  (2227, '{bitter}'), -- Chicory
  (2228, '{bitter}'), -- Corydalis
  (2229, '{bitter}'), -- Gotu Kola
  (2230, '{astringent}'), -- Grape Seed
  (2231, '{pungent,bitter}'), -- Grindelia
  (2232, '{bitter}'), -- Gymnema
  (2233, '{sour,astringent}'), -- Hibiscus
  (2234, '{sweet}'), -- Japanese Honeysuckle
  (2235, '{sour,sweet}'), -- Lemon Verbena
  (2236, '{salty}'), -- Lovage
  (2237, '{bitter}'), -- Madder
  (2238, '{sour,bitter}'), -- White Peony
  (2239, '{pungent,astringent}'), -- Pipsissewa
  (2240, '{sweet}'), -- Psyllium
  (2241, '{sour,astringent}'), -- White Oak
  (2242, '{bitter,astringent}'), -- White Pond Lily
  (2243, '{bitter}'), -- Yohimbe
  (2244, '{bitter}'), -- Yucca
  (2245, '{pungent,bitter}'), -- Zedoary
  (2246, '{pungent,sweet}'), -- Agastache
  (2247, '{bitter}'), -- Bupleurum (chinense)
  (2248, '{salty}'), -- Kelp (Laminaria)
  (2249, '{salty}'), -- Kelp (Saccharina)
  (2250, '{bitter}'), -- Lesser Periwinkle
  (2251, '{}'), -- Caper Spurge
  (2253, '{bitter}'), -- Silk Tassel (elliptica)
  (2274, '{bitter}'), -- Chinese Skullcap
  (2285, '{sweet,bitter}'), -- Silk Tree
  (2287, '{salty,sweet}'), -- Oat
  (2288, '{salty}'), -- Oat
  (2338, '{bitter}'), -- Mulberry Leaf
  (2350, '{bitter}'), -- Peyote
  (2363, '{pungent}'), -- Spilanthes
  (2381, '{bitter}'), -- Bacopa
  (2407, '{sweet}'), -- Codonopsis
  (2437, '{bitter}'), -- Self Heal
  (2461, '{}'), -- Jamaican Dogwood
  (2479, '{sweet,pungent}'), -- Spikenard
  (2498, '{pungent}'), -- Black Pepper
  (2556, '{bitter}'), -- Bitter Melon
  (2573, '{bitter,sweet}'), -- Saffron
  (2574, '{bitter,sweet}'), -- Guayusa
  (2575, '{bitter}'), -- Velvet Bean
  (2598, '{}'), -- Aconite
  (2599, '{}'), -- Dogbane
  (2600, '{}'), -- Belladonna
  (2601, '{}'), -- Cannabis
  (2602, '{bitter}'), -- Gravel Root
  (2603, '{}'), -- Ignatia
  (2604, '{}'), -- Nux Vomica
  (2605, '{}'), -- Podophyllum
  (2606, '{}'), -- Poison Ivy
  (2607, '{pungent,sweet}'), -- Spearmint
  (2608, '{}'), -- Veratrum
  (2609, '{}'), -- Yellow Parilla
  (2610, '{bitter}'), -- Aletris
  (2611, '{}'), -- Bryonia
  (2612, '{}'), -- Turkey Corn
  (2613, '{sour,sweet}'), -- Fireweed
  (2614, '{bitter}'), -- Henbane
  (2615, '{}'), -- Calabar Bean
  (2616, '{}'), -- Night-Blooming Cereus
  (2617, '{bitter}'), -- False Unicorn
  (2618, '{}'), -- Sticta
  (2619, '{}'), -- Jalap
  (2620, '{}'), -- Poison Hemlock
  (2621, '{}'), -- Strophanthus
  (2622, '{}'), -- Stramonium
  (2623, '{bitter}'), -- Japanese Knotweed
  (2624, '{bitter}'), -- Pedicularis
  (2625, '{bitter}'), -- Fo Ti
  (2626, '{}'), -- Trillium
  (2627, '{bitter}'), -- Yellow Pond Lily
  (2628, '{}'), -- Wild Ginger
  (2629, '{bitter}'), -- Andrographis
  (2632, '{sweet}'), -- Lion's Mane Mushroom
  (2633, '{sweet}'), -- Maitake
  (2634, '{sweet,salty}'), -- Cordyceps
  (2635, '{bitter}'), -- Cotton Root Bark
  (2636, '{sour}'), -- Lemongrass
  (2637, '{sour,astringent}'), -- Sumac
  (2638, '{bitter}'), -- Neem
  (2639, '{pungent}'), -- Bee Balm
  (2640, '{astringent}'), -- Bidens
  (2642, '{bitter}'), -- Agarita
  (2643, '{sour}'), -- Pine Needles
  (2645, '{pungent}'), -- Asafetida
  (2646, '{bitter,astringent}'), -- Cat's Claw
  (2653, '{}'), -- Bleeding Heart
  (2746, '{sweet}'), -- Silk Tree
  (2747, '{pungent}'), -- Nigella (Black Seed)
  (2748, '{sweet}'), -- Prickly Pear (Nopal)
  (2749, '{bitter,sweet,astringent}'), -- Cacao
  (2750, '{sweet}'), -- Chinese Yam
  (2751, '{pungent}'), -- California Bay Laurel
  (2752, '{pungent}'), -- Calamus
  (2753, '{}'), -- Pomegranate
  (2754, '{bitter,sweet}'), -- Chaga
  (2755, '{pungent,bitter}'), -- Dahhurian Angelica
  (2756, '{pungent,sweet}'), -- Mexican Marigold
  (2758, '{}'), -- Rauwolfia
  (2759, '{sweet,sour,astringent}') -- Apple
) AS v(id, tastes)
WHERE p.herb_id = v.id;

-- Additive kinds for herbs already in the DB
UPDATE herbal.herb_tea_profiles p
SET additive_kind = v.kind
FROM (VALUES
  (17, 'fruit'),
  (73, 'fruit'),
  (76, 'spice'),
  (100, 'spice'),
  (108, 'spice'),
  (111, 'spice'),
  (124, 'spice'),
  (127, 'spice'),
  (149, 'base'),
  (167, 'spice'),
  (407, 'citrus'),
  (535, 'citrus'),
  (748, 'citrus'),
  (849, 'fruit'),
  (882, 'fruit'),
  (1083, 'spice'),
  (1160, 'fruit'),
  (1212, 'fruit'),
  (1521, 'citrus'),
  (1528, 'fruit'),
  (1546, 'spice'),
  (1548, 'fruit'),
  (1569, 'fruit'),
  (1571, 'citrus'),
  (1595, 'spice'),
  (1604, 'spice'),
  (1651, 'fruit'),
  (2233, 'fruit'),
  (2498, 'spice'),
  (2749, 'base'),
  (2759, 'fruit')
) AS v(id, kind)
WHERE p.herb_id = v.id;
