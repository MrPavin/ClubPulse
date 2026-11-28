-- Q5. Members who keep registering but not turning up: candidates for a reminder message.
-- At least three registrations and a no-show rate of 50% or more.
SELECT m.full_name,
       m.email,
       COUNT(*)                                        AS registrations,
       SUM(1 - r.attended)                             AS no_shows,
       ROUND(100.0 * SUM(1 - r.attended) / COUNT(*), 1) AS no_show_pct
FROM registrations r
JOIN members m ON m.member_id = r.member_id
GROUP BY r.member_id
HAVING COUNT(*) >= 3 AND 100.0 * SUM(1 - r.attended) / COUNT(*) >= 50
ORDER BY no_show_pct DESC, registrations DESC, m.full_name;
