-- 498: Clickable links between flowcharts
--
-- Rewrites the plain-text cross-references in the synthesized flowcharts as
-- [[slug#node_key|Label]] links, which FlowchartText renders as buttons that open
-- the other flowchart at that node (with a "Back to ..." button in the header).
-- Also adds reverse links from the older charts into the newer ones.
-- The same edits were made in the source migrations (485-497), so re-running
-- any of them keeps the links.
--
-- Idempotent: each replacement is skipped if the new text is already present,
-- and the migration fails loudly if neither the old nor the new text is found.

SET search_path TO herbal, public;

DO $$
DECLARE
  r       RECORD;
  v_count INTEGER;
  v_done  BOOLEAN;
BEGIN
  FOR r IN SELECT * FROM (VALUES
    ('nervous-herb-selection', NULL, 'intro', 'Sleep has its own flowchart.', 'Sleep has its own flowchart: [[sleep-herb-selection#cause|Sleep]].'),
    ('nervous-herb-selection', NULL, 'how_to_use', 'For trouble sleeping, open the Sleep flowchart.', 'For trouble sleeping, open the [[sleep-herb-selection#cause|Sleep flowchart]].'),
    ('immune-herb-selection', NULL, 'intro', 'Colds, flu, and hay fever have their own branches in the Respiratory flowchart.', 'Colds, flu, and hay fever have their own branches in the [[respiratory-herb-selection#coldflu_q|Respiratory flowchart]].'),
    ('immune-herb-selection', 'acute_q', 'body', 'the Respiratory flowchart goes deeper', 'the [[respiratory-herb-selection#coldflu_q|Respiratory flowchart]] goes deeper'),
    ('immune-herb-selection', 'allergy', 'body', 'Hay fever: see the Respiratory flowchart', 'Hay fever: see the [[respiratory-herb-selection#allergy_q|Respiratory flowchart]]'),
    ('immune-herb-selection', 'local_q', 'body', 'Infected wounds and wound washes are in the Skin flowchart; bladder infections in the Urinary flowchart', 'Infected wounds and wound washes are in the [[skin-herb-selection#firstaid_q|Skin flowchart]]; bladder infections in the [[urinary-herb-selection#uti_q|Urinary flowchart]]'),
    ('endocrine-herb-selection', NULL, 'intro', 'PCOS has its own branch in the Menstrual flowchart.', 'PCOS has its own branch in the [[menstrual-herb-selection#pcos_q|Menstrual flowchart]].'),
    ('endocrine-herb-selection', 'picture', 'body', 'the Menstrual flowchart has a full branch', 'the [[menstrual-herb-selection#pcos_q|Menstrual flowchart]] has a full branch'),
    ('endocrine-herb-selection', 'hyper_sleep', 'body', 'More options in the Sleep flowchart', 'More options in the [[sleep-herb-selection#cause|Sleep flowchart]]'),
    ('endocrine-herb-selection', 'hash_calm', 'body', 'See the Immune flowchart for autoimmune conditions in general', 'See the [[immune-herb-selection#auto_general|Immune flowchart]] for autoimmune conditions in general'),
    ('mens-health-herb-selection', 'prostate_q', 'body', 'the Urinary flowchart goes deeper', 'the [[urinary-herb-selection#prostate_q|Urinary flowchart]] goes deeper'),
    ('cardiovascular-herb-selection', NULL, 'intro', 'open the Heart Health flowchart.', 'open the [[heart-health-herb-selection#quality|Heart Health flowchart]].'),
    ('cardiovascular-herb-selection', 'concern', 'body', 'use the Heart Health flowchart', 'use the [[heart-health-herb-selection#quality|Heart Health flowchart]]'),
    ('cardiovascular-herb-selection', 'palpitations', 'body', 'see the Heart Health flowchart', 'see the [[heart-health-herb-selection#rhythm_type|Heart Health flowchart]]'),
    ('heart-health-herb-selection', 'quality', 'body', 'Patterns rarely come alone. Work through every pattern that fits.', E'Patterns rarely come alone. Work through every pattern that fits.\n- For a condition-based view (blood pressure, cholesterol, veins, stroke recovery), see the [[cardiovascular-herb-selection#concern|Cardiovascular flowchart]]'),
    ('sleep-herb-selection', 'cause', 'body', 'than simply reaching for a strong hypnotic (BHC Nervous)', E'than simply reaching for a strong hypnotic (BHC Nervous)\n- For daytime anxiety, low mood, or exhaustion, see the [[nervous-herb-selection#complaint|Nervous System flowchart]]'),
    ('menstrual-herb-selection', 'pcos_q', 'body', '- 4-week protocol: dong quai in the follicular stage, then vitex (C71)', E'- 4-week protocol: dong quai in the follicular stage, then vitex (C71)\n- For blood sugar and insulin in more depth, see the [[endocrine-herb-selection#sugar_q|Endocrine flowchart]]'),
    ('respiratory-herb-selection', 'coldflu_q', 'body', 'sinusitis, ear infections, bronchitis (BHC Resp)', E'sinusitis, ear infections, bronchitis (BHC Resp)\n- For low immunity, swollen glands, and other infections, see the [[immune-herb-selection#picture|Immune flowchart]]'),
    ('urinary-herb-selection', 'prostate_q', 'body', 'Trapped urine can become infected, and back-pressure can lead to kidney infection (BHC Uri)', E'Trapped urine can become infected, and back-pressure can lead to kidney infection (BHC Uri)\n- For erections, hormones, and fertility, see the [[mens-health-herb-selection#concern|Men''s Health flowchart]]')
  ) AS v(slug, node_key, field, old_text, new_text)
  LOOP
    IF r.node_key IS NULL THEN
      EXECUTE format(
        'UPDATE herbal.flowcharts SET %1$I = replace(%1$I, $1, $2) WHERE slug = $3 AND position($1 in %1$I) > 0 AND position($2 in %1$I) = 0',
        r.field)
        USING r.old_text, r.new_text, r.slug;
      GET DIAGNOSTICS v_count = ROW_COUNT;
      EXECUTE format('SELECT EXISTS (SELECT 1 FROM herbal.flowcharts WHERE slug = $1 AND position($2 in %1$I) > 0)', r.field)
        INTO v_done USING r.slug, r.new_text;
    ELSE
      UPDATE herbal.flowchart_nodes n
         SET body = replace(n.body, r.old_text, r.new_text)
        FROM herbal.flowcharts f
       WHERE f.id = n.flowchart_id AND f.slug = r.slug AND n.node_key = r.node_key
         AND position(r.old_text in n.body) > 0 AND position(r.new_text in n.body) = 0;
      GET DIAGNOSTICS v_count = ROW_COUNT;
      SELECT EXISTS (
        SELECT 1 FROM herbal.flowchart_nodes n JOIN herbal.flowcharts f ON f.id = n.flowchart_id
         WHERE f.slug = r.slug AND n.node_key = r.node_key AND position(r.new_text in n.body) > 0
      ) INTO v_done;
    END IF;

    IF NOT v_done THEN
      RAISE EXCEPTION '498: text not found in % / % / %: %', r.slug, coalesce(r.node_key, '(flowchart)'), r.field, r.old_text;
    END IF;
  END LOOP;

  RAISE NOTICE '498: flowchart links applied';
END $$;
