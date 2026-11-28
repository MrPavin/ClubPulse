-- Q3. Podium for each hackathon using window functions.
-- DENSE_RANK keeps ties on the same place; the outer query keeps the top three places per event.
WITH ranked AS (
    SELECT e.title,
           tt.team_name,
           tt.total_points,
           DENSE_RANK() OVER (PARTITION BY tt.event_id ORDER BY tt.total_points DESC) AS place
    FROM v_team_totals tt
    JOIN events e ON e.event_id = tt.event_id
)
SELECT title, place, team_name, total_points
FROM ranked
WHERE place <= 3
ORDER BY title, place, team_name;
