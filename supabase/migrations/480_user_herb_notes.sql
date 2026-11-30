-- 480: Personal per-user notes for each herb (rich text from the Tiptap editor)
-- content_html is what the editor renders; plain_text is the editor's getText()
-- output and is what the By Herbs search box matches against.
SET search_path TO herbal, public;

CREATE TABLE IF NOT EXISTS herbal.user_herb_notes (
  id           serial PRIMARY KEY,
  user_id      uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  herb_id      integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  content_html text NOT NULL DEFAULT '',
  plain_text   text NOT NULL DEFAULT '',
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, herb_id)
);

CREATE INDEX IF NOT EXISTS idx_user_herb_notes_user ON herbal.user_herb_notes(user_id);
CREATE INDEX IF NOT EXISTS idx_user_herb_notes_herb ON herbal.user_herb_notes(herb_id);

GRANT ALL ON TABLE herbal.user_herb_notes TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_herb_notes_id_seq TO postgres, authenticated, service_role;

-- Owner-only RLS (NO anon_read: these are private to each user)
ALTER TABLE herbal.user_herb_notes ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_herb_notes' AND policyname='user_herb_notes_select') THEN
    CREATE POLICY "user_herb_notes_select" ON herbal.user_herb_notes FOR SELECT USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_herb_notes' AND policyname='user_herb_notes_insert') THEN
    CREATE POLICY "user_herb_notes_insert" ON herbal.user_herb_notes FOR INSERT WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_herb_notes' AND policyname='user_herb_notes_update') THEN
    CREATE POLICY "user_herb_notes_update" ON herbal.user_herb_notes FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_herb_notes' AND policyname='user_herb_notes_delete') THEN
    CREATE POLICY "user_herb_notes_delete" ON herbal.user_herb_notes FOR DELETE USING (auth.uid() = user_id);
  END IF;
  RAISE NOTICE 'user_herb_notes table and owner-only policies ready';
END $$;
