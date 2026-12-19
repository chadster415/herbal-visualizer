-- Cost per pound for an inventory container, synced from the Obsidian Herbal Instances
-- "Cost per lb" field (npm run sync-inventory). Obsidian owns it, like preparation and location.
-- The Tea Builder uses it to price a batch.

ALTER TABLE herbal.user_inventory_items
  ADD COLUMN IF NOT EXISTS cost_per_lb numeric(10,2) CHECK (cost_per_lb >= 0);

COMMENT ON COLUMN herbal.user_inventory_items.cost_per_lb IS
  'Price paid per pound (USD), from the Obsidian note''s "Cost per lb" field; null when not entered.';
