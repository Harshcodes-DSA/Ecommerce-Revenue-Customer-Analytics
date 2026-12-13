-- E-commerce analytics | KPI validation
-- Original summary uses delivered customers/orders, unlike dashboard all-order customer KPIs.
-- Delivery compares timestamps, not calendar dates. Review average is row-based.
-- Compare only against measures with matching definitions.

--Final KPI Summary
WITH delivered_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.customer_unique_id
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),

customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM delivered_orders
    GROUP BY customer_unique_id
),

revenue_data AS (
    SELECT
        SUM(oi.price) AS total_revenue,
        COUNT(DISTINCT oi.order_id) AS total_orders
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
),

review_data AS (
    SELECT
        AVG(review_score) AS average_review_score
    FROM order_reviews
),

delivery_data AS (
    SELECT
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                  <= order_estimated_delivery_date
        ) AS on_time_orders,

        COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                  > order_estimated_delivery_date
        ) AS late_orders

    FROM orders

    WHERE order_status = 'delivered'
),

customer_data AS (
    SELECT
        COUNT(*) AS total_customers,

        COUNT(*) FILTER (
            WHERE total_orders > 1
        ) AS repeat_customers

    FROM customer_orders
)

SELECT
    r.total_orders,

    ROUND(r.total_revenue, 2) AS total_revenue,

    ROUND(
        r.total_revenue / r.total_orders,
        2
    ) AS average_order_value,

    c.total_customers,

    c.repeat_customers,

    ROUND(
        c.repeat_customers * 100.0 /
        NULLIF(c.total_customers, 0),
        2
    ) AS repeat_customer_rate,

    ROUND(rd.average_review_score, 2) AS average_review_score,

    d.on_time_orders,

    d.late_orders,

    ROUND(
        d.on_time_orders * 100.0 /
        NULLIF(
            d.on_time_orders + d.late_orders,
            0
        ),
        2
    ) AS on_time_delivery_rate

FROM revenue_data r
CROSS JOIN customer_data c
CROSS JOIN review_data rd
CROSS JOIN delivery_data d;

-- Delivered revenue reconciliation
SELECT ROUND(SUM(oi.price)::numeric, 2) AS delivered_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';
