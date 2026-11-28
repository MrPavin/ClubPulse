-- Q2. Retention by join-month cohort.
-- For each month members joined, what share attended at least one event in the same month, and in each
-- of the next three months? Demonstrates CTEs, date arithmetic and conditional aggregation.
-- Only cohorts that joined from January 2026 are shown, because the club's first event was in January:
-- earlier joiners had nothing to attend in their own join month.
WITH cohort AS (
    SELECT member_id, strftime('%Y-%m', joined_on) AS cohort_month
    FROM members
    WHERE joined_on >= '2026-01-01'
),
activity AS (
    SELECT DISTINCT r.member_id, strftime('%Y-%m', e.event_date) AS active_month
    FROM registrations r
    JOIN events e ON e.event_id = r.event_id
    WHERE r.attended = 1
),
offsets AS (
    SELECT c.cohort_month,
           c.member_id,
           (CAST(substr(a.active_month, 1, 4) AS INTEGER) - CAST(substr(c.cohort_month, 1, 4) AS INTEGER)) * 12
         + (CAST(substr(a.active_month, 6, 2) AS INTEGER) - CAST(substr(c.cohort_month, 6, 2) AS INTEGER)) AS month_offset
    FROM cohort c
    JOIN activity a ON a.member_id = c.member_id
)
SELECT c.cohort_month,
       COUNT(DISTINCT c.member_id)                                                   AS members,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.month_offset = 0 THEN o.member_id END) / COUNT(DISTINCT c.member_id), 1) AS m0_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.month_offset = 1 THEN o.member_id END) / COUNT(DISTINCT c.member_id), 1) AS m1_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.month_offset = 2 THEN o.member_id END) / COUNT(DISTINCT c.member_id), 1) AS m2_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.month_offset = 3 THEN o.member_id END) / COUNT(DISTINCT c.member_id), 1) AS m3_pct
FROM cohort c
LEFT JOIN offsets o ON o.member_id = c.member_id
GROUP BY c.cohort_month
ORDER BY c.cohort_month;
