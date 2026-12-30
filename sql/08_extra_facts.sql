-- Extra Fact 1: Cancellation rate change

WITH period_rates AS (
    SELECT
        ROUND(
            SUM(CASE
                WHEN status = 'cancelled'
                AND order_date BETWEEN '2026-08-01' AND '2026-09-30'
                THEN 1 ELSE 0
            END) * 100.0 /
            SUM(CASE
                WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30'
                THEN 1 ELSE 0
            END), 1
        ) AS period1_rate,

        ROUND(
            SUM(CASE
                WHEN status = 'cancelled'
                AND order_date BETWEEN '2026-10-01' AND '2026-11-30'
                THEN 1 ELSE 0
            END) * 100.0 /
            SUM(CASE
                WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30'
                THEN 1 ELSE 0
            END), 1
        ) AS period2_rate
    FROM orders
)

SELECT *,
    ROUND(period2_rate - period1_rate, 1) AS change_pp
FROM period_rates;

-- Extra Fact 2: Website orders per reliable Dark Store

SELECT
    s.store_code,
    s.store_name,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        THEN 1 ELSE 0
    END) AS period1_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
        AND c.sign_up_channel = 'website'
        THEN 1 ELSE 0
    END) AS period1_website_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        THEN 1 ELSE 0
    END) AS period2_orders,

    SUM(CASE
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
        AND c.sign_up_channel = 'website'
        THEN 1 ELSE 0
    END) AS period2_website_orders

FROM stores AS s
LEFT JOIN orders AS o
    ON s.store_code = o.store_code
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE s.store_type = 'Dark Store'
GROUP BY s.store_code, s.store_name
ORDER BY s.store_code;


-- Extra Fact 2: Website orders per reliable Dark Store

WITH dark_store_counts AS (
    SELECT
        s.store_code,
        s.store_name,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 1 ELSE 0
        END) AS period1_orders,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
            AND c.sign_up_channel = 'website'
            THEN 1 ELSE 0
        END) AS period1_website_orders,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 1 ELSE 0
        END) AS period2_orders,

        SUM(CASE
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
            AND c.sign_up_channel = 'website'
            THEN 1 ELSE 0
        END) AS period2_website_orders

    FROM stores AS s
    LEFT JOIN orders AS o
        ON s.store_code = o.store_code
    LEFT JOIN customers AS c
        ON o.customer_id = c.customer_id
    WHERE s.store_type = 'Dark Store'
    GROUP BY s.store_code, s.store_name
)

SELECT
    ROUND(AVG(CASE
        WHEN period1_orders >= 20
        THEN period1_website_orders
    END), 2) AS period1_mean,

    ROUND(AVG(CASE
        WHEN period2_orders >= 20
        THEN period2_website_orders
    END), 2) AS period2_mean

FROM dark_store_counts;

-- Extra Fact 3: Vijayawada Central website vs other orders
WITH vijayawada_counts AS (
SELECT
    CASE
        WHEN c.sign_up_channel = 'website'
        THEN 'Website'
        ELSE 'Other orders'
    END AS channel_group,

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
WHERE o.store_code = '051'
GROUP BY channel_group)

SELECT *,
    ROUND(period1_cancelled * 100.0 /
          NULLIF(period1_orders, 0), 1) AS period1_rate,

    ROUND(period2_cancelled * 100.0 /
          NULLIF(period2_orders, 0), 1) AS period2_rate
FROM vijayawada_counts;

-- Extra Fact 4: Period 2 outside Dark Store website

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN o.status = 'cancelled'
        THEN 1 ELSE 0
    END) AS cancelled_orders,

    ROUND(SUM(CASE
        WHEN o.status = 'cancelled'
        THEN 1 ELSE 0
    END) * 100.0 / COUNT(*), 1) AS cancellation_rate

FROM orders AS o
LEFT JOIN stores AS s
    ON o.store_code = s.store_code
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id

WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
AND NOT (
    s.store_type = 'Dark Store'
    AND COALESCE(c.sign_up_channel, 'Unregistered') = 'website'
);

-- Extra Fact 5: Dark Store website value lost

SELECT
    COUNT(*) AS cancelled_orders,
    SUM(o.order_value) AS value_lost

FROM orders AS o
JOIN stores AS s
    ON o.store_code = s.store_code
JOIN customers AS c
    ON o.customer_id = c.customer_id

WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
AND s.store_type = 'Dark Store'
AND c.sign_up_channel = 'website'
AND o.status = 'cancelled';

-- Extra Fact 6: Opening dates of unreliable stores

SELECT
    store_code,
    store_name,
    date_opened
FROM stores
WHERE store_code IN ('071', '081')
ORDER BY store_code;

-- Extra Fact 7: Mean ratings per period

SELECT
    CASE
        WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30'
        THEN 'Period 1'

        WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30'
        THEN 'Period 2'
    END AS period,

    COUNT(rating) AS rated_orders,
    ROUND(AVG(rating), 2) AS mean_rating

FROM orders
WHERE status = 'delivered'
AND rating BETWEEN 1 AND 5
GROUP BY period;

-- Extra Fact 8: Cancelled orders with delivery dates

SELECT
    COUNT(*) AS cancelled_with_delivery_date
FROM orders
WHERE status = 'cancelled'
AND delivery_date IS NOT NULL;

-- Extra Fact 9: Data scope
-- This analysis covers a synthetic BigBasket Telangana
-- and Andhra Pradesh cluster from 2026-08-01 to 2026-11-30.
-- The dataset contains 9 stores across 5 cities,
-- 420 registered customers and 1587 clean orders.
-- Reliable groups require at least 20 orders per period.
-- Findings cannot be generalized beyond this dataset.
