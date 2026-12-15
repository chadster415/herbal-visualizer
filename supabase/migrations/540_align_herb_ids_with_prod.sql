-- 540: Align herb ids with prod for the 16 herbs added by 538
-- Prod numbered them in 538's VALUES order (what a fresh db reset also produces); the local DB
-- numbered them differently because 538 was applied in more than one pass. This renumbers the
-- local rows to prod's ids and carries every foreign key along with them.
--
-- Targeted and idempotent: herbs are found by common_name + latin_name. If every id already
-- matches (prod, or a fresh reset) it does nothing and touches no constraints.
-- Mechanics: the FKs that reference herbal.herbs are dropped, ids are moved in two passes
-- (via an offset, so swapped ids never collide), and the FKs are recreated and revalidated,
-- all inside this one transaction.
SET search_path TO herbal, public;

DO $$
DECLARE
  n_moves int;
  r record;
  off constant int := 1000000;
BEGIN
  CREATE TEMP TABLE _herb_id_map ON COMMIT DROP AS
  SELECT t.new_id, t.name, t.latin, h.id AS old_id
  FROM (VALUES
    (2760, 'Pear', 'Pyrus communis'),
    (2761, 'Fig', 'Ficus carica'),
    (2762, 'Date', 'Phoenix dactylifera'),
    (2763, 'Raisin', 'Vitis vinifera'),
    (2764, 'Tart Cherry', 'Prunus cerasus'),
    (2765, 'Blueberry', 'Vaccinium corymbosum'),
    (2766, 'Strawberry', 'Fragaria x ananassa'),
    (2767, 'Mulberry Fruit', 'Morus alba'),
    (2768, 'Grapefruit Peel', 'Citrus paradisi'),
    (2769, 'Lime', 'Citrus aurantiifolia'),
    (2770, 'Star Anise', 'Illicium verum'),
    (2771, 'Vanilla', 'Vanilla planifolia'),
    (2772, 'Allspice', 'Pimenta dioica'),
    (2773, 'Cumin', 'Cuminum cyminum'),
    (2774, 'Rooibos', 'Aspalathus linearis'),
    (2775, 'Honeybush', 'Cyclopia intermedia')
  ) AS t(new_id, name, latin)
  LEFT JOIN herbal.herbs h ON h.common_name = t.name AND h.latin_name = t.latin;

  -- every herb must resolve to exactly one row
  IF EXISTS (SELECT 1 FROM _herb_id_map WHERE old_id IS NULL)
     OR (SELECT count(*) FROM _herb_id_map) <> 16 THEN
    RAISE EXCEPTION 'herb lookup failed: missing or duplicate (common_name, latin_name) rows';
  END IF;

  DELETE FROM _herb_id_map WHERE old_id = new_id;
  SELECT count(*) INTO n_moves FROM _herb_id_map;
  IF n_moves = 0 THEN
    RAISE NOTICE '540: herb ids already match, nothing to do';
    RETURN;
  END IF;

  -- the target ids must belong only to herbs that are themselves being moved
  IF EXISTS (SELECT 1 FROM herbal.herbs h JOIN _herb_id_map m ON h.id = m.new_id
             WHERE h.id NOT IN (SELECT old_id FROM _herb_id_map)) THEN
    RAISE EXCEPTION 'a target id is held by a herb outside this mapping';
  END IF;

  -- save and drop the FKs that reference herbs
  CREATE TEMP TABLE _herb_fks ON COMMIT DROP AS
  SELECT c.conrelid::regclass AS tbl, c.conname, a.attname AS col, pg_get_constraintdef(c.oid) AS def
  FROM pg_constraint c
  JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
  WHERE c.contype = 'f' AND c.confrelid = 'herbal.herbs'::regclass;

  FOR r IN SELECT * FROM _herb_fks LOOP
    EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', r.tbl, r.conname);
  END LOOP;

  -- pass 1: old id -> new id + offset; pass 2: remove the offset
  UPDATE herbal.herbs h SET id = m.new_id + off FROM _herb_id_map m WHERE h.id = m.old_id;
  FOR r IN SELECT DISTINCT tbl, col FROM _herb_fks LOOP
    EXECUTE format('UPDATE %s t SET %I = m.new_id + %s FROM _herb_id_map m WHERE t.%I = m.old_id', r.tbl, r.col, off, r.col);
  END LOOP;

  UPDATE herbal.herbs SET id = id - off WHERE id > off;
  FOR r IN SELECT DISTINCT tbl, col FROM _herb_fks LOOP
    EXECUTE format('UPDATE %s SET %I = %I - %s WHERE %I > %s', r.tbl, r.col, r.col, off, r.col, off);
  END LOOP;

  -- recreate (and revalidate) the FKs exactly as they were
  FOR r IN SELECT * FROM _herb_fks LOOP
    EXECUTE format('ALTER TABLE %s ADD CONSTRAINT %I %s', r.tbl, r.conname, r.def);
  END LOOP;

  RAISE NOTICE '540: moved % herb ids to match prod', n_moves;
END $$;
