create database nursery_management_system;
CREATE TABLE plants (
    plant_id SERIAL PRIMARY KEY,
    plant_name VARCHAR(100) NOT NULL,
    category VARCHAR(50), -- e.g. Indoor, Outdoor, Flowering
    price NUMERIC(8,2),
    stock INT,
    date_added DATE DEFAULT CURRENT_DATE
);
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_number VARCHAR(15),
    city VARCHAR(50)
);
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    city VARCHAR(50)
);
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE DEFAULT CURRENT_DATE,
    total_amount NUMERIC(10,2)
);
CREATE TABLE order_items (
    order_id INT REFERENCES orders(order_id),
    plant_id INT REFERENCES plants(plant_id),
    quantity INT,
    item_price NUMERIC(8,2),
    PRIMARY KEY (order_id, plant_id)
);
INSERT INTO plants (plant_name, category, price, stock)
VALUES
('Aloe Vera', 'Indoor', 150.00, 40),
('Rose', 'Flowering', 200.00, 25),
('Tulsi', 'Herbal', 100.00, 50),
('Money Plant', 'Indoor', 180.00, 30),
('Marigold', 'Outdoor', 120.00, 20);
INSERT INTO suppliers (supplier_name, contact_number, city)
VALUES
('GreenGrow Suppliers', '9876543210', 'Pune'),
('NatureNest Co.', '9765432109', 'Delhi'),
('UrbanRoots Pvt Ltd', '9898989898', 'Bangalore');
INSERT INTO customers (full_name, phone, city)
VALUES
('Amit Sharma', '9823456789', 'Mumbai'),
('Priya Patel', '9876543211', 'Ahmedabad'),
('Ravi Kumar', '9767893456', 'Delhi'),
('Sonia Das', '9988776655', 'Kolkata');
INSERT INTO orders (customer_id, order_date, total_amount)
VALUES
(1, '2025-10-15', 350.00),
(2, '2025-10-16', 200.00),
(3, '2025-10-17', 450.00);
INSERT INTO order_items (order_id, plant_id, quantity, item_price)
VALUES
(1, 1, 1, 150.00),
(1, 3, 2, 100.00),
(2, 2, 1, 200.00),
(3, 4, 1, 180.00),
(3, 5, 2, 120.00);

--Retrieve the top 1 customers who spent the most in total purchases.
select cust.customer_id, SUM(ord.total_amount) from customers cust 
join orders ord 
on ord.customer_id = cust.customer_id 
group by ord.total_amount,cust.customer_id
order by total_amount desc limit 1;

--Find all plants that were never ordered by any customer.
select * from plants pl where plant_id not in (select plant_id from order_items);

--Show the most expensive plant in each category.
SELECT p.*
FROM plants p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM plants p2
    WHERE p2.category = p.category
);

--Display the total number of orders placed by customers in each city.
select cust.city, count (ord.order_id)
from customers cust 
join orders ord 
on ord.customer_id = cust.customer_id 
group by cust.city

--Show all customers who ordered more than 3 different plants in total.
SELECT 
    cust.customer_id,
    cust.full_name,
    COUNT(DISTINCT oi.plant_id) AS total_unique_plants
FROM customers cust
JOIN orders ord 
    ON ord.customer_id = cust.customer_id
JOIN order_items oi 
    ON oi.order_id = ord.order_id
GROUP BY cust.customer_id, cust.full_name
HAVING COUNT(DISTINCT oi.plant_id) > 3;

--Find the total stock value (price × stock) of all plants available in the nursery.
select sum(price * stock) from plants ;

--Display the order ID, total amount, and number of unique plant types in each order.
select ord.order_id, ord.total_amount, COUNT(DISTINCT oi.plant_id) 
from orders ord join order_items oi on oi.order_id = ord.order_id 
group by ord.order_id;

--Show the most frequently ordered plant (the plant with the highest total quantity sold).
SELECT 
    pl.plant_id,
    pl.plant_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM plants pl
JOIN order_items oi 
    ON oi.plant_id = pl.plant_id
GROUP BY pl.plant_id, pl.plant_name
ORDER BY total_quantity_sold DESC
LIMIT 1;

--Retrieve the customers who placed an order in the last 30 days.
SELECT DISTINCT
    c.*
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_date >= CURRENT_DATE - INTERVAL '30 DAY';

--Show each plant’s rank by price within its category (use window functions).
select plant_name,rank()over(partition by category order by price) from plants;

--Find the second-highest priced plant in each category.
SELECT 
    plant_name, category, price
FROM (
    SELECT 
        plant_name, category, price,
        ROW_NUMBER() OVER (
            PARTITION BY category 
            ORDER BY price DESC
        ) AS rn
    FROM plants
) t
WHERE rn = 2;

--Retrieve customers who have ordered both Indoor and Outdoor plants.
SELECT 
    cust.customer_id,
    cust.full_name
FROM customers cust
JOIN orders ord 
    ON ord.customer_id = cust.customer_id
JOIN order_items oi 
    ON oi.order_id = ord.order_id
JOIN plants pl 
    ON pl.plant_id = oi.plant_id
WHERE pl.category IN ('Indoor', 'Outdoor')
GROUP BY cust.customer_id, cust.full_name
HAVING COUNT(DISTINCT pl.category) = 2;


