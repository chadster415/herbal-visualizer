-- Menstrual Cycle Formula Wheel (Herbal Academy): 12 goals as "Cycle Wheel: <Phase> - <Goal>" recipes.
-- Each goal = one base herb (3 parts, choice of 2) + one balance herb (2 parts, choice of 2) + one boost
-- herb (1 part, choice of 2), all as recipe_herbs.choice_group (554). Clone to blend picks the option in
-- each group that best suits the constitution settings (then stock); the others are the row's swap choices.
-- Extracted from the wheel photos (Downloads/Menstruation Wheel; text copy in Menstrual Cycle Formula Wheel.txt).
-- Phases: Menstruation days 1-7, Follicular 1-13, Ovulation 13-16, Luteal 16-28. All linked to
-- Reproductive - Female (24); goal-specific systems and disorders added (Dysmenorrhea 91, Insomnia 72,
-- PMS 92, Depression 71, Acne 138). Tincture-only goals use preparation_label 'Tincture'.
-- The wheel's per-herb energetics icons are kept in each description ("Wheel energetics").
-- Herb picks: tulsi = Holy Basil; goji = Wolfberry Fruit (1548); hawthorn = berry; rose = petal; rose hip = Rose
-- (hips); milky oat = Oat (milky oats); oat straw = Oat (straw); white peony = White Peony root (2238, not the
-- TCM row); angelica = Angelica archangelica; orange peel = Sweet Orange; cinnamon = Cinnamon (Cinnamomum spp.);
-- reishi = Reishi Mushroom; lion's mane = Lion's Mane Mushroom; schisandra = Schizandra.
-- Uses herbal.add_tea_recipe (554); skips recipes that already exist.

SET search_path TO herbal;

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Menstruation - Soothe Pain',
  E'Antispasmodics for uterine cramping, low back pain, and diarrhea. From the Herbal Academy Menstrual Cycle Formula Wheel, menstruation phase (days 1-7).\n\nMake it with 3 parts of one base herb (cramp bark or wild yam), 2 parts of one balance herb (catnip or chamomile), and 1 part of one boost herb (ginger or cinnamon). Best preparation: infusion/decoction or tincture/glycerite.\n\nWheel energetics: cramp bark cooling, drying; wild yam warming; catnip (no icon); chamomile cooling, drying; ginger warming, drying; cinnamon warming.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Antispasmodic']::text[],
  1700,
  ARRAY[24, 11],
  ARRAY[]::text[],
  ARRAY[91]::integer[],
  '[{"id": 93, "q": "3 parts", "g": "base"}, {"id": 74, "q": "3 parts", "g": "base"}, {"id": 136, "q": "2 parts", "g": "balance"}, {"id": 84, "q": "2 parts", "g": "balance"}, {"id": 124, "q": "1 part", "g": "boost"}, {"id": 167, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Menstruation - Encourage Sleep',
  E'Sedatives for restorative sleep. From the Herbal Academy Menstrual Cycle Formula Wheel, menstruation phase (days 1-7). Evening use.\n\nMake it with 3 parts of one base herb (passionflower or valerian), 2 parts of one balance herb (california poppy or linden), and 1 part of one boost herb (lavender or nutmeg). Best preparation: tincture/glycerite.\n\nWheel energetics: passionflower cooling, drying; valerian warming; california poppy cooling; linden cooling, moistening; lavender cooling, drying; nutmeg warming, drying.',
  'Tincture',
  '[{"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Sedative', 'Hypnotic']::text[],
  1710,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[72]::integer[],
  '[{"id": 137, "q": "3 parts", "g": "base"}, {"id": 145, "q": "3 parts", "g": "base"}, {"id": 128, "q": "2 parts", "g": "balance"}, {"id": 90, "q": "2 parts", "g": "balance"}, {"id": 82, "q": "1 part", "g": "boost"}, {"id": 1595, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Menstruation - Boost Energy',
  E'Adaptogens for a sustainable boost when energy is low. From the Herbal Academy Menstrual Cycle Formula Wheel, menstruation phase (days 1-7). Daytime use.\n\nMake it with 3 parts of one base herb (tulsi or shatavari), 2 parts of one balance herb (nettle or lemon balm), and 1 part of one boost herb (peppermint or schisandra). Best preparation: infusion/decoction or tincture/glycerite or powder.\n\nWheel energetics: tulsi warming, drying; shatavari cooling, moistening; nettle cooling, drying; lemon balm cooling, drying; peppermint cooling, drying; schisandra warming.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Powder", "text": "Take 1-2 tsp/day stirred in hot water or added to food."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Adaptogen']::text[],
  1720,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 13, "q": "3 parts", "g": "base"}, {"id": 852, "q": "3 parts", "g": "base"}, {"id": 43, "q": "2 parts", "g": "balance"}, {"id": 134, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "1 part", "g": "boost"}, {"id": 17, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Menstruation - Center Mood',
  E'Nervines to center the mood. From the Herbal Academy Menstrual Cycle Formula Wheel, menstruation phase (days 1-7).\n\nMake it with 3 parts of one base herb (lemon balm or hawthorn), 2 parts of one balance herb (linden or milky oat), and 1 part of one boost herb (peppermint or tulsi). Best preparation: infusion/decoction or tincture/glycerite.\n\nWheel energetics: lemon balm cooling, drying; hawthorn cooling, drying; linden cooling, moistening; milky oat moistening; peppermint cooling, drying; tulsi warming, drying.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Nervine Relaxant']::text[],
  1730,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 134, "q": "3 parts", "g": "base"}, {"id": 73, "q": "3 parts", "g": "base"}, {"id": 90, "q": "2 parts", "g": "balance"}, {"id": 178, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "1 part", "g": "boost"}, {"id": 13, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Follicular - Nourish',
  E'Nutritives for rebuilding after menstruation. From the Herbal Academy Menstrual Cycle Formula Wheel, follicular phase (days 1-13).\n\nMake it with 3 parts of one base herb (nettle or oat straw), 2 parts of one balance herb (chickweed or fenugreek), and 1 part of one boost herb (rose hip or goji). Best preparation: infusion/decoction.\n\nWheel energetics: nettle cooling, drying; oat straw (no icon); chickweed cooling, moistening; fenugreek warming, moistening; rose hip cooling, drying; goji warming, moistening.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Nutritive']::text[],
  1740,
  ARRAY[24],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 43, "q": "3 parts", "g": "base"}, {"id": 2287, "q": "3 parts", "g": "base"}, {"id": 88, "q": "2 parts", "g": "balance"}, {"id": 91, "q": "2 parts", "g": "balance"}, {"id": 849, "q": "1 part", "g": "boost"}, {"id": 1548, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Follicular - Build Reserves',
  E'Replenish the nervous system and boost emotional resilience. From the Herbal Academy Menstrual Cycle Formula Wheel, follicular phase (days 1-13).\n\nMake it with 3 parts of one base herb (shatavari or milky oat), 2 parts of one balance herb (tulsi or ashwagandha), and 1 part of one boost herb (cardamom or fennel). Best preparation: infusion/decoction or tincture/glycerite or powder.\n\nWheel energetics: shatavari cooling, moistening; milky oat moistening; tulsi warming, drying; ashwagandha warming; cardamom warming, drying; fennel warming, drying.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Powder", "text": "Take 1-2 tsp/day stirred in hot water or added to food."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Nervine Tonic', 'Adaptogen']::text[],
  1750,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 852, "q": "3 parts", "g": "base"}, {"id": 178, "q": "3 parts", "g": "base"}, {"id": 13, "q": "2 parts", "g": "balance"}, {"id": 20, "q": "2 parts", "g": "balance"}, {"id": 127, "q": "1 part", "g": "boost"}, {"id": 76, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Ovulation - Ground & Connect',
  E'Keep emotions stable and connect with loved ones. From the Herbal Academy Menstrual Cycle Formula Wheel, ovulation phase (days 13-16).\n\nMake it with 3 parts of one base herb (ashwagandha or shatavari), 2 parts of one balance herb (white peony or maca), and 1 part of one boost herb (rose or ginger). Best preparation: infusion/decoction or tincture/glycerite or powder.\n\nWheel energetics: ashwagandha warming; shatavari cooling, moistening; white peony cooling; maca warming; rose cooling, drying; ginger warming, drying.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Powder", "text": "Take 1-2 tsp/day stirred in hot water or added to food."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Adaptogen']::text[],
  1760,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 20, "q": "3 parts", "g": "base"}, {"id": 852, "q": "3 parts", "g": "base"}, {"id": 2238, "q": "2 parts", "g": "balance"}, {"id": 851, "q": "2 parts", "g": "balance"}, {"id": 850, "q": "1 part", "g": "boost"}, {"id": 124, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Ovulation - Tone',
  E'Gentle tonics to soothe bloating and breast tenderness. From the Herbal Academy Menstrual Cycle Formula Wheel, ovulation phase (days 13-16).\n\nMake it with 3 parts of one base herb (red clover or raspberry leaf), 2 parts of one balance herb (rose or violet), and 1 part of one boost herb (fennel or fenugreek). Best preparation: infusion/decoction.\n\nWheel energetics: red clover cooling; raspberry leaf cooling, drying; rose cooling, drying; violet cooling, moistening; fennel warming, drying; fenugreek warming, moistening.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Uterine Tonic', 'Tonic']::text[],
  1770,
  ARRAY[24],
  ARRAY[]::text[],
  ARRAY[92]::integer[],
  '[{"id": 42, "q": "3 parts", "g": "base"}, {"id": 155, "q": "3 parts", "g": "base"}, {"id": 850, "q": "2 parts", "g": "balance"}, {"id": 198, "q": "2 parts", "g": "balance"}, {"id": 76, "q": "1 part", "g": "boost"}, {"id": 91, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Luteal - Release',
  E'Help clear metabolic waste for hormone, digestive, and skin balance. From the Herbal Academy Menstrual Cycle Formula Wheel, luteal phase (days 16-28).\n\nMake it with 3 parts of one base herb (artichoke or dandelion root), 2 parts of one balance herb (reishi or burdock), and 1 part of one boost herb (orange peel or angelica). Best preparation: tincture/glycerite.\n\nWheel energetics: artichoke cooling; dandelion root cooling; reishi drying; burdock cooling; orange peel warming, drying; angelica warming.',
  'Tincture',
  '[{"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Alterative', 'Hepatic']::text[],
  1780,
  ARRAY[24, 11, 16],
  ARRAY[]::text[],
  ARRAY[92, 138]::integer[],
  '[{"id": 172, "q": "3 parts", "g": "base"}, {"id": 122, "q": "3 parts", "g": "base"}, {"id": 11, "q": "2 parts", "g": "balance"}, {"id": 22, "q": "2 parts", "g": "balance"}, {"id": 748, "q": "1 part", "g": "boost"}, {"id": 65, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Luteal - Uplift',
  E'Uplift the mood when there is premenstrual depression or irritability. From the Herbal Academy Menstrual Cycle Formula Wheel, luteal phase (days 16-28).\n\nMake it with 3 parts of one base herb (lemon balm or hawthorn), 2 parts of one balance herb (linden or tulsi), and 1 part of one boost herb (peppermint or rose). Best preparation: infusion/decoction.\n\nWheel energetics: lemon balm cooling, drying; hawthorn cooling, drying; linden cooling, moistening; tulsi warming, drying; peppermint cooling, drying; rose cooling, drying.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Antidepressant', 'Nervine Relaxant']::text[],
  1790,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[92, 71]::integer[],
  '[{"id": 134, "q": "3 parts", "g": "base"}, {"id": 73, "q": "3 parts", "g": "base"}, {"id": 90, "q": "2 parts", "g": "balance"}, {"id": 13, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "1 part", "g": "boost"}, {"id": 850, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Luteal - Stabilize',
  E'Stabilize shifting moods. From the Herbal Academy Menstrual Cycle Formula Wheel, luteal phase (days 16-28).\n\nMake it with 3 parts of one base herb (skullcap or milky oat), 2 parts of one balance herb (wood betony or motherwort), and 1 part of one boost herb (blue vervain or lavender). Best preparation: tincture/glycerite.\n\nWheel energetics: skullcap cooling, drying; milky oat moistening; wood betony drying; motherwort cooling, drying; blue vervain cooling, drying; lavender cooling, drying.',
  'Tincture',
  '[{"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Nervine Tonic', 'Nervine Relaxant']::text[],
  1800,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[92]::integer[],
  '[{"id": 142, "q": "3 parts", "g": "base"}, {"id": 178, "q": "3 parts", "g": "base"}, {"id": 207, "q": "2 parts", "g": "balance"}, {"id": 131, "q": "2 parts", "g": "balance"}, {"id": 983, "q": "1 part", "g": "boost"}, {"id": 82, "q": "1 part", "g": "boost"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Menstrual Cycle Formula Wheel by Herbal Academy',
  'Cycle Wheel: Luteal - Focus',
  E'Clear the mind and improve energy. From the Herbal Academy Menstrual Cycle Formula Wheel, luteal phase (days 16-28). Daytime use.\n\nMake it with 3 parts of one base herb (gotu kola or lion''s mane), 2 parts of one balance herb (tulsi or schisandra), and 1 part of one boost herb (peppermint or rosemary). Best preparation: infusion/decoction or tincture/glycerite.\n\nWheel energetics: gotu kola cooling; lion''s mane moistening; tulsi warming, drying; schisandra warming; peppermint cooling, drying; rosemary warming, drying.',
  'Steeping',
  '[{"label": "Infusion or decoction", "text": "Use 1 tbsp per 8 fl oz hot water 2-4x/day, or 1 oz per 32 fl oz hot water 1x/day. Infusion: steep 5-20 minutes, covered (or overnight for a nutritive infusion). Decoction: simmer 20-30 minutes, covered. Strain and enjoy."}, {"label": "Tincture or glycerite", "text": "Take 1-2 mL in a small amount of water 2-3x/day."}, {"label": "Prepare", "text": "Choose a volume measurement to equal a part (tsp, cup, fl oz, mL). Combine tea herbs or powders in an airtight container, or tinctures in a dark-colored glass tincture bottle. Label, and store in a cool, dark location."}]'::jsonb,
  NULL,
  ARRAY['Nootropic', 'Adaptogen']::text[],
  1810,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 2229, "q": "3 parts", "g": "base"}, {"id": 2632, "q": "3 parts", "g": "base"}, {"id": 13, "q": "2 parts", "g": "balance"}, {"id": 17, "q": "2 parts", "g": "balance"}, {"id": 55, "q": "1 part", "g": "boost"}, {"id": 109, "q": "1 part", "g": "boost"}]'::jsonb
);
