-- ============================================================
-- SQL Practice: E-commerce schema (PostgreSQL)
-- Tables: customers, products, orders, order_items
-- Run top to bottom: CREATE TABLE, then INSERT, then the practice queries.
-- ============================================================

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city          VARCHAR(50),
    signup_date   DATE
);

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50),
    category     VARCHAR(30),
    price        NUMERIC(10,2)
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date  DATE,
    status      VARCHAR(20)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT REFERENCES orders(order_id),
    product_id    INT REFERENCES products(product_id),
    quantity      INT
);
INSERT INTO customers VALUES
(1, 'Ananya',  'Bengaluru', '2024-01-10'),
(2, 'Rohan',   'Mumbai',    '2024-02-05'),
(3, 'Priya',   'Bengaluru', '2024-02-20'),
(4, 'Karthik', 'Chennai',   '2024-03-15'),
(5, 'Sana',    'Delhi',     '2024-04-01'),
(6, 'Vikram',  'Mumbai',    '2024-04-18'),
(7, 'Neha',    'Bengaluru', '2024-05-09'),
(8, 'Imran',   'Delhi',     '2024-06-02');

INSERT INTO products VALUES
(101, 'Wireless Mouse', 'Electronics', 799),
(102, 'Laptop Stand',   'Electronics', 1499),
(103, 'Notebook Pack',  'Stationery',  250),
(104, 'Water Bottle',   'Home',        599),
(105, 'Desk Lamp',      'Home',        1299),
(106, 'Headphones',     'Electronics', 2999),
(107, 'Pen Set',        'Stationery',  150);

INSERT INTO orders VALUES
(1001, 1, '2024-03-05', 'Delivered'),
(1002, 2, '2024-03-12', 'Delivered'),
(1003, 1, '2024-04-02', 'Delivered'),
(1004, 3, '2024-04-15', 'Cancelled'),
(1005, 4, '2024-05-10', 'Delivered'),
(1006, 5, '2024-05-22', 'Delivered'),
(1007, 2, '2024-06-01', 'Returned'),
(1008, 6, '2024-06-14', 'Delivered'),
(1009, 1, '2024-06-20', 'Delivered'),
(1010, 3, '2024-07-03', 'Delivered');

INSERT INTO order_items VALUES
(1,  1001, 101, 2),
(2,  1001, 103, 3),
(3,  1002, 106, 1),
(4,  1003, 102, 1),
(5,  1004, 104, 2),
(6,  1005, 105, 1),
(7,  1005, 103, 5),
(8,  1006, 101, 1),
(9,  1007, 106, 1),
(10, 1008, 104, 3),
(11, 1008, 102, 1),
(12, 1009, 106, 2),
(13, 1010, 105, 1),
(14, 1010, 101, 1);

/*Level 1 warm-up. We’re starting easy again, since the table names are new:

1.List all customers from Bengaluru.
2.Show product names and prices, most expensive first.
3.Find the average product price.
4.Count how many orders have the status Delivered.*/

SELECT customer_name FROM customers WHERE city = 'Bengaluru';

SELECT product_name,price  FROM products ORDER BY price DESC;

SELECT AVG(price) AS avg_product_price
FROM products;

SELECT COUNT(order_id) AS count_of_orders
FROM orders
WHERE status = 'Delivered';

/*Level 2. These bring in JOINs and GROUP BY on the new schema:

Q5. Show each order’s order_id, the customer’s name, and the order_date. (You’ll need to join orders and customers.)

Q6. Count the orders per customer, showing customer_name and the count. For now, only customers who have placed at least one order will appear.

Q7. Show each product category with the number of products in it and its average price.

Q8. List the names of all products that were ordered at least once. (Think about which table links products to orders. Pen Set should not appear.)

Q9. Find customers from Bengaluru or Delhi who signed up after March 2024.

Q10. Show the total quantity ordered for each product, with the product_name rather than the ID.*/

SELECT o.order_id, c.customer_name,o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

SELECT c.customer_name,COUNT(o.order_id) AS count_of_orders_per_customer
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) >= 1;

SELECT category,COUNT(*),AVG(price)
FROM  products
GROUP BY category;

SELECT p.product_name,COUNT(o.order_id) 
FROM order_items oi
JOIN  products p ON oi. product_id = p. product_id 
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.product_name
HAVING COUNT(o.order_id) >= 1;

SELECT customer_name
FROM customers
WHERE city IN ('Bengaluru','Delhi') AND signup_date > '2024-03-31';

SELECT p.product_name, SUM(quantity) AS total_quantity
FROM order_items oi
JOIN  products p ON oi. product_id = p. product_id 
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.product_name;

/*Level 3 uses the edge cases in this schema. Pen Set doesn’t appear in the table above because an inner JOIN drops products with no matches.
You’ve seen this before with Meera. Try these:

Q11. List customers who have never placed an order. (Expected: Neha and Imran.)

Q12. Show every product with its total quantity ordered, using 0 for products that were never ordered. 
Pen Set should appear with 0. (You’ll need LEFT JOIN and COALESCE.)

Q13. For each order, show the order_id and its total value, which is the sum of quantity * price over its items. 
(You’ll need order_items and products.)

Q14. Show the total value of Delivered orders only, per customer, sorted from highest to lowest. (Now the join to orders is needed.)

Q13 is the new one, because you’re multiplying two columns from different tables inside SUM.
Do a quick prediction first: for order 1001, work out by hand what the total should be (2 mice at 799, 3 notebook packs at 250), 
then check that your query agrees.*/

SELECT customer_name 
FROM customers 
LEFT JOIN orders ON customers.customer_id = orders.customer_id 
WHERE orders.order_id IS NULL;

SELECT p.product_name, 
       COALESCE(SUM(oi.quantity), 0) AS total_quantity
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

SELECT oi.order_id, 
       SUM(oi.quantity * p.price) AS total_order_value
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY oi.order_id;

SELECT c.customer_name, 
       SUM(oi.quantity * p.price) AS total_delivered_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_delivered_value DESC;

--Q15. Rank customers by total delivered spend, highest first, using RANK().
WITH customer_spend AS (
    SELECT c.customer_name,
           SUM(oi.quantity * p.price) AS total_delivered_value
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name,
       total_delivered_value,
       RANK() OVER (ORDER BY total_delivered_value DESC) AS spend_rank
FROM customer_spend;

--Q16: monthly delivered revenue with a running total
WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', o.order_date) AS month,
           SUM(oi.quantity * p.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT month, revenue,
       SUM(revenue) OVER (ORDER BY month) AS running_total
FROM monthly_revenue;

--Q17: the most expensive product in each category (name, not just price)
WITH ranked_products AS (
    SELECT product_name, category, price,
           RANK() OVER (PARTITION BY category ORDER BY  price DESC) AS rnk
    FROM products
)
SELECT product_name, category, price
FROM ranked_products
WHERE rnk = 1;

/*Q18: customers whose delivered spend is above the average customer’s spend.
This reuses your customer_spend CTE with an average comparison, like the chained CTE question.*/

WITH customer_spend AS (
    -- same CTE as before, unchanged
    SELECT c.customer_name,
           SUM(oi.quantity * p.price) AS total_delivered_value
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name, total_delivered_value
FROM customer_spend
WHERE total_delivered_value > (SELECT AVG(total_delivered_value) FROM customer_spend);

--Q19: for each customer, show their first and most recent order date and the number of days between them.
SELECT c.customer_name,MIN(o.order_date)AS first_order,MAX(o.order_date) AS last_order,
MAX(o.order_date) - MIN(o.order_date) AS days_between
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id,c.customer_name;

SELECT c.customer_name,
       COALESCE(SUM(oi.quantity * p.price), 0) AS total_delivered_value
FROM customers c
LEFT JOIN orders o
       ON c.customer_id = o.customer_id AND o.status = 'Delivered'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_delivered_value DESC;

/*Q1. Show the total delivered revenue per product category, highest first. Join order_items, products and orders, and filter on status.
Check: the three category totals should add up to 21586.*/

SELECT p.category, SUM(oi.quantity * p.price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id  = o.order_id 
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY total_revenue DESC;

/*Q2. Find the orders whose total value is above the average order value, using all orders. Show the order_id and its total. 
(A CTE that computes order totals, then a comparison, like your chained CTE work.)
Check: you should get 4 orders. Work out the average by hand first.*/
WITH total_values AS (
SELECT o.order_id , SUM(oi.quantity * p.price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id  = o.order_id 
GROUP BY o.order_id
),
overall_avg AS(
SELECT AVG(total_revenue) AS overall_avg_revenue
FROM total_values
)
SELECT order_id,total_revenue
FROM total_values
WHERE total_revenue > (SELECT overall_avg_revenue FROM overall_avg);

/* Q3. List customers who have bought products from at least 2 different categories, across all their orders.
Check: 4 customers should appear. Think about whether you need COUNT(DISTINCT ...).*/

SELECT c.customer_id, c.customer_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT p.category) >= 2;

/*Q4. For each customer, show the status of their most recent order, along with the order date. 
(ROW_NUMBER() partitioned by customer, ordered by date descending, then filter to 1.)
Check: 6 rows, because Neha and Imran have no orders. Rohan’s most recent order should show Returned.*/

WITH ranked_orders AS(
SELECT c.customer_name, o.status, o.order_date,
ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY o.order_date DESC) AS order_rank_desc
FROM orders o 
LEFT JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_name,status,order_date
FROM ranked_orders
WHERE order_rank_desc = 1;

/*Q5. Show the percentage of orders in each status, for example Delivered 80%. (A COUNT(*) per status divided by the total number of orders. A window function can give you the total without a second query.)
Check: 3 rows, with percentages that add up to 100.*/
SELECT status,
       COUNT(*) AS order_count,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 1) AS pct
FROM orders
GROUP BY status;

/*Q1. Find products that were bought by more than one customer. Show the product name and the number of distinct customers.
Check: 4 products appear.

Q2. Show each customer’s total number of items bought (sum of quantity) across all orders, with 0 for customers who never ordered.
(A LEFT JOIN question.) Check: 8 rows, and Neha and Imran show 0.

Q3. For each month, show the number of orders and the change in order count compared to the previous month. 
(LAG() over the monthly counts, in a CTE.) Check: the first month has a NULL change.

Q4. Find the average number of days between a customer’s signup date and their first order. Include only customers who have ordered. 
This needs a CTE with MIN(order_date) per customer, a join back to customers, date subtraction and AVG.*/

SELECT p.product_name, COUNT(DISTINCT o.customer_id) AS distinct_customer
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.product_name,p.product_id
HAVING COUNT(DISTINCT o.customer_id) > 1;

SELECT c.customer_name, COALESCE(SUM(oi.quantity), 0) AS total_quantity
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_name, c.customer_id;

WITH monthly_orders AS (
SELECT DATE_TRUNC('month',order_date) AS order_month,COUNT(order_id) AS count_orders
FROM orders 
GROUP BY DATE_TRUNC('month',order_date)
)
SELECT order_month,count_orders,count_orders - LAG(count_orders) OVER(ORDER BY order_month) AS order_count_change
FROM  monthly_orders
ORDER BY order_month;

WITH first_orders AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT AVG(fo.first_order_date - c.signup_date) AS avg_days_to_first_order
FROM first_orders fo
JOIN customers c ON fo.customer_id = c.customer_id;

/*
Q1. Total delivered revenue per customer city, highest first.
Check: 4 cities, and the totals add up to 21586.

Q2. List the customers who ever ordered Headphones, in any order status. Show each name once.
Check: 2 customers.

Q3. For each city, find the top-spending customer by delivered revenue. Show city, customer name and spend.
Check: 4 rows. Mumbai’s top spender may not be who you expect, so work out both Mumbai customers’ totals before you run it.

Q4. Find the orders that contain more than one distinct product. Show order_id and the number of distinct products.
Check: 4 orders.

Q5. Show each product category’s percentage share of delivered revenue, rounded to 2 decimals.
Check: 3 rows adding up to 100, with Electronics about 70% of the total. Remember the 100.0 lesson from the status-percentage question.*/

SELECT c.city,SUM(oi.quantity * p.price) AS total_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.city
ORDER BY total_revenue DESC;


SELECT DISTINCT c.customer_name
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.product_name = 'Headphones';


WITH customer_spending AS (
SELECT 
c.city, c.customer_name,SUM(oi.quantity * p.price) AS spend,
ROW_NUMBER() OVER (PARTITION BY c.city ORDER BY SUM(oi.quantity * p.price) DESC) AS rank_1
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.city,c.customer_name
)
SELECT city,customer_name,spend
FROM customer_spending
WHERE rank_1 = 1;


SELECT order_id, COUNT(DISTINCT product_id) AS count_of_distinct_products
FROM order_items
GROUP BY order_id 
HAVING COUNT(DISTINCT product_id) > 1;


SELECT p.category, ROUND(SUM(oi.quantity * p.price)*100.0 / SUM(SUM(oi.quantity * p.price)) OVER (),2
) AS percentage_share
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category;

/*Q1. Find customers whose orders were all Delivered, with no cancelled or returned ones. Only include customers who have ordered.
Check: 4 customers.

Q2. Find customers whose average order value (all orders) is above 2500, highest first. Show the customer name and the average,
rounded to 2 decimals.
Check: 4 rows, and the top one is 3296.00.

Q3. Find products that were never ordered by any customer from Delhi.
Check: 6 products. Work out which one is the exception before you run it.

Q4. Show every order with the customer’s name and a number for which order it was for that customer (1st, 2nd, 3rd), ordered by date.
Check: 10 rows, and Ananya’s orders are numbered 1, 2, 3.

Q5. Show month-over-month growth % of delivered revenue, rounded to 2 decimals. It needs a CTE for the monthly revenue, LAG, 
and the formula (this month - last month) / last month * 100.
Check: the first month is NULL, and the next four are about -71.97, 123.35, 177.60 and -77.43. Remember 100.0, not 100.*/

SELECT c.customer_id, c.customer_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(CASE WHEN  o.status = 'Delivered' THEN 1 END) = COUNT(o.order_id);

SELECT c.customer_name,c.customer_id, 
ROUND(SUM(oi.quantity * p.price) / COUNT(DISTINCT o.order_id),2) AS average_order_value
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name,c.customer_id
HAVING ROUND(SUM(oi.quantity * p.price) / COUNT(DISTINCT o.order_id),2) > 2500
ORDER BY average_order_value DESC;

SELECT product_id,product_name
FROM products
WHERE product_id NOT IN (
SELECT DISTINCT oi.product_id
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.city = 'Delhi' AND oi.product_id IS NOT NULL);

SELECT o.order_id, c.customer_id, c.customer_name,
DENSE_RANK() OVER (PARTITION BY c.customer_id ORDER BY o.order_date) AS ranked
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

WITH monthly_revenue AS (
SELECT DATE_TRUNC('month',o.order_date) AS month_date,
SUM(oi.quantity * p.price) AS total_revenue
FROM order_items oi
JOIN orders o  ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY DATE_TRUNC('month',o.order_date)
)
SELECT month_date,total_revenue,
LAG(total_revenue) OVER(ORDER BY month_date) AS previous_month_revenue,
((total_revenue - LAG(total_revenue) OVER (ORDER BY month_date)) 
 / LAG(total_revenue) OVER (ORDER BY month_date) * 100.0) AS mom_growth_percent
 FROM monthly_revenue;

/*Q1. Find customers who placed orders in more than one different month. Show the name and the number of distinct months.
Check: 3 customers. (Hint: COUNT(DISTINCT DATE_TRUNC('month', order_date)).)

Q2. Show every product’s delivered revenue, including Pen Set at 0, then keep only the products below the average across all 7 products.
Check: 5 products, including Pen Set. The average is about 3083.71. 
You’ll need LEFT JOINs, with the status filter in the ON clause, as in the stretch question from before.

Q3. For each customer with delivered orders, show their delivered spend and their percentage of total delivered revenue, rounded to 2 decimals.
Check: 6 rows, Ananya on top at 45.61, and the percentages add up to 100.

Q4. For each delivered order, show the customer name, order date, order total and a running total of that customer’s spend, ordered by date.
Check: 8 rows. Ananya’s running totals are 2348, 3847, 9845.

Q5. For each customer, find their second most recent order (all statuses). Customers with only one order shouldn’t appear.
Check: 3 rows: Ananya (1003), Rohan (1002) and Priya (1004).*/

SELECT c.customer_name, COUNT(DISTINCT DATE_TRUNC('month', o.order_date)) AS count_of_months
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_name, c.customer_id
HAVING  COUNT(DISTINCT DATE_TRUNC('month', o.order_date)) > 1;


WITH product_revenue AS(
SELECT p.product_name, COALESCE(SUM(CASE WHEN o.status = 'Delivered'
                  THEN oi.quantity * p.price END), 0) AS delivered_revenue
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.status = 'Delivered'
GROUP BY p.product_name, p.product_id
)
SELECT product_name,delivered_revenue
FROM product_revenue
WHERE delivered_revenue < (SELECT AVG(delivered_revenue) FROM product_revenue);


WITH customer_revenue AS (
SELECT c.customer_name,SUM(oi.quantity * p.price) AS delivered_spend
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_name,c.customer_id
)
SELECT customer_name,delivered_spend,
ROUND(
(delivered_spend/SUM(delivered_spend) OVER ()) * 100,2) AS percentage_of_delivered
FROM customer_revenue
ORDER BY delivered_spend DESC;

WITH order_totals AS (
    SELECT o.order_id, c.customer_id, c.customer_name, o.order_date,
           SUM(oi.quantity * p.price) AS order_total
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY o.order_id, c.customer_id, c.customer_name, o.order_date
)
SELECT customer_name, order_date, order_total,
       SUM(order_total) OVER (PARTITION BY customer_id ORDER BY order_date) AS running_total
FROM order_totals
ORDER BY customer_name, order_date;


WITH rankedorders AS (
SELECT c.customer_name,o.order_id, o.order_date,ROW_NUMBER() OVER(
PARTITION BY c.customer_id ORDER BY o.order_date DESC
) AS order_rank FROM orders o JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_name,order_id
FROM rankedorders
WHERE order_rank = 2;

/*Q1. Find the customer(s) with the most orders (all statuses), including everyone tied for first. Show the name and the order count.
Check: 1 row, Ananya with 3 orders. Write it so a tie would return all tied customers, not just one.

Q2. For each product category, count how many different customers bought from it (all orders).
Check: Electronics 5, Home 3, Stationery 2.

Q3. For each order, show the customer name, the order date, and the number of days since that customer’s previous order. Keep only rows where a previous order exists. (LAG on the order date, partitioned by customer.)
Check: 4 rows, with gaps of 28, 79, 81 and 79 days.

Q4. Find customers who bought both a Wireless Mouse and Headphones, in any orders.
Check: 1 customer, Ananya. Try it with INTERSECT, or with HAVING COUNT(DISTINCT ...) = 2.

Q5. Find the orders whose total is above that same customer’s average order value (all statuses). 
Show the order ID, customer name, order total and the customer’s average.
Check: 2 rows, orders 1009 and 1010. Customers with a single order have nothing to compare against, so they shouldn’t appear.*/

WITH customers_order_rank AS (
SELECT c.customer_name, COUNT(o.order_id) AS order_count,
RANK() OVER(ORDER BY COUNT(o.order_id) DESC) AS ranked
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name,c.customer_id
)
SELECT customer_name, order_count
FROM customers_order_rank
WHERE ranked = 1;


SELECT p.category,COUNT(DISTINCT c.customer_id) AS distinct_customer_count
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category;


WITH order_history AS(
SELECT c.customer_name, o.order_date, o.order_date - LAG(o.order_date) OVER(
PARTITION BY c.customer_id ORDER BY o.order_date) AS days_since_previous
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
)
SELECT customer_name,order_date,days_since_previous
FROM order_history
WHERE days_since_previous IS NOT NULL;

SELECT c.customer_name,COUNT(DISTINCT p.product_name) AS distinct_product_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE product_name IN ('Wireless Mouse','Headphones')
GROUP BY c.customer_name,c.customer_id
HAVING COUNT(DISTINCT product_name) = 2;

--OR
SELECT c.customer_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.product_name = 'Wireless Mouse'
INTERSECT
SELECT c.customer_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE product_name = 'Headphones';


WITH OrderTotals AS (
    -- Step 1: Calculate the total for each order
    SELECT 
        o.order_id,
        o.customer_id,
        c.customer_name,
        SUM(oi.quantity * p.price) AS order_total
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.order_id, o.customer_id, c.customer_name
),
CustomerMetrics AS (
    -- Step 2: Determine customer averages and their total order count
    SELECT 
        order_id,
        customer_name,
        order_total,
        AVG(order_total) OVER(PARTITION BY customer_id) AS customer_average,
        COUNT(order_id) OVER(PARTITION BY customer_id) AS order_count
    FROM OrderTotals
)
-- Step 3: Filter results based on the check criteria
SELECT 
    order_id,
    customer_name,
    ROUND(order_total, 2) AS order_total,
    ROUND(customer_average, 2) AS customer_average
FROM CustomerMetrics
WHERE order_total > customer_average
  AND order_count > 1;


/*Q1. For each city, show the number of customers and the number of customers who have placed at least one order.
Check: Bengaluru 3 and 2, Mumbai 2 and 2, Chennai 1 and 1, Delhi 2 and 1. 
Neha and Imran are the ones who never ordered, so you’ll need a LEFT JOIN and COUNT(DISTINCT ...).

Q2. Find the order(s) with the most units in total (the sum of quantity). If two orders tie, both should appear.
Check: 1 row, order 1005 with 6 units.

Q3. Rank all 7 products by the number of orders they appear in, using RANK() and DENSE_RANK() side by side. Include Pen Set.
Check: Wireless Mouse and Headphones are tied at the top, with 3 orders each.
Pen Set has 0 orders, and its RANK is 7 but its DENSE_RANK is only 3. 
The gap between those two numbers is the tie behavior you worked out on Day 4.

Q4. Show each month’s delivered revenue as a percentage of the best month, rounded to 2 decimals.
Check: 5 months. June is 100.00, March is 57.53, May 36.02, July 22.57 and April 16.13. 
(MAX(...) OVER () is the tool, and you can build on your monthly revenue CTE.)

Q5. Find all pairs of products bought together in the same order. Show both product names and how many orders they appeared together in.
Write each pair only once, so you don’t get both (A, B) and (B, A).
Check: 4 pairs, each appearing together in 1 order. 
This is a self-join on order_items with the condition a.product_id < b.product_id, the same idea as your employee-manager self-join. 
It’s a classic “market basket” question that interviewers like.*/

SELECT c.city,
       COUNT(DISTINCT c.customer_id) AS total_customers,
       COUNT(DISTINCT o.customer_id) AS customers_with_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY c.city;

WITH ranked_orders AS (
SELECT o.order_id, SUM(oi.quantity) AS total_quantity,
DENSE_RANK() OVER( ORDER BY SUM(oi.quantity) DESC) AS qty_rank
FROM order_items oi
JOIN orders o ON oi.order_id  = o.order_id  
GROUP BY o.order_id
)
SELECT order_id,total_quantity
FROM ranked_orders
WHERE qty_rank = 1;


SELECT p.product_name,
       COUNT(DISTINCT oi.order_id) AS order_count,
       RANK()       OVER (ORDER BY COUNT(DISTINCT oi.order_id) DESC) AS "RANK",
       DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT oi.order_id) DESC) AS "DENSE_RANK"
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY order_count DESC, p.product_name;

WITH monthly_revenue AS (
SELECT DATE_TRUNC('month',o.order_date) AS order_month, SUM(oi.quantity * p.price) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY DATE_TRUNC('month',o.order_date)
)
SELECT order_month, total_revenue,
       ROUND(total_revenue * 100.0 / MAX(total_revenue) OVER (), 2) AS percentage_of_max
FROM monthly_revenue
ORDER BY order_month;

-- TODO (Q5 of this set): pairs of products bought together in the same order.
-- Self-join on order_items with a.product_id < b.product_id.
