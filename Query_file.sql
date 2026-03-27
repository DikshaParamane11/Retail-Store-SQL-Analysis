-- 1.Show all orders with customer name, order date, and total amount
SELECT c.first_name,c.last_name,o.order_date,o.total_amount
FROM customers c,orders o
WHERE c.customer_id=o.customer_id;

-- 2.List all products purchased by each customer (customer name, product name, quantity).
SELECT c.first_name,c.last_name,p.product_name,oi.quantity
FROM customers c,orders o,products p,order_items oi
WHERE c.customer_id=o.customer_id 
AND o.order_id=oi.order_id
AND p.product_id=oi.product_id;

-- 3.How many customers are registered in the system?
SELECT count(customer_id)AS total_customers
FROM customers;

-- 4.Who are the Top 5 customers by total spending?
SELECT c.customer_id,c.first_name,c.last_name,
SUM(oi.quantity*oi.unit_price) AS total_spent
FROM customers c,order_items oi,orders o
WHERE c.customer_id=o.customer_id 
AND o.order_id=oi.order_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 2;

-- 5.List all customers who have placed more than 1 order (loyal customers).
SELECT c.customer_id, c.first_name, c.last_name, COUNT(o.order_id) AS total_orders
FROM customers c,orders o
WHERE c.customer_id=o.customer_id 
GROUP BY c.customer_id
HAVING count(o.order_id)>1;

-- 6.What is the total revenue generated from all orders?
SELECT SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi;

-- 7.Show the monthly sales trend (month, total sales).
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
SUM(oi.quantity * oi.Unit_price) AS monthly_sales
FROM orders o,order_items oi
WHERE o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

-- 8.What is the average order value (AOV)?
SELECT AVG(order_total) AS avg_order_value
FROM (SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o,order_items oi 
WHERE o.order_id = oi.order_id
GROUP BY o.order_id
) AS order_totals;

-- 9.List the Top 10 best-selling products (by quantity sold).
SELECT p.product_id, p.product_name, SUM(oi.quantity) AS total_sold
FROM products p,order_items oi 
WHERE p.product_id = oi.product_id
GROUP BY p.product_id
ORDER BY total_sold DESC
LIMIT 10;

-- 10.List the Top 10 revenue-generating products (by sales amount).
SELECT p.product_id, p.product_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p,order_items oi 
WHERE p.product_id = oi.product_id
GROUP BY p.product_id
ORDER BY revenue DESC
LIMIT 10;

-- 11.Which products have never been ordered?
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

SELECT product_id, product_name
FROM products
WHERE product_id NOT IN (
SELECT product_id 
FROM order_items);

-- 12.Show the count of orders grouped by order status (Pending, Shipped, Delivered).
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

-- 13.List all pending deliveries with customer details.
SELECT o.order_id, c.customer_id,c.first_name,c.last_name, o.order_date, o.order_status
FROM orders o,customers c
WHERE c.customer_id=o.customer_id
AND order_status = 'Processing';

-- 14.Show revenue from delivered orders only
SELECT SUM(oi.quantity * oi.unit_price) AS delivered_revenue
FROM orders o, order_items oi 
WHERE o.order_id = oi.order_id
AND o.order_status = 'Delivered';

-- 15.Show the top 5 customers by delivered orders
-- (Identifies loyal customers with the most successful purchases.)
SELECT c.customer_id, c.first_name, c.last_name, COUNT(o.order_id) AS delivered_orders
FROM customers c, orders o 
WHERE c.customer_id = o.customer_id
AND o.order_status = 'Delivered'
GROUP BY c.customer_id
ORDER BY delivered_orders DESC
LIMIT 5;

-- 16.customer who atleast cancelled and delivered order 1 time
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c, orders o 
WHERE c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) > 0
AND SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) > 0;

-- 17.Show the total spending of each customer.
SELECT c.first_name, c.last_name, SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c, orders o,order_items oi
WHERE c.customer_id = o.customer_id
AND o.order_id = oi.order_id
GROUP BY c.customer_id
ORDER BY total_spent DESC;

-- 18.Find the Top 3 customers by spending.
SELECT c.city, c.customer_id, c.first_name, c.last_name,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c,orders o,order_items oi
WHERE c.customer_id = o.customer_id
AND o.order_id = oi.order_id
GROUP BY  c.customer_id
ORDER BY c.city, total_spent DESC
LIMIT 3;

-- 19.Find the Top 3 customers in each city by spending.
SELECT c.city, c.customer_id, c.first_name, c.last_name, 
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c,orders o,order_items oi
WHERE c.customer_id = o.customer_id
AND o.order_id = oi.order_id
GROUP BY  c.customer_id
HAVING (SELECT COUNT(*) 
FROM (SELECT c2.customer_id, SUM(oi2.quantity * oi2.unit_price) AS total_spent
FROM customers c2,orders o2,order_items oi2
WHERE c2.customer_id = o2.customer_id
AND o2.order_id = oi2.order_id
AND c2.city = c.city
GROUP BY c2.customer_id
HAVING SUM(oi2.quantity * oi2.unit_price) > SUM(oi.quantity * oi.unit_price)
   ) AS higher_spenders) < 3
ORDER BY c.city, total_spent DESC;

-- 20.Retrieve the most popular product category.
SELECT p.category, SUM(oi.quantity) AS total_sold
FROM products p,order_items oi 
WHERE p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_sold DESC
LIMIT 3;

-- 21.Show the month with the highest revenue.
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o,order_items oi
WHERE o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY revenue DESC
LIMIT 1;

-- 22.Create a view for the top 10 products by revenue.
CREATE VIEW top_10_products AS
SELECT p.product_id, p.product_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p,order_items oi
WHERE p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 10;

-- 23.Update the stock quantity of a product after an order is placed.
UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id =45;  


