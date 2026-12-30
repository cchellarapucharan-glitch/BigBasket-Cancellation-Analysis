SELECT
    customer_id,
    SUM(order_value) AS total_spend
FROM orders
WHERE status = 'delivered'
    AND customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY customer_id;

SELECT ROUND(AVG(total_spend), 2) AS average_spend
FROM (
    SELECT customer_id,SUM(order_value) AS total_spend
    FROM orders
    WHERE status = 'delivered' AND customer_id IS NOT NULL
    GROUP BY customer_id) AS customer_spend;


SELECT
    customer_id,
    SUM(order_value) AS total_spend
FROM orders
WHERE status = 'delivered'
    AND customer_id IS NOT NULL
GROUP BY customer_id
HAVING SUM(order_value) > (
    SELECT AVG(total_spend)
    FROM (
        SELECT
            customer_id,
            SUM(order_value) AS total_spend
        FROM orders
        WHERE status = 'delivered'
            AND customer_id IS NOT NULL
        GROUP BY customer_id
    ) AS customer_spending
)
ORDER BY total_spend DESC;


SELECT COUNT(*) AS high_spenders
FROM (
    SELECT
        customer_id,
        SUM(order_value) AS total_spend
    FROM orders
    WHERE status = 'delivered'
        AND customer_id IS NOT NULL
    GROUP BY customer_id
    HAVING SUM(order_value) > (
        SELECT AVG(total_spend)
        FROM (
            SELECT
                customer_id,
                SUM(order_value) AS total_spend
            FROM orders
            WHERE status = 'delivered'
                AND customer_id IS NOT NULL
            GROUP BY customer_id
        ) AS customer_spending
    )
) AS above_average_customers;


SELECT
    COUNT(DISTINCT customer_id) AS delivered_customers,
    SUM(order_value) AS total_customer_spend,
    ROUND(
        SUM(order_value) * 1.0 /
        COUNT(DISTINCT customer_id), 2
    ) AS average_spend
FROM orders
WHERE status = 'delivered'
    AND customer_id IS NOT NULL;
    
    

