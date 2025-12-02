CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    Name VARCHAR(50),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    Stock INT,
    SupplierID INT
);

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(50),
    Country VARCHAR(50)
);

INSERT INTO Products (ProductID, Name, Category, Price, Stock, SupplierID) VALUES
(1, 'Laptop', 'Electronics', 800, 50, 101),
(2, 'Phone', 'Electronics', 500, 200, 102),
(3, 'Headphones', 'Electronics', 50, 150, 101),
(4, 'Chair', 'Furniture', 100, 75, 103),
(5, 'Desk', 'Furniture', 200, 40, 103),
(6, 'Pen', 'Stationery', 2, 1000, 104),
(7, 'Notebook', 'Stationery', 5, 500, 104),
(8, 'Monitor', 'Electronics', 150, 60, 101),
(9, 'Mouse', 'Electronics', 25, 120, 102),
(10, 'Cabinet', 'Furniture', 300, 20, 103);

INSERT INTO Suppliers (SupplierID, Name, Country) VALUES
(101, 'TechCorp', 'USA'),
(102, 'MobileWorld', 'China'),
(103, 'HomeGoods', 'Germany'),
(104, 'StationeryInc', 'India');

SELECT DISTINCT Category FROM products;

SELECT Name, Price FROM products where price > 100 ORDER BY price DESC;

Select AVG(price)::numeric(10,2) from products group by (category);

SELECT name,price from products order by price desc limit 3;

select count(pro.ProductID),sup.name from products pro join Suppliers sup on pro.SupplierID=sup.SupplierID  group by pro.SupplierID,sup.name;

--Find the total stock of products for each category where total stock is greater than 100.
select SUM(stock),CATEGORY from products  group by category having  SUM(stock) > 100;

--Show all products supplied by suppliers from the USA.
SELECT pro.name,sup.Country from products pro join Suppliers sup on sup.SupplierID=pro.SupplierID WHERE sup.Country='USA'

--Find the maximum price of products in each category.
select  MAX(price) , category from products group by Category;

--Show the number of products per category and sort by count descending.
SELECT COUNT(ProductID) as counts,Category from products group by CATEGORY ORDER BY counts desc;

--*****
--List the products whose price is above the average price of all products.
SELECT name,productid from products group by name,ProductID having price > (select avg(price) from products);

--Show distinct suppliers’ countries.
select distinct Country from Suppliers;

--******
--Find the sum of stock for all products supplied by each supplier where the sum is more than 200.
select sum(stock),SupplierID, STRING_AGG(Name, ', ') AS product_names  from products group by SupplierID  having  sum(stock) > 200;

--Retrieve product names and prices where price is between 50 and 300, ordered by category then price.
select NAME, price, category FROM products where price BETWEEN 50 and 300 order by category,price

--Count the number of products in each category having more than 2 products.
select COUNT(productid), category from products group by category having COUNT(productid)>2;

--****
--Show the average price and total stock of products per supplier, but only for suppliers with more than 2 products.
select avg(price),sum(stock) from products group by SupplierID having 2 < count(productid);