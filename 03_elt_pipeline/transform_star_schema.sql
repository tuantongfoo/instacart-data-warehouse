-- 03_elt_pipeline/transform_star_schema.sql
-- Idempotent ELT pipeline transforming raw_instacart into analytics_instacart
-- Includes data cleaning, validation filtering, and derived cumulative totals

-- 1. Build dim_products (Clean strings, handle missing lookups)
CREATE OR REPLACE TABLE `my-project-9260-1724235797186.analytics_instacart.dim_products` AS
SELECT
    CAST(p.product_id AS INT64) AS product_id,
    TRIM(p.product_name) AS product_name,
    CAST(a.aisle_id AS INT64) AS aisle_id,
    COALESCE(TRIM(a.aisle), 'Unknown') AS aisle,
    CAST(d.department_id AS INT64) AS department_id,
    COALESCE(TRIM(d.department), 'Unknown') AS department
FROM `my-project-9260-1724235797186.raw_instacart.products` p
LEFT JOIN `my-project-9260-1724235797186.raw_instacart.aisles` a ON p.aisle_id = a.aisle_id
LEFT JOIN `my-project-9260-1724235797186.raw_instacart.departments` d ON p.department_id = d.department_id
WHERE p.product_id IS NOT NULL;

-- 2. Build dim_time (Validate DOW 0-6 and Hour 0-23)
CREATE OR REPLACE TABLE `my-project-9260-1724235797186.analytics_instacart.dim_time` AS
SELECT DISTINCT
    (order_dow * 100 + order_hour_of_day) AS time_id,
    order_dow,
    CASE order_dow
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_name,
    order_dow IN (0, 6) AS is_weekend,
    order_hour_of_day,
    CASE
        WHEN order_hour_of_day BETWEEN 6 AND 11 THEN 'Morning (06-11)'
        WHEN order_hour_of_day BETWEEN 12 AND 17 THEN 'Afternoon (12-17)'
        WHEN order_hour_of_day BETWEEN 18 AND 22 THEN 'Evening (18-22)'
        ELSE 'Late Night (23-05)'
    END AS daypart
FROM `my-project-9260-1724235797186.raw_instacart.orders`
WHERE order_dow BETWEEN 0 AND 6
  AND order_hour_of_day BETWEEN 0 AND 23;

-- 3. Build fact_order_items (Combine prior & train sets, impute NULL days_since_prior_order, compute order totals)
CREATE OR REPLACE TABLE `my-project-9260-1724235797186.analytics_instacart.fact_order_items`
PARTITION BY RANGE_BUCKET(order_dow, GENERATE_ARRAY(0, 7, 1))
CLUSTER BY user_id, product_id AS
WITH unioned_items AS (
    SELECT order_id, product_id, add_to_cart_order, reordered, 'prior' AS eval_set
    FROM `my-project-9260-1724235797186.raw_instacart.order_products__prior`
    UNION ALL
    SELECT order_id, product_id, add_to_cart_order, reordered, 'train' AS eval_set
    FROM `my-project-9260-1724235797186.raw_instacart.order_products__train`
),
order_totals AS (
    SELECT
        order_id,
        COUNT(product_id) AS order_total_items,
        SUM(reordered) AS order_total_reordered_items
    FROM unioned_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    ui.product_id,
    o.user_id,
    (o.order_dow * 100 + o.order_hour_of_day) AS time_id,
    o.order_number,
    o.order_dow,
    o.order_hour_of_day,
    COALESCE(o.days_since_prior_order, 0) AS days_since_prior_order,
    ui.add_to_cart_order,
    ui.reordered,
    ot.order_total_items,
    ot.order_total_reordered_items,
    ui.eval_set
FROM `my-project-9260-1724235797186.raw_instacart.orders` o
INNER JOIN unioned_items ui ON o.order_id = ui.order_id
INNER JOIN order_totals ot ON o.order_id = ot.order_id
WHERE o.order_id IS NOT NULL
  AND o.user_id IS NOT NULL
  AND ui.product_id IS NOT NULL
  AND ui.add_to_cart_order > 0
  AND ui.reordered IN (0, 1);

-- 4. Build dim_customers (Cumulative lifetime purchases, reorder rate, and behavioral segment)
CREATE OR REPLACE TABLE `my-project-9260-1724235797186.analytics_instacart.dim_customers` AS
WITH customer_orders AS (
    SELECT
        user_id,
        order_id,
        order_number,
        days_since_prior_order,
        MAX(order_total_items) AS basket_size,
        MAX(order_total_reordered_items) AS reordered_items
    FROM `my-project-9260-1724235797186.analytics_instacart.fact_order_items`
    GROUP BY 1, 2, 3, 4
),
aggregated AS (
    SELECT
        user_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(basket_size) AS lifetime_items_purchased,
        SUM(reordered_items) AS lifetime_reordered_items,
        ROUND(AVG(basket_size), 2) AS avg_basket_size,
        ROUND(SAFE_DIVIDE(SUM(reordered_items), SUM(basket_size)), 4) AS lifetime_reorder_rate,
        ROUND(AVG(NULLIF(days_since_prior_order, 0)), 1) AS avg_days_between_orders
    FROM customer_orders
    GROUP BY user_id
)
SELECT
    *,
    CASE
        WHEN total_orders >= 20 AND lifetime_reorder_rate >= 0.60 THEN 'VIP Habitual Loyalists'
        WHEN total_orders >= 10 THEN 'Regular Repeat Shoppers'
        WHEN total_orders BETWEEN 5 AND 9 THEN 'Developing Shoppers'
        ELSE 'Occasional / Trial Shoppers'
    END AS customer_segment
FROM aggregated;
