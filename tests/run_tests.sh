#!/usr/bin/env bash
# Integrity and business-rule tests. Each check prints PASS/FAIL; exit code is non-zero on any failure.
set -uo pipefail
cd "$(dirname "$0")/.."
DB=$(mktemp -u).db
sqlite3 "$DB" < schema.sql && sqlite3 "$DB" < seed.sql || { echo "FAIL load"; exit 1; }
fail=0
check() { # name expected actual
    if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1 (expected $2, got $3)"; fail=1; fi
}
q() { sqlite3 "$DB" "PRAGMA foreign_keys=ON; $1" 2>&1 | tail -1; }

check "foreign keys consistent" "" "$(sqlite3 "$DB" 'PRAGMA foreign_key_check;')"
check "no event over capacity" "0" "$(q 'SELECT COUNT(*) FROM v_event_funnel WHERE registered > capacity;')"
check "ratings only from attendees" "0" "$(q 'SELECT COUNT(*) FROM registrations WHERE rating IS NOT NULL AND attended = 0;')"
check "every team has 3 members" "0" "$(q 'SELECT COUNT(*) FROM (SELECT team_id FROM team_members GROUP BY team_id HAVING COUNT(*) <> 3);')"
check "every team scored on 3 criteria" "0" "$(q 'SELECT COUNT(*) FROM (SELECT team_id FROM scores GROUP BY team_id HAVING COUNT(*) <> 3);')"

# triggers and constraints, exercised on scratch events so seed data stays untouched
sqlite3 "$DB" "INSERT INTO events VALUES (99,'Tiny','talk','2027-01-01','Lab',1); INSERT INTO registrations VALUES (9001,99,1,'2026-12-30',0,NULL);
               INSERT INTO events VALUES (98,'Roomy','talk','2027-01-02','Lab',5); INSERT INTO registrations VALUES (9004,98,1,'2026-12-30',0,NULL);"
check "capacity trigger blocks overflow" "1" "$(sqlite3 "$DB" "INSERT INTO registrations VALUES (9002,99,2,'2026-12-30',0,NULL);" 2>&1 | grep -c 'event is full')"
check "future attendance trigger" "1" "$(sqlite3 "$DB" "UPDATE registrations SET attended=1 WHERE registration_id=9001;" 2>&1 | grep -c 'future event')"
check "duplicate registration rejected" "1" "$(sqlite3 "$DB" "INSERT INTO registrations VALUES (9003,98,1,'2026-12-30',0,NULL);" 2>&1 | grep -c 'UNIQUE')"
check "team member must have attended" "1" "$(sqlite3 "$DB" "INSERT INTO team_members VALUES (1, 1000);" 2>&1 | grep -c -E 'must have attended|FOREIGN KEY')"

# every query file must run without error
for f in queries/*.sql; do
    check "query runs: $f" "0" "$(sqlite3 "$DB" < "$f" >/dev/null 2>&1; echo $?)"
done
rm -f "$DB"
[ $fail -eq 0 ] && echo "ALL TESTS PASSED" || { echo "SOME TESTS FAILED"; exit 1; }
