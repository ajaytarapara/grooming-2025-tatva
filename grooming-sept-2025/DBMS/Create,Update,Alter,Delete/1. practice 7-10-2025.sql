------------------------practice simply 7/10/2050-----------------
create table employee(
id serial primary key,
name varchar(10) not null,
salary int not null,
create_at date default current_date
)

create table emp_salary (
	id serial primary key,
	amount varchar(10) not null,
	emp_id integer references employee(id)
)

insert into employee(name,salary) values ('urmi a','5000');
insert into employee(name,salary) values ('ajay u','1000');

alter table employee rename column salary to first_salary;

alter table employee alter column first_salary TYPE integer;

alter table employee drop column first_salary;

alter table employee add column dob date default '01-01-2001';

insert into emp_salary(amount,emp_id) values ('100000','2');

select * from employee ;

update employee set name='urmi' where id=1 RETURNING *;

UPDATE emp_salary s
SET amount = 80000
FROM employee e
WHERE  s.emp_id = e.id and e.name LIKE '%u%';





