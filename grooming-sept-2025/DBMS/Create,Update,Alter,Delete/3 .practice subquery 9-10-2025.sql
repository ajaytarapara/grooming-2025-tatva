create database subquery;

-- Departments table
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50)
);

-- Employees table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    salary DECIMAL(10,2),
    hire_date DATE,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100)
);

-- Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- Departments
INSERT INTO departments VALUES
(10, 'HR'),
(20, 'Sales'),
(30, 'IT'),
(40, 'Finance');

-- Employees
INSERT INTO employees VALUES
(1, 'John', 'Smith', 5000, '2020-01-10', 10),
(2, 'Jane', 'Doe', 6500, '2019-03-15', 20),
(3, 'Alice', 'Brown', 7000, '2018-06-20', 20),
(4, 'Bob', 'Jones', 4000, '2021-07-05', 10),
(5, 'Charlie', 'Davis', 9000, '2017-11-11', 30),
(6, 'Eve', 'Taylor', 8000, '2016-05-30', 30),
(7, 'Frank', 'Miller', 3000, '2022-02-01', 40),
(8, 'Grace', 'Lee', 9500, '2015-09-18', 30);

-- Customers
INSERT INTO customers VALUES
(101, 'Michael Johnson'),
(102, 'Sarah Wilson'),
(103, 'David Clark'),
(104, 'Emma Lewis'),
(105, 'Daniel Harris');

-- Orders
INSERT INTO orders VALUES
(201, 101, '2023-01-10', 1200.00),
(202, 101, '2023-02-15', 800.00),
(203, 102, '2023-03-05', 1500.00),
(204, 103, '2023-03-25', 500.00),
(205, 105, '2023-04-10', 2200.00);

-- Products
INSERT INTO products VALUES
(301, 'Laptop', 'Electronics', 1500.00),
(302, 'Mouse', 'Electronics', 25.00),
(303, 'Keyboard', 'Electronics', 45.00),
(304, 'Desk', 'Furniture', 250.00),
(305, 'Chair', 'Furniture', 150.00),
(306, 'Monitor', 'Electronics', 300.00),
(307, 'Bookcase', 'Furniture', 400.00);

--Write a query to find the employees who work in the same department as ‘John Smith’.
SELECT employee_id, first_name || ' '|| last_name AS emp_name
FROM employees 
WHERE department_id = (SELECT department_id FROM employees WHERE first_name='John' AND last_name='Smith');

SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS emp_name,
    d.department_id,
    d.department_name
FROM employees e
JOIN departments d 
    ON e.department_id = d.department_id
JOIN employees john
    ON e.department_id = john.department_id
    AND john.first_name = 'John'
    AND john.last_name = 'Smith'
WHERE e.employee_id <> john.employee_id;

--Display the names of employees whose salary is greater than the average salary of all employees.
SELECT first_name ||' '|| last_name AS emp_name
FROM employees 
WHERE salary > (SELECT AVG(salary) FROM employees);

SELECT first_name ||' '|| last_name AS emp_name
FROM employees 
join (select avg(emp.salary) as avg_sl from employees emp) as tyu
on tyu.avg_sl < salary;

--Retrieve the department name of the employee with the highest salary.
SELECT *,
(SELECT department_name from departments dept where emp.department_id=dept.department_id)  
from employees  emp where salary IN 
(select MAX(SALARY) FROM employees group by department_id);

--Find all products whose price is greater than the average price of products in their category.
select * FROM products prd where prd.price > (select avg(price) from products prd2 where prd2.category = PRD.CATEGORY)

--List the customer names who placed at least one order.
SELECT * from customers WHERE customer_id in ( select customer_id from orders);

--Display employees who earn more than the average salary of their department.
select * from employees emp where emp.salary > (select avg(salary) from employees emp2 where emp.department_id=emp2.department_id)

--Find the second highest salary among all employees using a subquery.
select salary from employees emp where salary < (select max(salary) from employees) order by salary desc limit 1

--Show the departments that have more than 1 employees.
select * from departments where department_id IN (select department_id from employees group by department_id having count(employee_id)>1);

--List orders whose total amount is greater than the average order total.
select * from orders where total_amount > (select avg(total_amount) from orders);

--Display the names of employees who were hired after the earliest hire date in their department.
select * from employees emp where emp.hire_date > (select min(hire_date) from employees emp2 where emp.department_id=emp2.department_id);

--Retrieve the top 3 employees with the highest salaries using subqueries.
select * from employees where salary in (select salary from employees order by salary desc limit 3);

--Find customers who have never placed an order using a subquery.
select * from customers cust where customer_id not in ( select customer_id from orders);

--Display the department name and average salary, but only for departments where the average salary exceeds the overall company average salary.
select *,(select avg(salary) from employees e where e.department_id = d.department_id)
from departments d where
department_id in (select department_id from employees where salary > (select AVG(salary) from employees))


