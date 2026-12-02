
-- ============================================
-- OLIST DATA WAREHOUSE
-- PHASE 2: STAGING LAYER
-- ============================================

-- 1. Clean customers
DROP TABLE IF EXISTS staging.stg_customers;

CREATE TABLE staging.stg_customers AS
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    LPAD(customer_zip_code_prefix::TEXT, 5, '0')
        AS customer_zip_code_prefix,
    INITCAP(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM raw.customers;


-- 2. Clean orders
DROP TABLE IF EXISTS staging.stg_orders;

CREATE TABLE staging.stg_orders AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    LOWER(TRIM(order_status)) AS order_status,

    NULLIF(TRIM(order_purchase_timestamp), '')::TIMESTAMP
        AS order_purchase_timestamp,

    NULLIF(TRIM(order_approved_at), '')::TIMESTAMP
        AS order_approved_at,

    NULLIF(TRIM(order_delivered_carrier_date), '')::TIMESTAMP
        AS order_delivered_carrier_date,

    NULLIF(TRIM(order_delivered_customer_date), '')::TIMESTAMP
        AS order_delivered_customer_date,

    NULLIF(TRIM(order_estimated_delivery_date), '')::TIMESTAMP
        AS order_estimated_delivery_date

FROM raw.orders;


-- 3. Display staging results
SELECT 'stg_customers' AS table_name, COUNT(*) AS total_rows
FROM staging.stg_customers

UNION ALL

SELECT 'stg_orders', COUNT(*)
FROM staging.stg_orders;

-- ============================================
-- 4. CLEAN PRODUCTS
-- ============================================

DROP TABLE IF EXISTS staging.stg_products;

CREATE TABLE staging.stg_products AS
SELECT
    TRIM(p.product_id) AS product_id,
    NULLIF(TRIM(p.product_category_name), '') AS product_category_name,
    t.product_category_name_english AS product_category_english,
    p.product_name_lenght AS product_name_length,
    p.product_description_lenght AS product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM raw.products p
LEFT JOIN raw.product_category_name_translation t
    ON p.product_category_name = t.product_category_name;


-- ============================================
-- 5. CLEAN SELLERS
-- ============================================

DROP TABLE IF EXISTS staging.stg_sellers;

CREATE TABLE staging.stg_sellers AS
SELECT
    TRIM(seller_id) AS seller_id,
    LPAD(seller_zip_code_prefix::TEXT, 5, '0')
        AS seller_zip_code_prefix,
    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM raw.sellers;


-- ============================================
-- 6. CLEAN ORDER ITEMS
-- ============================================

DROP TABLE IF EXISTS staging.stg_order_items;

CREATE TABLE staging.stg_order_items AS
SELECT
    TRIM(order_id) AS order_id,
    order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,
    NULLIF(TRIM(shipping_limit_date), '')::TIMESTAMP
        AS shipping_limit_date,
    price,
    freight_value
FROM raw.order_items;


-- ============================================
-- 7. CLEAN PAYMENTS
-- ============================================

DROP TABLE IF EXISTS staging.stg_order_payments;

CREATE TABLE staging.stg_order_payments AS
SELECT
    TRIM(order_id) AS order_id,
    payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,
    payment_installments,
    payment_value
FROM raw.order_payments;


-- ============================================
-- 8. CLEAN REVIEWS
-- ============================================

DROP TABLE IF EXISTS staging.stg_order_reviews;

CREATE TABLE staging.stg_order_reviews AS
SELECT
    TRIM(review_id) AS review_id,
    TRIM(order_id) AS order_id,
    review_score,
    NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
    NULLIF(TRIM(review_creation_date), '')::TIMESTAMP
        AS review_creation_date,
    NULLIF(TRIM(review_answer_timestamp), '')::TIMESTAMP
        AS review_answer_timestamp
FROM raw.order_reviews;


-- ============================================
-- 9. VERIFY STAGING TABLES
-- ============================================

SELECT 'stg_customers' AS table_name, COUNT(*) AS total_rows
FROM staging.stg_customers

UNION ALL
SELECT 'stg_orders', COUNT(*) FROM staging.stg_orders

UNION ALL
SELECT 'stg_products', COUNT(*) FROM staging.stg_products

UNION ALL
SELECT 'stg_sellers', COUNT(*) FROM staging.stg_sellers

UNION ALL
SELECT 'stg_order_items', COUNT(*) FROM staging.stg_order_items

UNION ALL
SELECT 'stg_order_payments', COUNT(*) FROM staging.stg_order_payments

UNION ALL
SELECT 'stg_order_reviews', COUNT(*) FROM staging.stg_order_reviews

ORDER BY table_name;
