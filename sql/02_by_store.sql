
SELECT
    s.store_code,
    s.store_name,
    COUNT(o.order_id) AS total_orders
FROM stores AS s
LEFT JOIN orders AS o
    ON s.store_code = o.store_code
GROUP BY s.store_code, s.store_name
ORDER BY s.store_code;
SELECT
    s.store_code,
    s.store_name,
    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        THEN 1 ELSE 0
    END) AS period1_orders,
    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        THEN 1 ELSE 0
    END) AS period2_orders
FROM stores AS s
LEFT JOIN orders AS o
    ON s.store_code = o.store_code
GROUP BY s.store_code, s.store_name
ORDER BY s.store_code;


SELECT
    s.store_code,
    s.store_name,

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

FROM stores AS s
LEFT JOIN orders AS o
    ON s.store_code = o.store_code
GROUP BY s.store_code, s.store_name
ORDER BY s.store_code;


WITH store_counts AS (
    SELECT
        s.store_code,
        s.store_name,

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

    FROM stores AS s
    LEFT JOIN orders AS o
        ON s.store_code = o.store_code
    GROUP BY s.store_code, s.store_name
)


SELECT *,
    ROUND(period1_cancelled * 100.0 /
          NULLIF(period1_orders, 0), 1) AS period1_rate,

    ROUND(period2_cancelled * 100.0 /
          NULLIF(period2_orders, 0), 1) AS period2_rate,

    CASE
        WHEN period1_orders = 0 THEN 'No orders'
        WHEN period1_orders >= 20 THEN 'Reliable'
        ELSE 'Below threshold'
    END AS period1_reliability,

    CASE
        WHEN period2_orders = 0 THEN 'No orders'
        WHEN period2_orders >= 20 THEN 'Reliable'
        ELSE 'Below threshold'
    END AS period2_reliability

FROM store_counts
ORDER BY store_code;
