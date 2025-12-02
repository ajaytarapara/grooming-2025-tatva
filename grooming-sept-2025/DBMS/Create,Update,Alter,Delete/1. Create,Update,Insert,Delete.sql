--------------------------------------------Date 6/10/2025----------------------------------------

--create query
CREATE TABLE users(
user_id SERIAL PRIMARY KEY ,
username VARCHAR(50) NOT NULL,
email VARCHAR(50) NOT NULL,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)

CREATE TABLE orders(
order_id  SERIAL PRIMARY KEY ,
user_id INT REFERENCES users(user_id),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)

--insert query
INSERT INTO users(username,email) VALUES ('ajay','ajay@gmail.com');

INSERT INTO users(email,username) VALUES ('rahul@gmail.com','rahul');

--alter query
ALTER TABLE users ADD COLUMN phone_number VARCHAR(13) DEFAULT '+919106417433';

ALTER TABLE users RENAME COLUMN phone_number TO phone;

ALTER TABLE orders ADD COLUMN status VARCHAR(3) DEFAULT '1';

ALTER TABLE orders RENAME  COLUMN status to track;

ALTER TABLE orders ALTER COLUMN track DROP DEFAULT;

ALTER TABLE orders ALTER COLUMN track TYPE INTEGER USING track::integer;

ALTER TABLE orders ALTER COLUMN track SET DEFAULT 1;

ALTER TABLE orders DROP COLUMN track;

INSERT INTO orders (user_id) VALUES ('2');

ALTER TABLE orders ADD COLUMN shop varchar(9);

INSERT INTO orders (user_id,shop) values ('1','flipkart');

alter table orders Alter column shop set default 'amazon';

ALTER TABLE orders DROP column shop;

--update query
UPDATE users SET username='ajay' where user_id=1;

UPDATE users SET email='ajay@gmail.com' where user_id=1;

Update users set username='urmi a',email='urmi1011@gmail.com' where user_id=2;

UPDATE orders SET user_id=1 from orders o where o.user_id=2;

--delete query 
DELETE FROM orders where order_id='4';

create table country (
 id  SERIAL primary key not null,
 name varchar(10) unique not null
);


-- Create a table to store user information
CREATE TABLE user_info (
 id  SERIAL primary key , 
 user_id INT REFERENCES users(user_id),
 country_id INT references country not null, 
 postal_code varchar(6)
);

-- Create a table to store country details
CREATE TABLE country (
    id SERIAL PRIMARY KEY NOT NULL,   -- Auto-increment ID
    name VARCHAR(10) UNIQUE NOT NULL  -- Country name must be unique
);

-- Create a table to store user information
CREATE TABLE user_info (
    id SERIAL PRIMARY KEY,             -- Auto-increment ID
    user_id INT REFERENCES users(user_id),  -- Foreign key to users table
    country_id INT REFERENCES country(id) NOT NULL, -- Foreign key to country
    postal_code VARCHAR(6)             -- Postal code, optional
);

-----------------------------------------ADVANCE QUERIES #START----------------------------------------------------
-- Insert some countries
INSERT INTO country (name) VALUES 
('india'), 
('sr. lanka'), 
('bangla');

-- Insert user info (ensure users table has data first!)
-- user_id=1 linked to country_id=1, postal_code='360004'
INSERT INTO user_info (user_id, country_id, postal_code) VALUES 
(1, 1, '360004'),
(2, 3, NULL);  -- user_id=2, country_id=3, postal_code is NULL

-- Add a salary column with default value 40000
ALTER TABLE user_info 
ADD COLUMN salary INTEGER NOT NULL DEFAULT 40000;

-- Update salary for user_id=2
UPDATE user_info 
SET salary = 50000 
WHERE user_id = 2;

-- Insert another user_info record
INSERT INTO user_info (user_id, country_id, postal_code, salary) VALUES 
(1, 1, '360004', 80000);

-- Insert into users table (make sure this happens before referencing user_info)
INSERT INTO users (username, email) VALUES 
('abhishek', 'abhi@gmail.com');

-- Update postal code for users with salary=40000 and username='ajay'
UPDATE user_info uf
SET postal_code = '360006'
FROM users u
WHERE uf.salary = 40000 
  AND u.username = 'ajay' 
  AND uf.user_id = u.user_id;

-- Delete orders for users whose username starts with 'abhi' and salary=80000
DELETE FROM orders ord
USING users urs
JOIN user_info ufo ON urs.user_id = ufo.user_id
WHERE urs.username LIKE 'abhi%' 
  AND urs.user_id = ord.user_id  
  AND ufo.salary = 80000;
-----------------------------------------ADVANCE QUERIES #END----------------------------------------------------

--select query 
SELECT * FROM users;
SELECT username, email from users;
SELECT username as name , email as cred from users;
SELECT * FROM users WHERE username LIKE '%a%';

SELECT urs.username as emp_name, ufo.salary as salary  FROM users urs join user_info ufo on urs.user_id=ufo.user_id where ufo.salary>60000;
