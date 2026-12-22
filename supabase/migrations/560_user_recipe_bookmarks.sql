-- Per-user recipe bookmarks. Set from a recipe page or a Tea Builder recipe card;
-- listed under the Recipes tab of the Tea Builder's Saved panel.
SET search_path TO herbal, public;

CREATE TABLE IF NOT EXISTS herbal.user_recipe_bookmarks (
  user_id    uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  recipe_id  integer NOT NULL REFERENCES herbal.recipes(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, recipe_id)
);

GRANT ALL ON TABLE herbal.user_recipe_bookmarks TO postgres, authenticated, service_role;

ALTER TABLE herbal.user_recipe_bookmarks ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_recipe_bookmarks' AND policyname='user_recipe_bookmarks_select') THEN
    CREATE POLICY "user_recipe_bookmarks_select" ON herbal.user_recipe_bookmarks FOR SELECT USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_recipe_bookmarks' AND policyname='user_recipe_bookmarks_insert') THEN
    CREATE POLICY "user_recipe_bookmarks_insert" ON herbal.user_recipe_bookmarks FOR INSERT WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_recipe_bookmarks' AND policyname='user_recipe_bookmarks_delete') THEN
    CREATE POLICY "user_recipe_bookmarks_delete" ON herbal.user_recipe_bookmarks FOR DELETE USING (auth.uid() = user_id);
  END IF;
  RAISE NOTICE 'user_recipe_bookmarks table and owner-only policies ready';
END $$;
