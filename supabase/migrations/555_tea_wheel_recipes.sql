-- Tea Blending Wheel (Herbal Academy): 12 wheel blends as "Wheel: <base herb>" recipes.
-- Each wheel blend = 1 base herb (3 parts) + one Balance herb (2 parts, choice of 3) + one Boost herb (1 part,
-- choice of 2). Balance and Boost options use recipe_herbs.choice_group (554); Clone to blend in the Tea
-- Builder takes the first of each and offers the rest first in the swap list.
-- Body systems follow each base herb's wheel actions. No seasons or disorders (the wheel is year-round).
-- Herb picks: Mint = Peppermint; Tulsi = Holy Basil; Elder base and elderberry = Elder (berry), elderflower =
-- Elder (flower); Oat = milky oats + straw (1.5 parts each); Rose = petal; Orange peel = Sweet Orange;
-- Hawthorn = berry; Cinnamon = Cinnamon (Cinnamomum spp.); Marshmallow = root; Nettle = leaf.
-- Cacao's "euphoriant, stimulant" maps to Nervine Stimulant (no euphoriant action in the DB).
-- Uses herbal.add_tea_recipe (re-created in 554); skips recipes that already exist.

SET search_path TO herbal;

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Linden',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Linden (Tilia spp.) flower and bract (hypotensive, nervine, tonic); cooling, moistening, sweet.\n\nMake it with 3 parts linden, 2 parts of one balance herb (raspberry leaf, shatavari or violet) for added support, and 1 part of one boost herb (hawthorn berry or lemongrass) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, moistening; sweet',
  ARRAY['Hypotensive', 'Nervine Relaxant', 'Tonic']::text[],
  1500,
  ARRAY[9, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 90, "q": "3 parts"}, {"id": 155, "q": "2 parts", "g": "balance"}, {"id": 852, "q": "2 parts", "g": "balance"}, {"id": 198, "q": "2 parts", "g": "balance"}, {"id": 73, "q": "1 part", "g": "boost"}, {"id": 2636, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Mint',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Mint (Mentha spp.) leaf (carminative, diaphoretic, nervine); cooling, drying, sweet, bitter.\n\nMake it with 3 parts mint, 2 parts of one balance herb (damiana, hibiscus or lemon balm) for added support, and 1 part of one boost herb (cacao or elderflower) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; sweet, bitter',
  ARRAY['Carminative', 'Diaphoretic', 'Nervine Relaxant']::text[],
  1510,
  ARRAY[11, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 55, "q": "3 parts"}, {"id": 144, "q": "2 parts", "g": "balance"}, {"id": 2233, "q": "2 parts", "g": "balance"}, {"id": 134, "q": "2 parts", "g": "balance"}, {"id": 2749, "q": "1 part", "g": "boost"}, {"id": 57, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Nettle',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Nettle (Urtica dioica) leaf (diuretic, nutritive tonic); cooling, drying, salty.\n\nMake it with 3 parts nettle, 2 parts of one balance herb (shatavari, tulsi or violet) for added support, and 1 part of one boost herb (chamomile or orange peel) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; salty',
  ARRAY['Diuretic', 'Nutritive', 'Tonic']::text[],
  1520,
  ARRAY[12, 14],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 43, "q": "3 parts"}, {"id": 852, "q": "2 parts", "g": "balance"}, {"id": 13, "q": "2 parts", "g": "balance"}, {"id": 198, "q": "2 parts", "g": "balance"}, {"id": 84, "q": "1 part", "g": "boost"}, {"id": 748, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Oat',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Oat (Avena sativa) milky seed and straw (nervine, nutritive tonic); warming, moistening, sweet.\n\nMake it with 3 parts oat, 2 parts of one balance herb (damiana, linden or nettle) for added support, and 1 part of one boost herb (lavender or rose) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb warming, moistening; sweet',
  ARRAY['Nervine Tonic', 'Nutritive', 'Tonic']::text[],
  1530,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "1.5 parts"}, {"id": 2287, "q": "1.5 parts"}, {"id": 144, "q": "2 parts", "g": "balance"}, {"id": 90, "q": "2 parts", "g": "balance"}, {"id": 43, "q": "2 parts", "g": "balance"}, {"id": 82, "q": "1 part", "g": "boost"}, {"id": 850, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Raspberry',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Raspberry (Rubus idaeus) leaf (astringent, nutritive tonic); cooling, drying, sweet, salty.\n\nMake it with 3 parts raspberry, 2 parts of one balance herb (alfalfa, nettle or violet) for added support, and 1 part of one boost herb (hibiscus or mint) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; sweet, salty',
  ARRAY['Astringent', 'Nutritive', 'Tonic']::text[],
  1540,
  ARRAY[24],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 155, "q": "3 parts"}, {"id": 885, "q": "2 parts", "g": "balance"}, {"id": 43, "q": "2 parts", "g": "balance"}, {"id": 198, "q": "2 parts", "g": "balance"}, {"id": 2233, "q": "1 part", "g": "boost"}, {"id": 55, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Tulsi',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Tulsi (Ocimum tenuiflorum) aerial parts (adaptogen, hypoglycemic, nervine); warming, drying, sweet, salty.\n\nMake it with 3 parts tulsi, 2 parts of one balance herb (alfalfa, chamomile or elderberry) for added support, and 1 part of one boost herb (rose or lemongrass) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb warming, drying; sweet, salty',
  ARRAY['Adaptogen', 'Hypoglycemic', 'Nervine Relaxant']::text[],
  1550,
  ARRAY[15, 33],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 13, "q": "3 parts"}, {"id": 885, "q": "2 parts", "g": "balance"}, {"id": 84, "q": "2 parts", "g": "balance"}, {"id": 1651, "q": "2 parts", "g": "balance"}, {"id": 850, "q": "1 part", "g": "boost"}, {"id": 2636, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Violet',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Violet (Viola spp.) aerial parts (demulcent, lymphatic, nutritive); cooling, moistening, sweet, salty.\n\nMake it with 3 parts violet, 2 parts of one balance herb (elderberry, linden or oat) for added support, and 1 part of one boost herb (mint or rose) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, moistening; sweet, salty',
  ARRAY['Demulcent', 'Lymphatic Tonic', 'Nutritive']::text[],
  1560,
  ARRAY[17, 10],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 198, "q": "3 parts"}, {"id": 1651, "q": "2 parts", "g": "balance"}, {"id": 90, "q": "2 parts", "g": "balance"}, {"id": 178, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "1 part", "g": "boost"}, {"id": 850, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Cacao',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Cacao (Theobroma cacao) fruit (euphoriant, stimulant, tonic); warming, moistening, salty.\n\nMake it with 3 parts cacao, 2 parts of one balance herb (ashwagandha, mint or oat) for added support, and 1 part of one boost herb (cinnamon or hawthorn) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb warming, moistening; salty',
  ARRAY['Nervine Stimulant', 'Tonic']::text[],
  1570,
  ARRAY[15, 9],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 2749, "q": "3 parts"}, {"id": 20, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "2 parts", "g": "balance"}, {"id": 178, "q": "2 parts", "g": "balance"}, {"id": 167, "q": "1 part", "g": "boost"}, {"id": 73, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Chamomile',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Chamomile (Matricaria chamomilla) flower (antiviral, carminative, nervine); cooling, drying, sweet, salty.\n\nMake it with 3 parts chamomile, 2 parts of one balance herb (nettle, oat or skullcap) for added support, and 1 part of one boost herb (cinnamon or fennel) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; sweet, salty',
  ARRAY['Antiviral', 'Carminative', 'Nervine Relaxant']::text[],
  1580,
  ARRAY[11, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 84, "q": "3 parts"}, {"id": 43, "q": "2 parts", "g": "balance"}, {"id": 178, "q": "2 parts", "g": "balance"}, {"id": 142, "q": "2 parts", "g": "balance"}, {"id": 167, "q": "1 part", "g": "boost"}, {"id": 76, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Elder',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Elder (Sambucus nigra) berry (antioxidant, antiviral, immune stimulant); cooling, sour.\n\nMake it with 3 parts elder, 2 parts of one balance herb (echinacea, chamomile or lemon balm) for added support, and 1 part of one boost herb (cinnamon or ginger) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling; sour',
  ARRAY['Antioxidant', 'Antiviral', 'Immune Stimulant']::text[],
  1590,
  ARRAY[17, 19],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 1651, "q": "3 parts"}, {"id": 26, "q": "2 parts", "g": "balance"}, {"id": 84, "q": "2 parts", "g": "balance"}, {"id": 134, "q": "2 parts", "g": "balance"}, {"id": 167, "q": "1 part", "g": "boost"}, {"id": 124, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Hibiscus',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Hibiscus (Hibiscus sabdariffa) calyx (antioxidant, astringent, tonic); cooling, drying, sour.\n\nMake it with 3 parts hibiscus, 2 parts of one balance herb (lemon balm, marshmallow or nettle) for added support, and 1 part of one boost herb (ginger or orange peel) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; sour',
  ARRAY['Antioxidant', 'Astringent', 'Tonic']::text[],
  1600,
  ARRAY[9],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 2233, "q": "3 parts"}, {"id": 134, "q": "2 parts", "g": "balance"}, {"id": 45, "q": "2 parts", "g": "balance"}, {"id": 43, "q": "2 parts", "g": "balance"}, {"id": 124, "q": "1 part", "g": "boost"}, {"id": 748, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Tea Blending Wheel by Herbal Academy',
  'Wheel: Lemon Balm',
  E'From the Herbal Academy Tea Blending Wheel. Base herb: Lemon balm (Melissa officinalis) aerial parts (antiviral, carminative, nervine); cooling, drying, sour.\n\nMake it with 3 parts lemon balm, 2 parts of one balance herb (ashwagandha, raspberry leaf or violet) for added support, and 1 part of one boost herb (fennel or orange peel) for flavor or energetic balance.',
  'Steeping',
  '[{"label": "Infusion", "text": "Choose a volume measurement to equal a part (a teaspoon, a cup, a handful). Combine the herbs and water, cover and steep for 5 to 20 minutes (or overnight), strain, and enjoy."}, {"label": "Herb to water", "text": "Standard infusion: 1 tablespoon of blend per 8 fl oz of water, or 1 oz of blend per 32 fl oz."}, {"label": "Storage", "text": "Combine the herbs in an airtight container, label it, and store the blend in a cool, dark place."}]'::jsonb,
  'base herb cooling, drying; sour',
  ARRAY['Antiviral', 'Carminative', 'Nervine Relaxant']::text[],
  1610,
  ARRAY[15, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 134, "q": "3 parts"}, {"id": 20, "q": "2 parts", "g": "balance"}, {"id": 155, "q": "2 parts", "g": "balance"}, {"id": 198, "q": "2 parts", "g": "balance"}, {"id": 76, "q": "1 part", "g": "boost"}, {"id": 748, "q": "1 part", "g": "boost"}]'::jsonb
);
