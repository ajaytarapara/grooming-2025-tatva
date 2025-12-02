-- Select all employees whose name starts with 'U' (case-insensitive)
SELECT * FROM employee WHERE name ILIKE 'U%';

-- Select all employees ordered by name in ascending order
SELECT * FROM employee ORDER BY name ASC;

-- Insert a new employee named 'abhishek' into the employee table
INSERT INTO employee(name) VALUES ('abhishek');

-- Insert a salary record for employee with ID 4, amount 120000
INSERT INTO emp_salary (amount, emp_id) VALUES ('120000', '4');

-- Select all unique (distinct) salary amounts
SELECT DISTINCT(amount) FROM emp_salary;

-- Count the total number of salary records
SELECT COUNT(amount) FROM emp_salary;

-- Find the minimum salary amount
SELECT MIN(amount::numeric) FROM emp_salary;

-- Find the maximum salary amount
SELECT MAX(amount::numeric) FROM emp_salary;

-- Calculate the total sum of all salary amounts (converted to numeric)
SELECT SUM(amount::numeric) FROM emp_salary;

-- Calculate the average salary, formatted to 2 decimal places
SELECT AVG(amount::numeric)::numeric(10,2) FROM emp_salary;

-- Join employee and salary tables where salary > 10000 
-- and employee name contains 'ur' (case-sensitive)
SELECT * 
FROM employee e 
JOIN emp_salary esl ON e.id = esl.emp_id 
WHERE esl.amount::numeric > 10000 
  AND e.name LIKE '%ur%';

-- Select salaries that are either 60000 or 120000
SELECT * FROM emp_salary WHERE amount::numeric IN (60000, 120000);

-- Select salaries that are NOT 80000 or 86000
SELECT * FROM emp_salary WHERE amount::numeric NOT IN ('80000', '86000');

-- Select salary records where the ID is either 1 or 3
SELECT * FROM emp_salary WHERE id IN (1, 3);

-- Select salary records with amount between 60000 and 90000 (inclusive)
SELECT * FROM emp_salary WHERE amount::numeric BETWEEN 60000 AND 90000;

-- Select employees whose names fall alphabetically between 'aj' and 'rZ'
SELECT * FROM employee WHERE name BETWEEN 'aj' AND 'rZ';

-- Concatenate name, dob, and create_at columns into a single column named 'haha'
SELECT name || dob || create_at AS haha FROM employee;

-- Select the employee(s) with the smallest salary below 90,000
SELECT * 
FROM emp_salary 
WHERE amount::numeric < 90000 
ORDER BY amount 
LIMIT 1;

-- Select the second smallest salary below 90,000
SELECT * 
FROM emp_salary 
WHERE amount::numeric < 90000 
ORDER BY amount 
LIMIT 1 OFFSET 1;

-- Retrieve the alphabetically smallest (earliest in order) employee name
SELECT MIN(name) 
FROM employee;

-- Retrieve all unique employee names (removes duplicates)
SELECT DISTINCT(name) 
FROM employee;

select version();


