-- Last customer activity
SELECT
    c.first_name,
    c.last_name,
    MAX(r.rental_date) AS last_activity
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Inactive customers
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    MAX(r.rental_date) AS activity
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING MAX(r.rental_date) < '2025-01-01';

-- Customer retention
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(p.payment_id) AS payment_count
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(p.payment_id) > 2
ORDER BY c.customer_id;

-- Group customers by the month of their first purchase
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    DATE_TRUNC('month', MIN(p.payment_date)) AS first_payment
FROM customer AS c
INNER JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY c.customer_id DESC;

-- Compare each customer's first and last payment
WITH ranked AS (
    SELECT
        customer_id,
        amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY payment_date ASC
        ) AS rn_first,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY payment_date DESC
        ) AS rn_last
    FROM
        payment
)

SELECT
    customer_id,
    MIN(CASE WHEN rn_first = 1 THEN amount END) AS first_payment,
    MAX(CASE WHEN rn_last = 1 THEN amount END) AS last_payment
FROM ranked
GROUP BY customer_id
ORDER BY customer_id;

-- Cohort analysis
WITH
first_payment AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(payment_date)) AS first_payment
    FROM payment
    GROUP BY customer_id
),

all_payments AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', payment_date) AS payment_month
    FROM payment
),

cohort_date AS (
    SELECT
        fp.customer_id,
        fp.first_payment,
        ap.payment_month,
        DATE_TRUNC('month', AGE(fp.first_payment, ap.payment_month))
            AS month_number
    FROM first_payment AS fp
    INNER JOIN all_payments AS ap
        ON fp.customer_id = ap.customer_id
)

SELECT
    first_payment,
    month_number,
    COUNT(DISTINCT customer_id) AS customers
FROM cohort_date
GROUP BY first_payment, month_number
ORDER BY first_payment, month_number;

-- Identify customers who are becoming inactive
WITH
first_rent AS (
    SELECT
        customer_id,
        DATE(rental_date) AS rental_date,
        DATE(MIN(rental_date)) AS first_rent
    FROM rental
    GROUP BY customer_id, DATE(rental_date)
)

SELECT
    customer_id,
    rental_date - first_rent AS diff,
    CASE
        WHEN rental_date - first_rent < 30 THEN 'AKTYWNY'
        ELSE 'Nieaktywny'
    END AS is_active
FROM first_rent;
