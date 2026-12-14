-- Linden: set plant_part so the Menstruum Calculator auto-detects
-- "Aerial parts (leaf + stem)" (22% absorption) via the 'leaf & flower' mapping.
UPDATE herbal.herbs
SET plant_part = 'leaf & flower'
WHERE id = 90 AND plant_part IS NULL;
