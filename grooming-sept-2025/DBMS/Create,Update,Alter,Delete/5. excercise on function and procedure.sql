==========Mixed Exercises: Functions & Stored Procedures===========

--Create a procedure to list all employees who earn more than a given salary.
CREATE OR REPLACE PROCEDURE list_of_employee_earn_more(salary_given numeric)
language plpgsql as $$
declare r RECORD;
begin
 for r in select name,salary from employees where salary > salary_given loop
    raise notice 'name: %,salary: %',r.name,r.salary;
 end loop;
end;
$$;

call list_of_employee_earn_more(5500);

DROP function  list_of_employee_earn_more_func;


create or replace function list_of_employee_earn_more_func(salary_given numeric)
returns table(emp_name VARCHAR, salary_emp numeric)
as $$
begin 
 return query 
 select name,salary from employees where salary > salary_given;
end;
$$ language plpgsql;

select * from list_of_employee_earn_more_func(5500);

--Create a function that returns the tax amount (10%) for a given salary.
CREATE OR REPLACE FUNCTION tax_amount_given_salary(salary_given numeric)
returns numeric as $$
begin 
 return salary_given * 0.1;
end;
$$ language plpgsql;

select * from tax_amount_given_salary(5000);

--Create a procedure to insert a new employee with EmpID, Name, Salary, DeptID.
CREATE OR REPLACE PROCEDURE insert_new_emp_with_data(emp_id_given int,name_given varchar,salary_given numeric, dept_id_given text)
language plpgsql as $$
begin
 insert into employees (emp_id,name,salary,department) VALUES (emp_id_given,name_given,salary_given,dept_id_given);
end;
$$;

call insert_new_emp_with_data(14,'new emp',5800,'HR');

--Create a function that concatenates first name and last name of an employee.
drop function combine_fname_lname();

CREATE or replace FUNCTION combine_fname_lname()
returns table (fullname TEXT) as $$
begin
 return query
 select name || ' '|| department from employees;
end;
$$ language plpgsql;

select * from combine_fname_lname();

--Create a procedure to update the department of an employee based on EmpID.
create or replace procedure update_department_proced(empId int,depart varchar)
language plpgsql  as $$
begin 
 update employees set department = depart where emp_id=empId;
end;
$$;

CALL update_department_proced(14,'IT');

--Create a FUNCTION to return the top N highest-paid employees in a specific department.
drop function highest_paid_emp_dept;
CREATE OR REPLACE FUNCTION highest_paid_emp_dept()
returns table(emp_name varchar,department_name varchar,salary_TAKEN_max_dep numeric) as $$
begin
 return query
 SELECT name, department, salary
    FROM (
        SELECT
            name,
            department,
            salary,
            MAX(salary) OVER (PARTITION BY department) AS max_salary_in_dept
        FROM employees
    ) AS sub
    WHERE salary = max_salary_in_dept;
end;
$$ language plpgsql;

select * from highest_paid_emp_dept();

--Create a function to return the number of employees in a given department.
CREATE OR REPLACE FUNCTION count_no_emp(department_give text)
returns int
as $$
declare counts int;
begin
 select count(*) into counts from employees where department = department_give;
 return counts;
end;
$$ language plpgsql;

select * from count_no_emp('IT');

--Create a function to calculate the factorial of a number.
CREATE OR REPLACE FUNCTION factorial(number_give int)
returns bigint as $$
begin
 if number_give = 0 OR number_give =1 then 
  return 1;
  else return number_give* factorial(number_give-1);
 end if;
end;
$$ language plpgsql;

SELECT * FROM factorial(1);

--Create a procedure that increases the salary of all employees in a department by a given percentage.
 create or replace procedure increase_salary_emp_by_dept(depart varchar,percentage numeric)
 language plpgsql as $$
 begin
    update employees set salary = salary - salary * percentage/100 where department=depart;
 end;
 $$;
 
call increase_salary_emp_by_dept('Finance',10);

--Create a function that checks if a given employee’s salary is above 5,000 and returns TRUE or FALSE.
create or replace function check_salary_is_higher(emp_id_given numeric)
returns text as $$
declare salary_emp numeric;
begin
 select salary into salary_emp from employees where emp_id = emp_id_given;
 if salary_emp > 5000 then
  return 'yes';
  else return 'no';
 end if;
end;
$$ language plpgsql;

select * from check_salary_is_higher(1);


