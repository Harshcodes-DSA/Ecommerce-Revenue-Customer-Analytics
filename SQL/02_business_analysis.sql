-- E-commerce analytics | Business analysis
-- Early exploratory revenue queries include all order statuses; later RFM, seller
-- and product analyses explicitly restrict to delivered orders. Revenue is item price, not profit.
-- Review joins may weight reviews by item/payment multiplicity; order-level reviews
-- cannot establish individual product or seller responsibility.

--"How much revenue did the e-commerce business generate, and how did it change over time?"--

SELECT SUM(price) AS total_revenue
FROM order_items;

SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
    SUM(oi.price) AS revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY year
ORDER BY year;
--Which product categories generate the most revenue? 

SELECT
    p.product_category_name AS category,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY category
ORDER BY revenue DESC;
--translation
SELECT
    ct.product_category_name_english AS category,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY revenue DESC;

--On average how much money does the customer spend per order? 
SELECT
    AVG(order_total) AS average_order_value
FROM (
    SELECT
        order_id,
        SUM(price) AS order_total
    FROM order_items
    GROUP BY order_id
) AS orders_summary;

--How many unique customers are actually placing orders? 
SELECT
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

--how many customers purchased only once and how many came back and purchased again? 

SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id;

SELECT
    CASE
        WHEN order_count = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY customer_type
ORDER BY customer_count DESC;

--Do repeat customers generate significantly more revenue than one-time customers? 

SELECT
    CASE
        WHEN customer_orders.order_count = 1
            THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    SUM(oi.price) AS total_revenue
FROM (
    SELECT
        c.customer_unique_id,
        o.order_id,
        COUNT(o.order_id) OVER (
            PARTITION BY c.customer_unique_id
        ) AS order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
) AS customer_orders
JOIN order_items oi
    ON customer_orders.order_id = oi.order_id
GROUP BY customer_type
ORDER BY total_revenue DESC;

--Average revenue per customer 

WITH order_revenue AS (
    SELECT
        o.order_id,
        c.customer_unique_id,
        SUM(oi.price) AS order_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        o.order_id,
        c.customer_unique_id
),

customer_revenue AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS order_count,
        SUM(order_revenue) AS total_revenue
    FROM order_revenue
    GROUP BY customer_unique_id
)

SELECT
    CASE
        WHEN order_count = 1
            THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    SUM(total_revenue) AS total_revenue,
    COUNT(*) AS customer_count,
    AVG(total_revenue) AS avg_revenue_per_customer
FROM customer_revenue
GROUP BY customer_type
ORDER BY avg_revenue_per_customer DESC;

--Which product categories have the highest average order value?
--Which product categories tend to generate larger orders?
WITH order_category_revenue AS (
    SELECT
        oi.order_id,
        ct.product_category_name_english AS category,
        SUM(oi.price) AS order_category_revenue
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        oi.order_id,
        ct.product_category_name_english
)

SELECT
    category,
    COUNT(*) AS number_of_orders,
    SUM(order_category_revenue) AS total_revenue,
    AVG(order_category_revenue) AS average_order_value
FROM order_category_revenue
GROUP BY category
ORDER BY average_order_value DESC;

--Top 10 Revenue-Generating Categories

SELECT
    ct.product_category_name_english AS category,
    SUM(oi.price) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY ct.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

--How much revenue did the business generate each month, and which months performed best?
SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
    EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
    SUM(oi.price) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    EXTRACT(YEAR FROM o.order_purchase_timestamp),
    EXTRACT(MONTH FROM o.order_purchase_timestamp)
ORDER BY
    year,
    month;
--highest-revenue month
SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
    EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
    SUM(oi.price) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    EXTRACT(YEAR FROM o.order_purchase_timestamp),
    EXTRACT(MONTH FROM o.order_purchase_timestamp)
ORDER BY
    monthly_revenue DESC
LIMIT 10;
--Did high-revenue months also have the highest number of orders?
SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp) AS year,
    EXTRACT(MONTH FROM order_purchase_timestamp) AS month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    EXTRACT(YEAR FROM order_purchase_timestamp),
    EXTRACT(MONTH FROM order_purchase_timestamp)
ORDER BY
    year,
    month;

--Are we generating more revenue because we're receiving more orders, or because customers are spending more per order?
SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
    EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS monthly_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    EXTRACT(YEAR FROM o.order_purchase_timestamp),
    EXTRACT(MONTH FROM o.order_purchase_timestamp)
ORDER BY
    year,
    month;

--Are orders being delivered on time, or are they arriving later than expected?
-- Original exploratory classification below treats missing dates as Late; use the following aggregate for valid-date comparisons.
SELECT
    order_id,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status
FROM orders
WHERE order_status = 'delivered';

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY total_orders DESC;

--Do late deliveries receive lower customer review scores than on-time deliveries?
SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(r.review_score) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY average_review_score DESC;

--Which payment methods do customers use most frequently?
SELECT
    payment_type,
    COUNT(*) AS total_payments
FROM order_payments
GROUP BY payment_type
ORDER BY total_payments DESC;

--Which payment methods account for the highest total payment value?
SELECT
    payment_type,
    SUM(payment_value) AS total_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;
--Which payment method has the highest average payment value per payment record?
SELECT
    payment_type,
    COUNT(*) AS total_payments,
    SUM(payment_value) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS average_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY average_payment_value DESC;

--Do customers using different payment methods give different average review scores?
SELECT
    p.payment_type,
    COUNT(r.review_score) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM order_payments p
JOIN order_reviews r
    ON p.order_id = r.order_id
GROUP BY p.payment_type
ORDER BY average_review_score DESC;

--How many customers gave 1, 2, 3, 4, or 5 stars?
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

--What do customers write in their 1-star reviews?
SELECT
    review_score,
    review_comment_message
FROM order_reviews
WHERE review_score = 1
  AND review_comment_message IS NOT NULL
LIMIT 20;

--Which product categories have the most 1-star reviews?
SELECT
    ct.product_category_name_english AS category,
    COUNT(*) AS one_star_reviews
FROM order_reviews r
JOIN order_items oi
    ON r.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE r.review_score = 1
GROUP BY ct.product_category_name_english
ORDER BY one_star_reviews DESC
LIMIT 10;

--Which categories have the highest one-star review percentage?
WITH category_reviews AS (
    SELECT
        ct.product_category_name_english AS category,
        COUNT(DISTINCT r.review_id) AS total_reviews,
        COUNT(DISTINCT CASE
            WHEN r.review_score = 1 THEN r.review_id
        END) AS one_star_reviews
    FROM order_reviews r
    JOIN order_items oi
        ON r.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY ct.product_category_name_english
)
SELECT
    category,
    total_reviews,
    one_star_reviews,
    ROUND(
        100.0 * one_star_reviews / NULLIF(total_reviews, 0),
        2
    ) AS one_star_percentage
FROM category_reviews
ORDER BY one_star_percentage DESC
LIMIT 10;

WITH category_reviews AS (
    SELECT
        ct.product_category_name_english AS category,
        COUNT(DISTINCT r.review_id) AS total_reviews,
        COUNT(DISTINCT CASE
            WHEN r.review_score = 1 THEN r.review_id
        END) AS one_star_reviews
    FROM order_reviews r
    JOIN order_items oi
        ON r.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY ct.product_category_name_english
    HAVING COUNT(DISTINCT r.review_id) >= 100
)

SELECT
    category,
    total_reviews,
    one_star_reviews,
    ROUND(
        100.0 * one_star_reviews / NULLIF(total_reviews, 0),
        2
    ) AS one_star_percentage
FROM category_reviews
ORDER BY one_star_percentage DESC
LIMIT 10;

--Which sellers have the highest number of orders associated with one-star reviews?
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT r.order_id) AS one_star_orders
FROM order_reviews r
JOIN order_items oi
    ON r.order_id = oi.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE r.review_score = 1
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY one_star_orders DESC
LIMIT 10;
--one-star review percentage for each seller.
WITH seller_reviews AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT r.order_id) AS total_reviewed_orders,
        COUNT(DISTINCT CASE
            WHEN r.review_score = 1 THEN r.order_id
        END) AS one_star_orders
    FROM sellers s
    JOIN order_items oi
        ON s.seller_id = oi.seller_id
    JOIN order_reviews r
        ON oi.order_id = r.order_id
    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state
    HAVING COUNT(DISTINCT r.order_id) >= 50
)

SELECT
    seller_id,
    seller_city,
    seller_state,
    total_reviewed_orders,
    one_star_orders,
    ROUND(
        100.0 * one_star_orders / total_reviewed_orders,
        2
    ) AS one_star_percentage
FROM seller_reviews
ORDER BY one_star_percentage DESC
LIMIT 10;
--Why Are Customers Giving 1-Star Reviews?
SELECT
    r.review_score,
    r.review_comment_message,
    oi.seller_id
FROM order_reviews r
JOIN order_items oi
    ON r.order_id = oi.order_id
WHERE r.review_score = 1
  AND r.review_comment_message IS NOT NULL
ORDER BY r.review_creation_date DESC
LIMIT 20;

--What are the most common problems mentioned in one-star reviews?
WITH complaint_analysis AS (
    SELECT
        CASE
            WHEN review_comment_message ILIKE '%não recebi%'
              OR review_comment_message ILIKE '%não chegou%'
              OR review_comment_message ILIKE '%nao recebi%'
              OR review_comment_message ILIKE '%nao chegou%'
            THEN 'Delivery Issues'

            WHEN review_comment_message ILIKE '%somente%'
              OR review_comment_message ILIKE '%apenas%'
              OR review_comment_message ILIKE '%faltou%'
            THEN 'Missing Items'

            WHEN review_comment_message ILIKE '%responder%'
              OR review_comment_message ILIKE '%contato%'
              OR review_comment_message ILIKE '%mensagem%'
            THEN 'Communication Issues'

            ELSE 'Other Complaints'
        END AS complaint_type
    FROM order_reviews
    WHERE review_score = 1
      AND review_comment_message IS NOT NULL
)

SELECT
    complaint_type,
    COUNT(*) AS total_complaints
FROM complaint_analysis
GROUP BY complaint_type
ORDER BY total_complaints DESC;

--5,749 Other Complaints to discover what else customers are unhappy about.
SELECT
    review_comment_message
FROM order_reviews
WHERE review_score = 1
  AND review_comment_message IS NOT NULL
  AND review_comment_message NOT ILIKE '%não recebi%'
  AND review_comment_message NOT ILIKE '%não chegou%'
  AND review_comment_message NOT ILIKE '%nao recebi%'
  AND review_comment_message NOT ILIKE '%nao chegou%'
  AND review_comment_message NOT ILIKE '%somente%'
  AND review_comment_message NOT ILIKE '%apenas%'
  AND review_comment_message NOT ILIKE '%faltou%'
  AND review_comment_message NOT ILIKE '%responder%'
  AND review_comment_message NOT ILIKE '%contato%'
  AND review_comment_message NOT ILIKE '%mensagem%'
LIMIT 20;
--classifying more other complaints
WITH complaint_analysis AS (
    SELECT
        CASE

            WHEN review_comment_message ILIKE '%cancel%'
              OR review_comment_message ILIKE '%cancelaram%'
            THEN 'Cancellation Issues'

            WHEN review_comment_message ILIKE '%reembolso%'
              OR review_comment_message ILIKE '%estorno%'
            THEN 'Refund Issues'

            WHEN review_comment_message ILIKE '%produto errado%'
              OR review_comment_message ILIKE '%veio outro produto%'
              OR review_comment_message ILIKE '%enviaram outro%'
              OR review_comment_message ILIKE '%modelo diferente%'
            THEN 'Wrong Product'

            WHEN review_comment_message ILIKE '%defeito%'
              OR review_comment_message ILIKE '%não funciona%'
              OR review_comment_message ILIKE '%nao funciona%'
              OR review_comment_message ILIKE '%mal acabado%'
              OR review_comment_message ILIKE '%quebrado%'
              OR review_comment_message ILIKE '%danificado%'
            THEN 'Product Quality Issues'

            WHEN review_comment_message ILIKE '%não serviu%'
              OR review_comment_message ILIKE '%nao serviu%'
              OR review_comment_message ILIKE '%não encaixa%'
              OR review_comment_message ILIKE '%nao encaixa%'
            THEN 'Compatibility Issues'

            WHEN review_comment_message ILIKE '%faltou%'
              OR review_comment_message ILIKE '%somente%'
              OR review_comment_message ILIKE '%apenas%'
            THEN 'Missing Items'

            WHEN review_comment_message ILIKE '%não recebi%'
              OR review_comment_message ILIKE '%nao recebi%'
              OR review_comment_message ILIKE '%não chegou%'
              OR review_comment_message ILIKE '%nao chegou%'
              OR review_comment_message ILIKE '%demora na entrega%'
            THEN 'Delivery Issues'

            WHEN review_comment_message ILIKE '%responder%'
              OR review_comment_message ILIKE '%contato%'
              OR review_comment_message ILIKE '%mensagem%'
              OR review_comment_message ILIKE '%atendimento%'
            THEN 'Communication Issues'

            ELSE 'Other Complaints'

        END AS complaint_type

    FROM order_reviews

    WHERE review_score = 1
      AND review_comment_message IS NOT NULL
)

SELECT
    complaint_type,
    COUNT(*) AS total_complaints
FROM complaint_analysis
GROUP BY complaint_type
ORDER BY total_complaints DESC;

--RFM Customer Segmentation
--R – Recency: When did the customer last purchase?
--F – Frequency: How often did the customer purchase?
--M – Monetary: How much did the customer spend?

--How many orders has each customer placed?
SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC
LIMIT 20;

--How recently did each customer make their last purchase?
SELECT
    c.customer_unique_id,
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    CURRENT_DATE - MAX(o.order_purchase_timestamp)::date AS days_since_last_purchase
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY days_since_last_purchase ASC
LIMIT 20;

--It means how much money each customer has spent.
SELECT
    c.customer_unique_id,
    SUM(oi.price) AS total_spent
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_spent DESC
LIMIT 20;

--combining Recency + Frequency + Monetary
WITH snapshot_date AS (
    SELECT
        MAX(order_purchase_timestamp)::date + 1 AS reference_date
    FROM orders
    WHERE order_status = 'delivered'
),

customer_rfm AS (
    SELECT
        c.customer_unique_id,

        (sd.reference_date -
         MAX(o.order_purchase_timestamp)::date) AS recency,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(oi.price) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    CROSS JOIN snapshot_date sd

    WHERE o.order_status = 'delivered'

    GROUP BY
        c.customer_unique_id,
        sd.reference_date
)

SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary
FROM customer_rfm
ORDER BY monetary DESC;

--Giving RMF scores
WITH snapshot_date AS (
    SELECT
        MAX(order_purchase_timestamp)::date + 1 AS reference_date
    FROM orders
    WHERE order_status = 'delivered'
),

customer_rfm AS (
    SELECT
        c.customer_unique_id,
        (sd.reference_date -
         MAX(o.order_purchase_timestamp)::date) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    CROSS JOIN snapshot_date sd
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, sd.reference_date
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (
            ORDER BY recency DESC
        ) AS r_rank,

        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS f_rank,

        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS m_rank
    FROM customer_rfm
)

SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,

    CASE
        WHEN r_rank <= 0.20 THEN 1
        WHEN r_rank <= 0.40 THEN 2
        WHEN r_rank <= 0.60 THEN 3
        WHEN r_rank <= 0.80 THEN 4
        ELSE 5
    END AS recency_score,

    CASE
        WHEN f_rank <= 0.20 THEN 1
        WHEN f_rank <= 0.40 THEN 2
        WHEN f_rank <= 0.60 THEN 3
        WHEN f_rank <= 0.80 THEN 4
        ELSE 5
    END AS frequency_score,

    CASE
        WHEN m_rank <= 0.20 THEN 1
        WHEN m_rank <= 0.40 THEN 2
        WHEN m_rank <= 0.60 THEN 3
        WHEN m_rank <= 0.80 THEN 4
        ELSE 5
    END AS monetary_score

FROM rfm_percentiles;
--Creating customer segments
WITH snapshot_date AS (
    SELECT
        MAX(order_purchase_timestamp)::date + 1 AS reference_date
    FROM orders
    WHERE order_status = 'delivered'
),

customer_rfm AS (
    SELECT
        c.customer_unique_id,
        (sd.reference_date -
         MAX(o.order_purchase_timestamp)::date) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    CROSS JOIN snapshot_date sd
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, sd.reference_date
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (
            ORDER BY recency DESC
        ) AS r_rank,
        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS f_rank,
        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS m_rank
    FROM customer_rfm
),

rfm_scores AS (
    SELECT
        *,
        CASE
            WHEN r_rank <= 0.20 THEN 1
            WHEN r_rank <= 0.40 THEN 2
            WHEN r_rank <= 0.60 THEN 3
            WHEN r_rank <= 0.80 THEN 4
            ELSE 5
        END AS recency_score,

        CASE
            WHEN f_rank <= 0.20 THEN 1
            WHEN f_rank <= 0.40 THEN 2
            WHEN f_rank <= 0.60 THEN 3
            WHEN f_rank <= 0.80 THEN 4
            ELSE 5
        END AS frequency_score,

        CASE
            WHEN m_rank <= 0.20 THEN 1
            WHEN m_rank <= 0.40 THEN 2
            WHEN m_rank <= 0.60 THEN 3
            WHEN m_rank <= 0.80 THEN 4
            ELSE 5
        END AS monetary_score
    FROM rfm_percentiles
)

SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,
    recency_score,
    frequency_score,
    monetary_score,

    CONCAT(
        recency_score,
        frequency_score,
        monetary_score
    ) AS rfm_score

FROM rfm_scores;

--Customer Segmentation
WITH snapshot_date AS (
    SELECT
        MAX(order_purchase_timestamp)::date + 1 AS reference_date
    FROM orders
    WHERE order_status = 'delivered'
),

customer_rfm AS (
    SELECT
        c.customer_unique_id,

        (sd.reference_date -
         MAX(o.order_purchase_timestamp)::date) AS recency,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(oi.price) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    CROSS JOIN snapshot_date sd

    WHERE o.order_status = 'delivered'

    GROUP BY
        c.customer_unique_id,
        sd.reference_date
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (
            ORDER BY recency DESC
        ) AS r_rank,

        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS f_rank,

        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS m_rank

    FROM customer_rfm
),

rfm_scores AS (
    SELECT
        *,
        
        CASE
            WHEN r_rank <= 0.20 THEN 1
            WHEN r_rank <= 0.40 THEN 2
            WHEN r_rank <= 0.60 THEN 3
            WHEN r_rank <= 0.80 THEN 4
            ELSE 5
        END AS recency_score,

        CASE
            WHEN f_rank <= 0.20 THEN 1
            WHEN f_rank <= 0.40 THEN 2
            WHEN f_rank <= 0.60 THEN 3
            WHEN f_rank <= 0.80 THEN 4
            ELSE 5
        END AS frequency_score,

        CASE
            WHEN m_rank <= 0.20 THEN 1
            WHEN m_rank <= 0.40 THEN 2
            WHEN m_rank <= 0.60 THEN 3
            WHEN m_rank <= 0.80 THEN 4
            ELSE 5
        END AS monetary_score

    FROM rfm_percentiles
)

SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,

    recency_score,
    frequency_score,
    monetary_score,

    CONCAT(
        recency_score,
        frequency_score,
        monetary_score
    ) AS rfm_score,

    CASE

        WHEN recency_score >= 4
         AND frequency_score >= 4
         AND monetary_score >= 4
        THEN 'Champions'

        WHEN recency_score >= 3
         AND frequency_score >= 4
        THEN 'Loyal Customers'

        WHEN recency_score >= 4
         AND frequency_score <= 3
        THEN 'Potential Loyalists'

        WHEN recency_score <= 2
         AND frequency_score >= 3
         AND monetary_score >= 3
        THEN 'At Risk'

        WHEN recency_score <= 2
         AND frequency_score <= 2
         AND monetary_score <= 2
        THEN 'Hibernating'

        ELSE 'Others'

    END AS customer_segment

FROM rfm_scores;
--number of customers in each segment.
WITH snapshot_date AS (
    SELECT
        MAX(order_purchase_timestamp)::date + 1 AS reference_date
    FROM orders
    WHERE order_status = 'delivered'
),

customer_rfm AS (
    SELECT
        c.customer_unique_id,

        (sd.reference_date -
         MAX(o.order_purchase_timestamp)::date) AS recency,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(oi.price) AS monetary

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    CROSS JOIN snapshot_date sd

    WHERE o.order_status = 'delivered'

    GROUP BY
        c.customer_unique_id,
        sd.reference_date
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS r_rank,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS f_rank,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS m_rank
    FROM customer_rfm
),

rfm_scores AS (
    SELECT
        *,
        CASE
            WHEN r_rank <= 0.20 THEN 1
            WHEN r_rank <= 0.40 THEN 2
            WHEN r_rank <= 0.60 THEN 3
            WHEN r_rank <= 0.80 THEN 4
            ELSE 5
        END AS recency_score,

        CASE
            WHEN f_rank <= 0.20 THEN 1
            WHEN f_rank <= 0.40 THEN 2
            WHEN f_rank <= 0.60 THEN 3
            WHEN f_rank <= 0.80 THEN 4
            ELSE 5
        END AS frequency_score,

        CASE
            WHEN m_rank <= 0.20 THEN 1
            WHEN m_rank <= 0.40 THEN 2
            WHEN m_rank <= 0.60 THEN 3
            WHEN m_rank <= 0.80 THEN 4
            ELSE 5
        END AS monetary_score
    FROM rfm_percentiles
),

customer_segments AS (
    SELECT
        *,
        CASE
            WHEN recency_score >= 4
             AND frequency_score >= 4
             AND monetary_score >= 4
            THEN 'Champions'

            WHEN recency_score >= 3
             AND frequency_score >= 4
            THEN 'Loyal Customers'

            WHEN recency_score >= 4
             AND frequency_score <= 3
            THEN 'Potential Loyalists'

            WHEN recency_score <= 2
             AND frequency_score >= 3
             AND monetary_score >= 3
            THEN 'At Risk'

            WHEN recency_score <= 2
             AND frequency_score <= 2
             AND monetary_score <= 2
            THEN 'Hibernating'

            ELSE 'Others'
        END AS customer_segment
    FROM rfm_scores
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count
FROM customer_segments
GROUP BY customer_segment
ORDER BY customer_count DESC;

--Seller Performance Analysis.
---Which sellers generate the most revenue?
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.price) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 20;

--Average Order Value (AOV) for each seller.
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.price) AS total_revenue,

    ROUND(
        SUM(oi.price) / COUNT(DISTINCT oi.order_id),
        2
    ) AS average_order_value

FROM sellers s

JOIN order_items oi
    ON s.seller_id = oi.seller_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state

ORDER BY average_order_value DESC

LIMIT 20;

--Which sellers generate good revenue while also receiving good customer ratings?
WITH seller_sales AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        SUM(oi.price) AS total_revenue

    FROM sellers s

    JOIN order_items oi
        ON s.seller_id = oi.seller_id

    JOIN orders o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state

    HAVING COUNT(DISTINCT oi.order_id) >= 10
),

seller_reviews AS (
    SELECT
        oi.seller_id,

        COUNT(DISTINCT r.review_id || r.order_id) AS total_reviews,

        AVG(r.review_score) AS average_review_score

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN order_reviews r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.seller_id
)

SELECT
    ss.seller_id,
    ss.seller_city,
    ss.seller_state,

    ss.total_orders,

    ROUND(ss.total_revenue, 2) AS total_revenue,

    ROUND(
        ss.total_revenue / ss.total_orders,
        2
    ) AS average_order_value,

    COALESCE(sr.total_reviews, 0) AS total_reviews,

    ROUND(sr.average_review_score, 2) AS average_review_score

FROM seller_sales ss

LEFT JOIN seller_reviews sr
    ON ss.seller_id = sr.seller_id

ORDER BY ss.total_revenue DESC

LIMIT 20;

-- the problematic high-revenue sellers
WITH seller_sales AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM sellers s
    JOIN order_items oi
        ON s.seller_id = oi.seller_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state
),

seller_reviews AS (
    SELECT
        oi.seller_id,
        AVG(r.review_score) AS average_review_score
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    JOIN order_reviews r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)

SELECT
    ss.seller_id,
    ss.seller_city,
    ss.seller_state,
    ss.total_orders,
    ROUND(ss.total_revenue, 2) AS total_revenue,
    ROUND(sr.average_review_score, 2) AS average_review_score

FROM seller_sales ss
JOIN seller_reviews sr
    ON ss.seller_id = sr.seller_id

WHERE ss.total_orders >= 100
  AND ss.total_revenue >= 100000
  AND sr.average_review_score < 4.0

ORDER BY ss.total_revenue DESC;

--Product Performance Analysis
--Which product categories generate the most revenue?

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS total_items_sold,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(
        SUM(oi.price) / COUNT(*),
        2
    ) AS average_item_price

FROM products p

JOIN order_items oi
    ON p.product_id = oi.product_id

JOIN orders o
    ON oi.order_id = o.order_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY total_revenue DESC

LIMIT 20;

--Which categories have poor customer satisfaction?
WITH category_orders AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,

        oi.order_id,

        SUM(oi.price) AS order_revenue

    FROM products p

    JOIN order_items oi
        ON p.product_id = oi.product_id

    JOIN orders o
        ON oi.order_id = o.order_id

    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ),
        oi.order_id
),

order_reviews_clean AS (
    SELECT
        order_id,
        MAX(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
)

SELECT
    co.category,

    COUNT(*) AS total_orders,

    ROUND(SUM(co.order_revenue), 2) AS total_revenue,

    COUNT(r.order_id) AS total_reviews,

    ROUND(AVG(r.review_score), 2) AS average_review_score

FROM category_orders co

LEFT JOIN order_reviews_clean r
    ON co.order_id = r.order_id

GROUP BY co.category

HAVING COUNT(*) >= 100

ORDER BY total_revenue DESC;

--Top 20 products
SELECT
    oi.product_id,

    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS units_sold,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(AVG(oi.price), 2) AS average_price

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    )

ORDER BY total_revenue DESC

LIMIT 20;

--Are our best-selling/high-revenue products actually making customers happy?
WITH product_sales AS (
    SELECT
        oi.product_id,

        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        COUNT(*) AS units_sold,

        SUM(oi.price) AS total_revenue,

        AVG(oi.price) AS average_price

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        oi.product_id,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        )
),

product_reviews AS (
    SELECT
        oi.product_id,

        COUNT(DISTINCT r.order_id) AS total_reviews,

        AVG(r.review_score) AS average_review_score

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN order_reviews r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.product_id
)

SELECT
    ps.product_id,
    ps.category,
    ps.total_orders,
    ps.units_sold,

    ROUND(ps.total_revenue, 2) AS total_revenue,

    ROUND(ps.average_price, 2) AS average_price,

    COALESCE(pr.total_reviews, 0) AS total_reviews,

    ROUND(pr.average_review_score, 2) AS average_review_score

FROM product_sales ps

LEFT JOIN product_reviews pr
    ON ps.product_id = pr.product_id

ORDER BY ps.total_revenue DESC

LIMIT 20;

