-- Fill plant_part for herbs where it was NULL, mostly TCM fruits and seeds.
-- The Tea Builder reads plant_part to decide decoction vs infusion and to
-- estimate grams per teaspoon; with no part these herbs were treated as light
-- leaf material and infused.

UPDATE herbal.herbs h
SET plant_part = v.part
FROM (VALUES
  -- TCM fruits
  (1635, 'fruit'),      -- Alpinia Fruit (Yi Zhi Ren)
  (1604, 'fruit'),      -- Amomum Fruit (Sha Ren)
  (1639, 'fruit'),      -- Bitter Orange Fruit
  (1507, 'fruit'),      -- Caltrop Fruit
  (1569, 'fruit'),      -- Cherokee Rose Fruit
  (1517, 'fruit'),      -- Cocklebur Fruit
  (1624, 'fruit'),      -- Evodia Fruit
  (1574, 'fruit'),      -- Forsythia Fruit
  (1642, 'fruit'),      -- Gardenia Fruit
  (1528, 'fruit'),      -- Jujube / Chinese Red Date
  (1586, 'fruit'),      -- Ligustrum Fruit
  (1516, 'fruit'),      -- Psoralea Fruit
  (1524, 'fruit'),      -- Sichuan Pagoda Tree Fruit
  (1556, 'fruit'),      -- Terminalia Fruit
  (1549, 'fruit'),      -- Trichosanthes Fruit
  (1548, 'fruit'),      -- Wolfberry Fruit
  -- TCM seeds and kernels
  (1629, 'seed'),       -- Apricot Kernel
  (1515, 'seed'),       -- Betel Nut / Areca Seed
  (1511, 'seed'),       -- Biota Seed
  (1591, 'seed'),       -- Euryale Seed
  (1605, 'seed'),       -- Flattened Milkvetch Seed
  (1575, 'seed'),       -- Lotus Seed
  (1573, 'seed'),       -- Lychee Seed
  (1620, 'seed'),       -- Pepperweed Seed
  (1616, 'seed'),       -- Sour Jujube Seed
  (1570, 'seed'),       -- Tangerine Seed
  -- TCM peels
  (1594, 'peel'),       -- Green Tangerine Peel
  (1571, 'peel'),       -- Red Tangerine Peel
  (1521, 'peel'),       -- Tangerine Peel
  -- Mulberry and Lycium parts
  (1602, 'leaf'),       -- Mulberry Leaf (TCM)
  (2338, 'leaf'),       -- Mulberry Leaf
  (1601, 'stem'),       -- Mulberry Mistletoe Stem
  (1600, 'root bark'),  -- Mulberry Root Bark
  (1603, 'twig'),       -- Mulberry Twig
  (1534, 'root bark'),  -- Lycium Root Bark
  -- Western herbs
  (108, 'seed'),        -- Aniseed
  (66, 'seed'),         -- Celery Seed
  (158, 'root bark'),   -- Barberry
  (119, 'root bark'),   -- Bayberry
  (46, 'leaf'),         -- Bearberry (Uva ursi)
  (1160, 'fruit'),      -- Bilberry
  (1212, 'fruit'),      -- Cranberry
  (190, 'fruit'),       -- Chasteberry
  (882, 'fruit'),       -- Indian Gooseberry (Amla)
  (188, 'aerial parts') -- Partridgeberry
) AS v(id, part)
WHERE h.id = v.id
  AND (h.plant_part IS NULL OR h.plant_part = '');
