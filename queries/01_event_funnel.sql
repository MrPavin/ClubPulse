-- Q1. Event funnel: how full was each event, and how many registrants actually came?
-- Uses the v_event_funnel view (LEFT JOIN + conditional aggregation + NULLIF to avoid divide-by-zero).
SELECT event_date, title, event_type, capacity, registered, attended, fill_pct, show_up_pct, avg_rating
FROM v_event_funnel
ORDER BY event_date;
