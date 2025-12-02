CREATE DATABASE joinpractice;

-- Customers table
CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  name        TEXT,
  city        TEXT
);

-- Products table
CREATE TABLE products (
  product_id SERIAL PRIMARY KEY,
  product_name TEXT,
  price NUMERIC(10,2)
);

-- Orders table
CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  product_id INT REFERENCES products(product_id),
  quantity INT,
  order_date DATE
);

-- Departments table
CREATE TABLE departments (
  dept_id SERIAL PRIMARY KEY,
  dept_name TEXT
);

-- Employees table
CREATE TABLE employees (
  emp_id SERIAL PRIMARY KEY,
  emp_name TEXT,
  dept_id INT REFERENCES departments(dept_id),
  manager_id INT
);

-- Insert sample data
INSERT INTO customers (name, city) VALUES
('Alice', 'New York'),
('Bob', 'Los Angeles'),
('Carol', 'Chicago'),
('David', 'New York');

INSERT INTO products (product_name, price) VALUES
('Laptop', 1200),
('Mouse', 25),
('Keyboard', 45),
('Monitor', 300);

INSERT INTO orders (customer_id, product_id, quantity, order_date) VALUES
(1, 1, 1, '2024-05-10'),
(1, 2, 2, '2024-05-10'),
(2, 3, 1, '2024-06-01'),
(3, 1, 1, '2024-06-15');

INSERT INTO departments (dept_name) VALUES
('Sales'), ('HR'), ('MECH');

INSERT INTO employees (emp_name, dept_id, manager_id) VALUES
('Emma', 1, NULL),
('Frank', 1, 1),
('Grace', 3, NULL),
('Henry', 3, 3),
('Isabel', 2, NULL);

--List all orders with customer names and product names.
SELECT ord.order_id,cust.name,prd.product_name
FROM orders ord
INNER JOIN customers cust ON ord.customer_id=cust.customer_id 
INNER JOIN products prd ON prd.product_id=ord.product_id;

--Show each customer and the number of orders they have placed.
SELECT cust.customer_id,cust.name, COUNT(ord.order_id)
FROM customers cust 
JOIN orders ord ON cust.customer_id=ord.customer_id 
GROUP BY cust.customer_id;

--Show all customers, even if they haven’t placed any orders.
SELECT cust.customer_id,cust.name, COUNT(ord.order_id)
FROM customers cust 
LEFT JOIN orders ord ON cust.customer_id=ord.customer_id 
GROUP BY cust.customer_id;

--Find customers who never ordered anything.
SELECT cust.name,COUNT(ord.order_id) 
FROM customers cust 
LEFT JOIN orders ord ON ord.customer_id=cust.customer_id 
GROUP BY cust.customer_id 
HAVING COUNT(ord.order_id) = 0;

SELECT * FROM customers cust
FULL JOIN orders ord ON cust.customer_id = ord.customer_id
WHERE ord.order_id IS null;

--Show order details (customer name, product name, quantity, total price) for orders after 2024-05-31.
SELECT cust.name,prd.product_name,ord.quantity,prd.price * ord.quantity AS total_price FROM orders ord 
JOIN customers cust ON cust.customer_id = ord.customer_id 
JOIN products prd ON prd.product_id=ord.product_id
WHERE ord.order_date > '2024-05-31';

--List all orders made by customers living in 'New York'.
SELECT cust.name FROM orders ord 
JOIN customers cust ON cust.customer_id = ord.customer_id
GROUP BY cust.city,cust.name
HAVING cust.city = 'New York';

--Show each employee with their manager’s name.
SELECT emp1.emp_name AS emp,
emp2.emp_name AS manager 
FROM employees emp1 
JOIN employees emp2 ON emp2.emp_id= emp1.manager_id;

--List departments and their employees (include departments even with no employees).
SELECT dept.dept_name,STRING_AGG(emp.emp_name,',') AS employee FROM departments dept 
FULL JOIN employees emp ON emp.dept_id=dept.dept_id
GROUP BY dept.dept_id;

--Show total sales amount (sum of price × quantity) per customer.
SELECT cust.name, SUM(prd.price * ord.quantity) AS sale FROM orders ord 
JOIN products prd ON prd.product_id = ord.product_id 
JOIN customers cust ON cust.customer_id = ord.customer_id
GROUP BY cust.customer_id;

--Show each city and how many unique customers from that city have made orders.
SELECT DISTINCT cust.city AS city, COUNT(cust.customer_id) AS UniqueCustomers FROM customers cust 
JOIN orders ord ON ord.customer_id = cust.customer_id
GROUP BY cust.city;

--Find top 1 most expensive order per customer.
SELECT 
    c.name,
    o.order_id,
    p.price * o.quantity AS total_price
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN products p ON p.product_id = o.product_id
JOIN (
    SELECT 
        cust.customer_id,
        MAX(prd.price * ord.quantity) AS max_total
    FROM customers cust
    JOIN orders ord ON ord.customer_id = cust.customer_id
    JOIN products prd ON prd.product_id = ord.product_id
    GROUP BY cust.customer_id
) t 
ON t.customer_id = c.customer_id 
AND t.max_total = p.price * o.quantity;

--Find products that have never been ordered.
SELECT prd.product_id, prd.product_name,
FROM products prd
FULL JOIN orders ord ON ord.product_id = prd.product_id 
GROUP BY prd.product_id
HAVING COUNT(ord.product_id) = 0;


