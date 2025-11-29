
/* Creating new table netflix_titles_clean (table with only movies and converting date_added column from VARCHAR(MAX) to date 
and with new year_added containing only year from date_added) */

--Cleaned and Transformed Table
SELECT
    show_id,
    type,
    title,
    director,
    cast,
    country,
    TRY_CONVERT(date, CAST(date_added AS VARCHAR(50)), 107) AS converted_date_added,
	YEAR(TRY_CONVERT(date, CAST(date_added AS VARCHAR(50)), 107)) AS year_added,
    release_year,
    rating,
    duration,
    listed_in,
    description
INTO dbo.netflix_titles_clean
FROM dbo.netflix_titles
WHERE type='movie';


SELECT * FROM dbo.netflix_titles_clean

/*Checking duplicates by title */



SELECT *
FROM dbo.netflix_titles_clean
WHERE title IN (
    SELECT title
    FROM dbo.netflix_titles_clean
    GROUP BY title
    HAVING COUNT(*) > 1
)
ORDER BY title;


/* Removing duplicates titles + removing movies with titles started with ??? */

SELECT * FROM dbo.netflix_titles_clean where show_id in ('s304', 's7346') or title LIKE '?%'

DELETE FROM dbo.netflix_titles_clean where show_id in ('s304', 's7346') or title LIKE '?%'

/* Checking completness of dataset */

SELECT 
	* 
FROM 
	dbo.netflix_titles_clean
where (type is null OR title is null OR director is null OR 
cast is null OR country is null OR year_added is null OR release_year is null OR duration is null OR listed_in is null)




-- completeness of director column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE director is null  --188 rows



-- completeness of cast column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE cast is null  --475 rows


-- completeness of country column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE country is null  --439 rows


-- completeness of year_added column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE year_added is null --0 rows


-- completeness of release_year column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE release_year is null --0 rows



-- completeness of duration column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE duration is null  --3 rows


-- completeness of listed_in column

SELECT 
	COUNT(*)
FROM 
	dbo.netflix_titles_clean
WHERE listed_in is null --0 rows


----ANALYZE PROCESS----

--Top 10 Producing Countries

SELECT country, COUNT(*) AS total
FROM dbo.netflix_titles_clean
WHERE country IS NOT NULL
GROUP BY country
ORDER BY total DESC
OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY;

--Top 10 Actors STRING_SPLIT +TRIM)

SELECT TOP 10
    LTRIM(RTRIM(value)) AS actor,
    COUNT(*) AS total_titles
FROM dbo.netflix_titles_clean
CROSS APPLY STRING_SPLIT(cast, ',')
WHERE cast IS NOT NULL
  AND LTRIM(RTRIM(value)) <> ''
GROUP BY LTRIM(RTRIM(value))
ORDER BY total_titles DESC;


--Top 10 directors

SELECT TOP 10
    LTRIM(RTRIM(value)) AS director,
    COUNT(*) AS total_titles
FROM dbo.netflix_titles_clean
CROSS APPLY STRING_SPLIT(director, ',')
WHERE director IS NOT NULL
  AND LTRIM(RTRIM(value)) <> ''
GROUP BY LTRIM(RTRIM(value))
ORDER BY total_titles DESC;


--The most popular genre in countries

WITH CountrySplit AS (
    SELECT 
        show_id,
        LTRIM(RTRIM(value)) AS country
    FROM dbo.netflix_titles_clean
    CROSS APPLY STRING_SPLIT(country, ',')
    WHERE country IS NOT NULL
),
GenreSplit AS (
    SELECT 
        show_id,
        LTRIM(RTRIM(value)) AS genre
    FROM dbo.netflix_titles_clean
    CROSS APPLY STRING_SPLIT(listed_in, ',')
    WHERE listed_in IS NOT NULL
),
GenreCountryCounts AS (
    SELECT 
        c.country,
        g.genre,
        COUNT(*) AS total_titles
    FROM CountrySplit c
    JOIN GenreSplit g
        ON c.show_id = g.show_id
    JOIN dbo.netflix_titles_clean n
        ON n.show_id = c.show_id
    WHERE n.type = 'Movie'  -- tylko filmy
    GROUP BY c.country, g.genre
),
Ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY country ORDER BY total_titles DESC) AS rn
    FROM GenreCountryCounts
)
SELECT 
    country,
    genre AS most_popular_genre,
    total_titles
FROM Ranked
WHERE rn = 1
ORDER BY country;


--Average Movie Duration by Genre

WITH GenreSplit AS (
    SELECT 
        show_id,
        LTRIM(RTRIM(value)) AS genre
    FROM NetflixClean
    CROSS APPLY STRING_SPLIT(listed_in, ',')
    WHERE listed_in IS NOT NULL
),
DurationMinutes AS (
    SELECT 
        show_id,
        CAST(REPLACE(duration, ' min', '') AS INT) AS duration_minutes
    FROM NetflixClean
    WHERE type = 'Movie'
      AND duration LIKE '%min%'  -- tylko filmy z czasem w minutach
)
SELECT 
    g.genre,
    ROUND(AVG(d.duration_minutes), 2) AS avg_duration_minutes,
    COUNT(*) AS total_movies
FROM GenreSplit g
JOIN DurationMinutes d
    ON g.show_id = d.show_id
GROUP BY g.genre
ORDER BY avg_duration_minutes DESC;