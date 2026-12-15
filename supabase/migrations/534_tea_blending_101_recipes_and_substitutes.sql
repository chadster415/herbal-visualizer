-- 534: Herbal Academy Tea Blending 101 Mini Course
--   1. "12 Tea-Friendly Herbs & their substitutes" chart -> herb_tea_substitutes
--   2. The course's 12 everyday tea recipes -> recipes (+ systems, actions, disorders, seasons)
--   3. Disorder/season tags for the 4 existing Sarah Farr tea recipes (migrations 291, 301-303)
-- All recipe herbs are dried unless noted (per the course).
SET search_path TO herbal, public;

-- ─── 1. Substitutes ─────────────────────────────────────────────────────────
DO $$
DECLARE n integer;
BEGIN
  INSERT INTO herbal.herb_tea_substitutes (herb_id, substitute_herb_id, substitute_name, note, is_primary, sort_order, source)
  SELECT v.herb_id, v.sub_id, v.sub_name, v.note, v.is_primary, v.ord, 'Herbal Academy, Tea Blending 101'
  FROM (VALUES
    -- herb,  substitute, name override, note, primary, order
    (108,  76,   NULL::text,   'Also a warming carminative with a licorice-like taste', true, 10),   -- Anise
    (108,  127,  NULL,         NULL, false, 20),
    (108,  NULL, 'Star anise (Illicium verum) pod', NULL, false, 30),
    (78,   70,   NULL,         'Also antimicrobial, demulcent, and alterative', true, 10),           -- Licorice
    (78,   45,   NULL,         NULL, false, 20),
    (78,   167,  NULL,         NULL, false, 30),
    (84,   58,   NULL,         'Also an aromatic carminative', true, 10),                            -- Chamomile
    (84,   134,  NULL,         NULL, false, 20),
    (84,   55,   NULL,         NULL, false, 30),
    (43,   42,   NULL,         'Also a mineral-rich nutritive tonic', true, 10),                     -- Nettle
    (43,   885,  NULL,         NULL, false, 20),
    (43,   2287, NULL,         NULL, false, 30),
    (167,  127,  NULL,         'Also warming and aromatic', true, 10),                               -- Cinnamon
    (167,  124,  NULL,         NULL, false, 20),
    (167,  111,  NULL,         NULL, false, 30),
    (748,  2233, NULL,         'Also a flavorful astringent and antioxidant', true, 10),             -- Orange peel
    (748,  73,   NULL,         NULL, false, 20),
    (748,  134,  NULL,         NULL, false, 30),
    (1648, 85,   NULL,         'Also a nutritive diuretic', true, 10),                               -- Dandelion leaf
    (1648, 43,   NULL,         NULL, false, 20),
    (55,   136,  NULL,         'Also a carminative and diaphoretic', true, 10),                      -- Peppermint
    (55,   2607, NULL,         NULL, false, 20),
    (55,   134,  NULL,         NULL, false, 30),
    (124,  111,  NULL,         'Also antimicrobial and aromatic', true, 10),                         -- Ginger
    (124,  167,  NULL,         NULL, false, 20),
    (124,  127,  NULL,         NULL, false, 30),
    (13,   61,   NULL,         'Also has an affinity for the respiratory tract', true, 10),          -- Tulsi
    (13,   55,   NULL,         NULL, false, 20),
    (13,   2639, NULL,         NULL, false, 30),
    (134,  850,  NULL,         'Also an uplifting nervine', true, 10),                               -- Lemon balm
    (134,  82,   NULL,         NULL, false, 20),
    (134,  90,   NULL,         NULL, false, 30),
    (198,  178,  NULL,         'Also a cooling nutritive', true, 10),                                -- Violet
    (198,  88,   NULL,         NULL, false, 20),
    (198,  45,   NULL,         NULL, false, 30)
  ) AS v(herb_id, sub_id, sub_name, note, is_primary, ord)
  ON CONFLICT DO NOTHING;
  GET DIAGNOSTICS n = ROW_COUNT;
  RAISE NOTICE 'herb_tea_substitutes inserted: %', n;
END $$;

-- ─── 2. Recipe helper (session-only) ────────────────────────────────────────
-- p_herbs: [{"id": 225, "q": "1/2 cup"}, {"name": "Star anise (Illicium verum)", "q": "8 pods"}]
CREATE OR REPLACE FUNCTION pg_temp.add_tea_recipe(
  p_name text, p_description text, p_prep_label text, p_instructions jsonb, p_taste text,
  p_actions text[], p_sort integer, p_systems integer[], p_seasons text[], p_disorders integer[], p_herbs jsonb
) RETURNS void LANGUAGE plpgsql AS $fn$
DECLARE
  v_id  integer;
  v_src text := 'Tea Blending 101 Mini Course by Herbal Academy';
  h     jsonb;
  i     integer := 0;
BEGIN
  SELECT id INTO v_id FROM herbal.recipes WHERE name = p_name AND source = v_src;
  IF v_id IS NOT NULL THEN
    RAISE NOTICE 'Recipe "%" already exists (id %), skipping', p_name, v_id;
    RETURN;
  END IF;

  INSERT INTO herbal.recipes (name, description, preparation_label, instructions, taste, herbal_actions, sort_order, source)
  VALUES (p_name, p_description, p_prep_label, p_instructions, p_taste, p_actions, p_sort, v_src)
  RETURNING id INTO v_id;

  INSERT INTO herbal.recipe_body_systems (recipe_id, body_system_id)
  SELECT v_id, unnest(p_systems) ON CONFLICT DO NOTHING;

  INSERT INTO herbal.recipe_primary_actions (recipe_id, action_id)
  SELECT v_id, a.id FROM herbal.primary_actions a WHERE a.name = ANY (p_actions) ON CONFLICT DO NOTHING;

  INSERT INTO herbal.recipe_seasons (recipe_id, season)
  SELECT v_id, unnest(p_seasons) ON CONFLICT DO NOTHING;

  INSERT INTO herbal.recipe_disorders (recipe_id, disorder_id)
  SELECT v_id, unnest(p_disorders) ON CONFLICT DO NOTHING;

  FOR h IN SELECT * FROM jsonb_array_elements(p_herbs) LOOP
    i := i + 10;
    INSERT INTO herbal.recipe_herbs (recipe_id, herb_id, herb_name_override, quantity, sort_order)
    VALUES (v_id, (h->>'id')::integer, h->>'name', h->>'q', i);
  END LOOP;

  RAISE NOTICE 'Added recipe "%" (id %)', p_name, v_id;
END;
$fn$;

-- Body systems: Cardiovascular 9, Urinary 12, Digestive 11, Musculoskeletal 14, Nervous 15, Immune 17, Endocrine 33

-- ─── 3. The 12 everyday tea recipes ─────────────────────────────────────────
SELECT pg_temp.add_tea_recipe(
  'Sweet & Spicy Adaptogenic Chai',
  E'A dessert tea to stimulate the palate while strengthening the body. Circulation-stimulating herbs that pack a punch in the flavor department sit alongside sweet, balancing adaptogens that benefit the whole body.\n\nA good morning or evening drink.',
  'Decoction',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Decoction", "text": "Place 2-3 tablespoons of chai blend in a saucepan with 1 cup (8 fl oz) of milk (dairy or nondairy) and 1 cup of water. Bring to a boil, immediately reduce to a simmer, cover and simmer 10-15 minutes. Strain, sweeten with raw honey to taste, and sip hot or serve over ice."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'sweet, spicy, warming',
  ARRAY['Adaptogen', 'Circulatory Stimulant', 'Carminative'], 100,
  ARRAY[17, 9, 33], ARRAY['autumn', 'winter'], ARRAY[69],
  '[{"id": 225, "q": "1/2 cup"}, {"id": 167, "q": "1/2 cup"}, {"id": 124, "q": "1/4 cup"}, {"id": 748, "q": "1/4 cup (peel)"},
    {"id": 78, "q": "1/8 cup"}, {"id": 111, "q": "1/8 cup"}, {"id": 127, "q": "6-10 pods, crushed"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Green Goddess Tea',
  E'Packed with antioxidants, flavonoids, vitamins, minerals, and volatile oils, and good for you from head to toe. Minty and refreshing enough to enjoy every day.\n\nFor a non-caffeinated version, simply omit the green tea.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Steep 1 tablespoon per 1 cup (8 fl oz) boiled water, covered, 3-5 minutes. Any longer and it turns bitter and overly astringent. Strain, sweeten as desired, sip hot or serve over ice with 2-3 fresh spearmint leaves."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'minty, refreshing, lightly grassy',
  ARRAY['Nutritive', 'Adaptogen', 'Antioxidant'], 110,
  ARRAY[15, 17], ARRAY['spring', 'summer'], ARRAY[]::integer[],
  '[{"id": 2607, "q": "1 cup"}, {"id": 149, "q": "1/2 cup (green tea)"}, {"id": 13, "q": "1/2 cup"}, {"id": 43, "q": "1/4 cup"},
    {"id": 850, "q": "1/8 cup"}, {"id": 178, "q": "1/8 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Keep Calm Tea',
  E'A nerve-nourishing companion for the days you just have to trudge through. It settles a frazzled spirit and uplifts it at the same time.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Steep 1 tablespoon per 1 cup (8 fl oz) boiled water, covered, 5-7 minutes. Strain, sweeten as desired, sip hot or serve over ice with 2-3 fresh peppermint leaves."},
    {"label": "Dose", "text": "1-4 cups a day."}]'::jsonb,
  'minty, lemony, mellow',
  ARRAY['Nervine Relaxant', 'Nervine Tonic'], 120,
  ARRAY[15], ARRAY[]::text[], ARRAY[70, 69],
  '[{"id": 134, "q": "1/2 cup"}, {"id": 178, "q": "1/2 cup"}, {"id": 55, "q": "1/2 cup"}, {"id": 136, "q": "1/4 cup"}, {"id": 84, "q": "1/8 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Elemental Boost Infusion Blend',
  E'A back-to-basics, nutrient-rich infusion. Packed with mineral-rich herbs, it is great for everyday use to support the whole body with minerals it needs to function.',
  'Long Infusion',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Long Infusion", "text": "Use 1/4 cup of blend per 4 cups (32 fl oz) boiled water, making sure 1 star anise pod is included. Cover and steep 4 hours to overnight. Strain, sweeten as desired. Reheat to sip hot or serve cold over ice."},
    {"label": "Dose", "text": "1-4 cups a day."}]'::jsonb,
  'mild, grassy, hint of anise',
  ARRAY['Nutritive', 'Alterative', 'Diuretic'], 130,
  ARRAY[14, 12], ARRAY['spring'], ARRAY[180, 144],
  '[{"id": 42, "q": "1/2 cup"}, {"id": 43, "q": "1/2 cup"}, {"id": 1648, "q": "1/2 cup"}, {"id": 198, "q": "1/2 cup"},
    {"name": "Star anise (Illicium verum)", "q": "8 pods"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Gut Check Tea',
  E'The digestive tract needs regular support: it handles nutrient absorption and is one of the main ways the body separates external from internal.\n\nThis blend soothes irritated gastrointestinal lining, encourages cell regeneration, and strengthens weak or lax junctions throughout the GI tract.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Steep 1 tablespoon per 1 cup (8 fl oz) boiled water, covered, 5-7 minutes. Strain, sweeten as desired, sip hot or serve over ice."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'mild, floral, lightly minty',
  ARRAY['Vulnerary', 'Astringent', 'Demulcent', 'Carminative'], 140,
  ARRAY[11], ARRAY[]::text[], ARRAY[10, 6],
  '[{"id": 70, "q": "1/2 cup"}, {"id": 2287, "q": "1/2 cup"}, {"id": 84, "q": "1/4 cup"}, {"id": 58, "q": "1/4 cup"},
    {"id": 85, "q": "1/4 cup"}, {"id": 55, "q": "1/4 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Hibiscus Rose High-C Iced Tea',
  E'A colorful tea packed with vitamin C and antioxidants, a great way to support immunity in the warmer months. Refreshing on a summer day, at a garden party, or at a family gathering.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1 tablespoon per 1 cup (8 fl oz) boiled water. Cover and steep 30-60 minutes. Strain, sweeten as desired. Serve cold over ice with a slice of fresh orange."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'tart, floral, citrusy',
  ARRAY['Antioxidant', 'Astringent'], 150,
  ARRAY[17, 9], ARRAY['summer'], ARRAY[]::integer[],
  '[{"id": 2233, "q": "1 cup"}, {"id": 850, "q": "1/2 cup"}, {"id": 748, "q": "1/4 cup (peel)"}, {"id": 124, "q": "1/8 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Cinnamon Apple Mock-Digestif Tea',
  E'An alcohol-free digestif to settle digestion after a rich meal. Carminative herbs aid digestion, ease gas and bloating, and soothe spasms in the gastrointestinal tract, with a flavor that pleasantly surprises.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1-2 tablespoons per 1 cup (8 fl oz) boiled water. Cover and steep 5-7 minutes. Strain, sweeten as desired. Sip hot after a heavy meal."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'sweet, spicy, apple',
  ARRAY['Carminative', 'Antispasmodic'], 160,
  ARRAY[11], ARRAY['autumn', 'winter'], ARRAY[9],
  '[{"id": 84, "q": "1 cup"}, {"id": 167, "q": "1 cup"}, {"name": "Dried apple slices", "q": "1/4 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Land of the Faeries Tea',
  E'Light, enchanting, and mysterious. Delicate herbs soothe, moisten, and strengthen the tissues while cheering the heart and lightening the mind, with a tangy flavor.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1 tablespoon per 1 cup (8 fl oz) boiled water. Cover and steep 5-10 minutes. Strain, sweeten as desired, sip hot or serve over ice."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'tangy, floral, lemony',
  ARRAY['Demulcent', 'Nervine Relaxant', 'Vulnerary'], 170,
  ARRAY[15, 11], ARRAY['spring', 'summer'], ARRAY[]::integer[],
  '[{"id": 85, "q": "3/4 cup"}, {"id": 850, "q": "1/2 cup"}, {"id": 134, "q": "1/2 cup"}, {"id": 70, "q": "1/4 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Rose Red Tea',
  E'Speaks to the lover, the wanderer, the friend, and the helper in all of us. Tightening and toning to the tissues and supportive of the nerves, it evokes warmth and heartfelt emotion even on the coldest days.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1 tablespoon per 1 cup (8 fl oz) boiled water. Cover and steep 5-10 minutes. Strain, sweeten as desired."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'sweet, floral, fruity',
  ARRAY['Astringent', 'Nervine Tonic'], 180,
  ARRAY[15, 9], ARRAY['winter'], ARRAY[]::integer[],
  '[{"name": "Red rooibos (Aspalathus linearis) leaf", "q": "1 cup"}, {"id": 850, "q": "1/2 cup"}, {"id": 178, "q": "1/4 cup"}, {"id": 849, "q": "1/4 cup"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Herbal Earl Grey Tea',
  E'An herbal twist on the classic, enjoyable any time of day. Add a splash of milk or cream and it is practically dessert.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients, incorporating the essential oil properly (drops onto a small portion first, then mix through). Store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1-2 teaspoons per 1 cup (8 fl oz) boiled water. Cover and steep 5-7 minutes. Strain, sweeten as desired, sip hot."},
    {"label": "Dose", "text": "1-2 cups a day."}]'::jsonb,
  'malty, citrus, floral',
  ARRAY[]::text[], 190,
  ARRAY[15], ARRAY[]::text[], ARRAY[]::integer[],
  '[{"id": 149, "q": "1 cup (black tea)"}, {"id": 198, "q": "1/4 cup (flower)"}, {"id": 407, "q": "10-15 drops essential oil"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Lavender Grey Tea',
  E'A twist on the classic Lady Grey: a pinch of lavender mellows the stimulating black tea while dried citrus adds an extra pop of flavor.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients, incorporating the essential oil properly. Store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1-2 teaspoons per 1 cup (8 fl oz) boiled water. Cover and steep 5-7 minutes. Strain, sweeten as desired, sip hot."},
    {"label": "Dose", "text": "1-2 cups a day."}]'::jsonb,
  'malty, citrus, floral',
  ARRAY['Nervine Relaxant'], 200,
  ARRAY[15], ARRAY[]::text[], ARRAY[]::integer[],
  '[{"id": 149, "q": "1 cup (black tea)"}, {"id": 82, "q": "1 tbsp (flower bud)"}, {"id": 407, "q": "10-15 drops essential oil"},
    {"id": 535, "q": "1 tbsp dried slices, chopped"}, {"id": 748, "q": "1 tbsp dried slices, chopped"}]'::jsonb
);

SELECT pg_temp.add_tea_recipe(
  'Lemon Surprise Iced Tea',
  E'A flavorful way to cool off, cleanse the palate, or stimulate the appetite. Enjoy it sweet or sour.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine all ingredients and store in a labeled container. Use within 12 months."},
    {"label": "Hot Infusion", "text": "Use 1 tablespoon per 1 cup (8 fl oz) boiled water. Cover and steep 10 minutes. Strain, sweeten as desired. Serve cold over ice."},
    {"label": "Dose", "text": "1-3 cups a day."}]'::jsonb,
  'lemony, zingy, sweet',
  ARRAY['Carminative', 'Nervine Relaxant'], 210,
  ARRAY[11, 15], ARRAY['summer'], ARRAY[9],
  '[{"id": 134, "q": "1 cup (leaf)"}, {"id": 124, "q": "1/4 cup"}, {"id": 535, "q": "1/4 cup slices, chopped"}, {"id": 76, "q": "1/8 cup"}]'::jsonb
);

-- ─── 4. Tags for the existing Sarah Farr tea recipes ────────────────────────
DO $$ BEGIN
  INSERT INTO herbal.recipe_disorders (recipe_id, disorder_id)
  SELECT r.id, v.disorder_id
  FROM (VALUES
    ('Dream', 72),                -- Insomnia
    ('Respite Nervine Tea', 69),  -- Ongoing Stress
    ('Respite Nervine Tea', 70),  -- Acute Stress
    ('Glow: Beauty Tea', 138),    -- Acne
    ('Glow: Beauty Tea', 136),    -- Eczema
    ('Digestive Tonic', 9)        -- Functional Dyspepsia
  ) AS v(recipe_name, disorder_id)
  JOIN herbal.recipes r ON r.name = v.recipe_name AND r.source = 'Healing Herbal Teas by Sarah Farr'
  ON CONFLICT DO NOTHING;
  RAISE NOTICE 'Tagged existing Sarah Farr recipes with disorders';
END $$;
