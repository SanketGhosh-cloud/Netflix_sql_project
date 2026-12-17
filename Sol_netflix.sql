-- Netflix Project
DR
CREATE TABLE netflix(
show_id VARCHAR(6),
type VARCHAR(10),
title VARCHAR(150),
director VARCHAR(208),
casts VARCHAR(1000),
country VARCHAR(150),
date_added VARCHAR(50),
release_year INT,
rating VARCHAR(10),
duration VARCHAR(15),
listed_in VARCHAR(25),
description VARCHAR(250)
);

SELECT * from netflix;

SELECT COUNT(*) as total_content FROM netflix;

SELECT distinct type from netflix; 

-- 15 Business Problems
--1. Count the number of Movies vs TV Shows
SELECT type, count(*) as total_content from netflix group by type;

--2. Find the most common rating for movies and TV shows
SELECT type, rating from (
SELECT 
 type, 
 rating,
 count(*),
 rank() over(partition by type order by count(*) desc) as ranking
from netflix group by 1,2) as t1 where ranking = 1;

--3. Find all movies released in a specific year (e.g.,2020)
SELECT * from netflix where type = 'Movie' and release_year = 2020;

--4. Find the top 5 countries with the most content on netflix
SELECT 
unnest(STRING_TO_ARRAY(country, ',')) as new_country,
count(show_id) as total_content 
from netflix
group by 1
order by 2 desc
limit 5;

--5. Identify the longest movie
SELECT * from netflix where 
type = 'Movie'
and 
duration = (SELECT MAX(duration) from netflix);

--6. Find content added in the last 6 years
SELECT *
FROM netflix
WHERE TO_DATE(TRIM(date_added), 'Month DD, YYYY')
      BETWEEN CURRENT_DATE - INTERVAL '6 years' AND CURRENT_DATE;

SELECT CURRENT_DATE - INTERVAL '6 years'

--7. Find all the movies/TV shows by director 'Rajiv Chilaka'
SELECT * from netflix
where director ilike '%Rajiv Chilaka%'

--8. List all TV shows with more than 5 seasons
SELECT * from netflix 
where type = 'TV Show' and 
SPLIT_PART(duration, ' ', 1)::numeric>5;

--9. Count the number of content items in each genre
SELECT UNNEST(STRING_TO_ARRAY(listed_in, ',')) as genre,
count(show_id) as total_content
from netflix group by 1

--10. Find each year and the average numbers of content release by India on netflix.
--return top 5 years with highest avg content release
SELECT 
EXTRACT(YEAR FROM TO_DATE(date_added, 'Month DD, YYYY')) as year,
COUNT(*) as yearly_content,
ROUND(
COUNT(*)::numeric/(SELECT COUNT(*) FROM netflix WHERE country = 'India')::numeric * 100,2)
as avg_content_per_year
FROM netflix
WHERE country = 'India'
Group BY 1 order by 3 desc limit 5

--11. List all the movies that are documentaries
SELECT * from netflix where 
type = 'Movie'
and listed_in ilike '%documentaries%'

--12. Find all the contents without a director
SELECT * from netflix where director is null;

--13.Find how many movies actor 'Salman Khan' appeared in last 10 years
SELECT * from netflix 
where
casts ilike '%salman Khan%'
and release_year > EXTRACT(YEAR FROM CURRENT_DATE)-10

--14.Find the top 10 actors who have appeared in the highest number of movies produced in India.
SELECT 
UNNEST(STRING_TO_ARRAY(casts, ',')) as actors,
COUNT(*) as total_content
from netflix
where country ilike '%india%'
group by 1 order by 2 desc limit 10
