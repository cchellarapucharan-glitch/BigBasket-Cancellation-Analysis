SELECT COUNT(*) AS never_ordered
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM orders
);
SELECT COUNT(*) AS never_ordered
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
);
SELECT
    (SELECT COUNT(*) FROM customers) AS total_customers,

    (SELECT COUNT(DISTINCT customer_id)
     FROM orders) AS customers_ordered,

    (SELECT COUNT(*) FROM customers) -
    (SELECT COUNT(DISTINCT customer_id)
     FROM orders) AS never_ordered;
