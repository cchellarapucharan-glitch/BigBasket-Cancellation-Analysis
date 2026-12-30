SELECT DISTINCT store_type
FROM stores;
SELECT
    o.order_id,
    o.order_date,
    o.status,
    s.store_type,
    COALESCE(c.sign_up_channel, 'Unregistered') AS channel
FROM orders AS o
LEFT JOIN stores AS s
    ON o.store_code = s.store_code
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id;
    SELECT
    s.store_type,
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
LEFT JOIN stores AS s
    ON o.store_code = s.store_code
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
GROUP BY s.store_type, channel
ORDER BY s.store_type, channel;
SELECT
    s.store_type,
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
LEFT JOIN stores AS s
    ON o.store_code = s.store_code
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
GROUP BY s.store_type, channel
ORDER BY s.store_type, channel;


WITH type_channel_counts AS (
    SELECT
        s.store_type,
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
    LEFT JOIN stores AS s
        ON o.store_code = s.store_code
    LEFT JOIN customers AS c
        ON o.customer_id = c.customer_id
    GROUP BY s.store_type, channel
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

FROM type_channel_counts
ORDER BY store_type, channel;



