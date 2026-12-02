
-- ============================================
-- OLIST DATA WAREHOUSE
-- PHASE 4: MART LAYER
-- STEP 1: CUSTOMER DIMENSION
-- ============================================

DROP TABLE IF EXISTS mart.dim_customers;

CREATE TABLE mart.dim_customers AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY customer_id
    ) AS customer_key,

    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state

FROM staging.stg_customers;

-- Verify the dimension
SELECT *
FROM mart.dim_customers
LIMIT 10;

SELECT COUNT(*) AS total_customers
FROM mart.dim_customers;


-- ============================================
-- STEP 2: PRODUCT DIMENSION
-- ============================================

DROP TABLE IF EXISTS mart.dim_products;

CREATE TABLE mart.dim_products AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY product_id
    ) AS product_key,

    product_id,
    product_category_name,
    product_category_english,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm

FROM staging.stg_products;


-- Verify product dimension
SELECT *
FROM mart.dim_products
LIMIT 10;

SELECT COUNT(*) AS total_products
FROM mart.dim_products;


-- ============================================
-- STEP 3: SELLER DIMENSION
-- ============================================

DROP TABLE IF EXISTS mart.dim_sellers;

CREATE TABLE mart.dim_sellers AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY seller_id
    ) AS seller_key,

    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state

FROM staging.stg_sellers;


-- Verify seller dimension
SELECT *
FROM mart.dim_sellers
LIMIT 10;

SELECT COUNT(*) AS total_sellers
FROM mart.dim_sellers;


-- ============================================
-- STEP 4: DATE DIMENSION
-- ============================================

DROP TABLE IF EXISTS mart.dim_date;

CREATE TABLE mart.dim_date AS

SELECT
    TO_CHAR(calendar_date, 'YYYYMMDD')::INTEGER AS date_key,

    calendar_date AS full_date,

    EXTRACT(YEAR FROM calendar_date)::INTEGER AS year,

    EXTRACT(QUARTER FROM calendar_date)::INTEGER AS quarter,

    EXTRACT(MONTH FROM calendar_date)::INTEGER AS month,

    TO_CHAR(calendar_date, 'Month') AS month_name,

    TO_CHAR(calendar_date, 'Day') AS day_name,

    EXTRACT(DAY FROM calendar_date)::INTEGER AS day_of_month,

    EXTRACT(ISODOW FROM calendar_date)::INTEGER AS day_of_week,

    CASE
        WHEN EXTRACT(ISODOW FROM calendar_date) IN (6, 7)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM generate_series(
    DATE '2016-01-01',
    DATE '2018-12-31',
    INTERVAL '1 day'
) AS calendar_date;


-- Verify date dimension
SELECT *
FROM mart.dim_date
ORDER BY full_date
LIMIT 10;

SELECT COUNT(*) AS total_dates
FROM mart.dim_date;


-- ============================================
-- STEP 5: ORDERS FACT TABLE
-- Grain: One row per order
-- ============================================

DROP TABLE IF EXISTS mart.fact_orders;

CREATE TABLE mart.fact_orders AS

SELECT
    o.order_id,

    c.customer_key,

    d.date_key AS purchase_date_key,

    o.order_status,

    o.order_purchase_timestamp,

    o.order_approved_at,

    o.order_delivered_carrier_date,

    o.order_delivered_customer_date,

    o.order_estimated_delivery_date,

    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
        THEN
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date
                    - o.order_purchase_timestamp
                )
            ) / 86400.0
        ELSE NULL
    END AS delivery_days

FROM staging.stg_orders o

LEFT JOIN mart.dim_customers c
    ON o.customer_id = c.customer_id

LEFT JOIN mart.dim_date d
    ON o.order_purchase_timestamp::DATE = d.full_date;


-- Verify fact table
SELECT COUNT(*) AS total_orders
FROM mart.fact_orders;

SELECT *
FROM mart.fact_orders
LIMIT 10;


-- ============================================
-- STEP 6: ORDER ITEMS FACT TABLE
-- Grain: One row per order item
-- ============================================

DROP TABLE IF EXISTS mart.fact_order_items;

CREATE TABLE mart.fact_order_items AS

SELECT
    ROW_NUMBER() OVER (
        ORDER BY i.order_id, i.order_item_id
    ) AS order_item_key,

    i.order_id,
    i.order_item_id,

    p.product_key,
    s.seller_key,

    i.shipping_limit_date,

    i.price AS product_price,

    i.freight_value,

    (i.price + i.freight_value) AS total_item_value

FROM staging.stg_order_items i

LEFT JOIN mart.dim_products p
    ON i.product_id = p.product_id

LEFT JOIN mart.dim_sellers s
    ON i.seller_id = s.seller_id;


-- Verify total rows
SELECT COUNT(*) AS total_order_items
FROM mart.fact_order_items;


-- Calculate business metrics
SELECT
    ROUND(SUM(product_price)::NUMERIC, 2)
        AS total_product_revenue,

    ROUND(SUM(freight_value)::NUMERIC, 2)
        AS total_freight,

    ROUND(SUM(total_item_value)::NUMERIC, 2)
        AS total_item_value

FROM mart.fact_order_items;
