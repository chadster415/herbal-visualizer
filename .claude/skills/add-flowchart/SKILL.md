---
name: add-flowchart
description: Write a content migration for the flowchart_* tables, either converting an Obsidian Mermaid herb-selection flowchart or synthesizing one for a complaint from DB notes. Use when the user asks to add or update a herb selection flowchart in the app.
---

# Adding a Herb Selection Flowchart

Flowcharts live in the database (schema: migration 484) and render in **Assessments → Herb Selection Flowcharts** as a walkthrough, an interactive map (React Flow + dagre), and a reference tab. Adding one is a single content migration. No code changes are needed.

**Reference migration:** `485_flowchart_heart_health.sql`. Copy its structure.

## Two kinds of flowchart

- **Converted:** a teacher's flowchart in an Obsidian note (Heart Health, 485). Follow sections 1-4.
- **Synthesized:** built for a general complaint from data already in the DB (Sleep, 486). Gather everything on the complaint: `class_note_snippets` matching its terms, `ailment_patterns` for its keyword, and the matching `disorders` entry (notes, specific remedies, prescriptions). Then group the indications into a tree. Rules:
  - Every indication gets a source tag, e.g. `(C17)` for BHC Class 17, `(HH W2)` for Heart Health Week 2, `(BHC Nervous)`, `(P&P)`. Add a "Sources" reference section listing the tags.
  - Use only what is in the notes. Flag gaps; never fill them from outside sources.
  - Set `family_labels` so the map legend names the colors for this chart (e.g. `{"rhythm": "Nervous system"}`).
  - Add an "About this draft" intro callout saying it is a synthesis to review.
  - Before handing the migration over, confirm every `(latin_name, plant_part)` pair it uses exists: extract the pairs with a regex and run one read-only `SELECT ... FROM (VALUES ...) WHERE NOT EXISTS (...)` against `herbal.herbs`. No rows back means `flowchart_herb_id` won't raise. In the same pass, check for duplicate herb terms (UNIQUE per flowchart) and the same herb listed twice on one node (UNIQUE per node); either would fail the migration.
  - Herbs the older sources list but the app has no safety notes for (e.g. pennyroyal, life root, celandine, internal comfrey) are left out as recommendations or kept only inside the source's own formulas, and flagged to the user.

## 1. Read the source

Obsidian flowcharts are usually a set of Mermaid blocks plus callouts and tables. Map them as follows:

| Obsidian | Table | Notes |
|---|---|---|
| Diamond `{...}` | `flowchart_nodes` kind `question` | Title is the question text |
| Box with herbs `[...]` | `flowchart_nodes` kind `pattern` | Title = pattern name, `sources` = week/class tags, `body` = non-herb guidance |
| "Refer out" box | kind `referral` (or `pattern` with family `stop`) | |
| "First rule out..." box | kind `info` | |
| Arrow label `-- "..." -->` | `flowchart_edges` | Short `label` for the map; put the full text in `signs`, `tongue`, `pulse` |
| Dotted arrow `-.->` | edge `style = 'dashed'` | Also use for cross-links between families |
| Herbs listed inside a box | `flowchart_node_herbs` | One row per herb with a short role `note` |
| `> [!danger]`, `[!warning]`, `[!note]`, `[!tip]` | `flowchart_callouts` | `section` = the node section it belongs to, or `intro` |
| Lookup and add-on tables or lists | `flowchart_sections` | `table_data` jsonb; add `node_keys` to rows so they jump to patterns |
| `classDef` colors | node `family` | `heat`, `empty_heat`, `cold`, `stuck`, `damp`, `rhythm`, `stop`, `neutral` |

### Combine the charts into one graph
Multiple Mermaid charts (for example "Start here" plus one chart per family) become **one connected graph**. Skip the "A. Heat patterns" placeholder boxes: point the start question's edge straight at the family's first question. Skip decorative start nodes too: the root should be the first real question (usually the safety screen).

### Edge text drives the look-alike comparison
When a user lands on a pattern, the app compares it with the other answers to the same question, using each edge's `signs`, `tongue`, and `pulse`. Put distinguishing signs on the **edge**, not in the node body.

## 2. Resolve herbs

Query the DB (don't read migrations) for each herb's `latin_name` and `plant_part`:

```bash
PGPASSWORD=postgres /opt/homebrew/Cellar/libpq/18.6/bin/psql -h 127.0.0.1 -p 54322 -U postgres -d postgres -At -F' | ' -c \
"SELECT id, common_name, latin_name, coalesce(plant_part,'-'), is_tcm FROM herbal.herbs WHERE common_name ~* '(hawthorn|linden)' ORDER BY 2;"
```

Reference herbs in the migration with `herbal.flowchart_herb_id('Latin name', 'part' or NULL)`. It **raises** if the herb isn't found, so a typo fails the migration. If an herb is missing from the DB, add it first (see the `add-herb` skill).

## 3. Herb terms

`flowchart_herb_terms` maps words in this flowchart's text (node bodies, callouts, reference sections) to herbs, so they become links. Matching is case-insensitive, whole-word, longest term first ("Baikal skullcap" wins over "skullcap"). Add every herb name the text uses, including variants ("dang gui" and "dong quai").

## 4. Write the migration

- Pick a stable `slug`. The migration starts with `DELETE FROM herbal.flowcharts WHERE slug = ...`, so re-running it reloads cleanly.
- Set `root_node_key` and `section_labels` (display names for node sections, in order).
- Insert nodes, edges (LEFT JOIN on node keys so a typo hits a NOT NULL error), node herbs, callouts, sections, and herb terms.
- End with `PERFORM herbal.validate_flowchart(v_slug);`. It checks that every node is reachable from the root, that callout sections exist, and that table `node_keys` exist.
- After validating, re-sync the intake assessment (migrations 501-502) so its Part 5 follow-ups pick up the new or changed questions: `PERFORM herbal.sync_intake_followups();`. Removed branches go inactive, not deleted, so saved intake answers survive.
- **A brand-new chart** (new slug) also needs a Part 4 body systems line, or the intake can never open its follow-ups. Add it after the sync, then validate:
  ```sql
  PERFORM herbal.intake_add_question('systems', 'sys:<short_name>',
    'Any <plain-language list of this chart''s complaints>?', 'yes_no', NULL,
    <next sort_order>, v_slug, true);
  PERFORM herbal.validate_intake();
  ```
  `validate_intake()` raises if any intake link points at a branch that no longer exists. If you renamed or removed a node key, fix the matching `intake_link_edge` rows (502 is the reference) in the same migration.
- Text fields support `**bold**`, `*italic*`, and `- ` bullet lines. Never use em-dashes.
- Link to another flowchart with `[[slug#node_key|Label]]` (or `[[slug|Label]]` for its start). It renders as a button that opens that chart at that node, with a "Back to ..." button in the header. Use it whenever a chart says "see the X flowchart", and add a link back from the other chart too. Check that the target `node_key` exists. Links work in node bodies, callouts, the intro and how-to-use text, and reference table cells (not in bold or italic spans). Migration 498 is the example.
