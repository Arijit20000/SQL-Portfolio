CREATE DATABASE wine_db;

CREATE SCHEMA wine_schema;

CREATE TABLE wine_schema.wine_table(
Wine_Index SERIAL PRIMARY KEY,
Wine_Type VARCHAR(20),
Wine_Name VARCHAR(20),
Wine_Country VARCHAR(30),
Wine_Region VARCHAR(30),
Wine_OriginWinery VARCHAR(30),
Average_Rating DECIMAL(2,1),
No_Of_People_Who_Rated_This_Wine INTEGER,
Price DECIMAL(5,2) CHECK(price > 0),
Year_Of_Production INTEGER CHECK(Year_Of_Production >= 1950)
)

COPY wine_schema.wine_table(Wine_Index,Wine_Type,Wine_Name,Wine_Country,Wine_Region,Wine_OriginWinery,Average_Rating,No_Of_People_Who_Rated_This_Wine,Price,Year_Of_Production)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 1 Resources\Level 1 - Final Project\WineDataset.csv'
DELIMITER ','
CSV HEADER;

--DROP TABLE wine_schema.wine_table;

ALTER TABLE wine_schema.wine_table
ALTER COLUMN Wine_Name TYPE VARCHAR(100),
ALTER COLUMN Wine_Country TYPE VARCHAR(100),
ALTER COLUMN Wine_Region TYPE VARCHAR(100),
ALTER COLUMN Wine_OriginWinery TYPE VARCHAR(100),
ALTER COLUMN price TYPE DECIMAL(6,2);

-- SELECT * FROM wine_schema.wine_table;

----------------------------------------------------------------(ANALYSIS)-------------------------------------------------------------->

SELECT * --Q1
FROM wine_schema.wine_table 
LIMIT 20;


SELECT Wine_Type, Wine_Name, Wine_Country, Average_Rating --Q2
FROM wine_schema.wine_table 
LIMIT 20;


SELECT DISTINCT wine_type --Q3
FROM wine_schema.wine_table; 


SELECT count(DISTINCT wine_type) AS TOTAL_WINE_TYPES --Q4
FROM wine_schema.wine_table;


SELECT count(DISTINCT wine_country) AS NO_OF_COUNTRIES_PRODUCING_SPARKLING_WINE --Q5
FROM wine_schema.wine_table 
WHERE wine_type = 'Sparkling';


SELECT wine_country, count(wine_name) AS NO_OF_WINES_MADE --Q6
FROM wine_schema.wine_table
GROUP BY wine_country
ORDER BY NO_OF_WINES_MADE DESC;


SELECT wine_type, round(avg(price), 2) AS AVG_PRICE --Q7
FROM wine_schema.wine_table
GROUP BY wine_type
ORDER BY AVG_PRICE ASC;


SELECT year_of_production ,round(avg(price),2) AS AVG_PRICE --Q8
FROM wine_schema.wine_table
WHERE year_of_production IS NOT NULL
GROUP BY year_of_production
ORDER BY year_of_production ASC;


SELECT wine_country, round(avg(price),2) AS AVG_PRICE, round(avg(average_rating),2) AS AVG_RATING_BY_COUNTRY --Q9
FROM wine_schema.wine_table
GROUP BY wine_country
ORDER BY wine_country;


SELECT year_of_production ,round(avg(price),2) AVG_PRICE_IN_ITALY, round(avg(average_rating),2) AVG_RATING_IN_ITALY --Q10
FROM wine_schema.wine_table
WHERE wine_country = 'Italy' AND year_of_production IS NOT NULL
GROUP BY year_of_production
ORDER BY year_of_production ASC;


SELECT wine_country, wine_region, round(avg(price),2) AS AVG_PRICE --Q11
FROM wine_schema.wine_table
WHERE wine_country IN ('Argentina', 'Canada', 'Italy', 'Greece')
GROUP BY wine_country, wine_region
ORDER BY wine_country ASC, AVG_PRICE DESC;


SELECT average_rating, count(DISTINCT(wine_name)) AS WINES_PER_EACH_RATING --Q12
FROM wine_schema.wine_table
GROUP BY average_rating;


SELECT wine_country, wine_type, count(DISTINCT wine_name) AS NO_OF_WINES --Q13
FROM wine_schema.wine_table
GROUP BY wine_country, wine_type
ORDER BY NO_OF_WINES;


SELECT wine_type, max(price) AS MAX_PRICE --Q14
FROM wine_schema.wine_table
WHERE year_of_production NOT IN ('2011', '2013', '2015', '2018')
GROUP BY wine_type
ORDER BY MAX_PRICE DESC;


SELECT wine_country, wine_region, wine_name, average_rating --Q15
FROM wine_schema.wine_table
WHERE wine_type = 'Red'
ORDER BY average_rating DESC
LIMIT 10;


SELECT wine_originwinery, average_rating, no_of_people_who_rated_this_wine --Q16
FROM wine_schema.wine_table
WHERE wine_country = 'France' AND no_of_people_who_rated_this_wine >= 200
ORDER BY average_rating DESC
LIMIT 10;


SELECT wine_type, round(avg(average_rating),2) AS AVG_RATING --Q17
FROM wine_schema.wine_table
WHERE (year_of_production BETWEEN '2000' AND '2010' OR year_of_production BETWEEN '2015' AND '2020')
GROUP BY wine_type
ORDER BY AVG_RATING DESC
LIMIT 1;


SELECT wine_country, round(avg(average_rating),2) AS AVG_RATING --Q18
FROM wine_schema.wine_table
WHERE price > 20
GROUP by wine_country
ORDER BY AVG_RATING DESC
LIMIT 5;


SELECT wine_region, count(wine_name) AS NO_OF_WINES --Q19
FROM wine_schema.wine_table
WHERE PRICE < 300 AND no_of_people_who_rated_this_wine > 100
GROUP BY wine_region
HAVING count(wine_name) >= 50
ORDER BY NO_OF_WINES DESC
LIMIT 20;