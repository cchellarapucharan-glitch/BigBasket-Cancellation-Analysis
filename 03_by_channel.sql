SELECT DISTINCT sign_up_channel
FROM customers;

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    COALESCE(c.sign_up_channel, 'Unregistered') AS channel
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id;

SELECT
    COUNT(*) AS total_orders,
    COUNT(customer_id) AS registered_orders,
    COUNT(*) - COUNT(customer_id) AS unregistered_orders
FROM orders;

SELECT COUNT(*) AS unmatched_orders
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE o.customer_id IS NOT NULL
    AND c.customer_id IS NULL;


SELECT
    COALESCE(c.sign_up_channel, 'Unregistered') AS channel,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        THEN 1 ELSE 0
    END) AS period1_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        THEN 1 ELSE 0
    END) AS period2_orders

FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
GROUP BY channel
ORDER BY channel;

SELECT
    COALESCE(c.sign_up_channel, 'Unregistered') AS channel,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        THEN 1 ELSE 0
    END) AS period1_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        AND o.status = 'cancelled'
        THEN 1 ELSE 0
    END) AS period1_cancelled,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        THEN 1 ELSE 0
    END) AS period2_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        AND o.status = 'cancelled'
        THEN 1 ELSE 0
    END) AS period2_cancelled

FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
GROUP BY channel
ORDER BY channel;

 
 WITH channel_counts AS (
    SELECT
        COALESCE(c.sign_up_channel, 'Unregistered') AS channel,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 1 ELSE 0
        END) AS period1_orders,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
            AND o.status = 'cancelled'
            THEN 1 ELSE 0
        END) AS period1_cancelled,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 1 ELSE 0
        END) AS period2_orders,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
            AND o.status = 'cancelled'
            THEN 1 ELSE 0
        END) AS period2_cancelled

    FROM orders AS o
    LEFT JOIN customers AS c
        ON o.customer_id = c.customer_id
    GROUP BY channel
)
SELECT *,
    ROUND(period1_cancelled * 100.0 /
          NULLIF(period1_orders, 0), 1) AS period1_rate,

    ROUND(period2_cancelled * 100.0 /
          NULLIF(period2_orders, 0), 1) AS period2_rate,

    CASE
        WHEN channel = 'Unregistered' THEN 'Not ranked'
        WHEN period1_orders = 0 THEN 'No orders'
        WHEN period1_orders >= 20 THEN 'Reliable'
        ELSE 'Below threshold'
    END AS period1_reliability,

    CASE
        WHEN channel = 'Unregistered' THEN 'Not ranked'
        WHEN period2_orders = 0 THEN 'No orders'
        WHEN period2_orders >= 20 THEN 'Reliable'
        ELSE 'Below threshold'
    END AS period2_reliability

FROM channel_counts
ORDER BY channel;
