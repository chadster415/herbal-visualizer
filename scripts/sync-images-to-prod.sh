#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env.prod"
LOCAL_PG="/opt/homebrew/Cellar/libpq/18.6/bin/psql"

if [ ! -f "$ENV_FILE" ]; then
  echo "Error: .env.prod not found"
  exit 1
fi

# Load prod env vars
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

sync_table() {
  local TABLE="$1"
  local CONFLICT_COL="$2"
  local SELECT_JSON="$3"
  local SELECT_SQL="$4"
  local SQL_FILE="$5"
  local RESOLUTION="${6:-ignore-duplicates}"

  ROW_COUNT=$(PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "SELECT COUNT(*) FROM herbal.${TABLE};")

  if [ "$ROW_COUNT" = "0" ]; then
    echo "${TABLE}: no rows — skipping."
    return
  fi

  # Regenerate the SQL sync file
  PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "$SELECT_SQL" > "$ROOT_DIR/supabase/${SQL_FILE}"

  # Build JSON array and POST to prod
  JSON=$(PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "$SELECT_JSON")

  echo "Syncing ${TABLE}: ${ROW_COUNT} row(s)..."

  HTTP_STATUS=$(curl -s -o /tmp/sync-images-response.json -w "%{http_code}" \
    -X POST "${NEXT_PUBLIC_SUPABASE_URL}/rest/v1/${TABLE}?on_conflict=${CONFLICT_COL}" \
    -H "apikey: ${SUPABASE_SERVICE_ROLE_KEY}" \
    -H "Authorization: Bearer ${SUPABASE_SERVICE_ROLE_KEY}" \
    -H "Content-Type: application/json" \
    -H "Content-Profile: herbal" \
    -H "Prefer: resolution=${RESOLUTION},return=minimal" \
    -d "$JSON")

  if [ "$HTTP_STATUS" = "200" ] || [ "$HTTP_STATUS" = "201" ]; then
    echo "${TABLE}: done — ${ROW_COUNT} row(s) synced (duplicates silently skipped)."
  else
    echo "Error: ${TABLE} prod API returned HTTP $HTTP_STATUS"
    cat /tmp/sync-images-response.json
    exit 1
  fi
}

sync_table \
  "herb_images" \
  "herb_id,image_key" \
  "SELECT json_agg(json_build_object('herb_id', herb_id, 'image_key', image_key, 'thumbnail_key', thumbnail_key) ORDER BY created_at) FROM herbal.herb_images;" \
  "SELECT 'INSERT INTO herbal.herb_images (herb_id, image_key, thumbnail_key) VALUES (' || herb_id || ', ' || quote_literal(image_key) || ', ' || COALESCE(quote_literal(thumbnail_key), 'NULL') || ') ON CONFLICT (herb_id, image_key) DO UPDATE SET thumbnail_key = EXCLUDED.thumbnail_key;' FROM herbal.herb_images ORDER BY created_at;" \
  "herb_images_sync.sql" \
  "merge-duplicates"

# recipe_images: recipe ids differ between local and prod (most recipes were inserted in a different order),
# so match recipes by name and send prod's id instead of copying the local recipe_id.
sync_recipe_images() {
  ROW_COUNT=$(PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "SELECT COUNT(*) FROM herbal.recipe_images;")
  if [ "$ROW_COUNT" = "0" ]; then
    echo "recipe_images: no rows - skipping."
    return
  fi

  # Name-based SQL sync file (works against any DB regardless of recipe ids)
  PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "SELECT 'INSERT INTO herbal.recipe_images (recipe_id, image_key) SELECT id, ' || quote_literal(ri.image_key) || ' FROM herbal.recipes WHERE name = ' || quote_literal(r.name) || ' ON CONFLICT (recipe_id) DO UPDATE SET image_key = EXCLUDED.image_key;' FROM herbal.recipe_images ri JOIN herbal.recipes r ON r.id = ri.recipe_id ORDER BY ri.created_at;" \
    > "$ROOT_DIR/supabase/recipe_images_sync.sql"

  LOCAL_JSON=$(PGPASSWORD=postgres "$LOCAL_PG" -h 127.0.0.1 -p 54322 -U postgres -d postgres -t -A \
    -c "SELECT json_agg(json_build_object('name', r.name, 'image_key', ri.image_key) ORDER BY ri.created_at) FROM herbal.recipe_images ri JOIN herbal.recipes r ON r.id = ri.recipe_id;")

  # Read with the anon key: in prod, service_role has no grant on herbal.recipes (anon has public SELECT)
  RECIPES_STATUS=$(curl -s -o /tmp/sync-images-recipes.json -w "%{http_code}" \
    "${NEXT_PUBLIC_SUPABASE_URL}/rest/v1/recipes?select=id,name" \
    -H "apikey: ${NEXT_PUBLIC_SUPABASE_ANON_KEY}" \
    -H "Authorization: Bearer ${NEXT_PUBLIC_SUPABASE_ANON_KEY}" \
    -H "Accept-Profile: herbal")
  if [ "$RECIPES_STATUS" != "200" ]; then
    echo "Error: could not fetch prod recipes (HTTP $RECIPES_STATUS)"
    cat /tmp/sync-images-recipes.json
    exit 1
  fi
  PROD_RECIPES=$(cat /tmp/sync-images-recipes.json)

  MISSING=$(jq -r --argjson prod "$PROD_RECIPES" \
    '($prod | map({(.name): .id}) | add) as $ids | .[] | select($ids[.name] == null) | .name' <<< "$LOCAL_JSON")
  if [ -n "$MISSING" ]; then
    echo "recipe_images: these recipes are not in prod yet, skipping their images:"
    echo "$MISSING" | sed 's/^/  - /'
  fi

  JSON=$(jq -c --argjson prod "$PROD_RECIPES" \
    '($prod | map({(.name): .id}) | add) as $ids | [.[] | select($ids[.name] != null) | {recipe_id: $ids[.name], image_key}]' <<< "$LOCAL_JSON")
  SEND_COUNT=$(jq 'length' <<< "$JSON")
  if [ "$SEND_COUNT" = "0" ]; then
    echo "recipe_images: nothing to sync."
    return
  fi

  echo "Syncing recipe_images: ${SEND_COUNT} row(s)..."
  HTTP_STATUS=$(curl -s -o /tmp/sync-images-response.json -w "%{http_code}" \
    -X POST "${NEXT_PUBLIC_SUPABASE_URL}/rest/v1/recipe_images?on_conflict=recipe_id" \
    -H "apikey: ${SUPABASE_SERVICE_ROLE_KEY}" \
    -H "Authorization: Bearer ${SUPABASE_SERVICE_ROLE_KEY}" \
    -H "Content-Type: application/json" \
    -H "Content-Profile: herbal" \
    -H "Prefer: resolution=merge-duplicates,return=minimal" \
    -d "$JSON")

  if [ "$HTTP_STATUS" = "200" ] || [ "$HTTP_STATUS" = "201" ]; then
    echo "recipe_images: done - ${SEND_COUNT} row(s) upserted (matched to prod recipes by name)."
  else
    echo "Error: recipe_images prod API returned HTTP $HTTP_STATUS"
    cat /tmp/sync-images-response.json
    exit 1
  fi
}

sync_recipe_images
