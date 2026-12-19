-- Chamomile (Matricaria recutita, id 84): temperature warming -> cooling. Moisture (drying) and tone
-- (relaxing) stay as they are.
-- Sources checked 2026-12-19:
--   Easley's Dispensatory: "ENERGETICS: Cooling and relaxing"
--   Herbal Reality monograph: Temperature > Cool, Moisture > Dry, Tone > Relaxing
--   Herbal Academy Menstrual Cycle Formula Wheel: cooling, drying
--   BHC class notes: cooling in Classes 7, 23 and 28; only Class 33 (a tincture tasting) says warming
--   MM, Hoffmann and Tilgner give no temperature.
-- Roman Chamomile (Chamaemelum nobile, id 213): also warming -> cooling. Easley's entry is
-- "CHAMOMILE (ENGLISH AND ROMAN)" with the same "Cooling and relaxing"; there is no Herbal Reality monograph.
-- Cramp bark (id 93) stays warming: Herbal Reality says Warm/Dry, Easley gives only "Relaxing", and the
-- class notes split (Class 36 "to cool the system", Class 57 "cold atonic condition").

SET search_path TO herbal;

UPDATE herbal.herbs
SET temperature = 'cooling',
    temperature_inferred = false
WHERE id = 84 AND common_name = 'Chamomile';

UPDATE herbal.herbs
SET temperature = 'cooling',
    temperature_inferred = false
WHERE id = 213 AND common_name = 'Roman Chamomile';
