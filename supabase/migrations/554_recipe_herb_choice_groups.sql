-- Choice groups on recipe ingredients: rows sharing a choice_group are alternatives ("pick one"),
-- e.g. the Tea Blending Wheel's Balance (2 parts) and Boost (1 part) herbs. NULL = a fixed ingredient.
-- The recipe page lists each group as "Balance (choose one)"; the Tea Builder's Clone to blend takes the
-- first option in each group and offers the others first in that row's swap list.
-- add_tea_recipe gains an optional "g" key per herb for the group (same signature, older calls unchanged).

SET search_path TO herbal;

ALTER TABLE herbal.recipe_herbs ADD COLUMN IF NOT EXISTS choice_group text;
ALTER TABLE herbal.recipe_herbs DROP CONSTRAINT IF EXISTS recipe_herbs_choice_group_check;
ALTER TABLE herbal.recipe_herbs ADD CONSTRAINT recipe_herbs_choice_group_check CHECK (choice_group IS NULL OR length(trim(choice_group)) > 0);

CREATE OR REPLACE FUNCTION herbal.add_tea_recipe(p_source text, p_name text, p_description text, p_prep_label text, p_instructions jsonb, p_taste text, p_actions text[], p_sort integer, p_systems integer[], p_seasons text[], p_disorders integer[], p_herbs jsonb)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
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
    INSERT INTO herbal.recipe_herbs (recipe_id, herb_id, herb_name_override, quantity, sort_order, choice_group)
    VALUES (v_id, (v_herb->>'id')::integer, v_herb->>'name', v_herb->>'q', v_ord, v_herb->>'g');
  END LOOP;

  RAISE NOTICE 'Added recipe "%" (id %)', p_name, v_id;
END;
$function$;
