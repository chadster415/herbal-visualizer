-- Fill missing herbs.plant_part from the parts recorded in herb_absorption_batches
-- (Tincture Ratio Calculator spreadsheet). Values use the Menstruum Calculator's
-- plant_part vocabulary so the absorption category auto-detects.
-- Only touches herbs whose plant_part is still NULL.
UPDATE herbal.herbs h
SET plant_part = v.part
FROM (VALUES
  (118, 'thallus'),        -- Bladderwrack (sheet: whole)
  (983, 'aerial parts'),   -- Blue Vervain (sheet: AP)
  (128, 'whole herb'),     -- California Poppy (sheet: whole)
  (127, 'fruit'),          -- Cardamom (sheet: pods)
  (205, 'bark'),           -- Cascara Sagrada
  (136, 'aerial parts'),   -- Catnip (sheet: AP / leaf)
  (28,  'aerial parts'),   -- Cleavers (sheet: AP)
  (144, 'leaf'),           -- Damiana
  (76,  'seed'),           -- Fennel
  (91,  'seed'),           -- Fenugreek
  (39,  'aerial parts'),   -- Figwort (sheet: AP)
  (102, 'root'),           -- Gentian
  (124, 'rhizome'),        -- Ginger (sheet: root)
  (13,  'aerial parts'),   -- Holy Basil / Tulsi (sheet: AP)
  (82,  'flower'),         -- Lavender
  (78,  'root'),           -- Licorice
  (45,  'root'),           -- Marshmallow (latin-name override still maps to Mucilaginous roots)
  (42,  'flower'),         -- Red Clover
  (981, 'root'),           -- Red Root
  (109, 'leaf'),           -- Rosemary
  (186, 'berry'),          -- Saw Palmetto
  (17,  'berry'),          -- Schisandra
  (142, 'aerial parts'),   -- Skullcap (sheet: AP)
  (81,  'flowering tops'), -- St. John's Wort (sheet: leaf and flower)
  (145, 'root'),           -- Valerian
  (130, 'whole herb'),     -- Wild Lettuce (sheet: whole)
  (309, 'whole herb')      -- Yerba Mansa (sheet: whole)
) AS v(id, part)
WHERE h.id = v.id AND h.plant_part IS NULL;
