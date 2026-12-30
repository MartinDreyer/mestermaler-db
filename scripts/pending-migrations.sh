#!/usr/bin/env bash
# Lists the migrations in this repo that a database hasn't applied yet. Reads only.
#   DB_URL=postgresql://... scripts/pending-migrations.sh
# The DB user needs nothing but SELECT on supabase_migrations.schema_migrations.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${DB_URL:?set DB_URL to a Postgres connection string}"

applied=$(psql "$DB_URL" -X -v ON_ERROR_STOP=1 -Atc "select version from supabase_migrations.schema_migrations order by version")
pending=()
known=" "
for file in supabase/migrations/*.sql; do
  name=$(basename "$file" .sql)
  known+="${name%%_*} "
  grep -qx "${name%%_*}" <<<"$applied" || pending+=("$name")
done
unknown=()
for version in $applied; do
  [[ "$known" == *" $version "* ]] || unknown+=("$version")
done

echo "## Migrations on the hosted project"
echo
if [ ${#pending[@]} -eq 0 ]; then
  echo "Nothing is pending."
else
  echo "**${#pending[@]} pending**, in the order they will run:"
  echo
  printf -- '- `%s`\n' "${pending[@]}"
fi
if [ ${#unknown[@]} -gt 0 ]; then
  echo
  echo "Applied to the database but missing in this repo (find out why before applying anything):"
  echo
  printf -- '- `%s`\n' "${unknown[@]}"
fi
