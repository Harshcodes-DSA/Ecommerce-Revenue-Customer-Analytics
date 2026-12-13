-- E-commerce analytics | Data quality and exploratory checks
-- Read-only checks; these queries do not modify data.
-- Requires populated tables from 00_database_schema.sql.

SELECT COUNT(*)
FROM customers;

SELECT COUNT(*) FROM order_items;

SELECT *
FROM customers
LIMIT 10;

SELECT *
FROM orders
LIMIT 10;

SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_orders,
    COUNT(order_id) AS order_id_count,
    COUNT(customer_id) AS customer_id_count,
    COUNT(order_status) AS status_count,
    COUNT(order_purchase_timestamp) AS purchase_date_count
FROM orders;

SELECT
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

SELECT *
FROM order_items
LIMIT 10;

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS item_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_items,
    COUNT(order_id) AS order_id_count,
    COUNT(product_id) AS product_id_count,
    COUNT(seller_id) AS seller_id_count,
    COUNT(price) AS price_count,
    COUNT(freight_value) AS freight_count
FROM order_items;

SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    AVG(price) AS average_price
FROM order_items;

SELECT
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight,
    AVG(freight_value) AS average_freight
FROM order_items;

SELECT *
FROM products
LIMIT 10;

SELECT
    product_id,
	COUNT(*) AS product_count
FROM products
GROUP BY product_id
HAVING COUNT(*)>1;

SELECT
    COUNT(*) AS total_products,
    COUNT(product_id) AS product_id_count,
    COUNT(product_category_name) AS category_count,
    COUNT(product_weight_g) AS weight_count,
    COUNT(product_length_cm) AS length_count,
    COUNT(product_height_cm) AS height_count,
    COUNT(product_width_cm) AS width_count
FROM products;

SELECT *
FROM products
WHERE product_category_name IS NULL
LIMIT 10;

SELECT
    COUNT(*) AS total_products,
    COUNT(product_weight_g) AS weight_count,
    COUNT(product_length_cm) AS length_count,
    COUNT(product_height_cm) AS height_count,
    COUNT(product_width_cm) AS width_count
FROM products;

SELECT *
FROM order_payments
LIMIT 10;

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS payment_count
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_payments,
    COUNT(order_id) AS order_id_count,
    COUNT(payment_type) AS payment_type_count,
    COUNT(payment_installments) AS installments_count,
    COUNT(payment_value) AS payment_value_count
FROM order_payments;

SELECT
    payment_type,
    COUNT(*) AS payment_count
FROM order_payments
GROUP BY payment_type
ORDER BY payment_count DESC;

SELECT *
FROM order_reviews
LIMIT 10;

SELECT
    review_id,
    COUNT(*) AS review_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;

SELECT
    review_id,
    COUNT(*) AS review_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
LIMIT 5;

SELECT
    review_id,
    order_id,
    COUNT(*) AS record_count
FROM order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_reviews,
    COUNT(review_id) AS review_id_count,
    COUNT(order_id) AS order_id_count,
    COUNT(review_score) AS score_count,
    COUNT(review_creation_date) AS creation_date_count
FROM order_reviews;

SELECT
    review_score,
    COUNT(*) AS review_count
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

SELECT *
FROM sellers
LIMIT 10;

SELECT
    seller_id,
    COUNT(*) AS seller_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_sellers,
    COUNT(seller_id) AS seller_id_count,
    COUNT(seller_city) AS city_count,
    COUNT(seller_state) AS state_count
FROM sellers;

SELECT *
FROM category_translation
LIMIT 10;

SELECT
    product_category_name,
    COUNT(*) AS category_count
FROM category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;

