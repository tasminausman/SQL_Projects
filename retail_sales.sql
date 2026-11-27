CREATE DATABASE IF NOT EXISTS retail_db;
USE retail_db;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
SET FOREIGN_KEY_CHECKS = 1;
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    city        VARCHAR(100) NOT NULL
);
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    category   VARCHAR(100) NOT NULL,
    price      DECIMAL(10,2) NOT NULL CHECK (price > 0)
);
CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date  DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
    item_id    INTEGER PRIMARY KEY,
    order_id   INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
INSERT INTO customers VALUES
 (1,'Ali Khan','Karachi'),(2,'Sara Ahmed','Lahore'),(3,'Usman Raza','Karachi'),
 (4,'Hina Malik','Islamabad'),(5,'Bilal Sheikh','Lahore'),(6,'Ayesha Noor','Karachi'),
 (7,'Zain Abbas','Islamabad'),(8,'Fatima Iqbal','Karachi'),(9,'Omar Farooq','Lahore'),
 (10,'Maryam Tariq','Karachi');
INSERT INTO products VALUES
 (1,'Laptop','Electronics',800),(2,'Smartphone','Electronics',500),
 (3,'Headphones','Electronics',80),(4,'Tablet','Electronics',300),
 (5,'T-Shirt','Clothing',15),(6,'Jeans','Clothing',40),
 (7,'Rice 5kg','Grocery',10),(8,'Cooking Oil','Grocery',8),
 (9,'Novel','Books',12),(10,'Notebook Pack','Stationery',5);
INSERT INTO orders VALUES
 (1,1,'2026-01-05'),(2,2,'2026-01-12'),(3,3,'2026-01-20'),(4,4,'2026-02-02'),
 (5,5,'2026-02-14'),(6,1,'2026-02-20'),(7,6,'2026-03-03'),(8,7,'2026-03-15'),
 (9,2,'2026-03-22'),(10,8,'2026-04-01'),(11,3,'2026-04-10'),(12,9,'2026-04-18'),
 (13,4,'2026-05-02'),(14,5,'2026-05-09'),(15,6,'2026-05-25');
INSERT INTO order_items VALUES
 (1,1,1,2),(2,1,5,3),
 (3,2,2,3),(4,2,7,5),
 (5,3,3,4),(6,3,6,2),
 (7,4,4,3),(8,4,9,2),
 (9,5,1,1),(10,5,8,4),
 (11,6,2,2),(12,6,10,6),
 (13,7,1,2),(14,7,5,2),
 (15,8,3,5),(16,8,7,3),
 (17,9,4,2),(18,9,6,1),
 (19,10,2,2),(20,10,9,1),
 (21,11,1,1),(22,11,8,2),
 (23,12,3,3),(24,12,5,4),
 (25,13,2,1),(26,13,10,4),
 (27,14,4,2),(28,14,7,2),
 (29,15,1,1),(30,15,6,3),
 (31,3,6,10),(32,7,5,12),(33,9,9,15),(34,11,7,12),(35,13,8,10);
SELECT * FROM customers WHERE city = 'Karachi';
SELECT name, category, price FROM products WHERE price > 100 ORDER BY price DESC;
SELECT name, category FROM products WHERE category IN ('Clothing','Grocery');
SELECT * FROM orders WHERE order_date BETWEEN '2026-02-01' AND '2026-02-28';
SELECT name FROM products WHERE name LIKE '%o%';
SELECT name, price FROM products ORDER BY price ASC LIMIT 3;
SELECT city, COUNT(*) AS customers FROM customers GROUP BY city;
SELECT category, ROUND(AVG(price),2) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price
FROM products GROUP BY category;
SELECT SUM(quantity) AS total_units FROM order_items;
SELECT o.order_id, c.name AS customer, p.name AS product, oi.quantity, p.price,
       oi.quantity * p.price AS line_total
FROM order_items oi
INNER JOIN orders o    ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN products p  ON oi.product_id = p.product_id
ORDER BY o.order_id;
SELECT SUM(oi.quantity * p.price) AS total_revenue
FROM order_items oi INNER JOIN products p ON oi.product_id = p.product_id;
SELECT p.category,
       SUM(oi.quantity * p.price) AS revenue,
       ROUND(100.0 * SUM(oi.quantity * p.price) /
             (SELECT SUM(oi2.quantity * p2.price)
              FROM order_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id), 2) AS pct_of_sales
FROM order_items oi INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;
SELECT p.name, SUM(oi.quantity * p.price) AS revenue
FROM order_items oi INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id ORDER BY revenue DESC LIMIT 5;
SELECT c.city, SUM(oi.quantity * p.price) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.city ORDER BY revenue DESC;
SELECT SUBSTR(o.order_date,1,7) AS month, SUM(oi.quantity * p.price) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY month ORDER BY month;
SELECT c.name, COUNT(o.order_id) AS orders_placed
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id ORDER BY orders_placed DESC;
SELECT c.name FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
SELECT p.name FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.item_id IS NULL;
SELECT c.name, SUM(oi.quantity * p.price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id
HAVING total_spent > 1000
ORDER BY total_spent DESC;
SELECT p.category, SUM(oi.quantity) AS units
FROM order_items oi JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category HAVING units > 2;
SELECT c.city, COUNT(o.order_id) AS orders
FROM customers c JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.city HAVING orders >= 3;
SELECT name, price FROM products
WHERE price > (SELECT AVG(price) FROM products);
SELECT name FROM customers WHERE customer_id IN (
    SELECT o.customer_id FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.category = 'Electronics');
SELECT order_id, order_total FROM (
    SELECT oi.order_id, SUM(oi.quantity * p.price) AS order_total
    FROM order_items oi JOIN products p ON oi.product_id = p.product_id
    GROUP BY oi.order_id) AS order_totals
WHERE order_total > (
    SELECT AVG(t) FROM (
        SELECT SUM(oi.quantity * p.price) AS t
        FROM order_items oi JOIN products p ON oi.product_id = p.product_id
        GROUP BY oi.order_id) AS x);
SELECT c.name, SUM(oi.quantity * p.price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id
HAVING total_spent = (
    SELECT MAX(s) FROM (
        SELECT SUM(oi2.quantity * p2.price) AS s
        FROM orders o2
        JOIN order_items oi2 ON o2.order_id = oi2.order_id
        JOIN products p2 ON oi2.product_id = p2.product_id
        GROUP BY o2.customer_id) AS y);
