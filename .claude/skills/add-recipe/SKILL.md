---
name: add-recipe
description: Add recipes linked to body systems, herbs, and actions. Use when the user wants to add a recipe or batch of recipes to the app.
---

# Adding Recipes

Recipes live under body systems and can reference herbs in the database. They appear in three places: the Body System tab ("Recipes"), the Herb detail page ("Recipes" section before My Stock), and as a standalone recipe detail page with image upload. Recipes also appear on the **By Action** page under any primary actions they are linked to.

---

## Database Tables

| Table | Purpose |
|---|---|
| `herbal.recipes` | Recipe metadata (name, description, instructions, taste, herbal_actions) |
| `herbal.recipe_body_systems` | Many-to-many: recipe ↔ body system |
| `herbal.recipe_herbs` | Herb ingredients (quantity, sort_order, optional herb_id) |
| `herbal.recipe_images` | One image per recipe (S3 key) |
| `herbal.recipe_primary_actions` | Many-to-many: recipe ↔ primary_action (drives By Action display) |
| `herbal.recipe_disorders` | Many-to-many: recipe ↔ disorder (drives the Tea Builder's disorder matches) |
| `herbal.recipe_seasons` | recipe ↔ season (`spring`/`summer`/`autumn`/`winter`; drives the Tea Builder's season matches) |

**Tea recipes:** always tag disorders and seasons too (skip a season when the recipe is year-round). Use the permanent helper `herbal.add_tea_recipe(p_source, p_name, p_description, p_prep_label, p_instructions, p_taste, p_actions, p_sort, p_systems, p_seasons, p_disorders, p_herbs)` (created in 535); it does all the inserts and skips recipes that already exist for that source. **Never write the word "into" in recipe text** ("strain into a mug", "cut into strips"): Supabase Studio's "Run and enable RLS" scanner reads `... into a ...` as `SELECT INTO a`, appends `ALTER TABLE a ENABLE ROW LEVEL SECURITY`, and the whole migration fails with `relation "a" does not exist`. Reword ("strain and pour", "slice thinly"), and avoid `SELECT ... INTO` / `RETURNING ... INTO` in new SQL. Ingredients that are not herb rows (star anise, rooibos, dried apple) go in as `herb_name_override`.

---

## Step 1 - Identify Herb IDs, System IDs, and Action IDs

Look up herbs, systems, and actions from the database:

```sql
-- Find herbs by name
SELECT id, common_name, latin_name FROM herbal.herbs
WHERE common_name ILIKE '%chamomile%' ORDER BY common_name;

-- All body systems
SELECT id, name FROM herbal.body_systems ORDER BY name;

-- All primary actions (use exact name in herbal_actions array and join table)
SELECT id, name FROM herbal.primary_actions ORDER BY name;
```

Key systems: Nervous=15, Musculoskeletal=14, Digestive=11, Respiratory=10, Cardiovascular=9, Immune=17, Skin=16, Urinary=12, Reproductive=13

**Action matching:** The `herbal_actions TEXT[]` column on `recipes` must use exact `primary_actions.name` values (e.g. `'Nervine Tonic'`, not `'nervine'`). This is what powers the join table and the By Action page display. Common mappings:

| Recipe label | Primary action name |
|---|---|
| nervine | Nervine Tonic |
| restorative | Tonic |
| detox | Detoxifying |
| liver support | Liver Tonic |
| digestive | Digestive Tonic |
| carminative | Carminative |

---

## Step 2 - Create a Migration File

Name it `NNN_recipe_<name>.sql` (next migration number). Use the CTE pattern:

```sql
SET search_path TO herbal;

WITH new_recipe AS (
  INSERT INTO recipes (name, description, preparation_label, instructions, taste, herbal_actions, sort_order, source)
  VALUES (
    'Recipe Name',
    E'First paragraph of description.\n\nSecond paragraph.',
    'Steeping',              -- or 'Preparation', 'Application', null
    '[
      {"label": "Hot Infusion", "text": "Instructions here."},
      {"label": "Cold Infusion", "text": "Instructions here."}
    ]'::jsonb,
    'taste description',
    ARRAY['Nervine Tonic', 'Tonic'],  -- must match exact primary_actions.name values
    10,                      -- sort_order (10, 20, 30... for ordering)
    'Healing Herbal Teas by Sarah Farr'  -- or null if unknown
  )
  RETURNING id, herbal_actions  -- herbal_actions needed by acts CTE below
),
sys AS (
  INSERT INTO recipe_body_systems (recipe_id, body_system_id)
  SELECT id, unnest(ARRAY[15, 14]) FROM new_recipe  -- list system IDs
  RETURNING recipe_id
),
acts AS (
  INSERT INTO recipe_primary_actions (recipe_id, action_id)
  SELECT r.id, a.id
  FROM new_recipe r
  CROSS JOIN LATERAL unnest(r.herbal_actions) AS action_name
  JOIN primary_actions a ON a.name = action_name
  RETURNING recipe_id
)
INSERT INTO recipe_herbs (recipe_id, herb_id, quantity, sort_order)
SELECT id, herb_id, qty, ord
FROM new_recipe,
  (VALUES
    (84,  '1.25 parts', 10),   -- (herb_id, quantity, sort_order)
    (136, '1 part',     20),
    (142, '1 part',     30)
  ) AS v(herb_id, qty, ord);
```

### instructions JSONB format

The `instructions` field is a JSON array of preparation steps:

```json
[
  {"label": "Hot Infusion", "text": "Pour 1.5 cups hot water over 2 tablespoons. Steep 10–15 minutes."},
  {"label": "Cold Infusion", "text": "Combine 2 cups cold water and 1–2 tablespoons in a lidded jar..."}
]
```

Other label examples: `"Tincture"`, `"Poultice"`, `"Steam"`, `"Salve"`, `"Decoction"`

### Herbs not in DB (herb_name_override)

If some ingredients aren't in the herbs table, add a named CTE before the final `INSERT INTO recipe_herbs` and use it alongside the regular herbs insert:

```sql
named AS (
  INSERT INTO recipe_herbs (recipe_id, herb_id, herb_name_override, quantity, sort_order)
  SELECT id, NULL, override, qty, ord
  FROM new_recipe,
    (VALUES
      ('Anise Seeds or Fennel', '1.5 parts', 10),
      ('Rose Petals (or 0.25 part Lavender)', '1 part', 50)
    ) AS v(override, qty, ord)
)
INSERT INTO recipe_herbs (recipe_id, herb_id, quantity, sort_order)
SELECT id, herb_id, qty, ord
FROM new_recipe,
  (VALUES
    (55, '1.5 parts', 20),
    (43, '1 part',    30)
  ) AS v(herb_id, qty, ord);
```

If ALL ingredients need overrides, omit the final `INSERT INTO recipe_herbs` and name the CTE something else (e.g. `herbs AS (...)`) making it the terminal statement.

---

## Step 3 - Run the Migration

Open the Supabase SQL Editor and paste the migration file contents. Run it there.

---

## Step 4 - Add a Recipe Image (optional)

After running the migration, navigate to the Body System → Recipes tab in the app. Select your recipe, then paste an image (⌘V) while logged in. The image uploads to S3 and is stored in `recipe_images`.

---

## Checklist for Each Recipe

- [ ] Herb IDs confirmed in DB (or `herb_name_override` used)
- [ ] Body system IDs correct
- [ ] Description written (paragraph breaks as `\n\n`)
- [ ] `preparation_label` set (or null if no prep section)
- [ ] `instructions` JSONB valid (test with `SELECT '...'::jsonb`)
- [ ] `taste` filled in
- [ ] `herbal_actions` uses exact `primary_actions.name` values (checked against DB)
- [ ] `source` set - defaults to same as last imported recipe; only change if explicitly different
- [ ] `sort_order` set (10, 20, 30... within a system)
- [ ] Migration file named `NNN_recipe_<slug>.sql`
- [ ] Migration run in SQL Editor
- [ ] Recipe appears in app under correct body system
- [ ] Image added via ⌘V paste (if available)

---

## Existing Recipes

| Migration | Name | Systems | Key Herbs |
|---|---|---|---|
| 291 | Dream | Nervous, Musculoskeletal | Chamomile, Catnip, Skullcap, Peppermint, Licorice, Hops |
| 301 | Respite Nervine Tea | Nervous, Musculoskeletal | Peppermint, Nettle, Chamomile, Skullcap, Raspberry, Catnip, Licorice + overrides |
| 302 | Glow: Beauty Tea | Digestive, Urinary, Skin, Endocrine | Dandelion, Burdock, Nettle, Licorice, Calendula |
| 303 | Digestive Tonic | Digestive | Dandelion, Fennel, Ginger, Peppermint, Spearmint |

All from: *Healing Herbal Teas* by Sarah Farr

| 534 | 12 everyday teas (Sweet & Spicy Adaptogenic Chai, Green Goddess, Keep Calm, Elemental Boost, Gut Check, Hibiscus Rose High-C, Cinnamon Apple Mock-Digestif, Land of the Faeries, Rose Red, Herbal Earl Grey, Lavender Grey, Lemon Surprise) | various | source: *Tea Blending 101 Mini Course by Herbal Academy* |
| 535 | 12 monthly teas (Immune-Boosting Chai, Uplift, Bitter Tonic, Herbal Nourishment Tonic, Happy Heart, Honeysuckle Iced, Strawberry Basil, Hibiscus Herbal Cooler, Brain Boost Tonic, Cumin Coriander & Fennel, High-C Immune Boosting, Holiday Stress Less) | various | source: *Herbal Teas Throughout the Seasons by Herbal Academy*; Dec-Feb winter, Mar-May spring, Jun-Aug summer, Sep-Nov autumn; month noted at the start of each description |
| 536 | remaining 97 teas of *Healing Herbal Teas* (tonics, chai variants, remedial teas, Seasonal Teas chapter) | various | same source as 291/301-303; generated from verified OCR (re-OCR at 300 dpi with tesseract, unclear lines checked on page crops); seasonal chapter sections map to recipe_seasons |
