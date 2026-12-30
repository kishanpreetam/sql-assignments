-- SQL Assignment 2: Built-in functions
-- Sakila database, MySQL Workbench

USE sakila;

-- 1. Identify if there are duplicates in Customer table. Don't use customer id to check the duplicates
SELECT first_name, last_name, email, COUNT(*) AS duplicate_count
FROM customer
GROUP BY first_name, last_name, email
HAVING COUNT(*) > 1;
-- no rows, so there are no duplicate customers

-- 2. Number of times letter 'a' is repeated in film descriptions
SELECT SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'a', ''))) AS a_count
FROM film;

-- 3. Number of times each vowel is repeated in film descriptions
SELECT SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'a', ''))) AS a_count,
       SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'e', ''))) AS e_count,
       SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'i', ''))) AS i_count,
       SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'o', ''))) AS o_count,
       SUM(CHAR_LENGTH(description) - CHAR_LENGTH(REPLACE(LOWER(description), 'u', ''))) AS u_count
FROM film;

-- 4. Display the payments made by each customer
--    1. Month wise
SELECT c.customer_id, c.first_name, c.last_name,
       YEAR(p.payment_date) AS pay_year, MONTH(p.payment_date) AS pay_month,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEAR(p.payment_date), MONTH(p.payment_date)
ORDER BY c.customer_id, pay_year, pay_month;

--    2. Year wise
SELECT c.customer_id, c.first_name, c.last_name,
       YEAR(p.payment_date) AS pay_year,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEAR(p.payment_date)
ORDER BY c.customer_id, pay_year;

--    3. Week wise
-- weeks start on Monday
SELECT c.customer_id, c.first_name, c.last_name,
       YEARWEEK(p.payment_date, 1) AS pay_week,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_amount
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, YEARWEEK(p.payment_date, 1)
ORDER BY c.customer_id, pay_week;

-- 5. Check if any given year is a leap year or not. You need not consider any table from sakila database. Write within the select query with hardcoded date
-- change the date to check a different year
SELECT YEAR('2024-06-15') AS given_year,
       CASE
           WHEN MOD(YEAR('2024-06-15'), 400) = 0 THEN 'Leap year'
           WHEN MOD(YEAR('2024-06-15'), 100) = 0 THEN 'Not a leap year'
           WHEN MOD(YEAR('2024-06-15'), 4) = 0 THEN 'Leap year'
           ELSE 'Not a leap year'
       END AS result;

-- 6. Display number of days remaining in the current year from today.
-- today is counted as well
SELECT CURDATE() AS today,
       DATEDIFF(CONCAT(YEAR(CURDATE()), '-12-31'), CURDATE()) + 1 AS days_remaining;

-- 7. Display quarter number(Q1,Q2,Q3,Q4) for the payment dates from payment table.
SELECT payment_id, payment_date, CONCAT('Q', QUARTER(payment_date)) AS quarter_number
FROM payment;
