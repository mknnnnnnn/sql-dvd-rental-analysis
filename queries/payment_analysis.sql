-- Count payments made by each customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS record_count
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id;

-- Calculate how much money each customer spent
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS expenses
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Find the top 10 customers by spending
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS expenses
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY expenses DESC
LIMIT 10;

-- Find customers without any payments
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
WHERE p.customer_id IS NULL;

-- Calculate the average payment amount per customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    AVG(p.amount) AS average
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, p.amount;

-- Find customers who spent more than the average
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS expenses
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING
    SUM(p.amount)
    > (
        SELECT AVG(total)
        FROM
            (
                SELECT SUM(amount) AS total
                FROM payment
                GROUP BY customer_id
            ) AS t
    );

-- Find active customers without payments
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
WHERE activebool = TRUE AND p.customer_id IS NULL;

-- Klienci w danych miastach a potem ich platnosci i top 3
WITH clients_in_city AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        ci.city
    FROM customer AS c
    LEFT JOIN address AS a
        ON c.address_id = a.address_id
    LEFT JOIN city AS ci
        ON a.city_id = ci.city_id
),

client_payment AS (
    SELECT
        customer_id,
        SUM(amount) AS sum
    FROM payment
    GROUP BY customer_id
),

ranked_clients AS (
    SELECT
        cc.customer_id,
        cc.city,
        cc.first_name,
        cc.last_name,
        COALESCE(cp.sum, 0) AS sum,
        DENSE_RANK() OVER (
            PARTITION BY cc.city
            ORDER BY COALESCE(cp.sum, 0) DESC
        ) AS rank
    FROM clients_in_city AS cc
    LEFT JOIN client_payment AS cp
        ON cc.customer_id = cp.customer_id
)

SELECT
    customer_id,
    city,
    first_name,
    last_name,
    sum
FROM ranked_clients
WHERE rank <= 3
ORDER BY city ASC, sum DESC;

-- Compare each payment with the average payment
WITH client_payment AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        p.amount
    FROM customer AS c
    LEFT JOIN payment AS p
        ON c.customer_id = p.customer_id
),

client_avarage_payment AS (
    SELECT
        customer_id,
        AVG(amount) AS srednie_expenses
    FROM payment
    GROUP BY customer_id
)

SELECT
    cp.customer_id,
    cp.first_name,
    cp.last_name,
    cp.amount,
    cap.srednie_expenses
FROM client_payment AS cp
LEFT JOIN client_avarage_payment AS cap
    ON cp.customer_id = cap.customer_id
ORDER BY cp.customer_id DESC;

-- Compare each payment with the average payment
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    AVG(p.amount) OVER (
        PARTITION BY c.customer_id
    ) AS srednie_expenses
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
ORDER BY c.customer_id DESC;

-- Find the best sales day
SELECT
    DATE(payment_date) AS day,
    SUM(amount) AS total
FROM payment
GROUP BY day
ORDER BY total DESC
LIMIT 1;

-- Calculate monthly revenue
SELECT
    DATE_TRUNC('month', payment_date) AS miesiace,
    SUM(amount) AS suma
FROM payment
GROUP BY miesiace
ORDER BY miesiace DESC;

-- Monthly total sales/revenue
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS month,
        SUM(amount) AS total
    FROM payment
    GROUP BY month
)

SELECT
    month,
    total,
    LAG(total) OVER (ORDER BY month) AS prev_month,
    total - LAG(total) OVER (ORDER BY month) AS diffrence
FROM month_sales
ORDER BY month;

-- Find the top customer in each city
WITH clients_payment AS (
    SELECT
        customer_id,
        SUM(amount) AS sum
    FROM payment
    GROUP BY customer_id
),

client_city AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        ci.city
    FROM customer AS c
    INNER JOIN address AS a
        ON c.address_id = a.address_id
    INNER JOIN city AS ci
        ON a.city_id = ci.city_id
),

ranked_clients AS (
    SELECT
        cc.customer_id,
        cc.first_name,
        cc.last_name,
        cc.city,
        cp.sum,
        ROW_NUMBER() OVER (PARTITION BY cc.city ORDER BY cp.sum DESC) AS rnk
    FROM clients_payment AS cp
    INNER JOIN client_city AS cc
        ON cp.customer_id = cc.customer_id
)

SELECT *
FROM ranked_clients
WHERE rnk = 1
ORDER BY city;

-- Find top customers by spending
WITH client_payment AS (
    SELECT
        customer_id,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    cp.total,
    RANK() OVER (ORDER BY cp.total DESC) AS rank
FROM customer AS c
INNER JOIN client_payment AS cp
    ON c.customer_id = cp.customer_id
ORDER BY cp.total DESC
LIMIT 10;

-- Calculate the average payment amount from the last 3 transactions
SELECT AVG(amount) AS avarage
FROM (
    SELECT amount FROM payment
    ORDER BY payment_id DESC LIMIT 3
) AS t;

-- Rank customers month by month
WITH monthly_payment AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        DATE_TRUNC('month', p.payment_date) AS month,
        SUM(p.amount) AS total
    FROM customer AS c
    INNER JOIN payment AS p
        ON c.customer_id = p.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, month
),

ranking AS (
    SELECT
        customer_id,
        first_name,
        last_name,
        month,
        total,
        ROW_NUMBER() OVER (PARTITION BY month ORDER BY total DESC) AS rnk
    FROM monthly_payment
)

SELECT *
FROM ranking
WHERE rnk = 1
ORDER BY month, rnk;

-- Customer ranking by city
WITH client_in_city AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        ci.city
    FROM customer AS c
    INNER JOIN address AS a
        ON c.address_id = a.address_id
    INNER JOIN city AS ci
        ON a.city_id = ci.city_id
),

client_total_payment AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total
    FROM customer AS c
    INNER JOIN payment AS p
        ON c.customer_id = p.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
),

rank AS (
    SELECT
        cin.customer_id,
        cin.first_name,
        cin.last_name,
        cin.city,
        ctp.total,
        DENSE_RANK() OVER (
            PARTITION BY cin.city
            ORDER BY ctp.total DESC
        ) AS rnk
    FROM
        client_in_city AS cin
    INNER JOIN client_total_payment AS ctp
        ON cin.customer_id = ctp.customer_id
)

SELECT *
FROM rank
WHERE rnk <= 3
ORDER BY city ASC, total DESC;

-- Top customer in each country
WITH client_country AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        co.country
    FROM customer AS c
    INNER JOIN address AS a
        ON c.address_id = a.address_id -- N:1
    INNER JOIN city AS ci
        ON a.city_id = ci.city_id -- N:1
    INNER JOIN country AS co
        ON ci.country_id = co.country_id -- N:1 -> N:1:1:1 ok 
),

client_payment AS (
    SELECT
        customer_id,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id
),

rank AS (
    SELECT
        cc.customer_id,
        cc.first_name,
        cc.last_name,
        cc.country,
        cp.total,
        DENSE_RANK() OVER (
            PARTITION BY cc.country
            ORDER BY cp.total DESC
        ) AS rnk
    FROM client_country AS cc
    INNER JOIN client_payment AS cp
        ON cc.customer_id = cp.customer_id
)

SELECT *
FROM rank
WHERE rnk = 1
ORDER BY country ASC, total DESC;

-- Top customer in each country
SELECT *
FROM (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        co.country,
        SUM(p.amount) AS total,
        DENSE_RANK() OVER (
            PARTITION BY co.country
            ORDER BY SUM(p.amount) DESC
        ) AS rnk
    FROM customer AS c
    INNER JOIN address AS a ON c.address_id = a.address_id
    INNER JOIN city AS ci ON a.city_id = ci.city_id
    INNER JOIN country AS co ON ci.country_id = co.country_id
    INNER JOIN payment AS p ON c.customer_id = p.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, co.country
) AS t
WHERE rnk = 1
ORDER BY country ASC, total DESC;

-- Month-over-month comparison
WITH month AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS month,
        SUM(amount) AS total
    FROM payment
    GROUP BY DATE_TRUNC('month', payment_date)
)

SELECT
    month,
    total,
    LAG(total) OVER (ORDER BY month) AS prev,
    total - LAG(total) OVER (ORDER BY month) AS diff
FROM month
ORDER BY month;

-- Calculate each customer's average payment from the last 3 transactions
WITH rank AS (
    SELECT
        customer_id,
        amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY payment_date DESC
        ) AS rn
    FROM payment
)

SELECT
    customer_id,
    AVG(amount) AS average
FROM rank
WHERE rn <= 3
GROUP BY customer_id
ORDER BY customer_id;

-- Top 10% customers
WITH
client_payments AS (
    SELECT
        customer_id,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id
),

ranked AS (
    SELECT
        customer_id,
        total,
        NTILE(10) OVER (ORDER BY total DESC) AS tile
    FROM client_payments
),

ranked_percent AS (
    SELECT
        customer_id,
        total,
        PERCENT_RANK() OVER (ORDER BY total DESC) AS percent
    FROM client_payments

)

SELECT *
FROM ranked
WHERE tile = 1;

-- Number of payments for each day of the week
SELECT
    EXTRACT(DOW FROM payment_date) AS day_number,
    COUNT(*) AS number_of_payments
FROM payment
GROUP BY day_number
ORDER BY day_number;

-- City, customer count, total revenue, and average revenue per customer
WITH clients_in_city AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        ci.city
    FROM customer AS c
    INNER JOIN address AS a
        ON c.address_id = a.address_id
    INNER JOIN city AS ci
        ON a.city_id = ci.city_id
),

clients_payment AS (
    SELECT
        customer_id,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id
)

SELECT
    cin.city,
    COUNT(DISTINCT cin.customer_id) AS customer_count,
    SUM(cp.total) AS suma_wydatkow,
    AVG(cp.total) AS average_wydatkow
FROM clients_in_city AS cin
LEFT JOIN clients_payment AS cp
    ON cin.customer_id = cp.customer_id
GROUP BY cin.city;

-- Rank customers over time
WITH client_payments AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', payment_date) AS payment_date,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id, DATE_TRUNC('month', payment_date)
),

ranking AS (
    SELECT
        customer_id,
        total,
        payment_date,
        DENSE_RANK() OVER (PARTITION BY payment_date ORDER BY total DESC) AS dr
    FROM client_payments
)

SELECT *
FROM ranking
WHERE dr = 1;

-- Client's best day
WITH client_payments AS (
    SELECT
        customer_id,
        DATE(payment_date) AS payment_date,
        COALESCE(SUM(amount), 0) AS total
    FROM payment
    GROUP BY customer_id, DATE(payment_date)
),

ranking AS (
    SELECT
        customer_id,
        payment_date,
        total,
        DENSE_RANK() OVER (PARTITION BY payment_date ORDER BY total DESC) AS rn
    FROM client_payments
)

SELECT *
FROM ranking
WHERE rn = 1;

-- Find customers whose spending improved by 50 percent
WITH client_payments AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', payment_date) AS payment_date,
        SUM(amount) AS total
    FROM payment
    GROUP BY customer_id, DATE_TRUNC('month', payment_date)
),

ranking AS (
    SELECT
        customer_id,
        total,
        NTILE(2) OVER (PARTITION BY customer_id ORDER BY payment_date) AS tile
    FROM client_payments
)

SELECT
    customer_id,
    AVG(CASE WHEN tile = 1 THEN total END) AS first_tile,
    AVG(CASE WHEN tile = 2 THEN total END) AS second_tile,
    CASE
        WHEN
            AVG(CASE WHEN tile = 1 THEN total END)
            < AVG(CASE WHEN tile = 2 THEN total END)
            THEN 'Improved'
        ELSE 'Not improved'
    END AS is_improved
FROM ranking
GROUP BY customer_id;
