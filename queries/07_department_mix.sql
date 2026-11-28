-- Q7. Which departments attend which kinds of events? A pivot built with conditional aggregation.
SELECT m.department,
       SUM(CASE WHEN e.event_type = 'workshop'  THEN 1 ELSE 0 END) AS workshops,
       SUM(CASE WHEN e.event_type = 'talk'      THEN 1 ELSE 0 END) AS talks,
       SUM(CASE WHEN e.event_type = 'contest'   THEN 1 ELSE 0 END) AS contests,
       SUM(CASE WHEN e.event_type = 'hackathon' THEN 1 ELSE 0 END) AS hackathons,
       COUNT(*)                                                    AS total_attendances,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS share_pct
FROM registrations r
JOIN members m ON m.member_id = r.member_id
JOIN events  e ON e.event_id  = r.event_id
WHERE r.attended = 1
GROUP BY m.department
ORDER BY total_attendances DESC;
