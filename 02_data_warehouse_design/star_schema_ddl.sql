-- 02_data_warehouse_design/star_schema_ddl.sql
-- Defines the Star Schema structure in BigQuery dataset: my-project-9260-1724235797186.analytics_instacart

CREATE SCHEMA IF NOT EXISTS `my-project-9260-1724235797186.analytics_instacart`
OPTIONS(location="US", description="Instacart Star Schema Data Warehouse");

-- Dimension 1: Products (Denormalized product + aisle + department hierarchy)
CREATE TABLE IF NOT EXISTS `my-project-9260-1724235797186.analytics_instacart.dim_products` (
    product_id INT64 NOT NULL,
    product_name STRING,
    aisle_id INT64,
    aisle STRING,
    department_id INT64,
    department STRING
);

-- Dimension 2: Time (Day-of-week and Hour-of-day analytical attributes)
CREATE TABLE IF NOT EXISTS `my-project-9260-1724235797186.analytics_instacart.dim_time` (
    time_id INT64 NOT NULL,
    order_dow INT64,
    day_name STRING,
    is_weekend BOOL,
    order_hour_of_day INT64,
    daypart STRING
);

-- Dimension 3: Customers (Cumulative lifetime behavior & segmentation attributes)
CREATE TABLE IF NOT EXISTS `my-project-9260-1724235797186.analytics_instacart.dim_customers` (
    user_id INT64 NOT NULL,
    total_orders INT64,
    lifetime_items_purchased INT64,
    lifetime_reordered_items INT64,
    avg_basket_size FLOAT64,
    lifetime_reorder_rate FLOAT64,
    avg_days_between_orders FLOAT64,
    customer_segment STRING
);

-- Fact Table: Order Items (Grain: 1 line item per order_id + product_id)
CREATE TABLE IF NOT EXISTS `my-project-9260-1724235797186.analytics_instacart.fact_order_items` (
    order_id INT64 NOT NULL,
    product_id INT64 NOT NULL,
    user_id INT64 NOT NULL,
    time_id INT64 NOT NULL,
    order_number INT64,
    order_dow INT64,
    order_hour_of_day INT64,
    days_since_prior_order FLOAT64,
    add_to_cart_order INT64,
    reordered INT64,
    order_total_items INT64,
    order_total_reordered_items INT64,
    eval_set STRING
)
PARTITION BY RANGE_BUCKET(order_dow, GENERATE_ARRAY(0, 7, 1))
CLUSTER BY user_id, product_id;
