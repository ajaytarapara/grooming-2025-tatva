====================DATE 13 OCT 2025==================
CREATE OR REPLACE PROCEDURE helloProcedure()
language plpgsql as $$
begin
  raise notice 'hi from sp';
end;
$$;

call helloProcedure();

--Procedure with Input Parameters
create or replace procedure input_parameter(name_n varchar)
language plpgsql as $$
begin
  raise notice 'hi,%', name_n;
end;
$$;

call input_parameter('ajay');

--Procedure with IN and OUT Parameters
create or replace procedure rating_of_movie(name_movie text,out ratess numeric)
language plpgsql as $$
begin
 select rating into ratess from movies where title=name_movie;
end;
$$;

DO $$
DECLARE
    r numeric;
BEGIN
    CALL rating_of_movie('Inception'::text, r);
    RAISE NOTICE 'Rating: %', r;
END;
$$;


SELECT version();


--Procedure to Insert a Movie
CREATE OR REPLACE procedure insert_movie(movie_title text,movie_rating numeric)
language plpgsql as $$
begin
 insert into movies(title,rating) values(movie_title,movie_rating);
end;
$$;

CALL insert_movie('new insert','8');

--Procedure to Update a Movie Rating
create or replace procedure update_rating(movie_name text,rating_add numeric)
language plpgsql as $$
begin 
update movies set rating=rating_add where title=movie_name;
end;
$$;

call update_rating('new insert','7');

--Simple Arithmetic Procedure
CREATE OR REPLACE PROCEDURE add_numbers(number1 numeric, number2 numeric)
language plpgsql as $$
declare resul numeric;
begin
 resul= number1 + number2;
 raise notice 'hi,%',resul;
end;
$$;

call add_numbers(2.0,4.0);

--Error Handling
create or replace procedure safe_divison(num1 numeric,num2 numeric)
language plpgsql as $$
begin
raise notice 'hi,%',num1/num2;
exception when division_by_zero  then
  raise notice 'error by div';
end;
$$;
 
call safe_divison(1,0);


--safe update movie rating
create or replace procedure rating_update(title_id int, rating_star numeric)
language plpgsql as $$
declare title_mov text;
begin
 if rating_star > 10 or rating_star  < 0  then 
 raise notice 'hi rating allowed 0 in 10 not allowed'; 
 return; 
 end if;

 select title into title_mov from MOVIES where movie_id=title_id;
 if not found then 
  raise notice 'no found';
  return;
  end if;
 update movies set rating = rating_star where movie_id=title_id;

end;
$$;

call rating_update(88,1);

--increase_rating_one
create or replace procedure increase_rating(title_mov text)
language plpgsql as $$
declare id_movie int;
begin
 select movie_id::int into id_movie from movies where title = title_mov;
 if not found then 
  raise notice 'not found movie';
  return;
  end if;
 update movies set rating = rating + 0.3 where title = title_mov;
end;
$$;

call increase_rating('Inception');

-- increate all movies rating by 0.3

create or replace procedure all_rating_increase()
language plpgsql as $$
declare r RECORD;
begin
  FOR r IN SELECT title FROM MOVIES loop
    call increase_rating(r.title);
    end loop;
end;
$$;

call all_rating_increase();