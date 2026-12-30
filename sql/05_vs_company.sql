SELECT
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN status = 'cancelled'
        THEN 1 ELSE 0
    END) AS cancelled_orders,

    ROUND(
        SUM(CASE
            WHEN status = 'cancelled'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 1
    ) AS company_rate

FROM orders
WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30';

SELECT
    s.store_code,
    s.store_name,
    COUNT(o.order_id) AS total_orders,

    SUM(CASE
        WHEN o.status = 'cancelled'
        THEN 1 ELSE 0
    END) AS cancelled_orders,

    ROUND(
        SUM(CASE
            WHEN o.status = 'cancelled'
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(o.order_id), 0), 1
    ) AS store_rate

FROM stores AS s
LEFT JOIN orders AS o
    ON s.store_code = o.store_code
    AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'

GROUP BY s.store_code, s.store_name
ORDER BY s.store_code;

WITH company_counts AS (
    SELECT
        ROUND(
            SUM(CASE
                WHEN status = 'cancelled'
                THEN 1 ELSE 0
            END) * 100.0 / COUNT(*), 1
        ) AS company_rate
    FROM orders
    WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30'
),

store_counts AS (
    SELECT
        s.store_code,
        s.store_name,
        COUNT(o.order_id) AS total_orders,

        SUM(CASE
            WHEN o.status = 'cancelled'
            THEN 1 ELSE 0
        END) AS cancelled_orders,

        ROUND(
            SUM(CASE
                WHEN o.status = 'cancelled'
                THEN 1 ELSE 0
            END) * 100.0 / NULLIF(COUNT(o.order_id), 0), 1
        ) AS store_rate

    FROM stores AS s
    LEFT JOIN orders AS o
        ON s.store_code = o.store_code
        AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'

    GROUP BY s.store_code, s.store_name
)

SELECT *
FROM store_counts
CROSS JOIN company_counts
WHERE total_orders >= 20
    AND store_rate > company_rate
ORDER BY store_code;
