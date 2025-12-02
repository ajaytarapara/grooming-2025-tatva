-------------------------------------10/10/2025------------------------------------
-- PL/pgSQL Procedures and Functions with Execution Commands

-----------------------------------Procedures---------------------------------------

-- Procedure to list all books with their ID, title, and author
CREATE OR REPLACE PROCEDURE public.listallbook()
LANGUAGE plpgsql
AS $BODY$
DECLARE 
    rec books%ROWTYPE;  -- Declare a record variable with the structure of 'books' table
BEGIN
    RAISE NOTICE 'LIST OF BOOKS:';  -- Print a header message
    FOR rec IN
        SELECT * FROM books  -- Iterate over each row in the books table
    LOOP
        RAISE NOTICE 'Book ID: %, Title: %, Author: %', rec.book_id, rec.title, rec.author; 
        -- Display book details
    END LOOP;
END;
$BODY$;

-- Call procedure:
CALL public.listallbook();


-----------------------------------Functions----------------------------------------

---- UDF Example ----
-- Function to return the same integer value provided as input
CREATE OR REPLACE FUNCTION return_value(numbers INT)
RETURNS INT AS $$
BEGIN
    RETURN numbers;  -- Simply return the input number
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT return_value(5);


---- Square Numbers ----
-- Function to return the square of an integer
CREATE OR REPLACE FUNCTION square_number(num INT)
RETURNS varchar AS $$
BEGIN
    RETURN num * num;  -- Multiply number by itself
END;
$$ LANGUAGE plpgsql;

-- Call function on a single number:
SELECT square_number(7);

-- Call function on book prices (casting numeric to integer):
SELECT square_number(price::integer) FROM books;


---- Check Even/Odd Number ----
-- Function to determine if a number is even or odd
CREATE OR REPLACE FUNCTION check_even_odd(numbers NUMERIC)
RETURNS TEXT AS $$
BEGIN
    IF MOD(numbers, 2) = 0 THEN
        RETURN 'even';  -- Number divisible by 2
    ELSE
        RETURN 'odd';   -- Number not divisible by 2
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT check_even_odd(10);
SELECT check_even_odd(7);


---- Get Books by Price ----
-- Function that returns all books with a specific price
CREATE OR REPLACE FUNCTION book_from_price(pricein NUMERIC)
RETURNS TABLE(name VARCHAR, price_OUT NUMERIC) AS $$
BEGIN 
    RETURN QUERY
    SELECT title, price
    FROM books
    WHERE price = pricein;  -- Filter by input price
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT * FROM book_from_price(15.99);


---- Count Total Books ----
-- Function to return total number of books in the table
CREATE OR REPLACE FUNCTION count_books()
RETURNS INT AS $$
DECLARE
    total INT;  -- Variable to store count
BEGIN
    SELECT COUNT(*) INTO total FROM books;  -- Count rows in books table
    RETURN total;
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT count_books();


---- Get User by Email ----
-- Function to return customer name and email for a given email address
CREATE OR REPLACE FUNCTION get_user_email(email_send VARCHAR)
RETURNS TABLE(names VARCHAR, emailterunr VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT customer_name, email
    FROM customers
    WHERE email = email_send;  -- Filter by input email
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT * FROM get_user_email('alice@example.com');

-- Example of joining function result with customers table:
SELECT * 
FROM customers
JOIN get_user_email(customers.email) tempe 
ON customers.email = tempe.emailterunr;


---- Check Number Sign ----
-- Function to determine if a number is positive, negative, or zero
CREATE OR REPLACE FUNCTION check_input(input_value NUMERIC)
RETURNS TEXT AS $$
BEGIN
    RETURN CASE 
        WHEN input_value > 0 THEN 'positive'
        WHEN input_value = 0 THEN 'zero'
        ELSE 'negative'
    END;
END;
$$ LANGUAGE plpgsql;

-- Call function:
SELECT check_input(-5);
SELECT check_input(0);
SELECT check_input(10);

---scalar function----
CREATE OR REPLACE FUNCTION addition(firsta int,secondb int)
returns int as $$
BEGIN 
  return firsta + secondb;
END;
$$ LANGUAGE plpgsql;

select * from addition(5,6);


--------- Window Functions ------

CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    department VARCHAR(50),
    salary NUMERIC,
    hire_date DATE
);

INSERT INTO employees (name, department, salary, hire_date) VALUES
('Alice', 'HR', 5000, '2020-01-15'),
('Bob', 'IT', 6000, '2019-03-20'),
('Charlie', 'IT', 6000, '2021-07-10'),
('David', 'Finance', 5500, '2018-11-05'),
('Eva', 'HR', 5000, '2022-06-18'),
('Frank', 'Finance', 7000, '2020-09-25'),
('Grace', 'IT', 8000, '2017-12-30');
=====================================Ranking Functions==========================================

| Function       | Description                                              |
| -------------- | -------------------------------------------------------- |
| `ROW_NUMBER()` | Gives a unique sequential number starting from 1.        |
| `RANK()`       | Assigns rank; ties get same rank, leaves gaps.           |
| `DENSE_RANK()` | Assigns rank; ties get same rank, no gaps.               |
| `NTILE(n)`     | Divides rows into `n` buckets and assigns bucket number. |


================================================================================================
--ROW_NUMBER()
-- Example: Rank employees in IT by salary descending
SELECT
    name,
    department,
    salary,
    DENSE_RANK() OVER(PARTITION BY department ORDER BY salary DESC) AS rank
FROM employees;

--Assign a sequential number to employees based on their hire date within each department.
select name,department,Rank() OVER(PARTITION BY department order by hire_date) as rank from employees;

SELECT
    emp_id,
    name,
    department,
    salary,
    hire_date,
    ROW_NUMBER() OVER(
        PARTITION BY department
        ORDER BY salary DESC, hire_date ASC
    ) AS row_num
FROM employees
WHERE department = 'Finance';

select title,row_number() over (order by book_id  desc) from books;

-- Example: Divide employees into 3 salary buckets
SELECT
    name,
    salary,
    NTILE(3) OVER(ORDER BY salary DESC) AS salary_bucket
FROM employees;

========================Aggregate Window Functions==============================

SUM() --cumulative sum
SELECT name,salary,SUM(salary)OVER(ORDER BY emp_id) FROM employees;

AVG() --AVG CUMULATIVE
SELECT name,salary ,AVG(SALARY) OVER (ORDER BY EMP_ID) FROM EMPLOYEES;

MAX() -- MAX 
SELECT DISTINCT department,MAX(SALARY) OVER (PARTITION BY DEPARTMENT ) FROM EMPLOYEES;

COUNT() -- COUNT
select distinct department , count(*) over (partition by department) from employees;

==========================Value Functions============================
LAG()
SELECT emp_id , LAG(SALARY, 1, 0) OVER () FROM EMPLOYEES;

LEAD()
SELECT name, salary,
       LEAD(salary, 1, 0) OVER(ORDER BY salary) AS next_salary
FROM employees;

FIRST_VALUE()
SELECT NAME,FIRST_VALUE(SALARY) OVER(ORDER BY SALARY DESC) FROM EMPLOYEES;

LAST_VALUE()
SELECT NAME,LAST_VALUE(SALARY) OVER(ORDER BY SALARY DESC) FROM EMPLOYEES;

NTH_VALUE – n-th value in the window
SELECT name,nth_value(salary,4) over(order by salary desc) from employees;



====CUME_DIST() – Cumulative distribution
select name,CUME_DIST() over (order by salary) from employees;

====PERCENT_RANK() – Percent rank of row
select percent_rank() over (order by salary) from employees;

=== ntile
select salary, ntile(3) over (order by salary) from employees;