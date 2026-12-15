-- 535: Herbal Academy, "Herbal Teas Throughout the Seasons" ebook (2018)
-- 12 recipes, one per month. Months map to seasons as the ebook (written in the US Northeast)
-- frames them: Dec-Feb winter, Mar-May spring, Jun-Aug summer, Sep-Nov autumn.
-- Each description opens with its month so the month is not lost.
-- All herbs are dried unless noted (per the ebook). Non-herb ingredients use herb_name_override.
SET search_path TO herbal, public;

-- Reusable helper for tea recipe migrations. A regular function (not a session-temp one), so it
-- works however the SQL editor runs the script. Re-runnable: skips a recipe that already exists for the source.
-- p_herbs: [{"id": 225, "q": "2 tsp"}, {"name": "Almond milk", "q": "1/2-1 cup"}]
CREATE OR REPLACE FUNCTION herbal.add_tea_recipe(
  p_source text, p_name text, p_description text, p_prep_label text, p_instructions jsonb, p_taste text,
  p_actions text[], p_sort integer, p_systems integer[], p_seasons text[], p_disorders integer[], p_herbs jsonb
) RETURNS void LANGUAGE plpgsql AS $fn$
DECLARE
  v_id     integer;
  v_action text;
  v_int    integer;
  v_text   text;
  v_herb   jsonb;
  v_ord    integer := 0;
BEGIN
  v_id := (SELECT recipes.id FROM herbal.recipes WHERE recipes.name = p_name AND recipes.source = p_source LIMIT 1);
  IF v_id IS NOT NULL THEN
    RAISE NOTICE 'Recipe "%" already exists (id %), skipping', p_name, v_id;
    RETURN;
  END IF;

  INSERT INTO herbal.recipes (name, description, preparation_label, instructions, taste, herbal_actions, sort_order, source)
  VALUES (p_name, p_description, p_prep_label, p_instructions, p_taste, p_actions, p_sort, p_source);
  v_id := (SELECT recipes.id FROM herbal.recipes WHERE recipes.name = p_name AND recipes.source = p_source LIMIT 1);

  FOREACH v_int IN ARRAY p_systems LOOP
    INSERT INTO herbal.recipe_body_systems (recipe_id, body_system_id) VALUES (v_id, v_int) ON CONFLICT DO NOTHING;
  END LOOP;

  FOREACH v_action IN ARRAY p_actions LOOP
    INSERT INTO herbal.recipe_primary_actions (recipe_id, action_id)
    SELECT v_id, primary_actions.id FROM herbal.primary_actions WHERE primary_actions.name = v_action
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOREACH v_text IN ARRAY p_seasons LOOP
    INSERT INTO herbal.recipe_seasons (recipe_id, season) VALUES (v_id, v_text) ON CONFLICT DO NOTHING;
  END LOOP;

  FOREACH v_int IN ARRAY p_disorders LOOP
    INSERT INTO herbal.recipe_disorders (recipe_id, disorder_id) VALUES (v_id, v_int) ON CONFLICT DO NOTHING;
  END LOOP;

  FOR v_herb IN SELECT value FROM jsonb_array_elements(p_herbs) LOOP
    v_ord := v_ord + 10;
    INSERT INTO herbal.recipe_herbs (recipe_id, herb_id, herb_name_override, quantity, sort_order)
    VALUES (v_id, (v_herb->>'id')::integer, v_herb->>'name', v_herb->>'q', v_ord);
  END LOOP;

  RAISE NOTICE 'Added recipe "%" (id %)', p_name, v_id;
END;
$fn$;

-- Body systems: Cardiovascular 9, Digestive 11, Musculoskeletal 14, Nervous 15, Immune 17
-- Disorders: Functional Dyspepsia 9, Flu 38, Colds 39, Ongoing Stress 69, Acute Stress 70, Depression 71

-- ─── Winter ─────────────────────────────────────────────────────────────────
SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Immune-Boosting Chai',
  E'January. A time to slow down, reflect on the past year and set intentions. A regular cup of chai awakens the senses, warms the body, and nourishes the soul through the cold, dark days of winter.\n\nImmune-stimulating herbs support the body through the winter rise in viral illness.',
  'Decoction',
  '[{"label": "Decoction", "text": "Bring the water and astragalus root to a boil, then simmer covered for 20 minutes."},
    {"label": "Spices and milk", "text": "Add the spices and the almond milk and simmer gently a few minutes more."},
    {"label": "Steep", "text": "Turn off the heat and add the black tea. Steep 10-15 minutes. Strain, pour, and sweeten to taste."}]'::jsonb,
  'spicy, warming, creamy',
  ARRAY['Immunomodulator', 'Circulatory Stimulant', 'Carminative'], 300,
  ARRAY[17], ARRAY['winter'], ARRAY[39, 38],
  '[{"name": "Water", "q": "1 1/2-2 cups"}, {"id": 225, "q": "2 tsp (root)"}, {"id": 2498, "q": "6 peppercorns, crushed"},
    {"id": 127, "q": "4 pods, crushed"}, {"id": 111, "q": "a few, ground or crushed"}, {"id": 124, "q": "1 slice fresh, minced"},
    {"id": 167, "q": "2 sticks"}, {"id": 748, "q": "1 tsp dried peel"}, {"name": "Almond milk", "q": "1/2-1 cup"},
    {"id": 149, "q": "1 tbsp loose black tea (or 2 bags)"}, {"name": "Maple syrup or sugar", "q": "to taste (optional)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Uplift Tea',
  E'February. With long dark nights and little sun, winter can feel endless, which often brings mild seasonal low mood and low energy.\n\nUplifting and building herbs support the nervous system and mental outlook through the latter half of winter.',
  'Steeping',
  '[{"label": "Blend", "text": "Blend all herbs, label, and store in an airtight container."},
    {"label": "Hot Infusion", "text": "Steep 1-2 tablespoons in 1 cup (8 fl oz) just-boiled water for 10-15 minutes, then strain. Sweeten with honey if desired."},
    {"label": "Dose", "text": "Up to 3-4 cups through the day."}]'::jsonb,
  'lemony, minty, mellow',
  ARRAY['Antidepressant', 'Nervine Tonic', 'Nervine Relaxant'], 310,
  ARRAY[15], ARRAY['winter'], ARRAY[71],
  '[{"id": 134, "q": "3 parts (leaf)"}, {"id": 81, "q": "2 parts (flower and leaf)"}, {"id": 178, "q": "2 parts"},
    {"id": 2607, "q": "2 parts (leaf)"}, {"id": 90, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Holiday Stress Less Tea',
  E'December. The holidays bring warmth and gatherings, but also stress, anxiety and loneliness for many.\n\nNervine and adaptogen herbs offer comfort and stress support. Grab a blanket, put your feet up, and sip slowly.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Combine the herbs in a mug strainer set inside a mug. Pour 1 cup (8 fl oz) just-boiled water over them, cover the mug with a plate, and steep 10-15 minutes."},
    {"label": "Serve", "text": "Strain, sweeten if desired, and enjoy any time of day."}]'::jsonb,
  'floral, minty, citrusy',
  ARRAY['Nervine Relaxant', 'Adaptogen', 'Carminative'], 320,
  ARRAY[15], ARRAY['winter'], ARRAY[69, 70],
  '[{"id": 84, "q": "1 tsp"}, {"id": 55, "q": "1 tsp"}, {"id": 90, "q": "1/2 tsp"}, {"id": 13, "q": "1/2 tsp"},
    {"id": 137, "q": "1/2 tsp"}, {"id": 748, "q": "1/4 tsp (peel)"}]'::jsonb
);

-- ─── Spring ─────────────────────────────────────────────────────────────────
SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Bitter Tonic Tea',
  E'March. As spring arrives, newly emerging herbs help us wake from winter hibernation. Early spring herbs often stimulate the digestive system and liver with their bitter flavor.\n\nAdd honey if you must, but also enjoy the bitterness and its effects.',
  'Decoction',
  '[{"label": "Blend", "text": "Blend all herbs, label, and store in an airtight container."},
    {"label": "Decoction", "text": "Use 1 tablespoon per 1 cup (8 fl oz) of water (4-5 tablespoons for a quart jar). Bring the water to a boil, then cover and simmer 15 minutes. Strain."}]'::jsonb,
  'bitter, earthy, floral',
  ARRAY['Bitter', 'Cholagogue', 'Digestive Tonic', 'Alterative'], 330,
  ARRAY[11], ARRAY['spring'], ARRAY[9],
  '[{"id": 84, "q": "2 parts"}, {"id": 122, "q": "1 part"}, {"id": 22, "q": "1 part (root)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Herbal Nourishment Tonic',
  E'April. Violet, chickweed and dandelion emerge, our energy rises with them, and we shift toward cooler, lighter fare.\n\nNutrient-rich spring herbs act as tonics, nourishing the body after a long winter with their vitamins and minerals.',
  'Steeping',
  '[{"label": "Blend", "text": "Blend all herbs, label, and store in an airtight container."},
    {"label": "Hot Infusion", "text": "Steep 1-2 tablespoons in 1 cup (8 fl oz) boiling water for 10-15 minutes. Sweeten with honey if desired."},
    {"label": "Long Infusion", "text": "For more vitamins and minerals, infuse a big batch for several hours or overnight and drink it through the next day, reheating if desired."}]'::jsonb,
  'minty, grassy, mild',
  ARRAY['Nutritive', 'Tonic'], 340,
  ARRAY[14], ARRAY['spring'], ARRAY[]::integer[],
  '[{"id": 43, "q": "2 parts (leaf)"}, {"id": 55, "q": "2 parts (or spearmint)"}, {"id": 134, "q": "1 part (leaf)"},
    {"id": 178, "q": "1 part"}, {"id": 42, "q": "1 part (blossom)"}, {"id": 885, "q": "1 part (leaf)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Happy Heart Herb Infusion',
  E'May. The blooming season: flowers popping, bees buzzing, spring greens and foraging.\n\nHerbs with an affinity for the heart are paired with flavorful herbs for a harmonizing blend that is good for wellness and delicious too. Motherwort is quite bitter, so start with a small amount and work up.',
  'Steeping',
  '[{"label": "Blend", "text": "Combine the herbs, mix well, and store in a labeled glass jar."},
    {"label": "Hot Infusion", "text": "Add 2 teaspoons of tea mix to 8 fl oz water and steep 15 minutes before straining. Sweeten as desired."},
    {"label": "Dose", "text": "2-3 cups a day."}]'::jsonb,
  'floral, spicy, slightly bitter',
  ARRAY['Cardiotonic', 'Nervine Relaxant'], 350,
  ARRAY[9, 15], ARRAY['spring'], ARRAY[]::integer[],
  '[{"id": 850, "q": "4 parts"}, {"id": 1652, "q": "2 parts"}, {"id": 90, "q": "2 parts"}, {"id": 198, "q": "2 parts"},
    {"id": 131, "q": "1-2 parts (start low, quite bitter)"}, {"id": 127, "q": "1 part"}, {"id": 167, "q": "1 part (bark)"}]'::jsonb
);

-- ─── Summer ─────────────────────────────────────────────────────────────────
SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Honeysuckle Iced Tea',
  E'June. Long, hot, busy days. Step outside, breathe in some fresh air, and take a moment of relaxation with a glass of iced tea that tastes of summer.',
  'Steeping',
  '[{"label": "Harvest", "text": "Pick fresh honeysuckle blossoms and buds, discarding any that are wilted, browned, or bug-eaten. Place in a glass tea pitcher."},
    {"label": "Infusion", "text": "Cover the flowers with 5 cups (40 fl oz) just-boiled water, stir, and steep 2 hours. Refrigerate until completely cool."},
    {"label": "Serve", "text": "Strain through a fine mesh strainer, cheesecloth, or unbleached coffee filter. Serve over ice with a spearmint sprig. Serves 4."}]'::jsonb,
  'sweet, floral, honeyed',
  ARRAY[]::text[], 360,
  ARRAY[17], ARRAY['summer'], ARRAY[]::integer[],
  '[{"id": 2234, "q": "4 cups fresh blossoms and buds"}, {"name": "Water", "q": "5 cups just-boiled"}, {"id": 2607, "q": "fresh sprig, to garnish"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Strawberry Basil Infusion',
  E'July. The dog days of summer: hot, humid weather aggravates a fiery nature and hot constitution.\n\nCooling herbs and foods help the body roll with the heat through their actions, their flavor, or their water content.',
  'Cold Infusion',
  '[{"label": "Prepare", "text": "Wash all ingredients in cool water. Slice the cucumber and strawberries thinly and slice the basil thinly."},
    {"label": "Cold Infusion", "text": "Place everything in a quart wide-mouth mason jar, cover with filtered or sparkling water, and stir. Refrigerate 30 minutes. Leave the ingredients in as you sip if you like."}]'::jsonb,
  'fresh, fruity, herby',
  ARRAY[]::text[], 370,
  ARRAY[11], ARRAY['summer'], ARRAY[]::integer[],
  '[{"name": "Organic cucumber", "q": "1 small"}, {"name": "Organic strawberries", "q": "5 large"}, {"id": 420, "q": "6 fresh leaves"},
    {"name": "Filtered or sparkling water", "q": "to fill a quart jar"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Hibiscus Herbal Cooler',
  E'August. Harvests are gathered and summer colors fade to browns, oranges and golds. Soak in the last days of summer with a tasty, refreshing drink.',
  'Decoction',
  '[{"label": "Decoction", "text": "Blend the herbs in a 4-quart saucepan, pour 8 cups (64 fl oz) water over them, bring to a boil, then simmer on low for 30 minutes."},
    {"label": "Sun Tea", "text": "Alternatively, place the herbs in a half-gallon jar with drinking water, cap, and set in the sun for several hours."},
    {"label": "Serve", "text": "Sweeten with honey if desired, shake well, and chill in the refrigerator."}]'::jsonb,
  'tart, fruity, lightly spiced',
  ARRAY['Antioxidant', 'Astringent'], 380,
  ARRAY[9, 17], ARRAY['summer'], ARRAY[]::integer[],
  '[{"id": 2233, "q": "1/4 cup"}, {"id": 84, "q": "1/4 cup"}, {"id": 849, "q": "2 tbsp"}, {"id": 167, "q": "1 tbsp chips"}]'::jsonb
);

-- ─── Autumn ─────────────────────────────────────────────────────────────────
SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Brain Boost Tonic',
  E'September. Cooler weather and busy fall routines. Adaptogens support a healthy stress response, helping bring the body back to balance when things have gone off track.\n\nBlended with a little fat for a creamy morning or afternoon drink.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour boiling water over the gotu kola and tulsi in a heat-safe container and steep 15-20 minutes. Strain."},
    {"label": "Blend", "text": "Blend the tea with the ginger, honey, MCT oil, and lemon juice. Run the blender on high until creamy, 1-2 minutes."},
    {"label": "Serve", "text": "Garnish with a sprig of fresh tulsi or a lemon slice. Add a splash of ginger kombucha or water kefir for light fizz if desired. Enjoy right away."}]'::jsonb,
  'creamy, herbal, zingy',
  ARRAY['Adaptogen', 'Nootropic'], 390,
  ARRAY[15], ARRAY['autumn'], ARRAY[69],
  '[{"name": "Water", "q": "2 cups"}, {"id": 2229, "q": "1 1/2 tbsp"}, {"id": 13, "q": "1 1/2 tbsp"},
    {"id": 124, "q": "small knob fresh, peeled (or 1 tsp dried powder)"}, {"name": "Raw honey", "q": "1 tsp"},
    {"name": "MCT oil (or 1 tsp coconut oil)", "q": "1 tbsp"}, {"id": 535, "q": "1 tsp fresh juice (and a slice to garnish)"},
    {"name": "Ginger kombucha or water kefir", "q": "splash (optional)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'Cumin, Coriander, & Fennel Seed Tea',
  E'October. As the days cool we shift from lighter foods to warmer, heavier ones, and digestive discomfort can follow.\n\nDaily carminative herbs warm the body and support healthy digestion. Sip before or after meals.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Mix the seeds in a glass mug, cover with 2 cups (16 fl oz) just-boiled water, and steep 20 minutes. Strain."},
    {"label": "Dose", "text": "Sip before or after meals."}]'::jsonb,
  'savory, warm, licorice-like',
  ARRAY['Carminative', 'Digestive Tonic'], 400,
  ARRAY[11], ARRAY['autumn'], ARRAY[9],
  '[{"name": "Cumin (Cuminum cyminum) seed", "q": "1/2 tsp"}, {"id": 100, "q": "1/2 tsp seeds"}, {"id": 76, "q": "1/2 tsp"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Herbal Teas Throughout the Seasons by Herbal Academy',
  'High-C Immune Boosting Tea',
  E'November. Cold winds, gray skies, and the start of cold and flu season.\n\nPrevention is key: herbs rich in vitamin C can be part of a protocol for supporting the immune system and keeping viruses at bay.',
  'Steeping',
  '[{"label": "Blend", "text": "Blend all herbs, label, and store in an airtight container."},
    {"label": "Hot Infusion", "text": "Add 2 tablespoons of blend to a mug, cover with 1 cup (8 fl oz) just-boiled water, cover, and steep 10-15 minutes. Strain and sweeten."},
    {"label": "Dose", "text": "2-3 cups a day."}]'::jsonb,
  'tart, lemony, fruity',
  ARRAY['Antioxidant', 'Immune Stimulant'], 410,
  ARRAY[17], ARRAY['autumn'], ARRAY[39, 38],
  '[{"id": 2233, "q": "1 part"}, {"id": 849, "q": "1 part"}, {"id": 2636, "q": "1/2 part"}, {"id": 535, "q": "1/2 part (peel)"},
    {"id": 167, "q": "1/4 part chips"}]'::jsonb
);
