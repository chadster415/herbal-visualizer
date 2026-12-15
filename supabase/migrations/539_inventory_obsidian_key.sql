-- 539: Link inventory items to their Obsidian "Herbal Instances" notes
--   obsidian_key = "<note filename>#<herb_id>#<n>"  (one note can hold a blend of
--   several herbs, and Quantity: 2 means two containers, so a note can own several rows)
--   NULL for items created in the app; the sync script never touches those.
-- Used by scripts/inventory-sync/sync.mjs (npm run sync-inventory).
SET search_path TO herbal, public;

ALTER TABLE herbal.user_inventory_items
  ADD COLUMN IF NOT EXISTS obsidian_key text;

-- Plain (non-partial) unique index so upserts can use ON CONFLICT (user_id, obsidian_key);
-- NULLs stay distinct, so app-created items are unaffected.
CREATE UNIQUE INDEX IF NOT EXISTS user_inventory_items_obsidian_key_uidx
  ON herbal.user_inventory_items (user_id, obsidian_key);

-- 285 granted user_inventory to authenticated only; the sync script runs as service_role
GRANT ALL ON TABLE herbal.user_inventory TO service_role;
GRANT USAGE, SELECT ON SEQUENCE herbal.user_inventory_id_seq TO service_role;
