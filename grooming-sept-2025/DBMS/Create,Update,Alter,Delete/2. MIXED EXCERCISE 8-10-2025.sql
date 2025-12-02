CREATE TABLE students (
 id serial primary key,
 first_name varchar(10) not null,
 last_name varchar(10) not null,
 age integer not null,
 major varchar(10) not null
)

Create table courses(
 id serial primary key,
 name varchar(20) not null,
 credit integer not null
)

create table enrollments(
id serial primary key,
student_id int references students(id),
course_id int references courses(id),
grade int not null
)

create table professors (
id  serial primary key,
name varchar(20) not null,
department varchar(10) not null
)

INSERT INTO Students (id, first_name, last_name, age, major) VALUES
(1, 'John', 'Doe', 20, 'CS'),
(2, 'Jane', 'Smith', 22, 'Math'),
(3, 'Bob', 'Brown', 21, 'CS'),
(4, 'Alice', 'Green', 23, 'Physics'),
(5, 'Mark', 'White', 19, 'Math');

INSERT INTO Courses (id, name, credit) VALUES
(101, 'SQL Basics', 3),
(102, 'Data Science', 4),
(103, 'Algorithms', 3),
(104, 'Physics I', 4);

INSERT INTO Enrollments (id, student_id, course_id, grade) VALUES
(1, 1, 101, 85),
(2, 2, 102, 90),
(3, 3, 101, 78),
(4, 1, 103, 92),
(5, 4, 104, 88),
(6, 5, 102, 75);

INSERT INTO Professors (id, name, department) VALUES
(1, 'Dr. Smith', 'CS'),
(2, 'Dr. Johnson', 'Math'),
(3, 'Dr. Lee', 'Physics');

--Select all students with age greater than 20 or majoring in CS.
SELECT * FROM students where age > 20 or major = 'CS';

--Insert a new course Machine Learning with 4 credits.
INSERT INTO courses(name,credit)values('Machine Learning','4');

INSERT INTO students(id,first_name,last_name,age,major)values('8','KITTY','pinky','30','CS');

--Update Bob’s age to 22.
UPDATE students set age = '22' where first_name = 'Bob';

--Delete any student with first_name='Mark'.
DELETE FROM students where first_name = 'Mark';

--Display the top 3 students by grade in descending order (use JOIN with Enrollments).
SELECT * from students st join enrollments enroll on st.id= enroll.student_id order by grade desc limit 3;

--List all courses along with the number of students enrolled in each course.
SELECT cr.name, Count(enr.student_id) FROM courses cr join enrollments enr on enr.course_id=cr.id group by cr.id;

--List students who are not enrolled in any course.
SELECT st.id,st.first_name FROM students st left join enrollments enr on enr.student_id=st.id  where enr.course_id is null;

--Find the average grade for each course.
select cr.name,AVG(enr.grade) from courses cr join enrollments enr on enr.course_id = cr.id group by cr.id;

--Display distinct majors of students using an alias Major_Name.
select distinct major as Major_Name from students;

--List students along with their enrolled courses using an INNER JOIN.
select st.first_name,cs.name from students st join enrollments enr on st.id = enr.student_id join courses cs on cs.id= enr.course_id  group by st.id,cs.id;

--Find the highest grade in each course and display it along with the course name.
select cs.name,max(enr.grade) from courses cs join enrollments enr on enr.course_id = cs.id group by cs.id;

--Select all professors from the Math department.
select * FROM professors where department = 'Math';

--Use a LEFT JOIN to display all courses along with students (even if a course has no students).
select cr.name,STRING_AGG(st.first_name,',') from courses cr left join enrollments enr on enr.course_id = cr.id left join students st on st.id=enr.student_id 
group by cr.id,cr.name;

