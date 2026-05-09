-- Show all customers 
SELECT * FROM customer;

-- Show all active customers
SELECT * FROM customer
WHERE activebool = true;

-- Show 10 customers sorted by last name
SELECT * FROM customer
ORDER BY last_name LIMIT 10;

-- Find customers whose last name starts with 'S'
SELECT * FROM customer
WHERE last_name LIKE 'S%';

-- Count all customers
SELECT COUNT(*) FROM customer;

-- Find customers from store_id = 1
SELECT * FROM customer
WHERE store_id = 1;

-- Find customers without an email
SELECT * FROM customer
WHERE email IS null;

-- Find customers whose email contains 'gmail'
SELECT * FROM customer
WHERE email LIKE '%gmail%';

-- Show customers added after 2006
SELECT * FROM public.customer
WHERE create_date > '2006-01-01';

-- Find active customers from a specific store
SELECT * FROM customer
WHERE activebool = true AND store_id = 1;

-- Show customers and their addresses
SELECT
    c.first_name,
    c.last_name,
    a.address,
    a.address_id
FROM customer AS c
LEFT JOIN address AS a
    ON c.address_id = a.address_id
LIMIT 10;

-- Show customers and their city
SELECT
    c.first_name,
    c.last_name,
    a.address,
    ci.city
FROM customer AS c
LEFT JOIN address AS a
    ON c.address_id = a.address_id
LEFT JOIN city AS ci
    ON a.city_id = ci.city_id;

-- Show customers and their country
SELECT
    c.first_name,
    c.last_name,
    a.address,
    ci.city,
    co.country
FROM customer AS c
LEFT JOIN address AS a
    ON c.address_id = a.address_id
LEFT JOIN city AS ci
    ON a.city_id = ci.city_id
LEFT JOIN country AS co
    ON ci.country_id = co.country_id;

-- Find customers from a specific city
SELECT
    first_name,
    last_name,
    city_id
FROM customer
LEFT JOIN address
    ON customer.address_id = address.address_id
WHERE address.city_id = 1;

-- Find customers without an address
SELECT * FROM customer AS c
LEFT JOIN address AS a
    ON c.address_id = a.address_id
WHERE a.address_id IS null;

-- Count customers in each store
SELECT
    store_id,
    COUNT(*) AS customer_count
FROM customer
GROUP BY store_id;

-- Count customers in each city
SELECT
    ci.city,
    COUNT(*) AS customer_count
FROM customer AS c
INNER JOIN address AS a
    ON c.address_id = a.address_id
INNER JOIN city AS ci
    ON a.city_id = ci.city_id
GROUP BY ci.city;

-- Count customers by country
SELECT
    co.country,
    COUNT(*) AS customer_count
FROM customer AS c
INNER JOIN address AS a
    ON c.address_id = a.address_id
INNER JOIN city AS ci
    ON a.city_id = ci.city_id
INNER JOIN country AS co
    ON ci.country_id = co.country_id
GROUP BY co.country
HAVING COUNT(*) > 10;

-- Find the city with the highest number of customers
SELECT
    ci.city,
    COUNT(*) AS record_count
FROM customer AS c
INNER JOIN address AS a
    ON c.address_id = a.address_id
INNER JOIN city AS ci
    ON a.city_id = ci.city_id
GROUP BY ci.city
ORDER BY record_count DESC
LIMIT 1;

-- Count customers by the first letter of their last name
SELECT
    LEFT(last_name, 1),
    COUNT(*) AS record_count
FROM customer
GROUP BY LEFT(last_name, 1);
