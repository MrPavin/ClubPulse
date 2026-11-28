-- Q4. Longest run of consecutive attended events per member (the classic "gaps and islands" problem).
-- Number every event overall, number the events each member attended, and subtract: members in the same
-- unbroken run share the same difference.
WITH event_order AS (
    SELECT event_id, ROW_NUMBER() OVER (ORDER BY event_date, event_id) AS event_seq FROM events
),
attended AS (
    SELECT r.member_id,
           eo.event_seq,
           ROW_NUMBER() OVER (PARTITION BY r.member_id ORDER BY eo.event_seq) AS attend_seq
    FROM registrations r
    JOIN event_order eo ON eo.event_id = r.event_id
    WHERE r.attended = 1
),
runs AS (
    SELECT member_id, event_seq - attend_seq AS island, COUNT(*) AS streak
    FROM attended
    GROUP BY member_id, event_seq - attend_seq
)
SELECT m.full_name, m.department, MAX(r.streak) AS longest_streak
FROM runs r
JOIN members m ON m.member_id = r.member_id
GROUP BY r.member_id
HAVING MAX(r.streak) >= 3
ORDER BY longest_streak DESC, m.full_name
LIMIT 10;
