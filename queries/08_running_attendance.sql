-- Q8. Cumulative attendance over the year with a moving average of the last three events.
SELECT event_date,
       title,
       attended,
       SUM(attended) OVER (ORDER BY event_date, event_id)                                        AS cumulative_attended,
       ROUND(AVG(attended) OVER (ORDER BY event_date, event_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS moving_avg_3,
       attended - LAG(attended) OVER (ORDER BY event_date, event_id)                              AS change_vs_previous
FROM v_event_funnel
ORDER BY event_date, event_id;
