CREATE DATABASE Travel_Tourism;

-- Destinations
CREATE TABLE Destinations (
    destination_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    type VARCHAR(30),
    rating DECIMAL(2,1)
);

-- Tour Packages
CREATE TABLE Tour_Packages (
    package_id SERIAL PRIMARY KEY,
    destination_id INT REFERENCES Destinations(destination_id),
    package_name VARCHAR(50),
    duration_days INT,
    price DECIMAL(10,2) UNIQUE
);

-- Customers
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(30),
    last_name VARCHAR(30),
    email VARCHAR(50) UNIQUE NOT NULL,
    phone VARCHAR(15)
);

-- Bookings
CREATE TABLE Bookings (
    booking_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES Customers(customer_id),
    package_id INT REFERENCES Tour_Packages(package_id),
    booking_date DATE,
    travelers INT NOT NULL
);

-- Insert sample data
INSERT INTO Destinations (name, country, type, rating) VALUES
('Santorini', 'Greece', 'Beach', 4.8),
('Kyoto', 'Japan', 'City', 4.7),
('Swiss Alps', 'Switzerland', 'Mountain', 4.9),
('Machu Picchu', 'Peru', 'Historical', 4.6),
('Bali', 'Indonesia', 'Beach', 4.5);

INSERT INTO Tour_Packages (destination_id, package_name, duration_days, price) VALUES
(1, 'Santorini Luxury Escape', 5, 2500),
(2, 'Kyoto Cultural Tour', 7, 3000),
(3, 'Alpine Adventure', 10, 4000),
(4, 'Inca Trail Expedition', 6, 2200),
(5, 'Bali Beach Holiday', 4, 1800);

INSERT INTO Customers (first_name, last_name, email, phone) VALUES
('Alice', 'Johnson', 'alice.johnson@example.com', '1234567890'),
('Bob', 'Smith', 'bob.smith@example.com', '2345678901'),
('Catherine', 'Lee', 'catherine.lee@example.com', '3456789012'),
('David', 'Brown', 'david.brown@example.com', '4567890123'),
('Eva', 'Davis', 'eva.davis@example.com', '5678901234');

INSERT INTO Bookings (customer_id, package_id, booking_date, travelers) VALUES
(1, 1, '2025-05-10', 2),
(2, 3, '2025-06-15', 4),
(3, 2, '2025-07-20', 1),
(4, 4, '2025-08-05', 3),
(5, 5, '2025-09-12', 2);

=====================================Introduction to Databases & Basic CRUD=================================

--Create a new destination for “Rio de Janeiro, Brazil, Beach, 4.6”.
INSERT INTO Destinations 
(name,country,type,rating) values ('Rio de Janeiro', 'Brazil', 'Beach', 4.6);

--Insert a new tour package for this destination.
INSERT INTO Tour_Packages (destination_id, package_name, duration_days, price) values (6,'Dubai visit',4,2000);

--Update the rating of “Bali” to 4.7.
UPDATE Destinations 
SET rating = 4.7 
WHERE name = 'Bali';

--Delete the booking made by “Eva Davis”.
DELETE FROM 
Bookings 
WHERE customer_id = (select customer_id
					 from customers 
					 where first_name = 'Eva' and last_name = 'Davis');

--Select all columns from Customers.
SELECT * FROM Customers;

--Select package_name and price from Tour_Packages.
SELECT package_name,price from Tour_Packages;

================================WHERE, Logical Operators, ORDER BY, LIMIT, DISTINCT, ALIAS===============================

--Find all packages with price greater than 2500.
SELECT * FROM Tour_Packages WHERE price > 2500;

--Retrieve all bookings with travelers > 2 AND package price > 2000.
SELECT * 
FROM Bookings 
WHERE travelers > 2 
AND package_id IN (select package_id 
				   from Tour_Packages 
				   where price > 2000);

--List all destinations in “Beach” type or “Mountain” type.
SELECT * FROM Destinations where type IN ('Beach','Mountain');

--Show all customers ordered by last_name ascending.
SELECT * FROM customers ORDER BY last_name;

--Display the top 3 most expensive packages.
SELECT * FROM Tour_Packages ORDER BY price DESC LIMIT 3;

--Show distinct destination types.
SELECT DISTINCT type FROM Destinations;

--Select package_name as “Tour Name” and price as “Cost”.
SELECT package_name AS "Tour Name" , price AS "Cost" FROM Tour_Packages;

==================================JOINS, Aggregates, GROUP BY, HAVING====================================

--Show all bookings with customer names and package names.
SELECT Cu.first_name||' '||Cu.Last_name as Customer_Name ,Tp.package_name 
FROM Bookings B
JOIN Customers Cu ON Cu.customer_id = B.customer_id 
JOIN  Tour_Packages Tp ON Tp.package_id = B.package_id;

--List tour packages with their destination names.
SELECT Tp.package_id,Tp.package_name,D.name 
FROM Tour_Packages Tp 
JOIN Destinations D ON D.destination_id = Tp.destination_id;

--Count the number of bookings per package.
SELECT package_name,tp.counter
FROM  Tour_Packages tp1 join 
(SELECT package_id, COUNT(*) as counter FROM Bookings GROUP BY package_id) 
tp ON tp1.package_id= tp.package_id ;

--Find total travelers per destination.
SELECT D.name ,D.destination_id, Sum(B.travelers)  FROM Bookings B 
JOIN Tour_Packages Tp ON Tp.package_id = B.package_id
JOIN Destinations D ON D.destination_id = Tp.destination_id
GROUP BY D.destination_id;

--Show the average package price for each destination type.
SELECT D.type, AVG(Tp.price) FROM Tour_Packages Tp 
JOIN Destinations D ON D.destination_id = Tp.destination_id
GROUP BY D.type;

--List destinations having total travelers greater than 3.
SELECT D.name , Sum(B.travelers) FROM Bookings B 
JOIN Tour_packages Tp  ON B.package_id = Tp.package_id 
Join Destinations D on D.destination_id = Tp.destination_id
Group by D.destination_id
having  Sum(B.travelers) > 3;

--Find the maximum, minimum, and average price of all packages.
SELECT destination_id, MAX(price),MIN(price),AVG(price) FROM Tour_Packages  GROUP BY destination_id;

--Find packages with price higher than the average package price.
SELECT * FROM Tour_Packages where price > (select avg(price) from Tour_Packages);

--List customers who booked the most expensive package.
SELECT * FROM Bookings B 
JOIN Customers cu ON cu.customer_id = B.customer_id
Join Tour_Packages Tp On Tp.package_id = B.package_id
where Tp.price = (SELECT 
				  max(price) 
				  from  Tour_Packages);

--Show destinations with at least one package cheaper than 2500.
SELECT DISTINCT pk.destination_id, D.name
FROM Tour_Packages pk
JOIN Destinations D ON D.destination_id = pk.destination_id
WHERE pk.price < 2500;

--Find customers who booked fewer travelers than the average travelers per booking.
SELECT B.customer_id, cu.first_name||' '|| cu.last_name as custName 
FROM Bookings B join Customers cu on cu.customer_id = B.customer_id 
WHERE travelers < (SELECT 
				   AVG(travelers) 
				   from Bookings);

--Display packages whose duration is greater than the average duration.
SELECT * FROM 
Tour_Packages 
WHERE duration_days > (SELECT 
					   AVG(duration_days) 
					   FROM Tour_Packages);
	
=========================================SQL Functions=============================================

--Find the length of each destination name.
CREATE OR REPLACE FUNCTION length_dest_name()
 RETURNS TABLE (destination varchar, length_name int) AS $$
BEGIN
 RETURN QUERY
 SELECT name, LENGTH(name) FROM Destinations;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM length_dest_name();

--Round the rating of all destinations to 1 decimal.
DROP FUNCTION rating_all_destination();
CREATE OR REPLACE FUNCTION rating_all_destination()
 RETURNS TABLE (dest_name varchar , rating_give NUMERIC) AS $$
 BEGIN
  RETURN QUERY 
  SELECT name, ROUND(rating , 1) FROM Destinations;
 END;
$$ LANGUAGE plpgsql;
 
SELECT * FROM rating_all_destination();
 
--Convert all destination names to uppercase.
DROP FUNCTION convert_upper_case();
CREATE OR REPLACE FUNCTION convert_upper_case()
 RETURNS TABLE (name_dept varchar, cnt_upper text) as $$
 BEGIN
 RETURN QUERY
 SELECT name, UPPER(name) FROM Destinations;
 END;
$$ LANGUAGE plpgsql;

select * from convert_upper_case();

--Concatenate first_name and last_name of customers as “Full Name”.
CREATE OR REPLACE FUNCTION get_full_name()
RETURNS TABLE (unique_id int, full_name text) AS $$
BEGIN
 RETURN QUERY
 SELECT customer_id , CONCAT(first_name, ' ', last_name) AS full_name FROM customers;
END;
$$ LANGUAGE plpgsql;

select* from get_full_name();

--Extract the year from all booking dates.
CREATE OR REPLACE FUNCTION extract_year()
RETURNS TABLE(unique_id int, year numeric) as $$
BEGIN
 RETURN QUERY
 SELECT booking_id , EXTRACT (YEAR FROM booking_date) from Bookings;
END;
$$ LANGUAGE plpgsql;

select * from extract_year();

==========================================Advanced Functions / Stored Procedures=========================================

--Create a function to calculate total cost per booking (price × travelers).
CREATE OR REPLACE FUNCTION total_cost_per_booking()
RETURNS TABLE(unique_id int , total_cost numeric) as $$
BEGIN
 RETURN QUERY
 SELECT booking_id,B.travelers * Tp.price from Bookings B  JOIN Tour_Packages Tp ON Tp.package_id= B.package_id;
END;
$$ LANGUAGE plpgsql;

select * from total_cost_per_booking();

--Create a function to return all packages for a given destination.
CREATE OR REPLACE FUNCTION package_from_dest(destination_name varchar)
RETURNS TABLE (unique_id int ,destination_name_take varchar) as $$
BEGIN
 RETURN QUERY
 SELECT Tp.package_id ,D.name 
 FROM Tour_Packages Tp 
 JOIN Destinations D ON Tp.destination_id = D.destination_id 
 WHERE D.name = destination_name;
END;
$$ LANGUAGE plpgsql;

select * from package_from_dest('Swiss Alps');

--Write a stored procedure to increase price of a package by 10%.
CREATE OR REPLACE PROCEDURE increase_price()
LANGUAGE plpgsql AS $$
BEGIN
   UPDATE Tour_Packages SET price = price + price * 0.10;
END;
$$;

CALL increase_price();

--Create a function to list all customers who booked more than a specified number of travelers.
CREATE OR REPLACE FUNCTION all_cust_more_num_travel(num_travel int)
RETURNS TABLE (customer_name text) as $$
BEGIN
 RETURN QUERY
 SELECT first_name||' '|| last_name FROM customers where customer_id in ( select customer_id from Bookings where travelers > num_travel);
END;
$$ LANGUAGE plpgsql;

select * from all_cust_more_num_travel(2);

--Write a stored procedure to delete bookings older than a given date.
CREATE OR REPLACE PROCEDURE delete_booking_older_date(older_date DATE)
LANGUAGE plpgsql AS $$
BEGIN
 DELETE FROM Bookings WHERE booking_date < older_date;
END;
$$;

CALL delete_booking_older_date('2025-06-15');

=============================check==========================
--create employee table
CREATE TABLE employees (
	id serial,
	name varchar not null,
	age int check (age > 0),
	PRIMARY KEY (id,age)
)

insert into employees(id,name,age) values(1,'jj',3);

DROP TABLE employees;

===============composite key=============================

CREATE OR REPLACE PROCEDURE calc_total_cost(
    IN booking_input INT,
    INOUT total_cost NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT (B.travelers * T.price)
    INTO total_cost
    FROM Bookings B
    JOIN Tour_Packages T ON B.package_id = T.package_id
    WHERE B.booking_id = booking_input;

    RAISE NOTICE 'Booking ID %, Total Cost: %', booking_input, total_cost;
END;
$$;

CALL calc_total_cost(2, 0);


CREATE OR REPLACE PROCEDURE get_packages_by_destination(
    INOUT ref REFCURSOR
)
LANGUAGE plpgsql
AS $$
BEGIN
    OPEN ref FOR
        SELECT Tp.package_id,
               Tp.package_name,
               Tp.duration_days,
               Tp.price,
               D.name AS destination
        FROM Tour_Packages Tp
        JOIN Destinations D ON D.destination_id = Tp.destination_id;
END;
$$;

CALL get_packages_by_destination('my_cursor');
FETCH ALL FROM my_cursor;

==========================================================

