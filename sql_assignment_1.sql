-- SQL Assignment 1
-- Sakila database, MySQL Workbench

USE sakila;


-- Part 1

-- 1. Get all customers whose first name starts with 'J' and who are active.
SELECT customer_id, first_name, last_name, email
FROM customer
WHERE first_name LIKE 'J%'
  AND active = 1;

-- 2. Find all films where the title contains the word 'ACTION' or the description contains 'WAR'.
SELECT film_id, title, description
FROM film
WHERE title LIKE '%ACTION%'
   OR description LIKE '%WAR%';

-- 3. List all customers whose last name is not 'SMITH' and whose first name ends with 'a'.
SELECT customer_id, first_name, last_name
FROM customer
WHERE last_name <> 'SMITH'
  AND first_name LIKE '%a';

-- 4. Get all films where the rental rate is greater than 3.0 and the replacement cost is not null.
SELECT film_id, title, rental_rate, replacement_cost
FROM film
WHERE rental_rate > 3.0
  AND replacement_cost IS NOT NULL;

-- 5. Count how many customers exist in each store who have active status = 1.
SELECT store_id, COUNT(*) AS active_customers
FROM customer
WHERE active = 1
GROUP BY store_id
ORDER BY store_id;

-- 6. Show distinct film ratings available in the film table.
SELECT DISTINCT rating
FROM film;

-- 7. Find the number of films for each rental duration where the average length is more than 100 minutes.
SELECT rental_duration, COUNT(*) AS film_count, ROUND(AVG(length), 2) AS avg_length
FROM film
GROUP BY rental_duration
HAVING AVG(length) > 100
ORDER BY rental_duration;

-- 8. List payment dates and total amount paid per date, but only include days where more than 100 payments were made.
SELECT DATE(payment_date) AS payment_day, COUNT(*) AS payment_count, SUM(amount) AS total_amount
FROM payment
GROUP BY DATE(payment_date)
HAVING COUNT(*) > 100
ORDER BY payment_day;

-- 9. Find customers whose email address is null or ends with '.org'.
SELECT customer_id, first_name, last_name, email
FROM customer
WHERE email IS NULL
   OR email LIKE '%.org';
-- all 599 emails end with '.org', so every customer is returned

-- 10. List all films with rating 'PG' or 'G', and order them by rental rate in descending order.
SELECT film_id, title, rating, rental_rate
FROM film
WHERE rating IN ('PG', 'G')
ORDER BY rental_rate DESC;

-- 11. Count how many films exist for each length where the film title starts with 'T' and the count is more than 5.
SELECT length, COUNT(*) AS film_count
FROM film
WHERE title LIKE 'T%'
GROUP BY length
HAVING COUNT(*) > 5;
-- no rows: no length has more than 5 films starting with 'T'

-- 12. List all actors who have appeared in more than 10 films.
SELECT a.actor_id, a.first_name, a.last_name, COUNT(fa.film_id) AS film_count
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
HAVING COUNT(fa.film_id) > 10
ORDER BY film_count DESC;

-- 13. Find the top 5 films with the highest rental rates and longest lengths combined, ordering by rental rate first and length second.
SELECT film_id, title, rental_rate, length
FROM film
ORDER BY rental_rate DESC, length DESC
LIMIT 5;

-- 14. Show all customers along with the total number of rentals they have made, ordered from most to least rentals.
SELECT c.customer_id, c.first_name, c.last_name, COUNT(r.rental_id) AS total_rentals
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_rentals DESC;

-- 15. List the film titles that have never been rented.
SELECT f.film_id, f.title
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
HAVING COUNT(r.rental_id) = 0;


-- Part 2: Built-in functions

-- 1. Identify duplicates in the Customer table. Do not use customer_id to check the duplicates.
SELECT first_name, last_name, email, COUNT(*) AS duplicate_count
FROM customer
GROUP BY first_name, last_name, email
HAVING COUNT(*) > 1;
-- no rows, so there are no duplicate customers

-- 2. Number of times the letter 'a' is repeated in film descriptions.
SELECT film_id, title,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'a', '')) AS a_count
FROM film;

-- 3. Number of times each vowel is repeated in film descriptions.
SELECT film_id, title,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'a', '')) AS a_count,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'e', '')) AS e_count,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'i', '')) AS i_count,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'o', '')) AS o_count,
       CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'u', '')) AS u_count
FROM film;

-- 4. Display payments made by each customer: month-wise, year-wise and week-wise.

-- 4a. Month-wise
SELECT c.customer_id, c.first_name, c.last_name,
       YEAR(p.payment_date) AS pay_year, MONTH(p.payment_date) AS pay_month,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEAR(p.payment_date), MONTH(p.payment_date)
ORDER BY c.customer_id, pay_year, pay_month;

-- 4b. Year-wise
SELECT c.customer_id, c.first_name, c.last_name,
       YEAR(p.payment_date) AS pay_year,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEAR(p.payment_date)
ORDER BY c.customer_id, pay_year;

-- 4c. Week-wise
SELECT c.customer_id, c.first_name, c.last_name,
       YEARWEEK(p.payment_date) AS pay_week,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEARWEEK(p.payment_date)
ORDER BY c.customer_id, pay_week;

-- 5. Check if any given year is a leap year or not. You need not consider any table from the Sakila database. Write within the SELECT query with a hardcoded date.
-- change the date to check a different year
SELECT YEAR('2024-06-15') AS given_year,
       CASE
           WHEN MOD(YEAR('2024-06-15'), 400) = 0 THEN 'Leap year'
           WHEN MOD(YEAR('2024-06-15'), 100) = 0 THEN 'Not a leap year'
           WHEN MOD(YEAR('2024-06-15'), 4) = 0 THEN 'Leap year'
           ELSE 'Not a leap year'
       END AS result;

-- 6. Display the number of days remaining in the current year from today.
SELECT CURDATE() AS today,
       DATEDIFF(CONCAT(YEAR(CURDATE()), '-12-31'), CURDATE()) AS days_remaining;

-- 7. Display the quarter number (Q1, Q2, Q3, Q4) for the payment dates from the payment table.
SELECT payment_id, payment_date, CONCAT('Q', QUARTER(payment_date)) AS quarter_number
FROM payment;
