
-- ============================================
-- OLIST DATA WAREHOUSE
-- PHASE 3: DATA QUALITY TESTS
-- ============================================

-- TEST 1: Duplicate customer IDs
SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM staging.stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- TEST 2: Duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM staging.stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- TEST 3: Orders without customers
SELECT COUNT(*) AS invalid_orders
FROM staging.stg_orders o
LEFT JOIN staging.stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- TEST 4: Invalid product prices
SELECT COUNT(*) AS invalid_prices
FROM staging.stg_order_items
WHERE price IS NULL OR price <= 0;


-- TEST 5: Negative freight values
SELECT COUNT(*) AS invalid_freight
FROM staging.stg_order_items
WHERE freight_value IS NULL OR freight_value < 0;


-- TEST 6: Invalid review scores
SELECT COUNT(*) AS invalid_reviews
FROM staging.stg_order_reviews
WHERE review_score IS NULL
   OR review_score NOT BETWEEN 1 AND 5;


-- TEST 7: Orders without valid products
SELECT COUNT(*) AS invalid_products
FROM staging.stg_order_items i
LEFT JOIN staging.stg_products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;


-- TEST 8: Orders without valid sellers
SELECT COUNT(*) AS invalid_sellers
FROM staging.stg_order_items i
LEFT JOIN staging.stg_sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;
