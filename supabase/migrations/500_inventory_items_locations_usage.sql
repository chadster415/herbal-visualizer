-- 500: Structured inventory
--   user_locations         - per-user location tree (kitchen > cube-shelf > basket > b)
--   user_inventory_items   - one row per bottle / jar / bag: preparation, cut, quantity, unit, location
--   user_inventory_usage   - reorder tracking per (herb, preparation): dose rate, lead time, date of last count
-- Then converts the existing free-text inventory notes, which follow the pattern
--   "<amount> <ounce|cup> - <form> - Location: <a/b/c>"
-- into items. Converted lines are removed from user_inventory.notes; lines that do
-- not match the pattern are left in the notes untouched.
-- user_inventory itself stays (in_stock flag + free-text notes per herb).
SET search_path TO herbal, public;

-- ─── Tables ──────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS herbal.user_locations (
  id         serial PRIMARY KEY,
  user_id    uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  parent_id  integer REFERENCES herbal.user_locations(id) ON DELETE CASCADE,
  name       text NOT NULL CHECK (btrim(name) <> '' AND position('/' in name) = 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE NULLS NOT DISTINCT (user_id, parent_id, name)
);
CREATE INDEX IF NOT EXISTS idx_user_locations_user ON herbal.user_locations(user_id);

CREATE TABLE IF NOT EXISTS herbal.user_inventory_items (
  id          serial PRIMARY KEY,
  user_id     uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  herb_id     integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  preparation text NOT NULL CHECK (preparation IN (
                'tincture','glycerite','vinegar','oxymel','honey','syrup','cordial',
                'oil','salve','essential-oil','essence','spray','dried','capsule','other')),
  cut         text CHECK (cut IN ('whole','cut','powder','root','leaf','resin')),
  quantity    numeric(10,2) CHECK (quantity >= 0),
  unit        text CHECK (unit IN ('ml','L','fl oz','tsp','tbsp','cup','g','kg','oz','lb','count')),
  location_id integer REFERENCES herbal.user_locations(id) ON DELETE SET NULL,
  notes       text NOT NULL DEFAULT '',
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_user_inventory_items_user ON herbal.user_inventory_items(user_id);
CREATE INDEX IF NOT EXISTS idx_user_inventory_items_herb ON herbal.user_inventory_items(herb_id);
CREATE INDEX IF NOT EXISTS idx_user_inventory_items_location ON herbal.user_inventory_items(location_id);

CREATE TABLE IF NOT EXISTS herbal.user_inventory_usage (
  id             serial PRIMARY KEY,
  user_id        uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  herb_id        integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  preparation    text NOT NULL,
  dose_amount    numeric(10,2) NOT NULL CHECK (dose_amount > 0),
  dose_unit      text NOT NULL CHECK (dose_unit IN ('ml','L','fl oz','tsp','tbsp','cup','dropperful','g','kg','oz','lb','count')),
  doses_per      numeric(6,2) NOT NULL DEFAULT 1 CHECK (doses_per > 0),
  period         text NOT NULL DEFAULT 'day' CHECK (period IN ('day','week')),
  lead_time_days integer CHECK (lead_time_days >= 0),   -- NULL = use the preparation's default (set in the app)
  counted_at     date NOT NULL DEFAULT current_date,     -- quantities were accurate on this date
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, herb_id, preparation)
);
CREATE INDEX IF NOT EXISTS idx_user_inventory_usage_user ON herbal.user_inventory_usage(user_id);
CREATE INDEX IF NOT EXISTS idx_user_inventory_usage_herb ON herbal.user_inventory_usage(herb_id);

-- ─── Grants + owner-only RLS (per-user tables: no anon) ──────────────────────

GRANT ALL ON TABLE herbal.user_locations       TO postgres, authenticated, service_role;
GRANT ALL ON TABLE herbal.user_inventory_items TO postgres, authenticated, service_role;
GRANT ALL ON TABLE herbal.user_inventory_usage TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_locations_id_seq       TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_inventory_items_id_seq TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_inventory_usage_id_seq TO postgres, authenticated, service_role;

ALTER TABLE herbal.user_locations       ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.user_inventory_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.user_inventory_usage ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['user_locations','user_inventory_items','user_inventory_usage'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_select') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR SELECT USING (auth.uid() = user_id)', t||'_select', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_insert') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR INSERT WITH CHECK (auth.uid() = user_id)', t||'_insert', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_update') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)', t||'_update', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_delete') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR DELETE USING (auth.uid() = user_id)', t||'_delete', t);
    END IF;
  END LOOP;
END $$;

-- ─── Convert free-text notes into items ──────────────────────────────────────
-- Idempotent: a herb is only converted when the user has no items for it yet,
-- and converted lines are removed from the notes.

DO $$
DECLARE
  r        record;
  ln       text;
  m        text[];
  v_form   text;
  v_loc    text;
  v_prep   text;
  v_cut    text;
  v_unit   text;
  v_parent integer;
  v_lid    integer;
  v_seg    text;
  v_kept   text[];
  v_items  integer := 0;
  v_herbs  integer := 0;
  v_left   integer := 0;
BEGIN
  FOR r IN
    SELECT i.id, i.user_id, i.herb_id, i.notes, h.common_name
    FROM herbal.user_inventory i
    JOIN herbal.herbs h ON h.id = i.herb_id
    WHERE btrim(i.notes) <> ''
      -- skip orphaned rows whose user isn't in this database's auth.users (prod had
      -- rows copied from local under the local user id)
      AND EXISTS (SELECT 1 FROM auth.users u WHERE u.id = i.user_id)
      AND NOT EXISTS (SELECT 1 FROM herbal.user_inventory_items x WHERE x.user_id = i.user_id AND x.herb_id = i.herb_id)
  LOOP
    v_kept := '{}';
    FOREACH ln IN ARRAY regexp_split_to_array(r.notes, E'\n') LOOP
      m := regexp_match(btrim(ln), '^([0-9]*\.?[0-9]+) (ounce|cup) - ([a-z-]+) - Location: (\S+)$');
      IF m IS NULL THEN
        IF btrim(ln) <> '' THEN v_kept := v_kept || ln; v_left := v_left + 1; END IF;
        CONTINUE;
      END IF;

      v_form := m[3];
      v_loc  := m[4];

      -- form -> preparation + cut
      IF v_form = 'dry' THEN
        v_prep := 'dried'; v_cut := NULL;
      ELSIF v_form IN ('whole','powder','root','leaf','resin') THEN
        v_prep := 'dried'; v_cut := v_form;
      ELSIF v_form IN ('tincture','glycerite','vinegar','oxymel','honey','syrup','cordial',
                       'oil','salve','essential-oil','essence','spray','capsule') THEN
        v_prep := v_form; v_cut := NULL;
      ELSE
        v_prep := 'other'; v_cut := NULL;
      END IF;

      -- Confirmed typos: these were tinctures entered as "whole" / "root"
      IF r.common_name IN ('Cleavers','Siberian Ginseng')
         AND v_form IN ('whole','root')
         AND v_loc IN ('kitchen/narrow-space','kitchen/tincture-cabinet') THEN
        v_prep := 'tincture'; v_cut := NULL;
      END IF;

      -- "ounce" is fluid ounces for liquids, weight ounces for dried herb and salves
      IF m[2] = 'cup' THEN
        v_unit := 'cup';
      ELSIF v_prep IN ('dried','salve') THEN
        v_unit := 'oz';
      ELSE
        v_unit := 'fl oz';
      END IF;

      -- walk / create the location path
      v_parent := NULL;
      FOREACH v_seg IN ARRAY string_to_array(v_loc, '/') LOOP
        SELECT id INTO v_lid FROM herbal.user_locations
        WHERE user_id = r.user_id AND parent_id IS NOT DISTINCT FROM v_parent AND name = v_seg;
        IF v_lid IS NULL THEN
          INSERT INTO herbal.user_locations (user_id, parent_id, name)
          VALUES (r.user_id, v_parent, v_seg)
          RETURNING id INTO v_lid;
        END IF;
        v_parent := v_lid;
      END LOOP;

      INSERT INTO herbal.user_inventory_items (user_id, herb_id, preparation, cut, quantity, unit, location_id)
      VALUES (r.user_id, r.herb_id, v_prep, v_cut, m[1]::numeric, v_unit, v_parent);
      v_items := v_items + 1;
    END LOOP;

    UPDATE herbal.user_inventory
    SET notes = array_to_string(v_kept, E'\n'), updated_at = now()
    WHERE id = r.id;
    v_herbs := v_herbs + 1;
  END LOOP;

  RAISE NOTICE 'Converted % lines into items across % herbs; % unmatched lines left in notes',
    v_items, v_herbs, v_left;
  RAISE NOTICE 'Skipped % user_inventory rows whose user_id is not in auth.users',
    (SELECT count(*) FROM herbal.user_inventory i WHERE NOT EXISTS (SELECT 1 FROM auth.users u WHERE u.id = i.user_id));
END $$;
