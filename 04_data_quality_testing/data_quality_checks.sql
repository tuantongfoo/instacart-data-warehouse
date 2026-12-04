-- 04_data_quality_testing/data_quality_checks.sql
-- Automated SQL assertions verifying completeness, uniqueness, referential integrity, and domain logic.
-- Every check must return 0 failed_records.

SELECT 'DQ-01: Null Primary/Foreign Keys in fact_order_items' AS check_name, COUNT(*) AS failed_records
FROM `my-project-9260-1724235797186.analytics_instacart.fact_order_items`
WHERE order_id IS NULL OR product_id IS NULL OR user_id IS NULL OR time_id IS NULL

UNION ALL

SELECT 'DQ-02: Duplicate (order_id, product_id) in fact_order_items' AS check_name, COUNT(*) AS failed_records
FROM (
    SELECT order_id, product_id
    FROM `my-project-9260-1724235797186.analytics_instacart.fact_order_items`
    GROUP BY 1, 2
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'DQ-03: Duplicate product_id in dim_products' AS check_name, COUNT(*) AS failed_records
FROM (
    SELECT product_id
    FROM `my-project-9260-1724235797186.analytics_instacart.dim_products`
    GROUP BY 1
    HAVING COUNT(*) > 1
)

UNION ALL

SELECT 'DQ-04: Orphan product_ids in fact_order_items' AS check_name, COUNT(*) AS failed_records
FROM `my-project-9260-1724235797186.analytics_instacart.fact_order_items` f
LEFT JOIN `my-project-9260-1724235797186.analytics_instacart.dim_products` p ON f.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 'DQ-05: Domain & Business Logic Violations' AS check_name, COUNT(*) AS failed_records
FROM `my-project-9260-1724235797186.analytics_instacart.fact_order_items`
WHERE order_dow NOT BETWEEN 0 AND 6
   OR order_hour_of_day NOT BETWEEN 0 AND 23
   OR reordered NOT IN (0, 1)
   OR add_to_cart_order < 1
   OR order_total_items < order_total_reordered_items;
