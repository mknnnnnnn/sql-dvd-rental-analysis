-- Count rentals for each customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY rental_count DESC;

-- Find customers who have not rented anything
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
WHERE r.rental_id IS NULL
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) = 0;

-- Find the most active customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS max
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY max DESC
LIMIT 1;

-- Show the last rental for each customer
SELECT DISTINCT ON (c.customer_id)
    c.first_name,
    c.last_name,
    f.title,
    r.rental_date
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
LEFT JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
LEFT JOIN film AS f
    ON i.film_id = f.film_id
ORDER BY c.customer_id ASC, r.rental_date DESC;

-- Find the top 10 customers by number of rentals
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY rental_count DESC
LIMIT 10;

-- Show each customer with rental count and total spending
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS rental_count,
    COALESCE((
        SELECT SUM(p.amount)
        FROM payment AS p
        WHERE p.customer_id = c.customer_id
    ), 0) AS expenses
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Show each customer with rental count and total spending
WITH rental_count AS (
    SELECT
        customer_id,
        COUNT(rental_id) AS record_count
    FROM rental
    GROUP BY customer_id
),

payment_sum AS (
    SELECT
        payment.customer_id,
        SUM(p.amount) AS expenses
    FROM payment
    GROUP BY payment.customer_id
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COALESCE(r.record_count, 0),
    COALESCE(p.expenses, 0)
FROM customer AS c
LEFT JOIN rental_count AS r ON c.customer_id = r.customer_id
LEFT JOIN payment_sum AS p ON c.customer_id = p.customer_id;

-- Find returning customers
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) > 2;

-- Find returning customers
SELECT *
FROM (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COUNT(r.rental_id) OVER (PARTITION BY c.customer_id) AS rental_count
    FROM customer AS c
    LEFT JOIN rental AS r
        ON c.customer_id = r.customer_id
) AS t
WHERE rental_count > 2;

-- Find customers with rentals but no payments
WITH clients_without_payment AS (
    SELECT c.customer_id
    FROM customer AS c
    LEFT JOIN payment AS p
        ON c.customer_id = p.customer_id
    WHERE p.payment_id IS NULL
),

clients_with_rents AS (
    SELECT DISTINCT c.customer_id
    FROM customer AS c
    INNER JOIN rental AS r
        ON c.customer_id = r.customer_id
)

SELECT cwp.customer_id
FROM clients_without_payment AS cwp
INNER JOIN clients_with_rents AS clr
    ON cwp.customer_id = clr.customer_id
ORDER BY cwp.customer_id;

-- Find each customer's most expensive rental
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    MAX(p.amount) AS najdrozsze
FROM customer AS c
INNER JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Show customers and the number of days between rentals
WITH rental_diff AS (
    SELECT
        customer_id,
        rental_date,
        LAG(rental_date)
            OVER (PARTITION BY customer_id ORDER BY rental_date)
            AS prev,
        rental_date
        - LAG(rental_date)
            OVER (PARTITION BY customer_id ORDER BY rental_date)
            AS days_beetwen
    FROM rental
    ORDER BY customer_id, rental_date
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    rd.rental_date,
    rd.prev,
    rd.days_beetwen
FROM customer AS c
INNER JOIN rental_diff AS rd
    ON c.customer_id = rd.customer_id
ORDER BY customer_id;

-- Find the most frequent customer for each day
WITH daily_counts AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        DATE(r.rental_date) AS date,
        COUNT(*) AS count
    FROM customer AS c
    INNER JOIN rental AS r
        ON c.customer_id = r.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, date
    ORDER BY count DESC
),

ranking AS (
    SELECT
        customer_id,
        first_name,
        last_name,
        count,
        date,
        ROW_NUMBER() OVER (PARTITION BY date ORDER BY count DESC) AS rank
    FROM daily_counts
)

SELECT
    customer_id,
    first_name,
    last_name,
    date,
    count
FROM ranking
WHERE rank = 1
ORDER BY customer_id, count;

-- Compare the first half and second half of the year based on monthly rentals
WITH monthly_rent AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        DATE_TRUNC('month', r.rental_date) AS rental_date,
        COUNT(*) AS rent_count
    FROM customer AS c
    INNER JOIN rental AS r
        ON c.customer_id = r.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        DATE_TRUNC('month', r.rental_date)
),

monthly_activity AS (
    SELECT
        customer_id,
        first_name,
        last_name,
        rental_date,
        rent_count,
        LAG(rent_count)
            OVER (PARTITION BY customer_id ORDER BY rental_date)
            AS prev,
        rent_count
        - LAG(rent_count)
            OVER (PARTITION BY customer_id ORDER BY rental_date)
            AS diff
    FROM monthly_rent
)

SELECT
    *,
    CASE
        WHEN diff > 0 THEN 'Wzrost'
        WHEN diff < 0 THEN 'Spadek'
        ELSE 'Bez zmian'
    END AS status
FROM monthly_activity
ORDER BY customer_id;
