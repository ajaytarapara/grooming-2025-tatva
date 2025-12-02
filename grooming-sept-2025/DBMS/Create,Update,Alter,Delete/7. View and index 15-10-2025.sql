CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name TEXT,
    department TEXT,
    salary NUMERIC
);

--create view ----
CREATE OR REPLACE VIEW view_employee AS 
SELECT NAME,SALARY,DEPARTMENT FROM employees;

INSERT INTO view_employee (name,SALARY) values ('dhruvik',30);
UPDATE employees set name='ajjju' where id=3;
DELETE FROM view_employee where NAME='dhruvik';

select * from employees;
select * from view_employee;

ALTER TABLE employees ALTER COLUMN salary SET  NOT null;
drop view view_employee;
drop table employees;


-- join view----
CREATE TABLE department(
	id serial primary key,
	name varchar not null
)

insert into department (name) values ('SCI-FI');
select * from department;
CREATE OR REPLACE VIEW data_with_dept AS
SELECT e.name as emp_name ,d.name as department FROM employees e JOIN  department d on d.name = e.department; 

select * from data_with_dept;

Insert into data_with_dept (emp_name,department)values('ut','qwqw');

CREATE VIEW scifi_employees AS
SELECT * FROM employees WHERE department = 'SCI-FI';

select * from scifi_employees;
INSERT INTO scifi_employees (name,department,salary) values('kiuuuu','HR',4000)

--AGGRI
create view grp_by_dep as 
select sum(salary) from employees;


-- materialized view
CREATE MATERIALIZED VIEW extra_mode as 
select e.name as emp ,d.name from employees e join department d on d.name = e.department;

REFRESH MATERIALIZED VIEW extra_mode;
SELECT * FROM extra_mode;

--inline view
SELECT emp_name, salary
FROM (SELECT * FROM employees WHERE salary > 50000) AS high_salary;


===========INDEXING===============================
INSERT INTO view_employee (name, salary)
SELECT
  'employee_' || i,
  (i % 100) * 10
FROM generate_series(1, 100000) AS s(i);

UPDATE EMPLOYEES
SET department = CASE
    WHEN (id % 3) = 0 THEN 'HR'
    WHEN (id % 3) = 1 THEN 'Sales'
    ELSE 'IT'
END
WHERE id >= 5;

CREATE INDEX idx_department ON employees (department);

EXPLAIN ANALYZE
select * from employees where department = 'HR';

DROP INDEX idx_department;

CREATE INDEX idx_hash_department ON employees USING HASH (department); 

Drop table theater;

create table theater(
	id int primary key,
	name varchar not null
)

insert into theater(id,name) values (3,'dharm') ;

drop index cluster_index;
create index cluster_index on theater(id);

CLUSTER theater USING cluster_index;

select * from theater;

====================================DATE 16/10/2025=================================

--WITH CHECK OPTION CLAUSE VIEW 

CREATE OR REPLACE VIEW  employees_view_with_clause AS
select name,department,salary from employees where department ='SCI-FI' WITH CHECK OPTION;

select * from  employees_view_with_clause;

insert into employees_view_with_clause (name, department,salary) values ('sagar','HR',7000);
