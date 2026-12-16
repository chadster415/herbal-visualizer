-- 548: Rename two TCM fruits whose English names made them look like true cardamom
-- - Sha Ren (Amomum villosum / Wurfbainia villosa) was "Cardamom Fruit", which read as a duplicate
--   of Cardamom (Elettaria cardamomum, id 127). Different genus and use, so renamed, not merged.
--   "Chinese Cardamom" is added as a synonym so a search for cardamom still finds it.
-- - Yi Zhi Ren (Alpinia oxyphylla) was "Black Cardamom Fruit / Alpinia Fruit". The black cardamom
--   sold as a spice is Cao Guo (Amomum tsao-ko), a different plant. Its synonyms already carry
--   "Bitter Cardamom" (correct for Alpinia oxyphylla).
-- Matched by pinyin and current name, so re-running is a no-op.
SET search_path TO herbal, public;

UPDATE herbal.herbs
SET common_name = 'Amomum Fruit',
    synonyms = CASE WHEN 'Chinese Cardamom' = ANY(coalesce(synonyms, '{}'))
                    THEN synonyms
                    ELSE coalesce(synonyms, '{}') || '{"Chinese Cardamom"}'::text[] END
WHERE pinyin_name = 'Sha Ren'
  AND common_name = 'Cardamom Fruit';

UPDATE herbal.herbs
SET common_name = 'Alpinia Fruit'
WHERE pinyin_name = 'Yi Zhi Ren'
  AND common_name = 'Black Cardamom Fruit / Alpinia Fruit';
