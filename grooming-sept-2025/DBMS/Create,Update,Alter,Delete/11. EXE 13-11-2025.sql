-- Create database
CREATE DATABASE festival_db;

-- Connect to the database
\c festival_db;

-- Table 1: cities
CREATE TABLE cities (
    city_id SERIAL PRIMARY KEY,
    city_name VARCHAR(50) NOT NULL,
    state VARCHAR(30),
    population INT CHECK (population > 0)
);

-- Table 2: festivals
CREATE TABLE festivals (
    festival_id SERIAL PRIMARY KEY,
    festival_name VARCHAR(50) NOT NULL,
    city_id INT REFERENCES cities(city_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    type VARCHAR(30) CHECK (type IN ('Music', 'Food', 'Cultural', 'Art'))
);

-- Table 3: performers
CREATE TABLE performers (
    performer_id SERIAL PRIMARY KEY,
    performer_name VARCHAR(50) NOT NULL,
    genre VARCHAR(30),
    country VARCHAR(30)
);

-- Table 4: performances
CREATE TABLE performances (
    performance_id SERIAL PRIMARY KEY,
    festival_id INT REFERENCES festivals(festival_id),
    performer_id INT REFERENCES performers(performer_id),
    performance_date DATE NOT NULL,
    duration_minutes INT CHECK (duration_minutes > 0)
);

-- Table 5: tickets
CREATE TABLE tickets (
    ticket_id SERIAL PRIMARY KEY,
    festival_id INT REFERENCES festivals(festival_id),
    buyer_name VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    price NUMERIC(7,2) CHECK (price >= 0)
);

-- Cities
INSERT INTO cities(city_name, state, population) VALUES
('New Harmony', 'Indiana', 3500),
('Brighton Bay', 'California', 12000),
('Silver Grove', 'Ohio', 7800),
('Maple Town', 'Vermont', 4300),
('Golden Peak', 'Colorado', 9800);

-- Festivals
INSERT INTO festivals(festival_name, city_id, start_date, end_date, type) VALUES
('Harmony Music Fest', 1, '2025-06-10', '2025-06-12', 'Music'),
('Bay Food Carnival', 2, '2025-07-05', '2025-07-07', 'Food'),
('Silver Art Expo', 3, '2025-08-20', '2025-08-22', 'Art'),
('Maple Cultural Week', 4, '2025-09-10', '2025-09-16', 'Cultural'),
('Golden Peak Jazz', 5, '2025-10-01', '2025-10-03', 'Music');

-- Performers
INSERT INTO performers(performer_name, genre, country) VALUES
('The Blue Notes', 'Jazz', 'USA'),
('Culinary Kings', 'Cooking Show', 'USA'),
('Artistic Souls', 'Painting', 'Canada'),
('Folk Troupe', 'Folk Dance', 'Mexico'),
('Melody Makers', 'Pop', 'UK');

-- Performances
INSERT INTO performances(festival_id, performer_id, performance_date, duration_minutes) VALUES
(1, 1, '2025-06-10', 90),
(2, 2, '2025-07-05', 120),
(3, 3, '2025-08-21', 60),
(4, 4, '2025-09-12', 75),
(5, 5, '2025-10-02', 80);

-- Tickets
INSERT INTO tickets(festival_id, buyer_name, purchase_date, price) VALUES
(1, 'Alice Green', '2025-05-20', 50.00),
(2, 'Bob White', '2025-06-15', 35.00),
(3, 'Charlie Black', '2025-07-30', 40.00),
(4, 'Diana Silver', '2025-08-25', 60.00),
(5, 'Ethan Gold', '2025-09-15', 55.00);


--1.List all cities with their population.
select city_name,population from cities ;

--2.Retrieve the names of all festivals and their start dates.
select festival_name, start_date from festivals;

--3.Show all performers who belong to the genre 'Jazz'.
select * from performers where genre = 'Jazz';

--4.Display all festivals happening in 'California'.
select * from festivals WHERE city_id = (select city_id from cities where state = 'California');

--5.List all tickets with buyer names and purchase dates.
select buyer_name,purchase_date from  tickets; 

--6.Find all festivals starting after '2025-07-01'.
select * from festivals where start_date > '2025-07-01';

--7.Show all festivals sorted by start_date in ascending order.
select * from festivals order by start_date asc;

--8.List all unique festival types.
select distinct type from festivals;

--9.Rename the column festival_name as Festival in a query output.
select festival_name as Festival from festivals;

--10.Retrieve all performances longer than 80 minutes.
select * from performances where duration_minutes > 80;

--11.List festival names along with the city name where they occur.
select fe.festival_name,ci.city_name from festivals fe join cities ci on ci.city_id = fe.city_id;

--12.Show each performer’s name along with the festival(s) they performed in.
select per.performer_name , fe.festival_name
from performers per 
join performances pc on pc.performer_id = per.performer_id 
join festivals fe on fe.festival_id = pc.festival_id

--13.Count the number of festivals happening in each city.
select ci.city_name , count(fe.festival_id) 
from festivals fe 
join cities ci on ci.city_id = fe.city_id 
group by ci.city_id ;

--14.Find the total number of tickets sold for each festival.
select fe.festival_name ,count(ti.ticket_id) 
from festivals fe 
join tickets ti on ti.festival_id = fe.festival_id 
group by fe.festival_id;

--15.List festivals with more than 2 performances.
select fe.festival_name 
from festivals fe 
join performances pr on pr.festival_id = fe.festival_id 
group by fe.festival_id 
having count(*) > 2;

--16.Find the average duration of performances for each festival.
select fe.festival_name,Round(AVG (pc.duration_minutes),2) as avg_du_minutes
from performances pc 
join festivals fe on pc.festival_id = fe.festival_id
group by fe.festival_id

--17.Retrieve all performers who have performed in festivals located in 'Vermont'.
select per.performer_name from performances pc 
join performers per on per.performer_id = pc.performer_id 
join festivals fe on fe.festival_id = pc.festival_id
join cities ct on ct.city_id = fe.city_id
where ct.state = 'Vermont';

--18.List festivals where the maximum ticket price is greater than 50.
select fe.festival_name 
from festivals fe 
join tickets tk on tk.festival_id = fe.festival_id 
group by fe.festival_id 
having MAX(tk.price) > 50;

--19.Show all festivals that start in the month of July using a subquery.
select fe.festival_name
from festivals fe 
where fe.festival_id 
in (select festival_id from 
	festivals where
	extract(month from start_date)='7');
	
--20.Find performers who have not performed in any festival.
select * from performers per 
left join performances pc 
on pc.performer_id = per.performer_id 
where pc.festival_id is null; 

--21.Display festival names, city, and number of performances for each festival.
select fe.festival_name , ci.city_name , count(*) 
from festivals fe 
join cities ci on ci.city_id = fe.city_id 
join performances per on per.festival_id = fe.festival_id
group by fe.festival_id,ci.city_id

--22.Retrieve the top 3 most expensive tickets sold.
select * from tickets order by price desc limit 3;

--23.Find the total duration of all performances for each performer.
select pr.performer_name , sum(pc.duration_minutes) as total_minutes 
from performances pc 
join performers pr on pr.performer_id = pc.performer_id 
group by pr.performer_id;

--24.Show all festivals where all performances are less than 90 minutes.
select * from festivals fe 
where fe.festival_id 
in (select festival_id 
	from performances 
	where duration_minutes < 90);

--25.Find cities that host only 'Music' type festivals.
select ci.city_name 
from cities ci 
join festivals fe on fe.city_id = ci.city_id 
where fe.type = 'Music';

--26.Create a view showing festival name, city, performer, and performance date.
create view view1 as 
select fe.festival_name,ci.city_name, per.performer_name ,pc.performance_date 
from festivals fe join cities ci on ci.city_id = fe.city_id
join performances pc on pc.festival_id = fe.festival_id
join performers per on pc.performer_id = per.performer_id;

--27.Write a query to update the price of tickets by 10% for festivals in 'Ohio'.
Update tickets  set price = price + (price* 0.10)
from festivals fe 
join cities ci on ci.city_id = fe.city_id 
where ci.city_name = 'Ohio';

--28.Delete all tickets for festivals that have already ended before '2025-09-01'.
delete from tickets using festivals fe where fe.festival_id =tickets.festival_id and fe.end_date < '2025-09-01';

--29.Write a transaction to insert a new festival, add performers, and sell tickets, ensuring rollback if any step fails.
DO $$
DECLARE
    v_festival_id INT;
    v_performer_id INT;
BEGIN
    -- Insert festival
    INSERT INTO festivals(festival_name, city_id, start_date, end_date, type)
    VALUES ('new Harmony Music Fest', 1, '2025-06-10', '2025-06-12', 'Music')
    RETURNING festival_id INTO v_festival_id;

    -- Insert performer
    INSERT INTO performers(performer_name, genre, country)
    VALUES ('new The Blue Notes', 'Jazz', 'USA')
    RETURNING performer_id INTO v_performer_id;

    -- Insert ticket
    INSERT INTO tickets(festival_id, buyer_name, purchase_date, price)
    VALUES (v_festival_id, 'Alice Green', '2025-05-20', 50.00);

EXCEPTION
    WHEN OTHERS THEN
        -- Any error will automatically roll back the DO block
        RAISE NOTICE 'Transaction failed and rolled back: %', SQLERRM;
END $$;

--30.Create a trigger that automatically sets the festival end_date 3 days after start_date if not provided.
CREATE TRIGGER trg_insert_end_auto
BEFORE INSERT ON festivals
FOR EACH ROW
EXECUTE FUNCTION func_auto_insert();

CREATE OR REPLACE FUNCTION func_auto_insert()
RETURNS trigger AS $$
BEGIN
    -- Check if end_date is NULL
    IF NEW.end_date IS NULL THEN
        NEW.end_date := NEW.start_date + INTERVAL '3 days';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--31.Create a function to calculate the total revenue from ticket sales for a given festival.
Create or replace function calc_total_revenue(festival_id_given int)
returns int as $$
declare total numeric;
begin
 select sum(ti.price) into total from tickets ti 
 join festivals fe on fe.festival_id = ti.festival_id
 group by fe.festival_id having fe.festival_id = festival_id_given;
 return total;
end;
$$
language plpgsql;

select * from calc_total_revenue(4);

--32.Write a procedure to assign performers to a festival automatically based on genre.
create or replace procedure assign_performer(genre int)
language plpgsql as
begin

end;
$$

--33.List the festivals along with the youngest and oldest performer attending each festival.
select max(per.performer_id),min(per.performer_id),fe.festival_id  from festivals fe 
join performances pc on pc.festival_id = fe.festival_id
join performers per on per.performer_id = pc.performer_id
group by fe.festival_id

--34.Find the festival with the highest total performance duration.
select fe.festival_id,sum(pc.duration_minutes) as total from festivals fe 
join performances pc on pc.festival_id = fe.festival_id 
group by fe.festival_id
order by total desc limit 1;

--35.Show festivals that overlap in dates with other festivals in the same city.
SELECT 
    fe.festival_id,
    fe.festival_name,
    fe.city_id,
    fe.start_date,
    fe.end_date,
    fe1.festival_id AS overlapping_festival_id,
    fe1.festival_name AS overlapping_festival_name,
    fe1.start_date AS overlapping_start_date,
    fe1.end_date AS overlapping_end_date
FROM festivals fe
JOIN festivals fe1 
    ON fe.city_id = fe1.city_id             
   AND fe.festival_id <> fe1.festival_id   
   AND fe.start_date <= fe1.end_date       
   AND fe.end_date >= fe1.start_date;       

--36.Retrieve performers who performed in at least 2 different festival types.
select per.performer_id from performers per 
join performances pc on pc.performer_id = per.performer_id
join festivals fe on fe.festival_id = pc.festival_id
group by per.performer_id
having count(distinct fe.type) >=2;

--37.Calculate the average ticket price per festival type.
select fe.type, avg(ti.price) 
from festivals fe 
left join tickets ti on ti.festival_id = fe.festival_id 
group by fe.type;

--38.Write a query to find cities without any festivals.
select * from cities ci 
left join festivals fe on fe.city_id = ci.city_id 
where fe.city_id is null;

--39.Show festivals whose total ticket sales exceed 200.
SELECT fe.festival_name
FROM festivals fe
JOIN tickets ti ON ti.festival_id = fe.festival_id
GROUP BY fe.festival_id, fe.festival_name
HAVING SUM(ti.price) > 200;

--40.Create a materialized view that summarizes festival revenue, number of performances, and average price of ticket.
create materialized view summary as 
select sum(ti.price),count(pc.performance_id),avg(ti.price) from festivals fe
left join performances pc on pc.festival_id = fe.festival_id
left join tickets ti on ti.festival_id = pc.festival_id
group by fe.festival_id

--41.Demonstrate a BEGIN…COMMIT transaction to update ticket prices and insert new ticket records.
do $$
begin;
 BEGIN;
	UPDATE tickets set price = 100 where ticket_id = 5;
	savepoint sp1;
	insert into  tickets(festival_id, buyer_name, purchase_date, price) VALUES
	(2, 'new Alice Green', '2025-05-20', 50.00);
 commit;
 
 exception 
  when others then
  rollback sp1;
end;
$$
--42.Use SAVEPOINT and ROLLBACK to revert part of a transaction after an error in ticket insert.
BEGIN;
UPDATE tickets 
SET price = 100 
WHERE ticket_id = 5;
DO $$
BEGIN
    INSERT INTO tickets (festival_id, buyer_name, purchase_date, price)
    VALUES (2, 'new Alice Green', '2025-05-20', 50.00);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Insert failed, changes from this block are ignored.';
END;
$$;
COMMIT;

--43.Grant SELECT access on the performances table to a user festival_reader.
------step 1. create user if not there 
CREATE USER festival_reader WITH PASSWORD 'festival_reader';
------STEP 2. give permit
GRANT SELECT ON performances to festival_reader;

--44.Revoke INSERT access on tickets from a user festival_editor.
REVOKE INSERT ON tickets FROM festival_editor;

--45.Demonstrate changing permissions so a user can only see festivals in 'California'.
ALTER TABLE festivals ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON festivals TO festival_reader;

GRANT SELECT ON cities TO festival_reader;

CREATE POLICY california_policy
ON festivals
FOR SELECT
TO festival_reader
USING (
    city_id IN (
        SELECT city_id FROM cities WHERE state = 'California'
    )
);

--46.Create a trigger to prevent inserting performances longer than 180 minutes.
create or replace trigger prev_long_dur
before insert on performances
for each row
execute function func_log_dur();

create or replace function func_log_dur()
returns trigger as $$
begin
 if new.duration_minutes > 180 then 
    raise exception 'no duration greate than 180';
 end if;
 return new;
end;
$$
language plpgsql;

INSERT INTO performances(festival_id, performer_id, performance_date, duration_minutes) VALUES
(1, 1, '2025-06-10', 190);

--47.Write a trigger to automatically increase ticket price by 5% if festival type is 'Music'.
create or replace trigger incre_five_music
before insert on tickets
for each row
execute function func_increase_five();

create or replace function func_increase_five()
returns trigger as $$
declare fest_type varchar;
begin
     select type into fest_type from festivals where festival_id = new.festival_id;	  
     if fest_type = 'Music' then
	    new.price := new.price + new.price * 0.05;
	 end if;
	 return new;
end;
$$
language plpgsql;

INSERT INTO tickets(festival_id, buyer_name, purchase_date, price) VALUES
(1, 'new Alice Green', '2025-05-20', 50.00)

--48.Create a trigger to log all deletions from the performances table into a separate audit table.
CREATE TABLE performance_audit (
    audit_id SERIAL PRIMARY KEY,
    performance_id INT,
    festival_id INT,
    performer_id INT,
    duration_minutes INT,
    deleted_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION func_log_performance_delete()
RETURNS trigger AS $$
BEGIN
    INSERT INTO performance_audit (
        performance_id,
        festival_id,
        performer_id,
        duration_minutes,
        deleted_at
    )
    VALUES (
        OLD.performance_id,
        OLD.festival_id,
        OLD.performer_id,
        OLD.duration_minutes,
        NOW()
    );

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_log_performance_delete
AFTER DELETE ON performances
FOR EACH ROW
EXECUTE FUNCTION func_log_performance_delete();

delete from performances where performance_id =5;

--49.Write a query that finds festivals where at least one performer is from outside the USA.
select fe.festival_name from festivals fe 
join performances pc on pc.festival_id = fe.festival_id 
join performers pr on pr.performer_id = pc.performer_id 
where pr.country <> 'USA'; 

--50.Combine multiple tables to generate a report showing festival name, city, performers, ticket sold count, and average ticket price.
SELECT 
    fe.festival_name,
    ci.city_name,
    COUNT(DISTINCT pc.performer_id) AS performer_count,
    COUNT(DISTINCT ti.ticket_id) AS tickets_sold,
    AVG(ti.price) AS avg_ticket_price
FROM festivals fe
JOIN cities ci 
    ON ci.city_id = fe.city_id
LEFT JOIN performances pc 
    ON pc.festival_id = fe.festival_id
LEFT JOIN tickets ti 
    ON ti.festival_id = fe.festival_id
GROUP BY fe.festival_id, fe.festival_name, ci.city_name;




