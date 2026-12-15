-- 536: Healing Herbal Teas by Sarah Farr (2018) - the remaining 97 recipes
-- The book's 4 recipes already in the DB (Dream, Respite Nervine Tea, Glow: Beauty Tea, Digestive Tonic) are skipped.
-- Quantities were re-OCR'd at 300 dpi and checked against page images where the OCR was unclear.
-- Seasons: the book's Seasonal Teas chapter (spring/summer/fall/winter sections) maps directly; tonic and
-- remedial recipes get a season only where the text says so (Strength: spring herbs, Indulge: summer).
-- Non-herb ingredients (goji, honeybush, rooibos, kukicha, star anise, allspice, vanilla, foods) use herb_name_override.
-- Uses herbal.add_tea_recipe (created in 535). No recipe text uses the word "into" (Supabase Studio RLS scanner bug).
SET search_path TO herbal, public;

-- ─── Tonics for Holistic Health ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Strength',
  E'A powerful nutritive tonic made from some of spring''s most beloved herbs. Nettle, raspberry leaf and mint are rich in mineral salts, which heighten the sweetness of the peppermint and soften bitterness and astringency, while fennel and rose petals balance the blend toward an aromatic delicacy.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'a really good combination of grassy, aromatic, sweet, and floral flavors',
  ARRAY['Nutritive', 'Tonic', 'Nervine Relaxant']::text[],
  500,
  ARRAY[24, 14, 9, 11, 15, 12],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 55, "q": "1.5 parts"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 155, "q": "1 part"}, {"id": 76, "q": "0.5 part"}, {"id": 850, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Daily Mineral Tea',
  E'A favorite vitamin and mineral tea for an active lifestyle; a mineral-rich tea can stand in for a daily mineral supplement, and whole-plant minerals are often absorbed better than pills.\n\nDrink a strong hot cup daily in winter, or add a strong cold infusion to a water bottle in summer. It also makes a good sun tea and keeps a week in the fridge.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'sweet and grassy with a wonderful aroma from the anise and mint',
  ARRAY['Nutritive', 'Tonic']::text[],
  510,
  ARRAY[14, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 91, "q": "3 parts (seeds)"}, {"id": 2287, "q": "2 parts"}, {"id": 178, "q": "2 parts"}, {"name": "Goji berries (Lycium barbarum)", "q": "2 parts"}, {"id": 55, "q": "2 parts (mint)"}, {"id": 885, "q": "1 part"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 9, "q": "1 part"}, {"id": 108, "q": "1 part (seeds)"}, {"name": "Safflower (Carthamus tinctorius)", "q": "0.5 part"}, {"id": 42, "q": "0.25 part (blossoms)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Respite without Mint',
  E'Similar to Respite Nervine Tea but without the mint. A pleasant-tasting tonic that promotes general wellness, with slight calming properties for times of stress and depletion. A teaspoon of honey per cup brings out its sweetness.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'earthy, sweet, spicy',
  ARRAY['Nutritive', 'Nervine Tonic']::text[],
  520,
  ARRAY[15, 14],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "1 part"}, {"id": 2287, "q": "1 part"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 124, "q": "1 part"}, {"id": 849, "q": "1 part"}, {"id": 84, "q": "0.5 part"}, {"id": 2636, "q": "0.5 part"}, {"id": 109, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Vitamin C Tea',
  E'A simple fruity blend rich in vitamins and antioxidants. Dried fruits make a wonderfully sweet tea, a healthy and satisfying choice when you crave sweet foods.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'fruity with notes of citrus',
  ARRAY['Antioxidant', 'Nutritive']::text[],
  530,
  ARRAY[17],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 849, "q": "2 parts"}, {"id": 2233, "q": "2 parts"}, {"name": "Dried berries", "q": "2 parts"}, {"id": 2636, "q": "1 part"}, {"id": 90, "q": "1 part"}, {"id": 149, "q": "1 part white tea (optional)"}, {"id": 167, "q": "0.75 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Gingerade',
  E'Spicy ginger tones immunity and digestion, balanced by the sweet nutritive herbs milky oats, fennel and honeybush. Rosemary supports memory, lemongrass brightens the mind and mood, and dried berries such as elderberry add sweetness, a touch of sour, and immune support.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'sweet, spicy, fruity',
  ARRAY['Digestive Tonic', 'Nutritive', 'Carminative']::text[],
  540,
  ARRAY[11, 17],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "3 parts"}, {"id": 124, "q": "2 parts"}, {"name": "Honeybush (Cyclopia spp.)", "q": "2 parts"}, {"id": 2636, "q": "1 part"}, {"id": 849, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"name": "Dried berries (e.g., elderberry, blackberry, blueberry)", "q": "1 part"}, {"id": 109, "q": "0.5 part"}, {"name": "Lemon essential oil (or fresh lemon zest to taste)", "q": "1 drop"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Vital Tea',
  E'Similar to Gingerade, but cinnamon and orange zest give it a more pronounced warming quality. A great tonic for cold, achy mornings that can lift your spirit on a dark day; though caffeine-free, it bolsters energy by making the body feel warm and primed for movement.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'spicy, fruity, citrus',
  ARRAY['Circulatory Stimulant', 'Nutritive', 'Digestive Tonic']::text[],
  550,
  ARRAY[9, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush (Cyclopia spp.)", "q": "2 parts"}, {"id": 124, "q": "2 parts"}, {"id": 178, "q": "2 parts"}, {"id": 2636, "q": "1.5 parts"}, {"id": 849, "q": "1.5 parts"}, {"id": 748, "q": "0.5 part (orange zest)"}, {"id": 109, "q": "0.5 part"}, {"id": 167, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Indulge',
  E'An expression of the lush summer season, honoring medicinal plants as they reach the end of their seasonal cycle. Dominated by fruits and flowers, it is calming, floral and sweet; lighter than the leafier nutritive blends but still full of vitamins and antioxidants. Chopped homemade fruit leather works for the dried berries.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'sweet and slightly acidic, with a delicate aromatic balance of rose, lavender, and lemongrass',
  ARRAY['Nutritive', 'Nervine Relaxant', 'Antioxidant']::text[],
  560,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush or rooibos", "q": "4 parts"}, {"id": 849, "q": "4 parts"}, {"name": "Dried berries (e.g., elderberry, currant, blackberry)", "q": "4 parts"}, {"id": 850, "q": "3 parts"}, {"id": 178, "q": "2 parts"}, {"id": 70, "q": "1 part (flowers)"}, {"id": 82, "q": "1 part (blossoms)"}, {"id": 2636, "q": "1 part"}, {"id": 84, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Balance',
  E'Centered on the protective and balancing properties of tulsi, which brings strength to the nervous system and helps restore mental function during and after periods of stress, fatigue and foggy thinking. Gotu kola promotes mental clarity; mint, rose, cinnamon and cardamom make it delicious and well rounded.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'spicy, mint',
  ARRAY['Adaptogen', 'Tonic']::text[],
  570,
  ARRAY[15, 11, 17],
  ARRAY[]::text[],
  ARRAY[69],
  '[{"id": 13, "q": "3 parts (if you have all three, 0.5 vana, 1.25 krishna, 1.25 rama)"}, {"id": 55, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 127, "q": "1 part"}, {"id": 850, "q": "0.5 part"}, {"id": 2229, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Think',
  E'An energizing brain tea and one of the most popular at the author''s shop, Harbor Herbalist. Gunpowder green tea encourages focus and endurance, tulsi and gotu kola give a mental boost, and lemony lemongrass awakens the senses.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'smooth green tea highlighted by aromatic tulsi and citrusy lemongrass',
  ARRAY['Nootropic', 'Nervine Stimulant']::text[],
  580,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1.25 parts gunpowder green tea"}, {"id": 2636, "q": "1 part"}, {"id": 13, "q": "0.75 part"}, {"id": 2229, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Athlete''s Tea',
  E'Designed for physically active people: builds endurance, aids recovery after long hours of activity, and provides nutrients for the skeletal muscles, nervous system and circulation, with herbs that boost confidence, focus and morale.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'earthy, minty, slightly bittersweet',
  ARRAY['Adaptogen', 'Nutritive', 'Tonic']::text[],
  590,
  ARRAY[14, 15],
  ARRAY[]::text[],
  ARRAY[141],
  '[{"id": 20, "q": "1 part"}, {"id": 122, "q": "1 part"}, {"id": 9, "q": "0.5 part"}, {"id": 55, "q": "0.5 part"}, {"id": 142, "q": "0.5 part"}, {"id": 43, "q": "0.5 part (leaf)"}, {"id": 2229, "q": "0.5 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Urinary Health Tea',
  E'A daily tonic for those prone to urinary tract infections or stress incontinence. The herbs promote kidney and bladder health and help keep unwanted bacteria from traveling up the urinary tract. Add rooibos or honeybush for a sweeter tea.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'sour, bittersweet',
  ARRAY['Urinary System Tonic', 'Diuretic', 'Nutritive']::text[],
  600,
  ARRAY[12],
  ARRAY[]::text[],
  ARRAY[134, 130],
  '[{"id": 1212, "q": "2 parts (dried cranberries)"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 151, "q": "1 part"}, {"id": 95, "q": "1 part"}, {"name": "Rooibos or honeybush (optional)", "q": "1 part"}, {"id": 1648, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Women''s Blend',
  E'Nourishes and balances female hormones to reduce painful periods and mood swings in menstruating women and lessen the physical discomfort of menopause. It also encourages nervous system balance.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 3 cups cold water in a lidded saucepan. Slowly bring to a simmer without allowing the water to boil over. Let simmer over low heat for at least 20 minutes. Strain and enjoy."}]'::jsonb,
  'earthy, spicy',
  ARRAY['Hormonal Normalizer', 'Uterine Tonic']::text[],
  610,
  ARRAY[33, 15, 24],
  ARRAY[]::text[],
  ARRAY[91, 92, 93],
  '[{"id": 849, "q": "1.5 parts"}, {"id": 122, "q": "1 part"}, {"id": 22, "q": "1 part"}, {"id": 1009, "q": "1 part"}, {"id": 225, "q": "1 part"}, {"id": 124, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 852, "q": "0.5 part"}, {"id": 748, "q": "0.5 part (orange peel)"}, {"id": 11, "q": "0.25 part"}, {"id": 111, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Daily Adrenal Support',
  E'A tonic for managing stress and rejuvenating the adrenal glands. Adaptogenic chaga, reishi, astragalus and codonopsis form the base; digestive spices balance it, since adrenal fatigue often comes with digestive issues. It nourishes the adrenals without an overall stimulating effect. Omit the ginger if you already feel hot and dry most of the time.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 3 cups cold water in a lidded saucepan. Slowly bring to a simmer without allowing the water to boil over. Let simmer over low heat for at least 20 minutes. Strain and enjoy."}]'::jsonb,
  'sweet and spicy with an earthy base',
  ARRAY['Adaptogen', 'Digestive Tonic', 'Tonic']::text[],
  620,
  ARRAY[15, 11, 17, 33],
  ARRAY[]::text[],
  ARRAY[162, 69],
  '[{"id": 2754, "q": "2 parts"}, {"id": 167, "q": "2 parts (Ceylon)"}, {"id": 11, "q": "1 part"}, {"id": 225, "q": "1 part"}, {"id": 2407, "q": "1 part (or Asian ginseng)"}, {"id": 76, "q": "1 part"}, {"id": 124, "q": "1 part dried or grated fresh"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Refresh',
  E'An adaptogenic blend with a slightly chai-like flavor, built on an aromatic masala chai base (ginger, cardamom, cinnamon, fennel, clove) with roasted kukicha twig tea, which is almost sweet and caffeine-free. It helps the body manage stress, eases digestion and supports general immunity; mint makes it refreshing hot or iced.',
  'Steeping',
  '[{"label": "Simmer or Steep", "text": "Lightly simmer the herbs in a combination of milk and water for 10 minutes, or steep in hot water for 10 to 15 minutes. A small amount of honey helps; try it both with and without milk."}]'::jsonb,
  'earthy, minty, spicy',
  ARRAY['Adaptogen', 'Digestive Tonic', 'Carminative']::text[],
  630,
  ARRAY[15, 11, 17],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"name": "Kukicha twig tea", "q": "2 parts"}, {"id": 124, "q": "1.5 parts"}, {"id": 167, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 127, "q": "0.75 part"}, {"id": 22, "q": "0.75 part"}, {"id": 76, "q": "0.75 part"}, {"id": 2754, "q": "0.75 part"}, {"id": 2407, "q": "0.5 part"}, {"id": 9, "q": "0.5 part"}, {"id": 111, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Repose',
  E'An adrenal support tea with a rich roasted flavor for people who consistently feel drained, overstimulated, or do not respond well to energizing adaptogens. Roasted barley or kukicha neutralizes the cooling herbs, and the blend gently rejuvenates the endocrine system without stimulating it.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 3 cups cold water in a lidded saucepan. Slowly bring to a simmer without allowing the water to boil over. Let simmer over low heat for at least 20 minutes. Strain and enjoy."}]'::jsonb,
  'rich roasted base with a good balance of sweet and slightly sour',
  ARRAY['Adaptogen', 'Tonic']::text[],
  640,
  ARRAY[15, 17, 33],
  ARRAY[]::text[],
  ARRAY[162, 69],
  '[{"name": "Kukicha twig tea or roasted barley", "q": "1 part"}, {"id": 2754, "q": "1 part"}, {"id": 225, "q": "1 part"}, {"id": 2407, "q": "1 part"}, {"id": 849, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"id": 11, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Kids'' Tea',
  E'A healthy, kid-friendly alternative to sugary drinks, full of delicious fruits and herbs packed with vitamins and minerals for growing kids. It doubles as a great vitamin C tea for adults.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}]'::jsonb,
  'sweet, citrusy, fruity, and a little tangy',
  ARRAY['Nutritive', 'Antioxidant']::text[],
  650,
  ARRAY[17],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "3 parts"}, {"id": 849, "q": "2 parts"}, {"id": 1651, "q": "2 parts"}, {"name": "Goji berries (Lycium barbarum)", "q": "1 part"}, {"id": 748, "q": "1 part (orange peel)"}, {"id": 167, "q": "1 part"}, {"id": 2636, "q": "1 part"}, {"id": 17, "q": "1 part (or other dried fruit, optional)"}, {"id": 2233, "q": "0.5 part"}, {"id": 22, "q": "0.5 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Basic Chai',
  E'A simple, elegant, semispicy chai concentrate with the rich, full-bodied flavor of chai in India, and a base for a more personal chai using local spices. The spice concentrate is made first and malty Assam black tea is added at the end; a teaspoon of honey draws out the sweetness of the fennel and cinnamon.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Use 2 teaspoons spice mix for every 1 cup water (for example, 1/4 cup spice mix for 6 cups water). Combine the spices and cool water in a lidded saucepan, bring to a slight boil, and simmer over low heat for 20 to 40 minutes with the lid on to keep the water and essential oils from evaporating. Keeps up to a week refrigerated; strain the spices when you prepare a serving."}, {"label": "A Cup of Chai", "text": "Combine 1 cup concentrate and 1 cup milk in a lidded saucepan and warm over medium heat without boiling. Once steaming, add 1 teaspoon black tea and 1 teaspoon honey. Steep for 4 to 6 minutes, strain, and enjoy."}]'::jsonb,
  'rich and spicy from aromatic spices and black pepper balanced with the sweetness of fennel and cinnamon',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  660,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "4 parts grated fresh (or 3 parts dried)"}, {"id": 76, "q": "2 parts (seeds)"}, {"id": 127, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 2498, "q": "0.25 part"}, {"name": "Bay leaves, crushed (optional)", "q": "1-2"}, {"id": 149, "q": "1 teaspoon Assam black tea per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Delight Chai',
  E'For those who love rich, deep spices: the basic chai with star anise, clove, orange zest and allspice. Add a little vanilla bean for even more decadence. Use 1 teaspoon Assam tea per cup.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Use 2 teaspoons spice mix for every 1 cup water (for example, 1/4 cup spice mix for 6 cups water). Combine the spices and cool water in a lidded saucepan, bring to a slight boil, and simmer over low heat for 20 to 40 minutes with the lid on to keep the water and essential oils from evaporating. Keeps up to a week refrigerated; strain the spices when you prepare a serving."}, {"label": "A Cup of Chai", "text": "Combine 1 cup concentrate and 1 cup milk in a lidded saucepan and warm over medium heat without boiling. Once steaming, add 1 teaspoon Assam black tea and 1 teaspoon honey. Steep for 4 to 6 minutes, strain, and enjoy."}]'::jsonb,
  'rich, deep spices',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  670,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "3 parts grated fresh"}, {"id": 167, "q": "2 parts"}, {"id": 127, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"name": "Star anise (Illicium verum)", "q": "0.5 part"}, {"name": "Allspice (Pimenta dioica)", "q": "0.25 part"}, {"id": 111, "q": "0.25 part"}, {"id": 748, "q": "0.25 part (orange zest)"}, {"id": 2498, "q": "0.1 part"}, {"id": 2573, "q": "pinch"}, {"id": 149, "q": "1 teaspoon Assam black tea per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Decaf Chai',
  E'A luxurious caffeine-free chai for a cool evening, accented by allspice and nutmeg and delicious with milk and a touch of honey. Rooibos is tangy and bright, honeybush fruitier and sweeter; both deepen in flavor when simmered and will not turn bitter like black tea.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Use 2 teaspoons spice mix for every 1 cup water (for example, 1/4 cup spice mix for 6 cups water). Combine the spices and cool water in a lidded saucepan, bring to a slight boil, and simmer over low heat for 20 to 40 minutes with the lid on to keep the water and essential oils from evaporating. Keeps up to a week refrigerated; strain the spices when you prepare a serving."}, {"label": "A Cup of Chai", "text": "Combine 1 cup concentrate (honeybush or rooibos simmered with the spices) and 1 cup milk, warm without boiling, add 1 teaspoon honey, strain, and enjoy."}]'::jsonb,
  'warm, spicy, sweet',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  680,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush or rooibos", "q": "3.5 parts"}, {"id": 124, "q": "3 parts"}, {"id": 76, "q": "2 parts"}, {"id": 127, "q": "2 parts"}, {"id": 167, "q": "1.5 parts"}, {"id": 748, "q": "0.5 part (orange zest)"}, {"name": "Allspice (Pimenta dioica)", "q": "0.5 part"}, {"id": 1595, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Vanilla Chai',
  E'Well balanced and delicate, like a fantastic dessert: fresh ginger, orange zest and real vanilla bean. The Darjeeling is listed in parts so the blend can also be steeped loose in milk; for a concentrate, omit it and add 1 teaspoon per cup. Top each cup with fresh orange zest.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Use 2 teaspoons spice mix for every 1 cup water (for example, 1/4 cup spice mix for 6 cups water). Combine the spices and cool water in a lidded saucepan, bring to a slight boil, and simmer over low heat for 20 to 40 minutes with the lid on to keep the water and essential oils from evaporating. Keeps up to a week refrigerated; strain the spices when you prepare a serving."}, {"label": "A Cup of Chai", "text": "Combine 1 cup concentrate and 1 cup milk in a lidded saucepan and warm over medium heat without boiling. Once steaming, add 1 teaspoon Darjeeling tea and 1 teaspoon honey. Steep for 4 to 6 minutes, strain, and enjoy."}]'::jsonb,
  'delicate, sweet, spiced vanilla',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  690,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "3 parts Darjeeling (or 1 teaspoon per cup)"}, {"id": 124, "q": "2 parts grated fresh"}, {"id": 167, "q": "1 part"}, {"id": 127, "q": "1 part"}, {"id": 748, "q": "1 part dried orange zest"}, {"id": 1595, "q": "0.5 part"}, {"id": 2498, "q": "0.25 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}, {"name": "Fresh orange zest", "q": "pinch, to garnish"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Rainy Day Chai',
  E'For days when you feel achy and damp: energizes body and mind on a gloomy day. Chai is strongly warming and drying; the orange zest dramatically brightens the flavor. Use 1 teaspoon black tea per cup.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Use 2 teaspoons spice mix for every 1 cup water (for example, 1/4 cup spice mix for 6 cups water). Combine the spices and cool water in a lidded saucepan, bring to a slight boil, and simmer over low heat for 20 to 40 minutes with the lid on to keep the water and essential oils from evaporating. Keeps up to a week refrigerated; strain the spices when you prepare a serving."}, {"label": "A Cup of Chai", "text": "Combine 1 cup concentrate and 1 cup milk in a lidded saucepan and warm over medium heat without boiling. Once steaming, add 1 teaspoon black tea and 1 teaspoon honey. Steep for 4 to 6 minutes, strain, and enjoy."}]'::jsonb,
  'warming, spicy, bright',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  700,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "3 parts grated fresh"}, {"id": 76, "q": "2 parts"}, {"id": 167, "q": "2 parts"}, {"id": 127, "q": "1 part"}, {"name": "Allspice (Pimenta dioica)", "q": "0.5 part"}, {"id": 1595, "q": "0.5 part"}, {"id": 111, "q": "0.5 part"}, {"id": 2498, "q": "0.25 part"}, {"name": "Vanilla bean", "q": "0.1 part"}, {"name": "Fresh orange zest", "q": "pinch, to garnish"}, {"id": 149, "q": "1 teaspoon black tea per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Bright Chai',
  E'A chai designed for infusing, with no concentrate needed: handy at work or on busy days. Sweet and spicy with luxurious aromatics; for more spice, reduce the black tea or add a pinch of black pepper to each cup.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water or hot milk over 1 tablespoon tea. Steep for 5 to 8 minutes."}]'::jsonb,
  'sweet and spicy with luxurious aromatics',
  ARRAY['Circulatory Stimulant', 'Carminative', 'Tonic']::text[],
  710,
  ARRAY[9, 17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "3 parts black tea (Assam or Ceylon), or rooibos"}, {"id": 124, "q": "2 parts dried (or 1 teaspoon grated fresh per cup)"}, {"id": 167, "q": "1 part"}, {"id": 127, "q": "0.5 part"}, {"name": "Star anise (Illicium verum)", "q": "0.5 part"}, {"name": "Allspice (Pimenta dioica)", "q": "0.25 part"}, {"id": 78, "q": "0.25 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}, {"id": 2573, "q": "1 thread per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Mint and Spice Chai',
  E'An infusion chai with a different character: less spicy and more herbal, with calming, uplifting mint and no ginger, so it is not as warming. A lovely digestif after a meal that satisfies a sweet tooth.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water or hot milk over 1 tablespoon tea. Steep for 5 to 7 minutes."}]'::jsonb,
  'herbal, minty, gently spiced',
  ARRAY['Carminative', 'Digestive Tonic']::text[],
  720,
  ARRAY[11, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2 parts Assam black tea"}, {"id": 55, "q": "1 part (mint)"}, {"id": 76, "q": "1 part"}, {"id": 167, "q": "0.5 part"}, {"id": 127, "q": "0.25 part"}, {"id": 111, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Cardamom-Rose Chai',
  E'Uplifting, digestive and delicious. Best in the morning or after lunch; it brings a sense of peace and clarity.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}]'::jsonb,
  'floral, spicy, malty',
  ARRAY['Carminative', 'Nervine Relaxant']::text[],
  730,
  ARRAY[11, 15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "3 parts black tea"}, {"id": 127, "q": "2 parts"}, {"id": 850, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Bliss',
  E'Fun, uplifting and nourishing to the nervous system. Relaxing passionflower balances the potency of damiana, licorice adds soothing sweetness, Ceylon cinnamon and clove are warming and sensual, rose hips add tangy sweetness, and roasted cacao nibs uplift and comfort.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'an interesting balance of bitter and sweet, with an aroma of mint and chocolate',
  ARRAY['Nervine Relaxant', 'Circulatory Stimulant']::text[],
  740,
  ARRAY[15, 9],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 55, "q": "3 parts (mint)"}, {"id": 2749, "q": "2 parts cacao nibs"}, {"id": 144, "q": "2 parts"}, {"id": 167, "q": "1.5 parts (Ceylon)"}, {"id": 849, "q": "1.5 parts"}, {"id": 137, "q": "1 part"}, {"id": 111, "q": "0.25 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Love Tea',
  E'Gently nourishes the nervous system and supports libido while enhancing feelings of self-love and natural beauty; share it with a partner to strengthen connection. Not super potent, so start with one cup.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}]'::jsonb,
  'slightly sweet, floral, spicy, and ever so slightly bitter',
  ARRAY['Nutritive', 'Nervine Tonic', 'Adaptogen']::text[],
  750,
  ARRAY[15, 13],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "5 parts"}, {"id": 144, "q": "3 parts"}, {"id": 9, "q": "2 parts"}, {"id": 852, "q": "2 parts"}, {"name": "Muira puama (Ptychopetalum olacoides)", "q": "2 parts"}, {"id": 76, "q": "2 parts"}, {"id": 55, "q": "2 parts"}, {"id": 124, "q": "1.5 parts"}, {"id": 850, "q": "1 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Love Your Life Tea',
  E'Rose and vanilla aromatics make this an uplifting, intensely enjoyable tea. Chamomile relaxes and its slight bitterness balances the sweet and floral notes, rose hips add vitamin C, and hibiscus turns tangy past 6 minutes, so let a pot keep steeping and taste each stage.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 10 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'sweet and sour base with floral and vanilla aromatics, delightfully heady',
  ARRAY['Nervine Relaxant']::text[],
  760,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 850, "q": "1 part"}, {"id": 84, "q": "1 part"}, {"id": 2233, "q": "0.5 part"}, {"id": 849, "q": "0.5 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Chocolatl',
  E'A spiced raw drinking chocolate. Cacao enhances and is enhanced by chilies, cinnamon and mints; make it as spicy as you like with chipotle or cayenne. Creamy, invigorating and a little sweet; a feel-good dessert tea for parties.',
  'Steeping',
  '[{"label": "Hot Tea", "text": "Combine 3/4 cup milk and 3/4 cup water in a saucepan and bring to a low simmer. Pour over 1 to 2 teaspoons tea, steep 5 to 10 minutes, strain, and add 1 teaspoon honey."}, {"label": "Iced Tea", "text": "Pour 3/4 cup hot water over 1 to 2 teaspoons tea, steep 5 to 10 minutes, strain, add 1 teaspoon honey, and refrigerate. Once chilled, add 3/4 cup milk and a few ice cubes."}]'::jsonb,
  'bittersweet base with warming aromatics, calming mints, and spicy chilies',
  ARRAY['Nervine Stimulant', 'Circulatory Stimulant']::text[],
  770,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 2749, "q": "2 parts raw cacao powder"}, {"id": 84, "q": "1.5 parts"}, {"id": 55, "q": "1 part"}, {"id": 167, "q": "0.75 part"}, {"name": "Star anise (Illicium verum)", "q": "0.35 part"}, {"id": 47, "q": "pinch per cup (or chipotle pepper)"}, {"name": "Honey", "q": "1 teaspoon per cup"}]'::jsonb
);

-- ─── Remedial and Medicinal Teas ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Wellness Tea',
  E'Keep this on hand to steep a potent cup the minute you feel under the weather, at the onset of colds, flus and infections, or regularly to support immunity. Yarrow and elderflower are diaphoretics that bring on a sweat; ginger, cinnamon and cardamom are antimicrobial; licorice soothes the throat and mint balances the flavor.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'sweet, spicy, slightly bitter, minty',
  ARRAY['Diaphoretic', 'Antimicrobial', 'Immune Stimulant']::text[],
  780,
  ARRAY[17, 11],
  ARRAY[]::text[],
  ARRAY[39, 38],
  '[{"id": 57, "q": "1 part"}, {"id": 124, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 44, "q": "0.5 part"}, {"id": 167, "q": "0.5 part"}, {"id": 127, "q": "0.5 part"}, {"id": 78, "q": "0.3 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Respiratory Health',
  E'A remedial lung and respiratory tea similar to Wellness, with more of a warming effect for general immune support. Drink it any time you feel congestion in the lungs.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 10 minutes."}]'::jsonb,
  'minty, menthol, licorice, spicy',
  ARRAY['Anticatarrhal', 'Expectorant']::text[],
  790,
  ARRAY[10, 18, 17],
  ARRAY[]::text[],
  ARRAY[35, 53],
  '[{"id": 101, "q": "3 parts"}, {"id": 76, "q": "3 parts (seeds)"}, {"id": 124, "q": "3 parts"}, {"id": 55, "q": "3 parts"}, {"id": 53, "q": "2 parts"}, {"id": 54, "q": "1 part (root)"}, {"id": 111, "q": "1 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Sore Throat Soother',
  E'Coats an inflamed, chapped throat with cooling mucilage, helps alleviate infection, and reduces the burning of a cough and sore throat. Very sweet and strong if you do not actually have a cold, but extremely soothing if you do.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 10 to 15 minutes."}, {"label": "Lukewarm Infusion", "text": "To get the most from the marshmallow root, pour 1.5 cups warm to hot tap water over 1 tablespoon tea and steep for 20 minutes."}]'::jsonb,
  'sweet, licorice',
  ARRAY['Demulcent', 'Expectorant', 'Antitussive']::text[],
  800,
  ARRAY[10, 19, 17],
  ARRAY[]::text[],
  ARRAY[34, 40],
  '[{"id": 849, "q": "4 parts"}, {"id": 167, "q": "3 parts"}, {"id": 78, "q": "2 parts"}, {"id": 140, "q": "2 parts"}, {"id": 45, "q": "2 parts"}, {"id": 76, "q": "2 parts"}, {"id": 124, "q": "1-inch piece fresh, grated, per cup (optional)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Constipation Relief',
  E'For occasional constipation during stress, dehydration or a diet heavy in processed foods: senna gently softens stools and stimulates peristalsis. It does not work instantly, so drink it before bed for relief in the morning, adding 1 part chamomile if you like. Fruits, vegetables, greens and water help chronic constipation.',
  'Steeping',
  '[{"label": "Steep", "text": "Combine 1 tablespoon herb mix, the prunes, and fresh ginger in a French press or teapot. Cover with hot water and steep for 15 minutes."}]'::jsonb,
  'sweet, spicy, minty',
  ARRAY['Laxative', 'Carminative']::text[],
  810,
  ARRAY[11],
  ARRAY[]::text[],
  ARRAY[1],
  '[{"id": 216, "q": "2 parts"}, {"id": 55, "q": "2 parts (mint)"}, {"id": 76, "q": "1 part"}, {"id": 167, "q": "0.5 part"}, {"name": "Dried prunes", "q": "2 per cup"}, {"id": 124, "q": "1 tablespoon grated fresh per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Cancer Care',
  E'Whole-body support during diagnosis, treatment or recovery. Linden and chamomile rejuvenate frazzled nerves; an adaptogen of your choice (goji or tulsi) supports the adrenals and resistance to infection; fennel, lemon balm and ginger are antimicrobial; and chamomile, ginger and fennel soothe digestion.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 10 to 15 minutes."}]'::jsonb,
  'warm, fruity, and floral, with a slight aniselike flavor that lingers on the tongue',
  ARRAY['Antimicrobial', 'Nervine Relaxant', 'Carminative', 'Adaptogen']::text[],
  820,
  ARRAY[17, 11, 15],
  ARRAY[]::text[],
  ARRAY[32],
  '[{"id": 76, "q": "1 part"}, {"id": 90, "q": "1 part"}, {"name": "Adaptogen of choice, such as goji berries or tulsi", "q": "1 part"}, {"id": 134, "q": "1 part"}, {"id": 124, "q": "0.5 part dried or grated fresh"}, {"id": 84, "q": "0.5 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Daytime Calm',
  E'A calming tea for days when life feels a little overwhelming and your nerves stay jumpy hours later; drinking it builds a physical pattern of calm breathing and action. Chamomile and passionflower relax, nourishing herbs replenish the nervous system and calm the stomach, and tart schisandra helps you adapt to stress.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 8 to 15 minutes."}]'::jsonb,
  'slightly sour, minty, and bittersweet',
  ARRAY['Nervine Relaxant', 'Adaptogen']::text[],
  830,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[70],
  '[{"id": 84, "q": "1 part"}, {"id": 137, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 17, "q": "0.5 part"}, {"id": 849, "q": "0.5 part"}, {"id": 134, "q": "0.5 part"}, {"id": 45, "q": "0.25 part (leaves)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Pregnancy Tea',
  E'A tremendous tea during pregnancy or when trying to conceive, with vitamin- and mineral-rich herbs that provide bioavailable nutrients for mother and baby. Raspberry leaf is traditionally used to shorten labor and support recovery, nettle nourishes the adrenals and kidneys, mints and chamomile settle digestion, and oats and alfalfa supply minerals. Add fresh ginger for nausea. Consult your doctor or midwife.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep for 15 to 20 minutes."}, {"label": "Cold Infusion", "text": "Because this is a nourishing tea, a cold infusion gives a stronger mineral extraction. Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar, shake to saturate, and refrigerate for at least 2 hours."}]'::jsonb,
  'herbaceous, minty, slightly sweet, floral',
  ARRAY['Nutritive', 'Uterine Tonic', 'Nervine Relaxant']::text[],
  840,
  ARRAY[24, 12, 15],
  ARRAY[]::text[],
  ARRAY[94],
  '[{"id": 43, "q": "2 parts (leaf)"}, {"id": 155, "q": "2 parts"}, {"id": 55, "q": "2 parts"}, {"id": 850, "q": "2 parts"}, {"id": 84, "q": "1 part"}, {"id": 885, "q": "1 part"}, {"id": 1648, "q": "1 part"}, {"id": 178, "q": "1 part"}, {"id": 2287, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Postpartum Nourish Tea',
  E'Feeds the nervous system and adrenals to help with the fatigue and stress of caring for a newborn around the clock, and encourages connective tissue healing after vaginal or cesarean births.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 4 cups hot water over 3 to 4 tablespoons tea. Steep for 5 to 15 minutes."}]'::jsonb,
  'grassy, sweet, slightly lemony',
  ARRAY['Nutritive', 'Vulnerary', 'Nervine Tonic']::text[],
  850,
  ARRAY[24, 15],
  ARRAY[]::text[],
  ARRAY[108],
  '[{"id": 2229, "q": "2 parts"}, {"id": 134, "q": "2 parts"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 2287, "q": "1 part"}, {"id": 178, "q": "1 part"}, {"id": 84, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Candida Support',
  E'Drying, antifungal and gastrointestinal herbs shown to limit candidiasis outbreaks; a preventive tea for recurrent candidiasis. Works best alongside a low glycemic diet, probiotics and prebiotic foods; Glow: Beauty Tea pairs well for its inulin-rich roots.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons tea. Steep for 10 to 15 minutes."}]'::jsonb,
  'a fabulous savory tea',
  ARRAY['Antifungal', 'Antimicrobial']::text[],
  860,
  ARRAY[17, 11],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 291, "q": "5 parts"}, {"id": 178, "q": "2 parts"}, {"name": "Cedar tips (optional)", "q": "2 parts"}, {"id": 59, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 70, "q": "1 part"}, {"id": 406, "q": "0.5 part"}, {"id": 111, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Nursing Mama Tea',
  E'Restores the new mother and keeps her replenished with vitamins and minerals for a healthy milk supply. Fenugreek and goat''s rue are traditional galactagogues; drinking it two to three times a day for the first two weeks after birth supports robust milk production.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 4 cups hot water over 3 to 4 tablespoons tea. Steep for 5 to 15 minutes."}]'::jsonb,
  'slightly bittersweet and minty',
  ARRAY['Galactagogue', 'Nutritive', 'Nervine Relaxant']::text[],
  870,
  ARRAY[24, 15, 11],
  ARRAY[]::text[],
  ARRAY[112],
  '[{"id": 91, "q": "10 parts (seeds)"}, {"id": 55, "q": "5 parts (mint)"}, {"id": 76, "q": "5 parts"}, {"id": 43, "q": "4 parts (leaf)"}, {"id": 134, "q": "2 parts"}, {"id": 1122, "q": "2 parts"}, {"id": 885, "q": "2 parts"}, {"id": 84, "q": "2 parts"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Calm Waters',
  E'For an active urinary tract infection: astringent, antibacterial herbs help eliminate pathogenic bacteria and soothe and heal damaged or inflamed tissue. Naturally sour and bitter, with slight sweetness from the corn silk, but powerful allies.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'fruity, sour, bitter',
  ARRAY['Antibacterial', 'Astringent', 'Diuretic']::text[],
  880,
  ARRAY[12],
  ARRAY[]::text[],
  ARRAY[134, 28],
  '[{"id": 1212, "q": "1 part (dried cranberries)"}, {"name": "Dried blueberries", "q": "1 part"}, {"id": 33, "q": "1 part"}, {"id": 95, "q": "1 part"}, {"id": 43, "q": "0.5 part (leaf)"}, {"id": 46, "q": "0.5 part (uva ursi)"}, {"id": 2233, "q": "0.5 part"}, {"id": 1648, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Blood Pressure Support',
  E'Helps lower LDL cholesterol and supports healthy blood flow, and tastes good enough for a cup or two a day. Hawthorn protects the heart and circulation, hibiscus lowers blood pressure, cinnamon helps regulate blood glucose, and soothing linden works alongside them. Add more dried berries for tartness, or mint or honey to soften it.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'bright citrus notes with tangy hibiscus and sweet linden',
  ARRAY['Hypotensive', 'Cardiotonic', 'Antioxidant']::text[],
  890,
  ARRAY[9],
  ARRAY[]::text[],
  ARRAY[82, 81],
  '[{"id": 1652, "q": "1 part (leaf)"}, {"id": 73, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 90, "q": "1 part"}, {"name": "Dried berries or mint (optional)", "q": "1 part"}, {"id": 2233, "q": "0.5 part"}, {"id": 2636, "q": "0.5 part"}, {"id": 748, "q": "0.5 part (orange peel)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Snooze',
  E'A valerian-based sleep tea for insomnia and restless sleep. It calms skeletal muscles and the nervous system, combining several relaxing herbs to reduce physical and mental tension so you fall asleep quickly and stay asleep. Not for use during pregnancy or breastfeeding.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep for 5 to 10 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'slightly bitter, spicy, minty; a little stinky, and the kava can slightly numb the lips and tongue',
  ARRAY['Hypnotic', 'Sedative', 'Nervine Relaxant']::text[],
  900,
  ARRAY[15, 14],
  ARRAY[]::text[],
  ARRAY[72],
  '[{"id": 145, "q": "2 parts"}, {"id": 138, "q": "1 part"}, {"id": 90, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 137, "q": "1 part"}, {"id": 129, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Inflammation Reduction',
  E'Based on an Ayurvedic recipe, practically a meal in a cup that tastes like a rich chai or curry. Fresh ginger and turmeric are wonderfully anti-inflammatory; butter helps extract their fat-soluble constituents, black pepper improves turmeric absorption, and goji berries support immunity. Measured, not in parts, since it does not suit bulk blending.',
  'Decoction',
  '[{"label": "Simmer", "text": "Combine the ginger, turmeric, goji berries, cardamom, clove, and pepper in a lidded saucepan with 4 cups water. Simmer over low heat for 15 minutes, then turn off the heat."}, {"label": "Finish", "text": "Add the tea, butter, and honey and let sit 5 minutes. Strain and enjoy. If the butter sits on top, blend the tea for 15 seconds."}]'::jsonb,
  'buttery, currylike flavor',
  ARRAY['Anti-Inflammatory', 'Circulatory Stimulant', 'Immunomodulator']::text[],
  910,
  ARRAY[14, 15, 17, 9],
  ARRAY[]::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "2 tablespoons grated fresh"}, {"id": 203, "q": "2 tablespoons grated fresh"}, {"name": "Goji berries (Lycium barbarum)", "q": "2 tablespoons"}, {"id": 127, "q": "1/2 teaspoon"}, {"id": 111, "q": "1/2 teaspoon"}, {"id": 2498, "q": "tiny pinch"}, {"name": "Black tea or rooibos", "q": "1 teaspoon per cup"}, {"name": "Butter, ghee, or coconut oil", "q": "1 teaspoon per cup"}, {"name": "Honey", "q": "1 teaspoon per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Happy Heart',
  E'Calms the physical heart and rebuilds the emotional heart. Linden, nettle and hawthorn soothe tense nerves and protect the cardiovascular system, red sage (dan shen) encourages circulation, and the blend centers on heart-calming motherwort. For heartache, palpitations from emotional trauma, nervousness and hypertension; designed for long-term use.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'bouquet of bright floral fragrance blended with bittersweet and mint',
  ARRAY['Cardiotonic', 'Nervine Relaxant']::text[],
  920,
  ARRAY[9, 15],
  ARRAY[]::text[],
  ARRAY[170, 82],
  '[{"id": 1652, "q": "1 part (leaf)"}, {"id": 73, "q": "1 part"}, {"id": 90, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 956, "q": "1 part (red sage root)"}, {"name": "Osmanthus flowers (Osmanthus fragrans)", "q": "0.5 part"}, {"id": 131, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Ease the Pain Tea',
  E'Addresses the patterns around acute or chronic pain: corydalis dulls pain without habit forming, skullcap and fennel relax, wild yam eases muscle tension, codonopsis helps manage the long-term stress of pain, and mint and licorice balance the blend.',
  'Steeping',
  '[{"label": "Warm Steep", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea in a lidded saucepan. Keep it warm on the lowest setting for at least 20 minutes without letting it simmer or boil."}]'::jsonb,
  'sweetness of licorice, fennel, and codonopsis balance the bitterness of skullcap, corydalis, and wild yam',
  ARRAY['Analgesic', 'Antispasmodic', 'Nervine Relaxant', 'Adaptogen']::text[],
  930,
  ARRAY[14, 15],
  ARRAY[]::text[],
  ARRAY[141, 172],
  '[{"id": 2228, "q": "1 part"}, {"id": 142, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"id": 74, "q": "0.5 part"}, {"id": 55, "q": "0.5 part (mint)"}, {"id": 2407, "q": "0.25 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Mindspring',
  E'For intense periods of brain flexing: encourages memory, focus and learning, and supports people with residual cognitive impairment after a brain injury. Tulsi and gotu kola reduce stress and strengthen thinking, codonopsis rejuvenates the nervous system, sage brings mental presence, green rooibos adds antioxidants, and licorice replenishes.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'strong aromatics of mint, sage, and tulsi; tangy base with a sweet aftertaste',
  ARRAY['Nootropic', 'Adaptogen']::text[],
  940,
  ARRAY[15],
  ARRAY[]::text[],
  ARRAY[69],
  '[{"id": 2229, "q": "2 parts"}, {"id": 13, "q": "1.5 parts"}, {"id": 55, "q": "1 part"}, {"id": 56, "q": "1 part"}, {"id": 78, "q": "1 part"}, {"name": "Green rooibos (Aspalathus linearis)", "q": "1 part"}, {"id": 2407, "q": "1 part"}]'::jsonb
);

-- ─── Seasonal Teas: Spring ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Allergy Tea',
  E'Blend it by early March and start a few weeks before allergies usually begin. Nettle has natural antihistamines, eyebright and elderflower help puffy red eyes, red clover and catnip ease congestion, and marshmallow soothes irritated throat and lungs. Local honey or bee pollen can help desensitize the body to allergens.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Cover and steep for 10 to 15 minutes. Add a touch of local honey for a sweeter taste."}]'::jsonb,
  'grassy, with accents of mints and anise',
  ARRAY['Antihistamine', 'Anticatarrhal', 'Demulcent']::text[],
  950,
  ARRAY[10, 19, 17, 15],
  ARRAY['spring']::text[],
  ARRAY[65],
  '[{"id": 43, "q": "3 parts (leaf)"}, {"id": 136, "q": "1.5 parts"}, {"id": 55, "q": "1.5 parts"}, {"id": 108, "q": "1.5 parts (seeds)"}, {"id": 51, "q": "1 part"}, {"id": 57, "q": "1 part"}, {"id": 45, "q": "1 part (root)"}, {"name": "Local bee pollen (or 1 teaspoon local honey, optional)", "q": "1 part"}, {"id": 42, "q": "0.5 part (blossoms)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Revival!',
  E'A nourishing caffeinated spring blend for the sluggish days as the body adjusts to the season, with energizing vitamins and minerals plus caffeine.',
  'Steeping',
  '[{"label": "Two Steeps", "text": "Pour 1.5 cups hot water over 1 tablespoon tea and steep 3 minutes. Strain, then re-steep for another 4 minutes. Straining between steeps keeps the black or oolong tea from going bitter."}]'::jsonb,
  'dark, malty base with accents of sweet mints, rose, and fennel',
  ARRAY['Nutritive', 'Nervine Stimulant']::text[],
  960,
  ARRAY[15],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 43, "q": "1 part (leaf)"}, {"id": 149, "q": "1 part black tea or oolong"}, {"id": 76, "q": "1 part"}, {"id": 55, "q": "0.5 part (mint)"}, {"id": 850, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Nutritive Tea',
  E'After a winter of preserved and shipped foods we crave fresh, grassy flavors. Oat straw and alfalfa are surprisingly nutritious, and this powerhouse of nutrients feeds muscles, bones, blood and joints as body and mind become more active in spring.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 20 minutes; the longer you steep, the more vitamins and minerals are extracted. For more than 20 minutes, use 2 cups water so the flavor is not too strong."}]'::jsonb,
  'mellow flavor of sweet milky oats, goji berries, and anise paired with grassy nettles and alfalfa',
  ARRAY['Nutritive']::text[],
  970,
  ARRAY[14, 15],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 91, "q": "3 parts (seeds)"}, {"id": 178, "q": "2 parts"}, {"id": 2287, "q": "2 parts"}, {"name": "Goji berries (Lycium barbarum)", "q": "2 parts"}, {"id": 55, "q": "2 parts (mint)"}, {"id": 885, "q": "1 part"}, {"id": 9, "q": "1 part"}, {"id": 108, "q": "1 part (seeds)"}, {"id": 43, "q": "1 part (leaf)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Elegance Tea',
  E'Soft, airy white tea, among the earliest spring pickings, perfectly complemented by bright rose petals and sweet, intoxicating osmanthus flowers. Warming, energizing and inspiring; best steeped many times in small amounts.',
  'Steeping',
  '[{"label": "Gongfu Style", "text": "Use about a teaspoon of tea in a small pot or gongfu set. Rinse the tea and pot with hot water for about 15 seconds and pour off, then steep for about 30 seconds per cup. It can be steeped five or six times, up to nine or ten, each with a different flavor."}]'::jsonb,
  'light and grassy, a wonderful play between fresh white tea and sweet osmanthus and rose',
  ARRAY['Nervine Stimulant', 'Antioxidant']::text[],
  980,
  ARRAY[15],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 part white tea"}, {"id": 850, "q": "0.5 part"}, {"name": "Osmanthus flowers (Osmanthus fragrans)", "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Aid',
  E'A tangy, vitamin-rich tea first formulated for after exercise. Rich in electrolytes and minerals, refreshing without the flavorings of store-bought sports drinks; supports muscle recuperation, energy and resilience. Great for long spring walks and bike rides.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}]'::jsonb,
  'bright sweet-and-sour taste with a touch of spicy ginger and aromatic cinnamon',
  ARRAY['Nutritive', 'Adaptogen']::text[],
  990,
  ARRAY[14],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 849, "q": "4 parts"}, {"id": 134, "q": "3 parts"}, {"id": 124, "q": "3 parts"}, {"id": 748, "q": "3 parts (orange zest)"}, {"id": 2636, "q": "3 parts"}, {"id": 17, "q": "3 parts"}, {"id": 167, "q": "2 parts"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Strength',
  E'A more warming version of Strength and a daily tonic especially for women: builds muscles and bones, tones the female reproductive system, improves mood and strengthens digestion. Dark, aromatic, and a powerful ritual for vitality.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for at least 8 minutes."}]'::jsonb,
  'a great aroma of licorice, mint, and rose; deep and earthy, with rising notes of spices and mints',
  ARRAY['Nutritive', 'Tonic', 'Uterine Tonic']::text[],
  1000,
  ARRAY[24, 14, 11],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 43, "q": "1 part (leaf)"}, {"id": 155, "q": "1 part"}, {"id": 76, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 124, "q": "0.5 part"}, {"id": 850, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Tonic',
  E'A general spring tonic, decocted to extract its full range of nutrients, to keep the body strong as physical activity ramps up after a sedentary winter. Supports muscle stamina and recovery, immunity and digestion; add a cup to your water bottle.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 2 tablespoons tea and 4 cups room-temperature water in a lidded saucepan. Simmer over low heat for 20 to 60 minutes. Strain, let cool a little, and enjoy."}]'::jsonb,
  'earthy with accents of sweet, spicy, and slight bitterness',
  ARRAY['Nutritive', 'Tonic', 'Adaptogen']::text[],
  1010,
  ARRAY[14, 17, 11],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 122, "q": "1 part"}, {"id": 22, "q": "1 part"}, {"id": 124, "q": "0.5 part"}, {"id": 167, "q": "0.5 part"}, {"id": 2407, "q": "0.5 part"}, {"id": 11, "q": "0.25 part"}, {"id": 225, "q": "0.25 part"}, {"id": 78, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Clarity',
  E'Light, clarifying white tea to hail warmer weather. Ginger and cinnamon support immunity and digestion and balance hot-then-cold spring days, sour schisandra stimulates digestion and tones the nerves, lemon balm calms, and rose hips add tangy vitamin C.',
  'Steeping',
  '[{"label": "Two Steeps", "text": "Pour 1.5 cups hot water over 1 teaspoon tea and steep 2 minutes. Strain, then steep again for 4 to 5 minutes."}]'::jsonb,
  'a nicely balanced blend of sweet, sour, and spicy; wonderfully bright and tangy',
  ARRAY['Nervine Stimulant', 'Digestive Tonic', 'Nutritive']::text[],
  1020,
  ARRAY[15, 17, 16],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2 parts white tea"}, {"id": 849, "q": "1 part"}, {"id": 124, "q": "0.5 part"}, {"id": 167, "q": "0.5 part"}, {"id": 2636, "q": "0.5 part"}, {"id": 17, "q": "0.25 part"}, {"id": 134, "q": "0.25 part"}, {"id": 748, "q": "0.25 part (orange zest)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Spring Immunity',
  E'A spicy immune tea that heats the body and brings on a sweat, strongly diaphoretic and antimicrobial; drink a cup or two at the first sign of a spring cold. Echinacea is used for its antimicrobial action, ginger is warming and settles the stomach, tulsi strengthens recovery, and lemongrass and mint add flavor and clear the sinuses.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'a bold blend of bittersweet and spicy',
  ARRAY['Diaphoretic', 'Antimicrobial', 'Immune Stimulant']::text[],
  1030,
  ARRAY[17],
  ARRAY['spring']::text[],
  ARRAY[39, 62],
  '[{"id": 13, "q": "1 part"}, {"id": 124, "q": "1 part"}, {"id": 55, "q": "1 part (mint)"}, {"id": 2636, "q": "0.5 part"}, {"id": 26, "q": "0.5 part"}, {"id": 47, "q": "0.1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Green Love',
  E'Bright, grassy Japanese sencha with the quintessential flavor of spring, plus nutritive milky oats, nettle and red clover, for tea lovers who cannot get enough spring.',
  'Steeping',
  '[{"label": "Short Steeps", "text": "Pour 1.5 cups hot water over 1 to 2 tablespoons tea. Steep several times for no more than 2 minutes each to get the most nutrients without bitterness."}]'::jsonb,
  'distinctly grassy with a touch of sweet grains',
  ARRAY['Nutritive', 'Nervine Stimulant']::text[],
  1040,
  ARRAY[15],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "5 parts sencha green tea"}, {"id": 178, "q": "2.5 parts"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 42, "q": "1 part (blossoms)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Wake Up!',
  E'A robust caffeinated morning blend on dark, enigmatic keemun tea; slightly bittersweet to help morning digestion. Hawthorn strengthens the heart, and the blend boosts circulation and provides vitamins and minerals for a get-up-and-go attitude. Tulsi may leave a pleasant tingle on the tongue.',
  'Steeping',
  '[{"label": "Two Steeps", "text": "Pour 1.5 cups hot water over 1 tablespoon tea, steep 4 minutes, strain, and enjoy. Then steep again for another 4 minutes for a distinctly different flavor."}]'::jsonb,
  'nice medley of bittersweet, spicy, and earthy',
  ARRAY['Nervine Stimulant', 'Cardiotonic', 'Nutritive']::text[],
  1050,
  ARRAY[9, 15, 14],
  ARRAY['spring']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2 parts keemun black tea"}, {"id": 748, "q": "2 parts (orange zest)"}, {"id": 13, "q": "1.5 parts"}, {"id": 849, "q": "1.5 parts"}, {"id": 1652, "q": "1.5 parts (leaf and flower)"}, {"id": 73, "q": "1 part"}, {"id": 2636, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 108, "q": "1 part (seeds)"}]'::jsonb
);

-- ─── Seasonal Teas: Summer ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Summer Solstice',
  E'Celebrates both spring and summer, forest and garden. Young Douglas fir tips taste earthy, resinous and citrusy; roses and mints are uplifting, hawthorn protects the heart, anise lightly sweetens, and nettle adds depth, minerals and kidney support. Good iced too.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}]'::jsonb,
  'bold, fresh, and aromatic',
  ARRAY['Nutritive', 'Cardiotonic']::text[],
  1060,
  ARRAY[15, 9],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Douglas fir tips (Pseudotsuga menziesii)", "q": "1 part"}, {"id": 1652, "q": "1 part (leaf and flower)"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 55, "q": "1 part (mint)"}, {"id": 850, "q": "1 part"}, {"id": 108, "q": "1 part (seeds)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Summer Sol',
  E'A celebration of the sun as summer arrives and plants turn their energy to flowers, fruits and seeds.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}]'::jsonb,
  'tangy, with sour hibiscus and rose hips making a refreshing base for aromatic tulsi and fir tips',
  ARRAY['Nutritive', 'Antioxidant']::text[],
  1070,
  ARRAY[9],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Douglas fir tips (cedar or spruce tips work too)", "q": "1 part"}, {"id": 849, "q": "1 part"}, {"id": 13, "q": "1 part"}, {"id": 2233, "q": "0.75 part"}, {"id": 70, "q": "0.5 part (flowers)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Berry Sun Tea',
  E'Fresh berries, mint and lemon with dried hibiscus: a playful, thirst-quenching summer blend. Start it in the morning and have it ready by midday.',
  'Sun Tea',
  '[{"label": "Sun Tea", "text": "Combine all ingredients with 2 quarts water in a lidded jar. Place in the sun for 1 to 3 hours, shaking whenever you walk by. Strain, sweeten with local honey if desired, and add ice."}]'::jsonb,
  'refreshing blend of sweet berries, tart hibiscus, aromatic mint, and bright lemon',
  ARRAY['Antioxidant']::text[],
  1080,
  ARRAY[9],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Fresh berries", "q": "2 cups"}, {"id": 55, "q": "1 handful fresh mint leaves"}, {"id": 2233, "q": "1 ounce"}, {"id": 535, "q": "1 lemon, sliced"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Summer Breeze Sun Tea',
  E'Fun to make: a delicious, bright, lightly spicy tea to quench thirst and cool you down on a hot day.',
  'Sun Tea',
  '[{"label": "Sun Tea", "text": "Combine all ingredients with 4 cups water in a lidded jar. Place in the sun for 1 to 3 hours, shaking whenever you walk by. Strain, add about a tablespoon of honey, and enjoy with ice or refrigerate."}]'::jsonb,
  'sweet, sour, spicy, and fruity',
  ARRAY['Carminative']::text[],
  1090,
  ARRAY[9, 11],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 55, "q": "1 handful fresh mint, chopped"}, {"id": 535, "q": "1/2 lemon, sliced"}, {"id": 2233, "q": "1/4 ounce"}, {"id": 124, "q": "1/2-inch piece fresh, grated"}, {"id": 109, "q": "1 sprig fresh"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Nutritive Sun Tea',
  E'Extra nutrients for active, sweaty summer days, from five herbs that are easy to grow in a backyard garden. Use fresh or dried herbs.',
  'Sun Tea',
  '[{"label": "Sun Tea", "text": "Combine 2 to 3 tablespoons tea and 4 cups water in a lidded jar. Place in the sun for 1 to 3 hours, shaking whenever you walk by. Strain and enjoy with ice, or refrigerate an hour first."}]'::jsonb,
  'light, with slight earthy, minty, floral, and citrus tones',
  ARRAY['Nutritive']::text[],
  1100,
  ARRAY[14, 16],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 43, "q": "1 part (leaf)"}, {"id": 155, "q": "1 part fresh or dried"}, {"id": 55, "q": "1 part fresh or dried mint"}, {"id": 850, "q": "0.5 part"}, {"id": 134, "q": "0.5 part fresh or dried"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Mint Green Tea',
  E'Fresh mint''s strong, intoxicating fragrance is worthy of sharing water with sweet-scented jasmine green tea. A little fresh lime zest and juice make it even brighter.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 4 cups water in a lidded jar, with a splash of lime juice and a little zest if you like. Refrigerate for at least 2 hours."}]'::jsonb,
  'delicate, sweet, perfumy notes of jasmine, and refreshing peppermint',
  ARRAY['Nervine Stimulant']::text[],
  1110,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 part jasmine green tea"}, {"id": 55, "q": "1 part fresh or dried"}, {"name": "Lime juice and zest (optional)", "q": "to taste"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Lemon Ginger Iced Tea',
  E'A perfect summer midday pick-me-up. Cold-brewed black tea tastes smooth and slightly sweet because its bitterness does not extract in cold water. Use homemade or store-bought lemonade.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine all ingredients in a lidded jar and refrigerate for at least 1 hour, or overnight for a strong black tea infusion."}]'::jsonb,
  'malty black tea paired perfectly with tart lemon and spicy ginger',
  ARRAY['Nervine Stimulant', 'Carminative']::text[],
  1120,
  ARRAY[15, 11],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Lemonade", "q": "1 cup"}, {"name": "Water", "q": "1/2 cup"}, {"id": 149, "q": "2 teaspoons black tea"}, {"id": 124, "q": "1/2-inch piece fresh, grated"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Apple Green Iced Tea',
  E'A low-sugar iced tea sweetened with fruit juice, balanced with spice, tartness and bitterness for a complex taste; fresh ginger adds a bite. Great for summer lunches and dinners.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine all ingredients in a lidded jar. Refrigerate overnight. Strain and drink."}]'::jsonb,
  'sweet, spicy, sour, citrusy',
  ARRAY['Antioxidant']::text[],
  1130,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Water", "q": "1 cup"}, {"name": "Apple juice", "q": "1/2 cup"}, {"name": "Unsweetened cranberry juice", "q": "2 tablespoons"}, {"id": 55, "q": "1 handful fresh mint, minced"}, {"id": 149, "q": "2 teaspoons green tea"}, {"id": 124, "q": "1 teaspoon grated fresh"}, {"id": 535, "q": "zest of 1/2 lemon"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Sol Mate',
  E'An incredible caffeinated tea, hot or cold, balancing earthy, mint, fruit, citrus and floral. Sweet osmanthus tangles with mint and lemongrass over herbaceous yerba mate; elderberry adds tart fruitiness, and linden and peppermint balance the mate''s strong stimulation.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 4 cups water in a lidded jar. Refrigerate for at least 2 hours. Shake, strain, and enjoy; add a touch of honey if you like."}]'::jsonb,
  'a heady combination of sweet linden, elderberry, and osmanthus, rounded out by the rich aromatics of mint, lemongrass, and yerba mate',
  ARRAY['Nervine Stimulant', 'Nutritive']::text[],
  1140,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 617, "q": "1 part"}, {"id": 2636, "q": "0.5 part"}, {"id": 55, "q": "0.5 part"}, {"name": "Osmanthus flowers (Osmanthus fragrans)", "q": "0.5 part"}, {"id": 1651, "q": "0.5 part"}, {"id": 90, "q": "0.25 part"}, {"id": 590, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Summer Goddess',
  E'A bright, nutritive, tangy tea for sun tea or cold infusion. Chrysanthemum clears heat, especially in the liver; the blend is full of vitamins and minerals, cools the body and helps manage stress.',
  'Sun Tea',
  '[{"label": "Sun Tea", "text": "Combine 3 tablespoons tea and 4 cups water in a lidded jar. Place in a warm, sunny place for 1 to 3 hours. Shake vigorously, strain, and enjoy with ice or refrigerate."}]'::jsonb,
  'bittersweet with a touch of sour, balanced by mints and fennel',
  ARRAY['Adaptogen', 'Nutritive', 'Liver Tonic']::text[],
  1150,
  ARRAY[9, 15, 11],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 13, "q": "1 part"}, {"id": 55, "q": "0.5 part (mint)"}, {"id": 2233, "q": "0.5 part"}, {"id": 155, "q": "0.5 part"}, {"id": 76, "q": "0.5 part"}, {"name": "Chrysanthemum flowers (Chrysanthemum morifolium)", "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Serenity',
  E'Encourages tranquility: lots of vitamins, minerals and uplifting aromatics to restore and reset mind and body during the summer months.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 4 cups water in a lidded jar. Refrigerate for at least 2 hours. Shake, strain, and enjoy."}]'::jsonb,
  'well balanced, with notes of grassy, citrus, berries, floral, grains',
  ARRAY['Nutritive', 'Cardiotonic', 'Nervine Relaxant']::text[],
  1160,
  ARRAY[9, 15, 14],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 178, "q": "4 parts"}, {"id": 1651, "q": "1.5 parts"}, {"id": 1652, "q": "1 part (leaf and flower)"}, {"id": 90, "q": "1 part (leaf and flower)"}, {"id": 76, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 2636, "q": "1 part"}, {"name": "Osmanthus flowers (Osmanthus fragrans)", "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Coconut Green',
  E'Toasted coconut adds a nutty character to subtle, antioxidant-rich green tea. Dao Ren green tea, picked early and lightly fermented, has both floral and tannin character; any green tea works.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep 2 minutes and strain right away. Re-steep two or three more times for 1 to 2 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 3 cups cold water in a lidded jar. Shake and refrigerate for at least 2 hours. Strain; a little lime zest and sugar make it truly delicious."}]'::jsonb,
  'light, floral green tea with toasted coconut',
  ARRAY['Nervine Stimulant', 'Antioxidant']::text[],
  1170,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 part Dao Ren green tea (or other green tea)"}, {"name": "Toasted coconut", "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Chillaxin',
  E'A fun summer blend with kava, always extracted in cool water as it is in Polynesia. Kava is a good therapy for tense skeletal muscles and anxiety held in the body; lemongrass, oats and dried berries (rose hips and blackberries) mellow its numbing flavor. Not for pregnancy, nursing, or acute liver disease.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 3 cups cold water in a lidded jar. Shake and refrigerate for at least 4 hours, shaking whenever you think of it; overnight gives a full extraction. Strain and enjoy."}]'::jsonb,
  'sweet, fruity, citrus, earthy',
  ARRAY['Nervine Relaxant', 'Antispasmodic']::text[],
  1180,
  ARRAY[14, 15],
  ARRAY['summer']::text[],
  ARRAY[70],
  '[{"id": 138, "q": "1 part (root)"}, {"id": 2636, "q": "1 part"}, {"id": 178, "q": "1 part"}, {"name": "Dried berries of choice (rose hips and blackberries)", "q": "1 part"}, {"id": 124, "q": "0.75 part dried or grated fresh"}, {"id": 78, "q": "0.25 part"}, {"id": 109, "q": "0.25 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Cucumber-Jalapeno Breeze',
  E'Citrus, cilantro and spicy pepper in the classic Mexican style, with green tea for energy, cucumber to cool inflamed tissues, fresh mint and honey. One of the best drinks on a hot day.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine all ingredients and 4 cups cold water in a lidded jar. Refrigerate overnight."}]'::jsonb,
  'fresh jalapeno, cucumber, lime, and cilantro pair beautifully with a grassy green tea',
  ARRAY[]::text[],
  1190,
  ARRAY[9],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 teaspoon green tea"}, {"name": "Cucumber", "q": "1 medium, chopped"}, {"name": "Lime", "q": "1, sliced"}, {"name": "Jalapeno", "q": "1/4, sliced"}, {"name": "Cilantro", "q": "a few sprigs"}, {"id": 55, "q": "a few sprigs fresh mint"}, {"name": "Honey", "q": "1 tablespoon"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Nervine Cold Brew',
  E'For when summer heat frays your nerves and makes sleep restless: prepare a liter or two early in the day and it is ready by bedtime. Each herb is cooling and refreshing to the nervous system.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 3 cups water in a lidded jar. Refrigerate for at least 2 hours."}]'::jsonb,
  'a base of leafy, herbaceous-tasting herbs, paired with the showy aromatic experience of rose, chamomile, and mint',
  ARRAY['Nutritive', 'Nervine Relaxant']::text[],
  1200,
  ARRAY[15],
  ARRAY['summer']::text[],
  ARRAY[72],
  '[{"id": 155, "q": "1 part"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 55, "q": "1 part (mint)"}, {"id": 142, "q": "0.5 part"}, {"id": 850, "q": "0.5 part"}, {"id": 84, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Summer Chill',
  E'A deep summer vibe: tangy hibiscus and lemongrass give a slightly tropical taste, complemented by sweet linden, Ceylon cinnamon and dried berries. Hydrating and refreshing, hot or cold.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}, {"label": "Iced Tea", "text": "Make the hot infusion, then chill."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 3 cups water in a lidded jar. Refrigerate for at least 2 hours."}]'::jsonb,
  'sweet-and-sour herbs and berries accented by aromatic cinnamon and lemongrass',
  ARRAY['Antioxidant']::text[],
  1210,
  ARRAY[9],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 2233, "q": "3 parts"}, {"id": 2636, "q": "2 parts"}, {"name": "Dried berries", "q": "2 parts"}, {"id": 90, "q": "1 part"}, {"id": 167, "q": "1 part (Ceylon)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Revive',
  E'A refreshing minty tea to rehydrate you and restore a cooler state of mind when the summer sun is brutal; ever so slightly sweet. In a dry climate, add moistening fennel or marshmallow root.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 3 cups water in a lidded jar. Refrigerate for at least 2 hours."}]'::jsonb,
  'soothing cool mints, fresh lemon, and sweet, tangy honeybush, with uplifting vanilla',
  ARRAY['Carminative']::text[],
  1220,
  ARRAY[11],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush (Cyclopia spp.)", "q": "2 parts"}, {"id": 2607, "q": "1 part"}, {"id": 55, "q": "1 part"}, {"id": 76, "q": "1 part (or 0.5 part marshmallow root, optional)"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}, {"id": 535, "q": "0.25 part zest or juice, plus zest of 1 small fresh lemon per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Shiso Iced Tea',
  E'Shiso tastes exotic and spicy, like basil and anise in one, complementing malty Assam tea and cooling mint. Easy to grow in a summer garden, since it is hard to find dried.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes. Add the lemon oil or zest."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea, 4 cups water, and the lemon oil or zest in a lidded jar. Refrigerate for at least 2 hours."}]'::jsonb,
  'slightly sweet and malty, with an aniselike flavor, aromatic mint, and a pop of fresh, revitalizing citrus',
  ARRAY['Nervine Stimulant', 'Carminative']::text[],
  1230,
  ARRAY[15, 11, 17],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2.5 parts Assam black tea"}, {"name": "Shiso (Perilla frutescens), dried or fresh", "q": "1 part"}, {"id": 55, "q": "0.75 part (mint)"}, {"id": 78, "q": "0.25 part"}, {"name": "Lemon essential oil (or a pinch of fresh lemon zest)", "q": "1 drop per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Black Beauty',
  E'In small amounts rose beautifully accents grassy mint and mellows its sharpness, a surprising and enjoyable pairing. Also a great hot tea in fall.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 4 to 8 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 4 cups water in a lidded jar. Refrigerate for at least 2 hours."}]'::jsonb,
  'a base of malty black tea, with sweet mints and floral rose',
  ARRAY['Nervine Stimulant']::text[],
  1240,
  ARRAY[15],
  ARRAY['summer', 'autumn']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 part black tea"}, {"id": 55, "q": "1 part fresh or dried mint"}, {"id": 850, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Iced Chai',
  E'A soothing, sweet summer chai, almost like dessert. Any black tea works, though smooth, perfumy Formosa black tea from Taiwan is ideal. Reduce the ginger if you do not want to sweat.',
  'Decoction',
  '[{"label": "Concentrate", "text": "Combine 5 cups water and 1/4 cup spice blend in a lidded saucepan. Simmer over low heat for at least 15 minutes. Turn off the heat and add 2 tablespoons honey or sugar. Cool in an ice bath or the refrigerator, then add 4 tablespoons black tea and refrigerate for at least 2 hours."}, {"label": "A Cup of Iced Chai", "text": "Combine 1 cup strained chai concentrate and 1/4 cup milk. Pour over ice."}]'::jsonb,
  'sweet and spicy',
  ARRAY['Circulatory Stimulant', 'Carminative']::text[],
  1250,
  ARRAY[11, 17],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "3 parts grated fresh"}, {"id": 76, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 127, "q": "0.5 part"}, {"id": 1595, "q": "0.25 part"}, {"id": 78, "q": "0.25 part"}, {"name": "Honey or sugar", "q": "2 tablespoons per batch"}, {"id": 149, "q": "4 tablespoons black tea per batch"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Iced Choco-Chai',
  E'Simple yet complex: roasted cacao chaff with a mellow combination of spices makes an energizing, comforting cold infusion. A sweet treat after a meal.',
  'Cold Infusion',
  '[{"label": "Cold Infusion", "text": "Combine 2 tablespoons tea and 4 cups water in a lidded jar, with a teaspoon of honey for extra sweetness. Refrigerate for at least 2 hours."}]'::jsonb,
  'smooth roasted cacao chaff combined with a bouquet of sweet and spicy',
  ARRAY['Carminative', 'Immunomodulator']::text[],
  1260,
  ARRAY[15, 11, 17],
  ARRAY['summer']::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "3 parts"}, {"id": 167, "q": "2.5 parts"}, {"id": 76, "q": "2.5 parts"}, {"id": 127, "q": "2.5 parts"}, {"id": 2749, "q": "2 parts roasted cacao skins (chaff)"}, {"id": 149, "q": "2 parts black tea (optional)"}, {"id": 2754, "q": "1.5 parts"}, {"id": 2498, "q": "0.5 part"}]'::jsonb
);

-- ─── Seasonal Teas: Fall ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'General Fall Tonic',
  E'Get a jump on immunity before cold and flu season: a daily immune tonic with liver and kidney support. Reishi and chaga are anti-inflammatory, adaptogenic and grounding, astragalus builds resistance to stress and disease, dandelion and burdock support elimination, and the spices aid digestion.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 4 cups water in a lidded saucepan. Slowly bring to a simmer and simmer for at least 30 minutes."}]'::jsonb,
  'smooth, light taste and fragrance',
  ARRAY['Tonic', 'Adaptogen', 'Immunomodulator', 'Digestive Tonic']::text[],
  1270,
  ARRAY[17, 11, 12],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"id": 11, "q": "3 parts"}, {"id": 122, "q": "3 parts"}, {"id": 22, "q": "3 parts"}, {"id": 76, "q": "3 parts"}, {"id": 124, "q": "1.5 parts"}, {"id": 2754, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 225, "q": "1 part"}, {"id": 111, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'The Fall (Fall Repose)',
  E'A soothing blend to restore and build energy reserves from the inside out. Chaga, astragalus and reishi gently relieve stress and support immunity, roasted barley adds a satisfying sweet roasted flavor (use kukicha or roasted buckwheat if gluten-sensitive), and aromatic spices warm the tea.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 4 cups water in a lidded saucepan. Slowly bring to a low simmer and simmer for at least 10 minutes."}, {"label": "Roasting Barley", "text": "Spread barley on a sheet pan and roast at 350°F (180°C) for about 25 minutes, until fragrant and a few shades darker."}]'::jsonb,
  'roasted grain base with sweet herbs and spices',
  ARRAY['Adaptogen', 'Immunomodulator']::text[],
  1280,
  ARRAY[15, 17],
  ARRAY['autumn']::text[],
  ARRAY[69],
  '[{"name": "Roasted barley", "q": "3 parts"}, {"id": 2754, "q": "1 part"}, {"id": 225, "q": "1 part"}, {"id": 11, "q": "1 part"}, {"name": "Star anise (Illicium verum)", "q": "0.5 part"}, {"id": 22, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Mulling Spices',
  E'Comforting aromatic spices to simmer in apple cider, hard cider or wine for fall and winter gatherings. The volatile oils in cinnamon, ginger, clove and cardamom are antimicrobial, build internal heat and support digestion. Spices 6 to 8 cups; add fresh ginger and orange slices for more tang, and honey for dry wine or hard cider.',
  'Mulling',
  '[{"label": "Mulling", "text": "Combine 6 to 8 cups cold cider or wine and the spices in a lidded saucepan. Slowly heat until steaming without boiling, and let the herbs extract for 20 minutes. Keep on the lowest setting to serve hot, straining each cup as you pour. With wine or hard cider, add 1 teaspoon honey per cup."}]'::jsonb,
  'comforting scents and flavors of cinnamon, cardamom, and clove, accented by citrus and real vanilla bean',
  ARRAY['Carminative', 'Immune Stimulant']::text[],
  1290,
  ARRAY[11, 17],
  ARRAY['autumn', 'winter']::text[],
  ARRAY[]::integer[],
  '[{"id": 124, "q": "2 tablespoons grated fresh"}, {"id": 167, "q": "2 teaspoons"}, {"id": 108, "q": "2 teaspoons anise seeds (or star anise)"}, {"id": 111, "q": "1 teaspoon whole or slightly crushed"}, {"id": 127, "q": "1 teaspoon"}, {"id": 748, "q": "1 teaspoon orange zest (or zest of 1 orange)"}, {"id": 225, "q": "1 teaspoon"}, {"id": 849, "q": "1 teaspoon"}, {"id": 1595, "q": "1/2 seed, crushed or zested"}, {"name": "Vanilla bean (or 1/2 teaspoon extract)", "q": "1/4 bean"}, {"name": "Apple cider, hard cider, or wine", "q": "6 to 8 cups"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Peace Tea',
  E'Brings calm and homeostasis back to the nervous system at the end of a busy fall day. Skullcap quiets racing thoughts, catnip relaxes, nettle nourishes, rose petals and hips add uplifting floral and fruity notes, hibiscus is tangy, and chamomile eases tension and irritability. A little cooling; add fresh ginger if you feel chilled.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 8 to 10 minutes."}, {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1 to 2 tablespoons tea in a lidded jar. Shake the jar to make sure all the tea is saturated. Place in the refrigerator or a cool place for at least 2 hours."}]'::jsonb,
  'grassy with floral and sweet tangy notes',
  ARRAY['Nervine Relaxant', 'Nutritive']::text[],
  1300,
  ARRAY[15],
  ARRAY['autumn']::text[],
  ARRAY[69],
  '[{"id": 142, "q": "1 part"}, {"id": 136, "q": "1 part"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 155, "q": "1 part"}, {"id": 850, "q": "1 part"}, {"id": 84, "q": "0.5 part"}, {"id": 849, "q": "0.5 part"}, {"id": 2233, "q": "0.5 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}, {"id": 124, "q": "small piece fresh, grated, per cup"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Brain Tonic',
  E'Lifts spirits, increases energy and immunity, and keeps you motivated through the cool, dark days of late fall. Spicy cardamom and cinnamon invigorate and help the body tackle viruses, eleuthero builds stamina, gotu kola and rosemary support memory, peppery tulsi aids focus and stress, and mint balances the blend.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'highlights of aromatic spices, mint, and rosemary',
  ARRAY['Nootropic', 'Adaptogen']::text[],
  1310,
  ARRAY[15],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"id": 13, "q": "3 parts"}, {"id": 55, "q": "2 parts (mint)"}, {"id": 9, "q": "1 part"}, {"id": 2229, "q": "1 part"}, {"id": 109, "q": "1 part"}, {"id": 127, "q": "1 part"}, {"id": 167, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Golden Garden',
  E'A caffeinated blend for shorter days, best in hot or steamed milk with honey, which mutes lavender''s bitterness and enhances cardamom''s sweetness. Vanilla and cardamom complement malty black tea; a smooth, slightly aged cooked puerh also works.',
  'Steeping',
  '[{"label": "Milk Infusion", "text": "Pour 1.5 cups hot milk over 1 tablespoon tea. Steep for 4 to 6 minutes. Strain and add 1 teaspoon honey."}]'::jsonb,
  'malty black tea enhanced by spicy cardamom, floral lavender, and uplifting vanilla bean',
  ARRAY['Nervine Stimulant', 'Carminative']::text[],
  1320,
  ARRAY[15, 11],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "4 parts black tea (or cooked puerh)"}, {"id": 127, "q": "1 part"}, {"id": 82, "q": "1 part (blossoms)"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Kukicha Gold',
  E'Feels like a hearth: delicately roasted kukicha twig tea wrapped in warming spices for a fierce, warm core as autumn sun fades. No flavorings, just the warming, antimicrobial essential oils of cinnamon, clove, orange peel, cardamom and allspice.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water or milk over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'roasted base with accents of orange spice',
  ARRAY['Circulatory Stimulant', 'Carminative']::text[],
  1330,
  ARRAY[11, 9],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"name": "Kukicha twig tea", "q": "10 parts"}, {"id": 167, "q": "5 parts"}, {"id": 748, "q": "3 parts (orange peel)"}, {"id": 2407, "q": "3 parts"}, {"id": 127, "q": "3 parts"}, {"id": 111, "q": "2 parts"}, {"name": "Allspice (Pimenta dioica)", "q": "1 part"}, {"id": 78, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Delight',
  E'An homage to spring and summer: herbs preserved to brighten fall and winter, on a base of rich roasted cacao skins that grounds you in the present.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'sweet and minty base with an aroma of roasted chocolate, vanilla, and jasmine',
  ARRAY['Nutritive', 'Nervine Stimulant']::text[],
  1340,
  ARRAY[15],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush (Cyclopia spp.)", "q": "3 parts"}, {"id": 2749, "q": "3 parts cacao skins (chaff)"}, {"id": 43, "q": "1 part (leaf)"}, {"id": 55, "q": "1 part"}, {"name": "Jasmine blossoms (Jasminum officinale), or 1 drop jasmine essential oil", "q": "0.5 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Honeybush Spice',
  E'A decaf spicy chai without milk and sugar. Honeybush is slightly sweet and tangy and grows more complex the longer it steeps; ginger and anise aid digestion and circulation, cinnamon and cardamom are warming and antimicrobial, and orange zest and vanilla uplift.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}, {"label": "Stronger Cup", "text": "Simmer 1 tablespoon tea in 2 cups water in a lidded saucepan for 10 minutes."}]'::jsonb,
  'similar to chai but slightly less spicy',
  ARRAY['Circulatory Stimulant', 'Antimicrobial', 'Carminative']::text[],
  1350,
  ARRAY[11, 17],
  ARRAY['autumn']::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush (Cyclopia spp.)", "q": "4 parts"}, {"id": 167, "q": "3 parts"}, {"id": 124, "q": "1.5 parts"}, {"name": "Star anise (Illicium verum)", "q": "1.5 parts"}, {"id": 127, "q": "1.5 parts"}, {"id": 111, "q": "1 part"}, {"id": 748, "q": "1 part (orange zest)"}, {"id": 78, "q": "0.35 part"}, {"name": "Vanilla bean (optional)", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Lift the Grey',
  E'For rising above the gray, whether clouds or mental fog: mostly aromatherapy. Citrusy lemongrass and bergamot give an almost immediate lift, clove increases circulation, and rose and vanilla comfort, turning sluggishness to clarity.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot milk or water over 1 to 2 teaspoons tea. Steep for 4 to 7 minutes. Add a touch of honey."}]'::jsonb,
  'smooth black tea coupled with uplifting aromatics of bergamot orange, lemongrass, and rose; lingering flavor of warm, deep, sensual cloves',
  ARRAY['Nervine Stimulant', 'Antidepressant']::text[],
  1360,
  ARRAY[15, 17],
  ARRAY['autumn']::text[],
  ARRAY[71],
  '[{"id": 149, "q": "1 part Earl Grey black tea"}, {"id": 2636, "q": "0.5 part"}, {"id": 850, "q": "0.25 part"}, {"id": 111, "q": "0.2 part"}, {"name": "Vanilla bean", "q": "1 bean per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Vira Protect',
  E'Antibacterial and antiviral; keep it on hand from fall when kids, crowds and full schedules run you down. Drink it right away when you feel under the weather to help resist infection during cold and flu season.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'slightly bittersweet and spicy with accents of mint and citrus',
  ARRAY['Antiviral', 'Antimicrobial', 'Immune Stimulant']::text[],
  1370,
  ARRAY[17],
  ARRAY['autumn']::text[],
  ARRAY[39, 38],
  '[{"id": 1651, "q": "6 parts"}, {"id": 124, "q": "6 parts"}, {"id": 55, "q": "5 parts (mint)"}, {"id": 13, "q": "3 parts"}, {"id": 108, "q": "3 parts anise seeds (or clove)"}, {"id": 748, "q": "2 parts (orange zest)"}, {"id": 44, "q": "1.5 parts"}, {"id": 78, "q": "1 part"}]'::jsonb
);

-- ─── Seasonal Teas: Winter ───
SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Winter Solstice Tea',
  E'Honors the turning of the year and the protective energy of evergreens. Cedar grounds and energizes the senses; chaga, elderberry and clove add earthy, fruity and spicy notes on a honeybush base. Doubles as an immune tonic.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'sweet honeybush base accented by earthy chaga, evergreen foliage, fruity elderberry, and spicy cloves',
  ARRAY['Nutritive', 'Immunomodulator']::text[],
  1380,
  ARRAY[17],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"name": "Honeybush (Cyclopia spp.)", "q": "4 parts"}, {"id": 1651, "q": "2 parts"}, {"name": "Cedar tips", "q": "1 part"}, {"id": 2754, "q": "1 part"}, {"id": 111, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Memoria',
  E'Evokes the rich complexity of summer in the depths of winter: fruity and floral, with lemongrass for brightness, and wonderfully antioxidant.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'a stunning combination of sweet, tangy, fruity, floral, and citrus',
  ARRAY['Nutritive', 'Antioxidant']::text[],
  1390,
  ARRAY[17, 15],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"id": 849, "q": "2 parts"}, {"name": "Honeybush (Cyclopia spp.)", "q": "2 parts"}, {"id": 1651, "q": "2 parts"}, {"id": 850, "q": "1.5 parts"}, {"id": 70, "q": "1 part (flowers)"}, {"id": 82, "q": "1 part (blossoms)"}, {"id": 2636, "q": "1 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Winter Comfort',
  E'A tea for December and introspective time on the solstice, evocative of holiday spice with deep evergreen energy. Douglas fir needles give a mild citrus flavor, vitamin C and a red hue; fenugreek adds maple-like sweetness and eases digestion; cinnamon, ginger, cardamom and nutmeg are part pleasure, part immune therapy.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'comforting blend of winter spices and fresh evergreen foliage',
  ARRAY['Circulatory Stimulant', 'Immunomodulator']::text[],
  1400,
  ARRAY[17, 11],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"name": "Douglas fir tips or needles (Pseudotsuga menziesii)", "q": "2 parts"}, {"id": 91, "q": "2 parts (seeds)"}, {"id": 2754, "q": "1 part"}, {"id": 167, "q": "1 part"}, {"id": 127, "q": "1 part"}, {"id": 124, "q": "1 part"}, {"id": 1595, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Rejuvenate',
  E'Worth learning to love: taken regularly, its adaptogens (reishi, chaga, astragalus, codonopsis, rhodiola, ashwagandha) restore and protect the body from stress, supporting the nervous system, immunity and musculoskeletal system. Dandelion and burdock support the liver and kidneys after rich winter food; add ginger or cinnamon if you run cold. Helpful for environmental stress, PTSD, head trauma and chronic fatigue.',
  'Decoction',
  '[{"label": "Decoction", "text": "Combine 3 tablespoons tea and 4 cups water in a lidded saucepan. Slowly bring to a simmer and simmer for 20 to 60 minutes or longer; longer decoctions are more potent and need more water. Dilute with more water if the flavor is too strong at first."}]'::jsonb,
  'earthy roots paired with aromatic spices',
  ARRAY['Adaptogen', 'Tonic', 'Liver Tonic']::text[],
  1410,
  ARRAY[15, 17, 14, 12],
  ARRAY['winter']::text[],
  ARRAY[69, 162],
  '[{"id": 22, "q": "5 parts"}, {"id": 122, "q": "3 parts"}, {"id": 91, "q": "3 parts (seeds)"}, {"id": 20, "q": "2.5 parts"}, {"id": 2407, "q": "2.5 parts"}, {"id": 2754, "q": "2 parts"}, {"id": 16, "q": "2 parts"}, {"id": 225, "q": "2 parts"}, {"id": 167, "q": "2 parts (optional)"}, {"id": 11, "q": "1 part"}, {"id": 124, "q": "fresh, grated (optional)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Deep Wellness',
  E'For cold symptoms that linger and a damp feeling in the lungs and sinuses. Elderberry for respiratory illness, elecampane to clear congestion, eucalyptus to break up mucus, and resinous yerba santa for the lungs; licorice and slippery elm soothe the throat, lemon balm is antiviral, and spearmint helps clear the sinuses.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'sweet and moistening with strong menthol aromatics and hints of berries and citrus',
  ARRAY['Immune Stimulant', 'Anticatarrhal', 'Demulcent', 'Expectorant']::text[],
  1420,
  ARRAY[17, 10, 18],
  ARRAY['winter']::text[],
  ARRAY[35, 56, 64],
  '[{"id": 1651, "q": "1 part"}, {"id": 54, "q": "1 part (root)"}, {"id": 26, "q": "1 part"}, {"id": 101, "q": "1 part"}, {"id": 2607, "q": "1 part"}, {"id": 134, "q": "1 part"}, {"id": 78, "q": "0.5 part"}, {"id": 590, "q": "0.5 part"}, {"id": 92, "q": "0.5 part (or marshmallow root)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Fire Tea',
  E'Smoky lapsang souchong as an accent, like a fine bourbon, full of complexity to sit with around the solstice. Tulsi and gotu kola support the brain, peppermint dances above the cup, and licorice and goji add just enough sweetness.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'wood smoke contrasted with sweet mints and licorice, plus the aromatic, peppery tulsi',
  ARRAY['Nervine Stimulant', 'Nootropic', 'Nutritive']::text[],
  1430,
  ARRAY[15],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2 parts lapsang souchong"}, {"id": 13, "q": "1 part"}, {"id": 55, "q": "1 part"}, {"id": 2229, "q": "0.5 part"}, {"name": "Goji berries (Lycium barbarum)", "q": "0.5 part"}, {"id": 78, "q": "0.5 part"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Late Winter Woodsman Tea',
  E'Inspired by darkness and memories of the light: smoky lapsang souchong and roasted kukicha evoke fire and the earthy side of winter, nettle nourishes and supports metabolism, cedar tips are antimicrobial and grounding, and jasmine and vanilla inspire.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}]'::jsonb,
  'a full, sensual experience of flavors and aromas; a rich, smoky, roasted base, with cedar and jasmine playfully dancing above the cup',
  ARRAY['Nervine Stimulant', 'Nutritive']::text[],
  1440,
  ARRAY[15, 17],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "1 part lapsang souchong"}, {"id": 43, "q": "1 part (leaf)"}, {"name": "Kukicha twig tea", "q": "1 part"}, {"name": "Cedar tips", "q": "1 part"}, {"name": "Jasmine flowers (optional, for color and subtle taste)", "q": "0.5 part"}, {"name": "Jasmine essential oil", "q": "a few drops per pound of blended tea"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Kahwa',
  E'Inspired by the Kashmiri tea made in a samovar and served to guests after dinner, with saffron for the most special guests. Green tea and cardamom are a stellar combination; rose, cinnamon and almonds add depth and richness.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 10 minutes."}, {"label": "Simmered", "text": "Alternatively, simmer in a saucepan over low heat and add a little sugar for a unique bittersweet taste."}]'::jsonb,
  'nutty, floral, spicy, and grassy',
  ARRAY['Nervine Stimulant', 'Carminative']::text[],
  1450,
  ARRAY[15, 11],
  ARRAY['winter']::text[],
  ARRAY[]::integer[],
  '[{"id": 149, "q": "2 parts green tea"}, {"name": "Roasted almonds", "q": "2 parts"}, {"id": 850, "q": "1 part"}, {"id": 127, "q": "1 part"}, {"id": 167, "q": "0.5 part"}, {"id": 2573, "q": "1 thread per cup (optional)"}]'::jsonb
);

SELECT herbal.add_tea_recipe(
  'Healing Herbal Teas by Sarah Farr',
  'Traveler''s Tea',
  E'For holiday travel, loosely based on a Bedouin tea of black tea and desert herbs. Black tea gives endurance while warming, antimicrobial and antiviral kitchen herbs protect the immune system when it is fully tested; licorice restores the nervous system.',
  'Steeping',
  '[{"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 1 tablespoon tea. Steep for 5 to 8 minutes."}]'::jsonb,
  'bold black tea with savory herbs and sweet licorice',
  ARRAY['Antimicrobial', 'Antiviral', 'Nervine Stimulant']::text[],
  1460,
  ARRAY[17, 15],
  ARRAY['winter']::text[],
  ARRAY[39],
  '[{"id": 149, "q": "10 parts black tea"}, {"id": 167, "q": "3 parts"}, {"id": 56, "q": "2 parts"}, {"id": 59, "q": "2 parts"}, {"name": "Winter savory (Satureja montana)", "q": "2 parts"}, {"id": 78, "q": "2 parts"}, {"id": 109, "q": "2 parts"}]'::jsonb
);
