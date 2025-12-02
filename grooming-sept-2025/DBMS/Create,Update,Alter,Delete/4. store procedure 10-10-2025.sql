CREATE DATABASE store_procedure;

-- Table 1: Books
CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(100),
    author VARCHAR(50),
    price NUMERIC(8,2),
    stock INT
);

-- Table 2: Orders
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    book_id INT REFERENCES books(book_id),
    quantity INT,
    order_date DATE DEFAULT CURRENT_DATE
);

-- Table 3: Customers
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(50),
    email VARCHAR(50)
);

-- Insert sample data
INSERT INTO books (title, author, price, stock) VALUES
('The Great Gatsby', 'F. Scott Fitzgerald', 15.99, 50),
('1984', 'George Orwell', 12.50, 100),
('To Kill a Mockingbird', 'Harper Lee', 10.00, 75);

INSERT INTO customers (customer_name, email) VALUES
('Alice Brown', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Johnson', 'charlie@example.com');

INSERT INTO orders (book_id, quantity) VALUES
(1, 2),
(2, 1),
(3, 5);

-- Basic Stored Procedure – List All Books
CREATE OR REPLACE PROCEDURE ListAllBook()
LANGUAGE plpgsql
AS $$
DECLARE
    rec books%ROWTYPE;
BEGIN
    RAISE NOTICE 'LIST OF BOOKS:';
    
    FOR rec IN SELECT * FROM books LOOP
        RAISE NOTICE 'Book ID: %, Title: %, Author: %', rec.book_id, rec.title, rec.author;
    END LOOP;
END;
$$;


CALL ListAllBook();

