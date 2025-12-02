CREATE DATABASE Rare_Book_Library;

-- 1. Authors Table
CREATE TABLE Authors (
    AuthorID SERIAL PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    BirthYear INT
);

-- 2. RareBooks Table
CREATE TABLE RareBooks (
    BookID SERIAL PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Genre VARCHAR(50),
    PublicationYear INT,
    AuthorID INT NOT NULL,
    FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID)
);

-- 3. BookCopies Table
CREATE TABLE BookCopies (
    CopyID SERIAL PRIMARY KEY,
    BookID INT NOT NULL,
    InventoryCode VARCHAR(20) UNIQUE NOT NULL,
    AcquisitionDate DATE,
    ConditionDescription VARCHAR(100),
    FOREIGN KEY (BookID) REFERENCES RareBooks(BookID)
);

-- 4. Members Table
CREATE TABLE Members (
    MemberID SERIAL PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    MembershipDate DATE NOT NULL
);

-- 5. BorrowHistory Table
CREATE TABLE BorrowHistory (
    BorrowID SERIAL PRIMARY KEY,
    CopyID INT NOT NULL,
    MemberID INT NOT NULL,
    BorrowDate DATE NOT NULL,
    ReturnDate DATE,
    FOREIGN KEY (CopyID) REFERENCES BookCopies(CopyID),
    FOREIGN KEY (MemberID) REFERENCES Members(MemberID)
);

-- Insert Authors
INSERT INTO Authors (FirstName, LastName, BirthYear) VALUES
('Jules', 'Verne', 1828),
('Mary', 'Shelley', 1797),
('H.G.', 'Wells', 1866);

-- Insert RareBooks
INSERT INTO RareBooks (Title, Genre, PublicationYear, AuthorID) VALUES
('Journey to the Center of the Earth', 'Science Fiction', 1864, 1),
('Frankenstein', 'Gothic', 1818, 2),
('The Time Machine', 'Science Fiction', 1895, 3),
('20,000 Leagues Under the Sea', 'Adventure', 1870, 1),
('The Invisible Man', 'Science Fiction', 1897, 3);

-- Insert BookCopies
INSERT INTO BookCopies (BookID, InventoryCode, AcquisitionDate, ConditionDescription) VALUES
(1, 'RC-001', '2025-01-15', 'Excellent condition'),
(1, 'RC-002', '2025-02-20', 'Slight wear'),
(2, 'RC-003', '2025-03-10', 'Restored edition'),
(3, 'RC-004', '2025-04-05', 'Mint condition'),
(3, 'RC-005', '2025-04-15', 'Good condition'),
(4, 'RC-006', '2025-05-01', 'Fair condition');

-- Insert Members
INSERT INTO Members (FirstName, LastName, MembershipDate) VALUES
('Alice', 'Johnson', '2025-01-10'),
('Bob', 'Smith', '2025-02-12'),
('Catherine', 'Lee', '2025-03-15'),
('David', 'Brown', '2025-04-20');

-- Insert BorrowHistory
INSERT INTO BorrowHistory (CopyID, MemberID, BorrowDate, ReturnDate) VALUES
(1, 1, '2025-06-01', '2025-06-15'),
(2, 2, '2025-06-05', NULL),
(3, 3, '2025-06-10', '2025-06-20'),
(4, 1, '2025-07-01', NULL),
(5, 4, '2025-07-05', '2025-07-15');

=============================================excercise===============================
--Retrieve all books published after 1850.
select * from RareBooks where PublicationYear > 1850;

--Show all members whose names contain 'a'.
select MemberID, FirstName || ' '||  LastName from Members where FirstName like '%a%' or LastName like '%a%';

--List book copies in ascending order of acquisition date.
select * from BookCopies ORDER BY AcquisitionDate; 

--Display unique genres of books.
SELECT DISTINCT Genre FROM RareBooks;

--Show a list of all books along with their authors.
SELECT  rb.Title,auth.FirstName|| ' '|| auth.LastName as authorname
from RareBooks rb 
JOIN Authors auth 
on auth.AuthorID=rb.AuthorID;

--Find total copies available for each book.
SELECT 
    rb.Title,
    COUNT(bc.CopyID) AS TotalCopies
FROM 
    RareBooks rb
JOIN 
    BookCopies bc ON rb.BookID = bc.BookID
GROUP BY 
    rb.Title;

--Display the oldest book in each genre.
SELECT 
    Genre,
    Title,
    PublicationYear
FROM 
    RareBooks rb
WHERE 
    PublicationYear = (
        SELECT MIN(PublicationYear)
        FROM RareBooks
        WHERE Genre = rb.Genre
    );

SELECT 
    Genre,
    MIN(PublicationYear) AS OldestYear
FROM 
    RareBooks
GROUP BY 
    Genre;

--List all members who borrowed more than 1 book.
select mem.MemberID,mem.FirstName FROM Members mem JOIN BorrowHistory bh on bh.MemberID = mem.MemberID group by mem.MemberID HAVING COUNT(*) > 1;

--Find books that have never been borrowed.
SELECT DISTINCT rb.Title
FROM RareBooks rb
JOIN BookCopies bc ON rb.BookID = bc.BookID
LEFT JOIN BorrowHistory bh ON bc.CopyID = bh.CopyID
WHERE bh.BorrowID IS NULL;

--List members who borrowed books by 'H.G. Wells'.
SELECT DISTINCT 
    mem.MemberID, 
    mem.FirstName, 
    mem.LastName
FROM 
    Members mem
JOIN 
    BorrowHistory bh ON bh.MemberID = mem.MemberID
JOIN 
    BookCopies bc ON bc.CopyID = bh.CopyID
JOIN 
    RareBooks b ON b.BookID = bc.BookID
JOIN 
    Authors au ON au.AuthorID = b.AuthorID
WHERE 
    au.FirstName = 'H.G.' 
    AND au.LastName = 'Wells';
	
--Find the most recently acquired book copy.
SELECT 
    InventoryCode,
    AcquisitionDate
FROM 
    BookCopies
WHERE 
    AcquisitionDate = (SELECT MAX(AcquisitionDate) FROM BookCopies);
	
--Create a function to calculate the age of a book based on the current year.
CREATE OR REPLACE FUNCTION age_of_book()
RETURNS TABLE(book_name VARCHAR, age NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        Title,
        EXTRACT(YEAR FROM NOW()) - PublicationYear AS age
    FROM 
        RareBooks;
END;
$$ LANGUAGE plpgsql;

select * from age_of_book();

--Create a function to count total borrowings by a member.
CREATE OR REPLACE FUNCTION count_book_per_mem()
RETURNS table (mem_id int,member_name text, counts_books int) as $$
begin
 return QUERY
 select mem.memberId , mem.FirstName || ' '||mem.LastName, 
 count (*)::int  from Members mem 
 left join BorrowHistory bh on bh.memberId= mem.memberId 
 group by mem.memberId;
end;
$$ language plpgsql;

select * from count_book_per_mem();

--Create a stored procedure to insert a new book along with its copies.
CREATE OR REPLACE PROCEDURE insert_new_book_copy(
    p_Title VARCHAR,
    p_Genre VARCHAR,
    p_PublicationYear INT,
    p_AuthorID INT,
    p_InventoryCode VARCHAR,
    p_AcquisitionDate DATE,
    p_ConditionDescription VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    new_book_id INT;
BEGIN
    -- Try to insert into RareBooks
    BEGIN
        INSERT INTO RareBooks (Title, Genre, PublicationYear, AuthorID)
        VALUES (p_Title, p_Genre, p_PublicationYear, p_AuthorID)
        RETURNING BookID INTO new_book_id;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Invalid AuthorID % - cannot insert book.', p_AuthorID;
            RETURN;
        WHEN others THEN
            RAISE NOTICE 'Error inserting book: %', SQLERRM;
            RETURN;
    END;

    -- Try to insert into BookCopies
    BEGIN
        INSERT INTO BookCopies (BookID, InventoryCode, AcquisitionDate, ConditionDescription)
        VALUES (new_book_id, p_InventoryCode, p_AcquisitionDate, p_ConditionDescription);
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'InventoryCode % already exists - cannot insert copy.', p_InventoryCode;
        WHEN others THEN
            RAISE NOTICE 'Error inserting book copy: %', SQLERRM;
    END;

    RAISE NOTICE 'Book and copy insertion completed successfully (if no errors).';
END;
$$;

CALL insert_new_book_copy(
    'The War of the Worlds', 
    'Science Fiction', 
    1898, 
    3,  -- assuming AuthorID 3 is H.G. Wells
    'RC-007',
    '2025-10-13',
    'Mint condition'
);




