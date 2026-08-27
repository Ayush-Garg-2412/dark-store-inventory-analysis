-- Q1. Stockut rate by category
SELECT
    category,
    COUNT(DISTINCT sku_id)                              AS total_skus,
    SUM(stockout_flag)                                  AS stockout_days,
    ROUND(SUM(stockout_flag)*100.0 / COUNT(*), 2)       AS stockout_rate_pct,
    ROUND(SUM(units_wasted)*100.0 /
          NULLIF(SUM(units_sold)+SUM(units_wasted),0),2) AS wastage_rate_pct,
    ROUND(SUM(units_sold * price),0)                    AS total_gmv,
    ROUND(AVG(days_of_stock),1)                         AS avg_days_of_stock
FROM inventory
GROUP BY category
ORDER BY stockout_rate_pct DESC;



-- Q2. Top 15 higest risk SKUs right now
SELECT
    sku_id, sku_name, category,
    ROUND(current_stock, 0)       AS current_stock,
    ROUND(current_days_stock, 1)  AS days_remaining,
    lead_time,
    ROUND(current_rop, 0)         AS reorder_point,
    stockout_days,
    urgency,
    ROUND(current_stock * price, 0) AS gmv_at_risk
FROM sku_summary
WHERE urgency IN ('CRITICAL','WARNING')
ORDER BY current_days_stock ASC, gmv_at_risk DESC
LIMIT 15;



-- Q3. Weekly stockout trends
SELECT
    STRFTIME('%Y-W%W', date)        AS week,
    SUM(stockout_flag)              AS stockout_events,
    ROUND(AVG(days_of_stock),1)     AS avg_days_stock,
    ROUND(SUM(units_sold*price),0)  AS weekly_gmv
FROM inventory
GROUP BY week
ORDER BY week;