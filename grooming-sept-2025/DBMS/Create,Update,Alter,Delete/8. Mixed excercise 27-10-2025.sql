--creation database
create database space_exploration;

-- Space Agencies
CREATE TABLE space_agencies (
    agency_id SERIAL PRIMARY KEY,
    agency_name VARCHAR(100),
    country VARCHAR(50),
    founded_year INT
);

-- Missions
CREATE TABLE missions (
    mission_id SERIAL PRIMARY KEY,
    agency_id INT REFERENCES space_agencies(agency_id),
    mission_name VARCHAR(150),
    launch_date DATE,
    status VARCHAR(30)  -- Planned, Active, Completed, Failed
);

-- Spacecraft
CREATE TABLE spacecraft (
    craft_id SERIAL PRIMARY KEY,
    mission_id INT REFERENCES missions(mission_id),
    craft_name VARCHAR(100),
    type VARCHAR(50),   -- Probe, Rover, Satellite, Capsule
    crew_capacity INT
);

-- Astronauts
CREATE TABLE astronauts (
    astronaut_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    nationality VARCHAR(50),
    birth_year INT
);

-- Crew Assignments
CREATE TABLE crew_assignments (
    mission_id INT REFERENCES missions(mission_id),
    astronaut_id INT REFERENCES astronauts(astronaut_id),
    role VARCHAR(50),
    PRIMARY KEY (mission_id, astronaut_id)
);

-- Experiments
CREATE TABLE experiments (
    experiment_id SERIAL PRIMARY KEY,
    mission_id INT REFERENCES missions(mission_id),
    title VARCHAR(150),
    category VARCHAR(50),  -- Biology, Physics, Engineering, Astronomy
    success BOOLEAN
);

-- Space Agencies
INSERT INTO space_agencies (agency_name, country, founded_year) VALUES
('NASA', 'USA', 1958),
('ESA', 'Europe', 1975),
('ISRO', 'India', 1969),
('JAXA', 'Japan', 2003);

-- Missions
INSERT INTO missions (agency_id, mission_name, launch_date, status) VALUES
(1, 'Artemis I', '2022-11-16', 'Completed'),
(1, 'Artemis II', '2025-05-10', 'Planned'),
(2, 'Rosetta', '2004-03-02', 'Completed'),
(3, 'Chandrayaan-3', '2023-07-14', 'Completed'),
(4, 'Hayabusa2', '2014-12-03', 'Completed');

-- Spacecraft
INSERT INTO spacecraft (mission_id, craft_name, type, crew_capacity) VALUES
(1, 'Orion', 'Capsule', 4),
(2, 'Orion', 'Capsule', 4),
(3, 'Rosetta Probe', 'Probe', 0),
(4, 'Vikram Lander', 'Lander', 0),
(5, 'Hayabusa2 Probe', 'Probe', 0);

-- Astronauts
INSERT INTO astronauts (full_name, nationality, birth_year) VALUES
('Jessica Watkins', 'USA', 1988),
('Reid Wiseman', 'USA', 1975),
('Thomas Pesquet', 'France', 1978),
('Rakesh Sharma', 'India', 1949),
('Koichi Wakata', 'Japan', 1963);

-- Crew Assignments
INSERT INTO crew_assignments (mission_id, astronaut_id, role) VALUES
(1, 1, 'Mission Specialist'),
(1, 2, 'Commander'),
(2, 1, 'Mission Specialist'),
(2, 3, 'Pilot'),
(2, 5, 'Flight Engineer');

-- Experiments
INSERT INTO experiments (mission_id, title, category, success) VALUES
(1, 'Lunar Orbit Stability', 'Physics', TRUE),
(3, 'Comet 67P Composition', 'Astronomy', TRUE),
(4, 'Lunar Soil Analysis', 'Engineering', TRUE),
(5, 'Asteroid Sample Return', 'Astronomy', TRUE),
(2, 'Crew Life Support Simulation', 'Biology', FALSE);

----------------------------------------Exercises--------------------------------------------------
--List all missions and their statuses.
select mission_name,status from missions;

--Show all spacecraft and their types.
select DISTINCT craft_name,type from spacecraft;

--Find all astronauts from the USA.
select full_name from astronauts where nationality = 'USA';

--Display all missions launched after 2020.
select mission_name from missions where EXTRACT (Year from launch_date) > 2020;

--Show mission name and agency name
select mi.mission_name,sa.agency_name from missions mi join space_agencies sa on sa.agency_id=mi.agency_id;

--Find missions that have no astronauts assigned
select mi.mission_name 
from missions mi 
full join crew_assignments ca 
on ca.mission_id = mi.mission_id 
where astronaut_id is null; 

select mission_name 
from missions 
where mission_id 
not in (select mission_id 
		from crew_assignments 
		where missions.mission_id=crew_assignments.mission_id);
		
--Show all experiments that were successful.
select title from experiments where success = 'True';

--Display the total number of missions handled by each space agency.
select count(*),sa.agency_name from missions mi join space_agencies sa on sa.agency_id = mi.agency_id group by sa.agency_id;

--Find astronauts who have participated in more than one mission.
select a.full_name from astronauts a join crew_assignments ca on ca.astronaut_id = a.astronaut_id group by a.astronaut_id having count(*) > 1;

--Use CASE to label missions as:
--“Historic” if launched before 2015
--“Recent” if between 2015–2022
--“Upcoming” if after 2022
select mission_name, 
case 
 when extract(year from launch_date) < 2015 then 'Historic'
 when  extract(year from launch_date) between 2015 and 2022 then 'Recent'
 else 'Upcoming'
end case
 from missions;
 
--Find agencies that have only completed missions
select sa.agency_name from space_agencies sa where 'Completed' = ALL 
(SELECT mi.status
    FROM missions mi
    WHERE mi.agency_id = sa.agency_id );
	
--Find missions that have any failed experiment
SELECT mi.mission_name
FROM missions mi
WHERE 'FALSE' = ANY (
    SELECT ex.success
    FROM experiments ex
    WHERE ex.mission_id = mi.mission_id
);

select mi.mission_name from missions mi join experiments ex on mi.mission_id = ex.mission_id GROUP BY mi.mission_id,ex.success having ex.success = 'FALSE';

--Display the mission that has conducted the most experiments.
select mi.mission_name from missions mi join experiments ex on ex.mission_id =mi.mission_id group by mi.mission_name ORDER BY COUNT(ex.experiment_id) DESC;

--List astronauts who worked with more than one space agency
select an.full_name from astronauts an 
join crew_assignments ca on ca.astronaut_id = an.astronaut_id
join missions mi on mi.mission_id = ca.mission_id
group by an.full_name
having count(DISTINCT mi.agency_id) > 1;

--Find agencies with no active missions
select agency_name from space_agencies where agency_id NOT IN (
    SELECT agency_id
    FROM missions
    WHERE status IN ('Planned', 'Ongoing', 'Active')
);

--Display each experiment’s mission and mark as “Success” or “Failure” using CASE.
select experiment_id ,mission_id ,
case 
 when success = 'true' then 'Success'
 when success = 'false' then 'Failure'
end case
from experiments;

--Find the earliest mission launched by each agency.
select sa.agency_name,mi.mission_name,mi.launch_date
from space_agencies sa join missions mi on mi.agency_id = sa.agency_id 
where mi.launch_date = (select min(launch_date) from missions where mi.agency_id= missions.agency_id);

--Create a function to return the total number of missions.
create or replace function total_mission()
returns int as $$
declare total int;
begin
 select count (*)into total from missions;
 return total;
end;
$$ language plpgsql;

select * from total_mission();

--Create a function to return all mission names for a given agency.
create or replace function mission_for_agency(agency_id_para int)
returns table(name_of_mi varchar) as $$
begin
 return query
 select mission_name from missions where agency_id= agency_id_para;
end;
$$ language plpgsql;

select * from mission_for_agency(3);

--Create a function to calculate how many successful experiments a mission has.
create or replace function calc_success_exp_for_mission(mission_id_para int)
returns int as $$
declare total_exp int;
begin
 select count(experiment_id) into total_exp from experiments where mission_id = mission_id_para and success = 'true';
 return total_exp;
end;
$$ language plpgsql;

select * from calc_success_exp_for_mission(4);

--Create a function to return average experiment success rate per agency.
create or replace function avg_success_exp_for_agency (agency_id_para int)
returns NUMERIC  as $$
declare total_exp int;
declare success_exp int;
DECLARE rate numeric;
begin
 select count(ex.experiment_id) into total_exp  from experiments ex join missions mi on mi.mission_id = ex.mission_id where mi.agency_id = agency_id_para;
 select count(ex.experiment_id) into success_exp  from experiments ex join missions mi on mi.mission_id = ex.mission_id where mi.agency_id = agency_id_para and ex.success = TRUE;
 rate= (success_exp::numeric/total_exp::numeric) * 100;
 return rate;
end;
$$ language plpgsql;

select * from avg_success_exp_for_agency(1);

--Stored Procedures
--Insert a new mission safely
create or replace procedure insert_data_mission(agency_id_para int, mission_name_para varchar, launch_date_para date, status_para varchar)
language plpgsql as $$
begin
if launch_date_para < current_date then raise notice 'date is not in past';
else
 INSERT INTO missions (agency_id, mission_name, launch_date, status) VALUES
(agency_id_para, mission_name_para, launch_date_para,status_para);
END IF;
end;
$$

CALL insert_data_mission(1, 'Ar', '2027-10-22', 'Planned');

--trigger 
create or replace trigger raise_msg_on_mis_add
after insert on missions
for each row
execute function logger_funct_mis();

create or replace function logger_funct_mis()
returns trigger as $$
begin
 raise notice 'mission added: %',new.mission_name;
 RETURN NEW;
end;
$$ language plpgsql;

create or replace trigger trg_validate_mission
before insert on missions
for each row
execute function  check_mission()

create or replace function check_mission()
returns trigger as $$
begin
 if length(new.mission_name) < 3 then
 raise exception 'add big name';
 else 
  return new;
 end if;
end;
$$ language plpgsql;

--Find how many spacecraft each mission has.
select mi.mission_name, count(sc.craft_id) from missions mi join spacecraft sc on sc.mission_id = mi.mission_id group by mi.mission_id;

--List astronauts and how many missions they have participated in.
SELECT a.full_name, COUNT(ca.mission_id) AS total_missions
FROM astronauts a
JOIN crew_assignments ca ON a.astronaut_id = ca.astronaut_id
GROUP BY a.full_name;

--Find the agency that launched the most missions.
select sa.agency_name,COUNT(mi.mission_id)
from space_agencies sa 
join missions mi on mi.agency_id = sa.agency_id 
group by sa.agency_name 
order by 
COUNT(mi.mission_id) desc limit 1;

--List missions with both the mission and spacecraft names.
select mi.mission_name, sc.craft_name from missions mi join spacecraft sc on sc.mission_id=mi.mission_id;

--Find all astronauts who never participated in any mission.
select ast.full_name from astronauts ast where astronaut_id not in (select astronaut_id from crew_assignments);

--Show agencies that have at least one failed experiment.
select DISTINCT sa.agency_name from space_agencies sa 
join missions mi on mi.agency_id = sa.agency_id
join experiments ex on ex.mission_id = mi.mission_id
where ex.success = 'FALSE';

--Count how many experiments each mission conducted, including those with zero.
select mi.mission_name,count(ex.experiment_id) from missions mi left join experiments ex on ex.mission_id = mi.mission_id group by mi.mission_id;

--Find all agencies that have launched missions with spacecraft of type ‘Probe’.
select sa.agency_name
from space_agencies sa 
join missions mi on mi.agency_id = sa.agency_id 
join spacecraft sf on sf.mission_id= mi.mission_id 
where sf.type = 'Probe';

--Find the mission that has the latest launch date per agency.
SELECT sa.agency_name, mi.mission_name, mi.launch_date
FROM missions mi
JOIN space_agencies sa ON mi.agency_id = sa.agency_id
WHERE mi.launch_date = (
    SELECT MAX(m2.launch_date)
    FROM missions m2
    WHERE m2.agency_id = sa.agency_id
);

--Display average crew capacity per agency.
select sa.agency_name, avg(ca.crew_capacity)from space_agencies sa
join missions mi on mi.agency_id = sa.agency_id
join spacecraft ca on ca.mission_id = mi.mission_id
group by sa.agency_name



