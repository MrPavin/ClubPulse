#!/usr/bin/env bash
# Builds clubpulse.db from schema.sql + seed.sql, then runs every query in queries/.
set -euo pipefail
cd "$(dirname "$0")"
DB=clubpulse.db
rm -f "$DB"
sqlite3 "$DB" < schema.sql
sqlite3 "$DB" < seed.sql
for q in queries/*.sql; do
    echo
    echo "=== $q"
    sqlite3 -header -column "$DB" < "$q"
done
