-- Q6. Dormant members: joined the club but have not attended anything in the last 90 days of the data.
-- Anchored to the latest event date so the result is reproducible, and uses NOT EXISTS (anti-join).
WITH horizon AS (SELECT MAX(event_date) AS last_event FROM events)
SELECT m.member_id, m.full_name, m.department, m.year_of_study,
       (SELECT MAX(e.event_date)
          FROM registrations r JOIN events e ON e.event_id = r.event_id
         WHERE r.member_id = m.member_id AND r.attended = 1) AS last_attended
FROM members m, horizon h
WHERE NOT EXISTS (
    SELECT 1
    FROM registrations r
    JOIN events e ON e.event_id = r.event_id
    WHERE r.member_id = m.member_id
      AND r.attended = 1
      AND e.event_date >= date(h.last_event, '-90 days'))
ORDER BY last_attended IS NULL, last_attended, m.full_name
LIMIT 15;
