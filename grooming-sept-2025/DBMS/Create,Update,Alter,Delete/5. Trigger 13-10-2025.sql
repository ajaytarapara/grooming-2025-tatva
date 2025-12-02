=============================================== triggers========================================
CREATE DATABASE trigger_groom;

CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    created_at TIMESTAMP
);


alter table employees add column department varchar not null default 'HR';
alter table employees add column salary varchar not null default '9000';

--Automatically set created_at when inserting a new employee.
create or replace trigger set_created_at_insert
before insert ON employees
for each row
execute function trig_func_set_created_at();

create or replace function trig_func_set_created_at()
returns trigger as $$
begin
  new.created_at = NOW();
  new.department = 'IT';
  RETURN NEW;
end;
$$ language plpgsql;

INSERT INTO EMPLOYEES(name) values('dipak');

--Keep a log of salary changes.
CREATE TABLE salary_audit (
    emp_id INT,
    old_salary NUMERIC(10,2),
    new_salary NUMERIC(10,2),
    change_date TIMESTAMP
);

-- Trigger: salary_audit_log
-- Purpose: Automatically log any changes to an employee's salary into the salary_audit table.
-- Fires: AFTER UPDATE on the employees table
-- For each row: checks if the salary changed and inserts old and new salary into salary_audit

CREATE OR REPLACE TRIGGER salary_audit_log
after update on employees
for each row
execute function track_salary_change();

CREATE OR REPLACE FUNCTION track_salary_change()
RETURNS trigger AS $$
BEGIN
  IF OLD.salary IS DISTINCT FROM NEW.salary THEN
    INSERT INTO salary_audit(emp_id, old_salary, new_salary, change_date)
    VALUES (OLD.emp_id, OLD.salary::numeric, NEW.salary::numeric, NOW());
  END IF;
  RAISE NOTICE 'hi from trigger func';
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

update employees SET salary = 10000 where emp_id =1;
UPDATE EMPLOYEES set salary =12000 WHERE EMP_ID=2;

-- Trigger: trig_prevent_neg_salary
-- Purpose: Prevent insertion of negative salary values in the employees table
-- Fires: BEFORE INSERT on employees
-- For each row: checks if the salary is negative and raises an exception if so

CREATE OR REPLACE FUNCTION func_prevent_neg_value()
Returns trigger as $$
begin
 if NEW.salary::numeric < 0 then
  raise exception 'salary not be negative';
  end if;
 return new;
end;
$$ language plpgsql;

CREATE OR REPLACE TRIGGER trig_prevent_neg_salary
BEFORE INSERT ON employees
FOR EACH ROW
EXECUTE FUNCTION func_prevent_neg_value();

INSERT INTO employees (name,salary) values ('ajay',2);

-- Trigger: notify_emp_delete
-- Purpose: Notify (via RAISE NOTICE) whenever an employee row is deleted
-- Fires: AFTER DELETE on employees
-- For each row: prints the name of the deleted employee

CREATE OR REPLACE FUNCTION notify_delete_emp()
RETURNS TRIGGER AS $$
BEGIN
 RAISE NOTICE 'THIS IS DELETED, %',OLD.name;
 RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER notify_emp_delete
AFTER DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION notify_delete_emp();

DELETE FROM employees where emp_id =2;






