--VIP Customers
WITH revenue_ranked AS (
    SELECT
        customerid,
        monetary,
        segment,
        recency,
        frequency,
        rfm_score,
        ROUND(
            (PERCENT_RANK() OVER (ORDER BY monetary) * 100)::NUMERIC
        , 1) AS revenue_percentile
    FROM rfm_segments
)
SELECT
    customerid,
    ROUND(monetary::NUMERIC, 2)     AS lifetime_value,
    segment,
    recency                         AS days_since_purchase,
    frequency                       AS total_orders,
    rfm_score,
    revenue_percentile
FROM revenue_ranked
WHERE revenue_percentile >= 80
ORDER BY monetary DESC;

--Q2 At-Risk Win-Back List
SELECT
    r.customerid,
    r.recency                               AS days_inactive,
    r.frequency                             AS lifetime_orders,
    ROUND(r.monetary::NUMERIC, 2)           AS lifetime_value,
    r.r_score,
    r.f_score,
    r.m_score,
    r.rfm_score,
    r.cluster_label,
    CASE
        WHEN r.recency < 90                 THEN 'Just Became At-Risk'
        WHEN r.recency BETWEEN 90  AND 180  THEN 'Warming Up'
        WHEN r.recency BETWEEN 181 AND 365  THEN 'Getting Cold'
        WHEN r.recency > 365                THEN 'Critical'
    END AS urgency
FROM rfm_segments r
WHERE r.segment = 'At Risk (High Value)'
ORDER BY r.monetary DESC;

-- Q3 Repeat vs One-Time Buyers
WITH customer_orders AS (
    SELECT
        customerid,
        COUNT(DISTINCT invoiceno)       AS order_count,
        SUM(totalprice)                 AS customer_revenue
    FROM transactions
    GROUP BY customerid
),
classified AS (
    SELECT
        customerid,
        customer_revenue,
        order_count,
        CASE
            WHEN order_count > 1 THEN 'Repeat Buyer'
            ELSE 'One-Time Buyer'
        END AS buyer_type
    FROM customer_orders
)
SELECT
    buyer_type,
    COUNT(*)                                                        AS customers,
    ROUND(AVG(order_count)::NUMERIC, 1)                             AS avg_orders,
    ROUND(SUM(customer_revenue)::NUMERIC, 2)                        AS total_revenue,
    ROUND(
        (SUM(customer_revenue) * 100.0
        / NULLIF(SUM(SUM(customer_revenue)) OVER(), 0))::NUMERIC
    , 1)                                                            AS pct_of_revenue
FROM classified
GROUP BY buyer_type
ORDER BY total_revenue DESC;


--Q4 — Segment Action Plan

SELECT
    segment,
    customers,
    avg_recency                                         AS avg_days_inactive,
    avg_frequency                                       AS avg_orders,
    ROUND(total_revenue::NUMERIC, 0)                    AS total_revenue,
    ROUND(
        (total_revenue / NULLIF(customers, 0))::NUMERIC
    , 0)                                                AS avg_revenue_per_customer,
    pct_revenue                                         AS revenue_pct,
    recommended_action,
    CASE segment
        WHEN 'Champions'            THEN 1
        WHEN 'At Risk (High Value)' THEN 2
        WHEN 'Loyal Customers'      THEN 3
        WHEN 'New Customers'        THEN 4
        WHEN 'Need Attention'       THEN 5
        WHEN 'Promising'            THEN 6
        WHEN 'Hibernating / Lost'   THEN 7
        ELSE 8
    END AS budget_priority
FROM segment_action_plan
ORDER BY budget_priority;


-- Q5 — Revenue at Risk

SELECT
    'At Risk (High Value)'                              AS segment,
    COUNT(*)                                            AS customers_at_risk,
    ROUND(SUM(monetary)::NUMERIC, 0)                    AS revenue_at_risk,
    ROUND(AVG(monetary)::NUMERIC, 0)                    AS avg_value_per_customer,
    ROUND(
        (SUM(monetary) * 100.0
        / NULLIF((SELECT SUM(monetary) FROM rfm_segments), 0))::NUMERIC
    , 1)                                                AS pct_of_total_revenue,
    ROUND(AVG(recency)::NUMERIC, 0)                     AS avg_days_inactive,
    ROUND(AVG(frequency)::NUMERIC, 1)                   AS avg_lifetime_orders
FROM rfm_segments
WHERE segment = 'At Risk (High Value)';





CREATE OR REPLACE VIEW vw_kpi_summary AS
SELECT
    COUNT(DISTINCT customerid)                                          AS total_customers,
    ROUND(SUM(monetary)::NUMERIC, 0)                                    AS total_revenue,
    ROUND(AVG(monetary)::NUMERIC, 0)                                    AS avg_customer_value,
    COUNT(*) FILTER (WHERE segment = 'Champions')                       AS champions_count,
    COUNT(*) FILTER (WHERE segment = 'At Risk (High Value)')            AS at_risk_count,
    COUNT(*) FILTER (WHERE segment = 'Hibernating / Lost')              AS hibernating_count,
    ROUND(
        SUM(monetary) FILTER (WHERE segment = 'At Risk (High Value)')::NUMERIC
    , 0)                                                                AS revenue_at_risk,
    ROUND(
        (SUM(monetary) FILTER (WHERE segment = 'At Risk (High Value)')
        * 100.0 / NULLIF(SUM(monetary), 0))::NUMERIC
    , 1)                                                                AS pct_revenue_at_risk
FROM rfm_segments;


CREATE OR REPLACE VIEW vw_revenue_by_segment AS
SELECT
    segment,
    COUNT(*)                                                AS customers,
    ROUND(SUM(monetary)::NUMERIC, 0)                        AS total_revenue,
    ROUND(AVG(monetary)::NUMERIC, 0)                        AS avg_monetary,
    ROUND(AVG(recency)::NUMERIC, 0)                         AS avg_recency,
    ROUND(AVG(frequency)::NUMERIC, 1)                       AS avg_frequency,
    ROUND(
        (SUM(monetary) * 100.0
        / SUM(SUM(monetary)) OVER())::NUMERIC
    , 1)                                                    AS pct_of_revenue
FROM rfm_segments
GROUP BY segment;


CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT
    DATE_TRUNC('month', invoicedate)            AS month,
    TO_CHAR(invoicedate, 'Mon YYYY')            AS month_label,
    COUNT(DISTINCT invoiceno)                    AS total_orders,
    COUNT(DISTINCT customerid)                   AS active_customers,
    ROUND(SUM(totalprice)::NUMERIC, 2)           AS monthly_revenue,
    ROUND(AVG(totalprice)::NUMERIC, 2)           AS avg_order_value
FROM transactions
GROUP BY
    DATE_TRUNC('month', invoicedate),
    TO_CHAR(invoicedate, 'Mon YYYY')
ORDER BY month;


CREATE OR REPLACE VIEW vw_country_revenue AS
SELECT
    country,
    COUNT(DISTINCT customerid)              AS customers,
    COUNT(DISTINCT invoiceno)               AS orders,
    ROUND(SUM(totalprice)::NUMERIC, 2)      AS revenue,
    ROUND(
        (SUM(totalprice) * 100.0
        / SUM(SUM(totalprice)) OVER())::NUMERIC
    , 1)                                    AS pct_of_revenue
FROM transactions
GROUP BY country
ORDER BY revenue DESC;


CREATE OR REPLACE VIEW vw_customer_detail AS
SELECT
    r.customerid,
    r.recency,
    r.frequency,
    ROUND(r.monetary::NUMERIC, 2)           AS monetary,
    r.r_score,
    r.f_score,
    r.m_score,
    r.rfm_score,
    r.rfm_total,
    r.segment,
    r.cluster_label,
    s.recommended_action
FROM rfm_segments r
LEFT JOIN segment_action_plan s ON r.segment = s.segment;


CREATE OR REPLACE VIEW vw_winback_list AS
SELECT
    r.customerid,
    r.recency                               AS days_inactive,
    r.frequency                             AS lifetime_orders,
    ROUND(r.monetary::NUMERIC, 2)           AS lifetime_value,
    r.rfm_score,
    r.cluster_label,
    CASE
        WHEN r.recency < 90                 THEN 'Just Became At-Risk'
        WHEN r.recency BETWEEN 90  AND 180  THEN 'Warming Up'
        WHEN r.recency BETWEEN 181 AND 365  THEN 'Getting Cold'
        WHEN r.recency > 365                THEN 'Critical'
    END                                     AS urgency_level
FROM rfm_segments r
WHERE r.segment = 'At Risk (High Value)'
ORDER BY r.monetary DESC;

SELECT table_name AS view_name
FROM information_schema.views
WHERE table_schema = 'public'
ORDER BY table_name;

CREATE OR REPLACE VIEW vw_winback_list AS
SELECT
    r.customerid,
    r.recency                               AS days_inactive,
    r.frequency                             AS lifetime_orders,
    ROUND(r.monetary::NUMERIC, 2)           AS lifetime_value,
    r.rfm_score,
    r.cluster_label,
    CASE
        WHEN r.recency BETWEEN 181 AND 365  THEN 'Getting Cold'
        WHEN r.recency > 365                THEN 'Critical'
    END                                     AS urgency_level,
    CASE
        WHEN r.recency BETWEEN 181 AND 365  THEN 1
        WHEN r.recency > 365                THEN 2
    END                                     AS urgency_rank
FROM rfm_segments r
WHERE r.segment = 'At Risk (High Value)'
ORDER BY r.monetary DESC;