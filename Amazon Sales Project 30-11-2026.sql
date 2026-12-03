--Table 1-Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(50)
);

--Table 2-Products
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

--Table 3-Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    status VARCHAR(30)
);

--Table 4-Orderitems
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10,2)
);

--Customers Data
INSERT INTO customers VALUES
(1,'Rahul','Delhi','Delhi'),
(2,'Amit','Mumbai','Maharashtra'),
(3,'Priya','Pune','Maharashtra'),
(4,'Neha','Gurgaon','Haryana'),
(5,'Vikas','Jaipur','Rajasthan'),
(6,'Anjali','Noida','Uttar Pradesh');

Select * from customers;

--Products Data
INSERT INTO products VALUES
(101,'Laptop','Electronics'),
(102,'Mobile','Electronics'),
(103,'Headphones','Electronics'),
(104,'Shoes','Fashion'),
(105,'T-Shirt','Fashion'),
(106,'Watch','Accessories'),
(107,'Keyboard','Electronics'),
(108,'Bag','Fashion');

Select * from products;

--Orders Data
INSERT INTO orders VALUES
(1001,1,'2025-01-10','Completed'),
(1002,2,'2025-01-15','Completed'),
(1003,3,'2025-02-05','Completed'),
(1004,4,'2025-02-20','Cancelled'),
(1005,5,'2025-03-12','Completed'),
(1006,1,'2025-03-18','Completed'),
(1007,6,'2025-04-10','Completed'),
(1008,2,'2025-04-22','Completed'),
(1009,3,'2025-05-05','Cancelled'),
(1010,4,'2025-05-15','Completed');

Select * from orders;

--Order items Data
INSERT INTO order_items VALUES
(1,1001,101,1,55000),
(2,1001,103,2,1500),
(3,1002,102,1,20000),
(4,1002,104,2,2500),
(5,1003,105,3,800),
(6,1003,106,1,3000),
(7,1004,101,1,55000),
(8,1005,102,2,20000),
(9,1005,107,1,1200),
(10,1006,108,2,1800),
(11,1007,103,2,1500),
(12,1008,106,2,3000),
(13,1009,104,1,2500),
(14,1010,101,1,55000);

Select * from order_items;

--Display all customers
Select * from customers;

--Find all products in Electronics category.
Select * from products
Where category ='Electronics';

--Display completed orders
Select * from orders
Where status = 'Completed';

--Find total number of customers.
Select COUNT(*) AS total_customers
From customers;

--Calculate total sales revenue.
SELECT
SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.status = 'Completed';

--Find category-wise revenue.
SELECT
p.category,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o
ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY revenue DESC;

--Find top 5 selling products by quantity.
SELECT
p.product_name,
SUM(oi.quantity) AS total_quantity
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o
ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.product_name
ORDER BY total_quantity DESC
LIMIT 5;

--Find highest revenue-generating product.
SELECT
p.product_name,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o
ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 1;

--Find state-wise revenue.
SELECT
c.state,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.state
ORDER BY revenue DESC;

--Find second-highest revenue product using DENSE_RANK().
WITH product_sales AS (
    SELECT
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi
    ON p.product_id = oi.product_id
    JOIN orders o
    ON oi.order_id = o.order_id
    WHERE o.status = 'Completed'
    GROUP BY p.product_name
),
ranked_products AS (
    SELECT *,
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS rnk
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE rnk = 2;

--Find monthly sales revenue.
SELECT
TO_CHAR(o.order_date,'YYYY-MM') AS month,
SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY month
ORDER BY month;

--Find top 5 customers by spending.
Select
c.customer_name,
SUM(oi.quantity * oi.unit_price) AS spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_name
ORDER BY spending DESC
LIMIT 5;

--Find customers who have placed more than one completed order.
SELECT
c.customer_name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1;

