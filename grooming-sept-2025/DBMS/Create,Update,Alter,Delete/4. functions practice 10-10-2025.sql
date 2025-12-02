CREATE TABLE movies (
    movie_id SERIAL PRIMARY KEY,
    title VARCHAR(100),
    genre VARCHAR(50),
    release_year INT,
    rating NUMERIC(3,1)
);

INSERT INTO movies (title, genre, release_year, rating) VALUES
('Inception', 'Sci-Fi', 2010, 8.8),
('The Matrix', 'Sci-Fi', 1999, 8.7),
('Interstellar', 'Sci-Fi', 2014, 8.6),
('Titanic', 'Romance', 1997, 7.8),
('The Notebook', 'Romance', 2004, 7.9),
('Gladiator', 'Action', 2000, 8.5),
('Avengers', 'Action', 2012, 8.1);

--Create a function get_movie_rating(movie_title VARCHAR) that returns the rating of a given movie.
CREATE OR REPLACE FUNCTION get_movie_rating(movie_title varchar)
RETURNS numeric AS $$
DECLARE rate numeric;
BEGIN 
  SELECT rating  into rate from movies WHERE TITLE = movie_title;
  RETURN rate;
END;
$$ LANGUAGE plpgsql;

select * from get_movie_rating('Interstellar');


--Create a function is_movie_classic(release_year INT) that returns 'Yes' if the movie is before 2000, otherwise 'No'.
CREATE OR REPLACE FUNCTION is_movie_classic(re_year int)
returns bool as $$
begin
   if re_year  < 2000 then return true;
   else return false;
   end if;
end;
$$ language plpgsql;

SELECT * FROM is_movie_classic(3000);

--Create a function movies_in_genre(genre_name VARCHAR) that returns a table of title and release_year for movies in that genre.
CREATE OR REPLACE FUNCTION movies_in_genre(genre_name VARCHAR)
returns table(titleSI varchar, re_year int)as $$
BEGIN
 RETURN QUERY
 SELECT TITLE,release_year FROM MOVIES WHERE GENRE=genre_name;
END;
$$ LANGUAGE PLPGSQL;

select * from movies_in_genre('Romance');

--Create a function average_genre_rating(genre_name VARCHAR) that returns the average rating of all movies in a genre.
CREATE OR REPLACE FUNCTION average_genre_rating(genre_name VARCHAR)
RETURNS numeric as $$
declare average numeric;
begin
  select AVG(rating) into average from movies where genre= genre_name;
  return average;
end;
$$ language plpgsql;

select * from average_genre_rating('Action');

--Create a function highest_rated_movie() that returns the title and rating of the highest-rated movie.
CREATE OR REPLACE FUNCTION highest_rated_movie()
RETURNS TABLE(titlename varchar, ratingStar numeric) as $$
begin
 return query
 select title,rating from movies where rating = (select Max(rating) from movies);
end;
$$ language plpgsql;

select * from highest_rated_movie();

--Create a function movie_age(release_year INT) that returns the age of a movie (current year minus release year).
CREATE OR REPLACE FUNCTION movie_age(release_year INT)
returns numeric as $$
declare ageofmovie int;
begin
   ageofmovie = EXTRACT (YEAR from current_date) -release_year;
   return ageofmovie;
end;
$$ language plpgsql;

select * from movie_age(2010);

--Create a function compare_ratings(movie1 VARCHAR, movie2 VARCHAR) that returns 'Movie1 > Movie2', 'Movie1 < Movie2', or 'Movie1 = Movie2'.
create or replace function compare_ratings(movie1 VARCHAR, movie2 VARCHAR)
returns TEXT AS $$
DECLARE rate1 numeric ; rate2 numeric;
BEGIN
 select rating into rate1 from movies where title=movie1;
 select rating into rate2 from movies where title= movie2;
 IF  rate1 > rate2 then
   return 'Movie1 > Movie2';
   else return 'Movie1 < Movie2';
   end IF;
END;
$$ LANGUAGE plpgsql;

select * from compare_ratings('Titanic','Inception');

=============================================date 13/10/2025==================================
--Function to get movies by rating range
CREATE OR REPLACE FUNCTION get_movie_by_rating_range(min_rate numeric,max_rate numeric)
returns table(movie_title varchar, rate numeric) as $$
begin
 return query
 select title,rating from movies where rating > min_rate and rating < max_rate;
end;
$$ language plpgsql;

select * from get_movie_by_rating_range(7.8,8.6)

--Function to check if a movie is highly rated
CREATE OR REPLACE FUNCTION highly_rated(movie_name varchar)
returns text as $$
DECLARE max_rate numeric;rate numeric;
begin
 select max(rating) into max_rate from movies;
 select rating into rate from movies where title=movie_name;
 if(max_rate=rate) then
 return 'yes';
 else return 'no';
 end if;
end;
$$ language plpgsql;

SELECT * FROM highly_rated('Interstellar');

--Function to count movies in a genre
CREATE OR REPLACE FUNCTION count_movies_in_genre(genre_name varchar)
returns table(count bigint) as $$
begin
 return query
 select count(*) from movies where genre = genre_name;
end;
$$ language plpgsql;

select * from count_movies_in_genre('Sci-Fi');

