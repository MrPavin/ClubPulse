# ClubPulse

A **SQL analytics database for a college coding club**: members, events, registrations, hackathon teams and judge scores,
plus eight analysis queries that answer the questions a club committee actually asks.

Written for SQLite 3.25 or newer (window functions required). The SQL is standard enough to port to PostgreSQL or MySQL 8
with small changes to date functions (`strftime`, `date()`).

## What it demonstrates

| Skill | Where |
|---|---|
| Schema design, keys, `CHECK` and `UNIQUE` constraints | `schema.sql` |
| Triggers enforcing business rules (capacity, future attendance, team eligibility) | `schema.sql` |
| Views for reusable logic | `v_event_funnel`, `v_team_totals` |
| CTEs and multi-step analysis | `queries/02`, `03`, `04`, `06` |
| Window functions: `DENSE_RANK`, `ROW_NUMBER`, `LAG`, running `SUM`/`AVG` | `queries/03`, `04`, `08` |
| Gaps-and-islands streak detection | `queries/04_attendance_streaks.sql` |
| Cohort retention analysis | `queries/02_retention_cohorts.sql` |
| Pivoting with conditional aggregation | `queries/07_department_mix.sql` |
| Anti-joins with `NOT EXISTS` | `queries/06_dormant_members.sql` |

## Data model

```
members --< registrations >-- events --< teams >-- scores
   |                                        |
   +-------------- team_members ------------+
```

- `registrations` holds one row per member per event, with an `attended` flag and optional 1 to 5 `rating`.
- `teams`, `team_members` and `scores` model hackathon judging (three criteria, 0 to 10 points each).

## Run it

Requires the `sqlite3` command-line tool.

```bash
./run.sh              # builds clubpulse.db and prints every query result
./tests/run_tests.sh  # integrity checks, trigger tests, and a smoke run of each query
```

The sample data (70 members, 12 events, 534 registrations, 20 hackathon teams) is synthetic and reproducible:

```bash
python3 tools/generate_seed.py > seed.sql
```

## The eight questions

1. **Event funnel:** fill rate, show-up rate and average rating per event
2. **Retention cohorts:** do members who join in a month keep coming back in the following months?
3. **Hackathon podium:** top three teams per hackathon, handling ties
4. **Attendance streaks:** who attended the most events in a row?
5. **No-show risk:** members who register but do not turn up
6. **Dormant members:** nobody seen in the last 90 days of data
7. **Department mix:** which departments attend which event types
8. **Running attendance:** cumulative total and three-event moving average

## Sample output

```
$ sqlite3 -header -column clubpulse.db < queries/03_hackathon_leaderboard.sql
title                 place  team_name          total_points
--------------------  -----  -----------------  ------------
Build Week Hackathon  1      Merge Conflict     28
Build Week Hackathon  2      Rubber Ducks       27
Build Week Hackathon  3      Async Avengers     25
Monsoon Hackfest      1      Segfault Squad     27
Monsoon Hackfest      2      Rubber Ducks       24
Monsoon Hackfest      2      Stack Overflowers  24
Monsoon Hackfest      3      Lambda Llamas      23
```
