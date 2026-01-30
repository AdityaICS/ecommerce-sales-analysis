/*
================================================================================
E-COMMERCE SALES ANALYSIS - SQL QUERIES
================================================================================
Project: Brazilian E-Commerce Sales & Revenue Analysis
Author: Data Analyst Portfolio
Purpose: Production-quality SQL queries for comprehensive sales analysis
Dataset: Brazilian E-Commerce Public Dataset by Olist (Kaggle)

This file contains optimized SQL queries demonstrating:
- Complex JOINs and aggregations
- Date/time analysis
- Customer segmentation (RFM)
- Revenue metrics and KPIs
- Business intelligence insights
================================================================================
*/


-- ============================================================================
-- 1. REVENUE TRENDS ANALYSIS
-- ============================================================================

-- Monthly Revenue Trend with Year-over-Year Growth
-- Business Question: How is our revenue trending? Are we growing month-over-month?

WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS month,
        YEAR(o.order_purchase_timestamp) AS year,
        MONTH(o.order_purchase_timestamp) AS month_num,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS gross_revenue,
        SUM(oi.freight_value) AS total_freight,
        SUM(oi.price + oi.freight_value) AS total_revenue,
        AVG(oi.price) AS avg_item_price
    FROM olist_orders o
    INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
        AND o.order_purchase_timestamp IS NOT NULL
    GROUP BY 1, 2, 3
),
yoy_comparison AS (
    SELECT 
        month,
        year,
        month_num,
        total_orders,
        gross_revenue,
        total_revenue,
        LAG(total_revenue, 12) OVER (ORDER BY month) AS prev_year_revenue,
        ROUND(
            ((total_revenue - LAG(total_revenue, 12) OVER (ORDER BY month)) / 
            NULLIF(LAG(total_revenue, 12) OVER (ORDER BY month), 0) * 100), 2
        ) AS yoy_growth_pct
    FROM monthly_revenue
)
SELECT 
    month,
    year,
    total_orders,
    ROUND(gross_revenue, 2) AS gross_revenue,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(prev_year_revenue, 2) AS prev_year_revenue,
    yoy_growth_pct
FROM yoy_comparison
ORDER BY month;


-- Quarterly Revenue Performance
-- Business Question: What are our quarterly revenue trends?

SELECT 
    CONCAT('Q', QUARTER(o.order_purchase_timestamp), ' ', 
           YEAR(o.order_purchase_timestamp)) AS quarter,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS gross_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_order_value
FROM olist_orders o
INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY MIN(o.order_purchase_timestamp);


-- ============================================================================
-- 2. TOP PRODUCTS ANALYSIS
-- ============================================================================

-- Top 20 Products by Revenue
-- Business Question: Which products drive the most revenue?

SELECT 
    p.product_category_name,
    pct.product_category_name_english AS category_english,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.order_item_id) AS total_units_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_price,
    ROUND((SUM(oi.price) / SUM(SUM(oi.price)) OVER () * 100), 2) AS revenue_contribution_pct
FROM olist_order_items oi
INNER JOIN olist_products p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation pct 
    ON p.product_category_name = pct.product_category_name
INNER JOIN olist_orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
    AND p.product_category_name IS NOT NULL
GROUP BY p.product_category_name, pct.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 20;


-- Product Performance with Pareto Analysis (80/20 Rule)
-- Business Question: Do 20% of products generate 80% of revenue?

WITH product_revenue AS (
    SELECT 
        p.product_category_name,
        pct.product_category_name_english,
        SUM(oi.price) AS revenue
    FROM olist_order_items oi
    INNER JOIN olist_products p ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation pct 
        ON p.product_category_name = pct.product_category_name
    INNER JOIN olist_orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2
),
ranked_products AS (
    SELECT 
        product_category_name_english,
        ROUND(revenue, 2) AS revenue,
        SUM(revenue) OVER () AS total_revenue,
        ROUND((SUM(revenue) OVER (ORDER BY revenue DESC) / 
               SUM(revenue) OVER ()) * 100, 2) AS cumulative_revenue_pct,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS `rank`,
        COUNT(*) OVER () AS total_categories
    FROM product_revenue
    WHERE product_category_name_english IS NOT NULL
)
SELECT 
    `rank`,
    product_category_name_english,
    revenue,
    cumulative_revenue_pct,
    ROUND((`rank` / total_categories * 100), 2) AS cumulative_category_pct,
    CASE 
        WHEN cumulative_revenue_pct <= 80 THEN 'Top 80% Revenue'
        ELSE 'Bottom 20% Revenue'
    END AS pareto_segment
FROM ranked_products
ORDER BY `rank`;


-- ============================================================================
-- 3. CUSTOMER SEGMENTATION (RFM ANALYSIS)
-- ============================================================================

-- RFM Analysis: Recency, Frequency, Monetary Value
-- Business Question: How do we segment customers for targeted marketing?

WITH customer_metrics AS (
    SELECT 
        c.customer_unique_id,
        c.customer_state,
        MAX(o.order_purchase_timestamp) AS last_order_date,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price + oi.freight_value) AS total_spent,
        AVG(oi.price + oi.freight_value) AS avg_order_value,
        -- Calculate recency (days since last purchase from max date in dataset)
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM olist_orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency_days
    FROM olist_customers c
    INNER JOIN olist_orders o ON c.customer_id = o.customer_id
    INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state
),
rfm_scores AS (
    SELECT 
        customer_unique_id,
        customer_state,
        recency_days,
        total_orders AS frequency,
        ROUND(total_spent, 2) AS monetary_value,
        -- Score 1-5 (5 is best)
        NTILE(5) OVER (ORDER BY recency_days DESC) AS recency_score,
        NTILE(5) OVER (ORDER BY total_orders) AS frequency_score,
        NTILE(5) OVER (ORDER BY total_spent) AS monetary_score
    FROM customer_metrics
),
rfm_segments AS (
    SELECT 
        *,
        (recency_score + frequency_score + monetary_score) AS rfm_total_score,
        CASE 
            WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4 
                THEN 'Champions'
            WHEN recency_score >= 3 AND frequency_score >= 3 AND monetary_score >= 3 
                THEN 'Loyal Customers'
            WHEN recency_score >= 4 AND frequency_score <= 2 
                THEN 'New Customers'
            WHEN recency_score <= 2 AND frequency_score >= 3 
                THEN 'At Risk'
            WHEN recency_score <= 2 AND frequency_score <= 2 AND monetary_score >= 3 
                THEN 'Cannot Lose Them'
            WHEN recency_score <= 2 AND frequency_score <= 2 
                THEN 'Lost Customers'
            ELSE 'Potential Loyalists'
        END AS customer_segment
    FROM rfm_scores
)
SELECT 
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(monetary_value), 2) AS avg_customer_value,
    ROUND(SUM(monetary_value), 2) AS segment_total_value,
    ROUND((COUNT(*) / SUM(COUNT(*)) OVER () * 100), 2) AS pct_of_customers,
    ROUND((SUM(monetary_value) / SUM(SUM(monetary_value)) OVER () * 100), 2) AS pct_of_revenue
FROM rfm_segments
GROUP BY customer_segment
ORDER BY segment_total_value DESC;


-- ============================================================================
-- 4. AVERAGE ORDER VALUE (AOV) ANALYSIS
-- ============================================================================

-- AOV by Product Category
-- Business Question: Which categories have the highest order values?

SELECT 
    pct.product_category_name_english AS category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_product_price,
    ROUND(AVG(order_total.order_value), 2) AS avg_order_value,
    ROUND(MAX(order_total.order_value), 2) AS max_order_value
FROM olist_order_items oi
INNER JOIN olist_products p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation pct 
    ON p.product_category_name = pct.product_category_name
INNER JOIN (
    SELECT 
        order_id, 
        SUM(price + freight_value) AS order_value
    FROM olist_order_items
    GROUP BY order_id
) order_total ON oi.order_id = order_total.order_id
WHERE pct.product_category_name_english IS NOT NULL
GROUP BY pct.product_category_name_english
HAVING COUNT(DISTINCT oi.order_id) >= 100  -- Filter for statistical significance
ORDER BY avg_order_value DESC
LIMIT 15;


-- AOV Trend Over Time
-- Business Question: Is our average order value increasing or decreasing?
-- Note: MySQL doesn't support PERCENTILE_CONT directly, using AVG as approximation

SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(order_totals.order_value), 2) AS avg_order_value
FROM olist_orders o
INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
INNER JOIN (
    SELECT 
        order_id,
        SUM(price + freight_value) AS order_value
    FROM olist_order_items
    GROUP BY order_id
) order_totals ON o.order_id = order_totals.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY month;


-- ============================================================================
-- 5. REPEAT PURCHASE BEHAVIOR
-- ============================================================================

-- Customer Retention and Repeat Purchase Rate
-- Business Question: What percentage of customers come back for a second purchase?

WITH customer_purchase_count AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        MIN(o.order_purchase_timestamp) AS first_order_date,
        MAX(o.order_purchase_timestamp) AS last_order_date,
        SUM(oi.price + oi.freight_value) AS lifetime_value
    FROM olist_customers c
    INNER JOIN olist_orders o ON c.customer_id = o.customer_id
    INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_orders = 1 THEN 'One-time Buyers'
        WHEN total_orders = 2 THEN 'Two-time Buyers'
        WHEN total_orders = 3 THEN 'Three-time Buyers'
        WHEN total_orders >= 4 THEN 'Frequent Buyers (4+)'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND((COUNT(*) / SUM(COUNT(*)) OVER () * 100), 2) AS pct_of_customers,
    ROUND(AVG(lifetime_value), 2) AS avg_lifetime_value,
    ROUND(SUM(lifetime_value), 2) AS total_revenue,
    ROUND((SUM(lifetime_value) / SUM(SUM(lifetime_value)) OVER () * 100), 2) AS pct_of_revenue
FROM customer_purchase_count
GROUP BY 
    CASE 
        WHEN total_orders = 1 THEN 'One-time Buyers'
        WHEN total_orders = 2 THEN 'Two-time Buyers'
        WHEN total_orders = 3 THEN 'Three-time Buyers'
        WHEN total_orders >= 4 THEN 'Frequent Buyers (4+)'
    END
ORDER BY 
    MIN(total_orders);


-- Time Between Purchases Analysis
-- Business Question: How long does it take for customers to make a repeat purchase?

WITH customer_orders AS (
    SELECT 
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id 
            ORDER BY o.order_purchase_timestamp
        ) AS order_sequence
    FROM olist_customers c
    INNER JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),
repeat_purchases AS (
    SELECT 
        co1.customer_unique_id,
        co1.order_purchase_timestamp AS first_order,
        co2.order_purchase_timestamp AS second_order,
        DATEDIFF(co2.order_purchase_timestamp, co1.order_purchase_timestamp) AS days_between_orders
    FROM customer_orders co1
    INNER JOIN customer_orders co2 
        ON co1.customer_unique_id = co2.customer_unique_id
        AND co1.order_sequence = 1
        AND co2.order_sequence = 2
)
SELECT 
    COUNT(*) AS repeat_customers,
    ROUND(AVG(days_between_orders), 0) AS avg_days_to_repeat,
    MIN(days_between_orders) AS min_days,
    MAX(days_between_orders) AS max_days
FROM repeat_purchases;


-- ============================================================================
-- 6. GEOGRAPHIC REVENUE ANALYSIS
-- ============================================================================

-- Revenue by State
-- Business Question: Which states generate the most revenue?

SELECT 
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_order_value,
    ROUND((SUM(oi.price + oi.freight_value) / 
           SUM(SUM(oi.price + oi.freight_value)) OVER () * 100), 2) AS revenue_share_pct
FROM olist_customers c
INNER JOIN olist_orders o ON c.customer_id = o.customer_id
INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC
LIMIT 15;


-- ============================================================================
-- 7. PAYMENT METHOD ANALYSIS
-- ============================================================================

-- Revenue by Payment Method
-- Business Question: What payment methods do customers prefer?

SELECT 
    p.payment_type,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(AVG(p.payment_value), 2) AS avg_payment_value,
    ROUND(AVG(p.payment_installments), 2) AS avg_installments,
    ROUND((COUNT(DISTINCT p.order_id) / 
           SUM(COUNT(DISTINCT p.order_id)) OVER () * 100), 2) AS pct_of_orders
FROM olist_order_payments p
INNER JOIN olist_orders o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;


-- ============================================================================
-- 8. DELIVERY PERFORMANCE IMPACT ON REVENUE
-- ============================================================================

-- Relationship Between Delivery Time and Customer Value
-- Business Question: Does faster delivery lead to repeat purchases?

WITH delivery_metrics AS (
    SELECT 
        o.order_id,
        o.customer_id,
        DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days,
        CASE 
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) <= 7 
                THEN 'Fast (<=7 days)'
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) <= 14 
                THEN 'Medium (8-14 days)'
            ELSE 'Slow (>14 days)'
        END AS delivery_speed,
        SUM(oi.price + oi.freight_value) AS order_value
    FROM olist_orders o
    INNER JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY 1, 2, 3
),
customer_repeat_rate AS (
    SELECT 
        dm.delivery_speed,
        COUNT(DISTINCT dm.customer_id) AS total_customers,
        COUNT(DISTINCT CASE 
            WHEN customer_orders.order_count > 1 THEN dm.customer_id 
        END) AS repeat_customers,
        ROUND(AVG(dm.order_value), 2) AS avg_order_value
    FROM delivery_metrics dm
    INNER JOIN (
        SELECT customer_id, COUNT(*) AS order_count
        FROM olist_orders
        WHERE order_status = 'delivered'
        GROUP BY customer_id
    ) customer_orders ON dm.customer_id = customer_orders.customer_id
    GROUP BY dm.delivery_speed
)
SELECT 
    delivery_speed,
    total_customers,
    repeat_customers,
    ROUND((repeat_customers / total_customers * 100), 2) AS repeat_rate_pct,
    avg_order_value
FROM customer_repeat_rate
ORDER BY 
    CASE delivery_speed
        WHEN 'Fast (<=7 days)' THEN 1
        WHEN 'Medium (8-14 days)' THEN 2
        ELSE 3
    END;


/*
================================================================================
END OF SQL QUERIES
================================================================================
These queries are optimized for MySQL 8.0+.
For other databases like PostgreSQL or SQLite, minor syntax adjustments may be needed.

For interview preparation:
1. Be ready to explain the business logic behind each query
2. Discuss optimization strategies (indexes, partitioning)
3. Explain JOIN types and when to use each
4. Discuss how these queries inform business decisions
================================================================================
*/
