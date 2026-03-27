-- Retrieve all customers' first and last names.
SELECT first_name,last_name
FROM customers;

-- List all products with their prices.
SELECT product_name,price
FROM products;

-- Find the total number of orders placed.
SELECT COUNT(order_status) AS total_order_placed FROM orders
where order_status='delivered';

-- Show all orders placed by a specific customer.
SELECT o.order_id,o.customer_id,p.product_name,o.order_date,o.order_status,oi.quantity,oi.unit_price 
FROM orders o,order_items oi,products p
where o.order_id=oi.order_id and customer_id=50;

-- Get the details of a specific order (order ID = 1).
SELECT * FROM orders
WHERE order_id=1;

-- Count how many times each product has been ordered.
SELECT product_id,COUNT(*) AS order_count
FROM order_items
GROUP BY product_id
ORDER BY order_count DESC;

