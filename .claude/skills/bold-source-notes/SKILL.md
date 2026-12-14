---
name: bold-source-notes
description: Add curated bold and herb-link markup to Herbal Reality Clinical References notes (herb_source_notes), one batch of 20 herbs per migration, via scripts/hr-bold/generate.mjs. Use when the user asks to bold Herbal Reality / Clinical References text or to continue the HR bold batches.
---

# Curated bold for Herbal Reality Clinical References

Same markup convention as `herbs.class_notes_synopsis` (see the class-notes-synopsis skill):
`<strong>` for actions, body systems, disorders and contraindication clauses;
`<a href="?herb=ID"><strong>Name</strong></a>` for other herbs. HerbView renders the content as HTML
(`sourceNoteHtml`), and on top of that automatically bolds "Label:" lead-ins (line-start "Nervous:",
mid-text ". Culpeper:"), so never put those in the curation.

The text is never retyped. The generator applies the curated terms to the current DB text and
verifies that stripping the tags gives back the exact original.

## Batch workflow

1. Dump the next 20 herbs (alphabetical by common_name; batch N = OFFSET (N-1)*20):
   ```bash
   PGPASSWORD=postgres /opt/homebrew/Cellar/libpq/18.6/bin/psql -h 127.0.0.1 -p 54322 -U postgres -d postgres -At -c "
   WITH hr AS (SELECT n.* FROM herbal.herb_source_notes n JOIN herbal.sources s ON s.id=n.source_id WHERE s.short_name='herbal_reality'),
   b AS (SELECT DISTINCT h.id, h.common_name FROM hr JOIN herbal.herbs h ON h.id=hr.herb_id ORDER BY h.common_name LIMIT 20 OFFSET 20)
   SELECT '### '||b.id||' '||b.common_name||' ['||hr.section_type||']'||E'\n'||hr.content FROM b JOIN hr ON hr.herb_id=b.id
   ORDER BY b.common_name, array_position(ARRAY['summary','clinical_use','energetics','traditional_use'], hr.section_type);"
   ```
2. Write `scripts/hr-bold/batchNN.json` (format documented at the top of `generate.mjs`):
   - `bold`: actions, specific disorders, body-system terms, key concepts (rasayana, qi tonic). Exact
     wording as it appears; plural and singular forms are separate terms ("carminative", "carminatives").
     Prefer specific multi-word phrases over generic words ("tension headaches", not "pain").
   - `herbs`: other herbs mentioned, as written in the text. Resolved via `herb-aliases.json`, then exact
     common_name. Look up unknown ones in the DB; add aliases for spelling variants (dang gui, chai hu).
     Herbs not in the DB (propolis, long pepper) are left out. Pin an id with `"name=ID"` when the text means
     a different herb than the default match (Coptis "skullcap" means Chinese skullcap: `"skullcap=2274"`) or
     for one-off TCM names (`"mu xiang=1584"`).
   - Duplicate herb rows with identical notes (Comfrey 89/1650 etc.): curate once, spread the same entry onto both ids.
   - Build the JSON from a small .mjs in the scratchpad (apostrophes break shell-quoted node -e).
   - `caution`: exact contraindication / safety clauses (pregnancy, toxicity, "not a stand-alone treatment").
3. Run: `PATH="/opt/homebrew/bin:$PATH" node scripts/hr-bold/generate.mjs scripts/hr-bold/batchNN.json <migration#> herbal_reality_bold_batchN`
   It fails with a list of problems; the usual ones:
   - term "not found": typo, a hyphenated neighbour ("wintergreen-type" - hyphen counts as a word char),
     or the term sits inside a "Label:" lead-in (summaries starting "Bitter, cooling berberine herb:" are
     lead-ins too). Drop or fix the term.
4. Spot-check a couple of notes in the generated migration, then tell the user to run it (dev and prod).

Duplicate herb rows (Comfrey 89/1650, Dandelion 122/1648, Hawthorn 73/1652, Nettle, Elder, Oat, Mulberry,
Silk Tree, Rose, Gravel Root, Bupleurum) each have their own notes: curate both ids (copy the entry).
