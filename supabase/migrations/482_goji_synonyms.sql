-- Add synonyms to Wolfberry Fruit (Fructus Lycii Chinensis / Gou Qi Zi) so it is
-- findable as "Goji". Source species: Lycium chinense and Lycium barbarum.
-- Idempotent: merges with any existing synonyms without duplicating.

UPDATE herbal.herbs
SET synonyms = ARRAY(
  SELECT DISTINCT s FROM unnest(
    synonyms || ARRAY[
      'Goji',
      'Goji Berry',
      'Chinese Wolfberry',
      'Lycium Fruit',
      'Lycium barbarum',
      'Lycium chinense',
      'Lycii Fructus',
      'Gou Qi'
    ]
  ) AS s
  ORDER BY s
)
WHERE id = 1548
  AND latin_name = 'Fructus Lycii Chinensis';
