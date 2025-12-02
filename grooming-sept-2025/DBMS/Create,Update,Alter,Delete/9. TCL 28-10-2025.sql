------------------------------------------- TCL -------------------------------------
select * from pg_database;
--single unit + COMMIT
BEGIN;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test3','La',1860);
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test4','Vieat',1860);
COMMIT;

--single unit + ROLLBACK
BEGIN;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test3','La',1860);
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test4','Vieat',1860);
ROLLBACK;

--Save point + rollback to savepoint 
BEGIN;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test3','La',1860);
SAVEPOINT sp1;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test4','Vieat',1860);
ROLLBACK TO SAVEPOINT sp1;
COMMIT;

-- Release save point 
-- Gives error if We are release and call after it to rollback.
BEGIN;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test5','La',1860);
SAVEPOINT sp1;
INSERT INTO astronauts (full_name,nationality,birth_year) values ('test6','Vieat',1860);
RELEASE SAVEPOINT sp1;
ROLLBACK TO SAVEPOINT sp1;
COMMIT;

------------------------------------------ DCL (Data Control Language) ------------------------------------------------------------

-- Create a user without specifying LOGIN or PASSWORD
-- By default, a user can log in, but without a password you can't authenticate unless using other auth methods (e.g., trust, peer)
CREATE USER test;

-- Create a user with LOGIN privilege and a password (this user can log in)
CREATE USER alice WITH LOGIN PASSWORD 'alice_pw';

-- Create a role without LOGIN privilege (cannot log in directly)
CREATE ROLE role1;

-- Create a role with LOGIN privilege and password (acts like a user account)
CREATE ROLE role2 WITH LOGIN PASSWORD 'role2';

-- Grant SELECT permission on the 'astronauts' table to role1
GRANT SELECT ON astronauts TO role1;

-- Create a user with LOGIN privilege and password (this user can log in)
CREATE USER role1User WITH LOGIN PASSWORD 'role1User';

-- Grant role1 privileges to role1User (role1User inherits SELECT permission on 'astronauts')
GRANT role1 TO role1User;

-- Create another user without a password (cannot log in yet)
CREATE USER role2User;

-- Grant role2 privileges to role2User (role2User inherits all privileges of role2)
GRANT role2 TO role2User;

-- NOTE:
-- If a role (like role2) has a password but the user (role2User) does not,
-- you CANNOT log in using the user's name. Each login role must have its own password.

-- Set a password for role2User to allow login
ALTER USER role2User WITH PASSWORD 'role2User';

-- Grant ALL privileges on the 'astronauts' table to role2
GRANT ALL ON astronauts TO role2;

------------------------------practice on giving access-----

-- Create a new user that will manage all databases
CREATE USER dbAdmin WITH LOGIN PASSWORD 'dbAdmin_pw';
ALTER USER dbAdmin WITH SUPERUSER;

---If you don’t want dbAdmin to have full superuser powers, then do this instead:
ALTER ROLE dbAdmin CREATEDB CREATEROLE;
--✅ Can create and manage databases.
--✅ Can create and manage other roles (but not superusers).
--🚫 Cannot access system tables or override permissions.
--🚫 Cannot drop other people’s databases unless granted.

-- Create a new schema named 'mission_data'
CREATE SCHEMA mission_data;

-- Create a table 'missions' inside the 'mission_data' schema
CREATE TABLE mission_data.missions (
    mission_id SERIAL PRIMARY KEY,
    mission_name TEXT NOT NULL,
    launch_date DATE NOT NULL,
    destination TEXT NOT NULL,
    success BOOLEAN
);

-- Create another table 'spaces' inside the 'mission_data' schema
CREATE TABLE mission_data.spaces (
  space_id SERIAL PRIMARY KEY,
  space_name TEXT NOT NULL
);

CREATE TABLE mission_data.crafts (
  craft_id SERIAL PRIMARY KEY,
  craft_name TEXT NOT NULL
);

-- Insert sample data into the 'missions' table
INSERT INTO mission_data.missions (mission_name, launch_date, destination, success)
VALUES
    ('Apollo 11', '1969-07-16', 'Moon', TRUE),
    ('Challenger STS-51-L', '1986-01-28', 'Low Earth Orbit', FALSE),
    ('Curiosity Rover', '2011-11-26', 'Mars', TRUE),
    ('Artemis I', '2022-11-16', 'Moon', TRUE),
    ('Starship Test Flight 1', '2023-04-20', 'Orbit Attempt', FALSE);

-- Insert sample data into the 'spaces' table
INSERT INTO mission_data.spaces (space_name)
VALUES ('sky line');

INSERT INTO mission_data.crafts (craft_name)
VALUES ('apllo eleven');
------------------------------------------------------
-- Grant and Revoke Permissions
------------------------------------------------------

-- Grant ALL privileges (SELECT, INSERT, UPDATE, DELETE, etc.)
-- on all tables in the 'mission_data' schema to the role 'role2'
GRANT ALL ON ALL TABLES IN SCHEMA mission_data TO role2;

-- Grant ALL privileges on all sequences (used for SERIAL columns)
-- in the 'mission_data' schema to the role 'role2'
GRANT ALL ON ALL SEQUENCES IN SCHEMA mission_data TO role2;

-- Revoke all privileges from 'role2' on all tables in the schema
REVOKE ALL ON ALL TABLES IN SCHEMA mission_data FROM role2;

-- Grant SELECT privilege (read-only access) on all tables in the schema
-- This allows 'role2' to query any table under 'mission_data'
GRANT SELECT ON ALL TABLES IN SCHEMA mission_data TO role2;

------------------------------------------------------
-- Privileges on Specific Tables
------------------------------------------------------

-- Grant ALL privileges on the 'missions' table to 'role2'
GRANT ALL ON mission_data.missions TO role2;

-- Revoke ALL privileges on the 'missions' table from 'role2'
REVOKE ALL ON mission_data.missions FROM role2;

------------------------------------------------------
-- Privileges on Specific Columns
------------------------------------------------------

-- Grant SELECT privilege only on the 'mission_id' column
-- of the 'missions' table to 'role2'
-- This allows 'role2' to view only the 'mission_id' column
-- while restricting access to other columns in the table
GRANT SELECT (mission_id) ON mission_data.missions TO role2;

GRANT DELETE ON mission_data.missions TO role2;

--Granting Privileges on Future Objects
ALTER DEFAULT PRIVILEGES IN SCHEMA mission_data GRANT SELECT ON TABLES TO role2;
ALTER DEFAULT PRIVILEGES IN SCHEMA mission_data REVOKE SELECT ON TABLES FROM role2;

--Granting Schema-Level Privileges
Grant USAGE ON SCHEMA mission_data to role2;
GRANT CREATE ON SCHEMA mission_data TO role2; 

-----grant permission of table for selection---
GRANT SELECT ON astronauts TO alice;

GRANT ALL ON astronauts TO alice;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE astronauts_astronaut_id_seq TO alice;
-----take back all permission from table-------
REVOKE ALL ON astronauts FROM alice;  




