PRAGMA table_info(orders);
PRAGMA table_info(customers);
PRAGMA table_info(stores);
SELECT COUNT(*) AS total_orders
FROM orders;
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT COUNT(*) AS total_stores
FROM stores;
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS difference
FROM orders;
SELECT
    MIN(order_date) AS earliest_date,
    MAX(order_date) AS latest_date,
    COUNT(order_date) AS non_null_dates,
    COUNT(DATE(order_date)) AS recognized_dates
FROM orders;
SELECT
    CASE
        WHEN DATE(order_date) BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 'Period 1'
        WHEN DATE(order_date) BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 'Period 2'
        ELSE 'Outside Period'
    END AS period,
    COUNT(*) AS total_orders
FROM orders
GROUP BY period;
SELECT
    CASE
        WHEN DATE(order_date) BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 'Period 1'
        WHEN DATE(order_date) BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 'Period 2'
        ELSE 'Outside Period'
    END AS period,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled_orders
FROM orders
GROUP BY period;
SELECT
    CASE
        WHEN DATE(order_date) BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 'Period 1'
        WHEN DATE(order_date) BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 'Period 2'
        ELSE 'Outside Period'
    END AS period,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    SUM(order_value) AS total_order_value,
    SUM(CASE WHEN status = 'delivered' THEN order_value ELSE 0 END) AS delivered_revenue,
    SUM(CASE WHEN status = 'cancelled' THEN order_value ELSE 0 END) AS cancelled_value_lost
FROM orders
GROUP BY period;
SELECT
    CASE
        WHEN DATE(order_date) BETWEEN '2026-08-01' AND '2026-09-30'
            THEN 'Period 1'
        WHEN DATE(order_date) BETWEEN '2026-10-01' AND '2026-11-30'
            THEN 'Period 2'
        ELSE 'Outside Period'
    END AS period,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    SUM(order_value) AS total_order_value,
    SUM(CASE WHEN status = 'delivered' THEN order_value ELSE 0 END) AS delivered_revenue,
    SUM(CASE WHEN status = 'cancelled' THEN order_value ELSE 0 END) AS cancelled_value_lost,
    ROUND(
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 1
    ) AS cancellation_rate
FROM orders
GROUP BY period;


