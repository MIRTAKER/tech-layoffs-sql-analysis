 -- Vraj Modi , Project

SELECT * FROM world_layoffs.layoffs;


CREATE TABLE world_layoffs.layoffs_stagging
LIKE world_layoffs.layoffs;


SELECT *
FROM world_layoffs.layoffs_stagging;

INSERT world_layoffs.layoffs_stagging
SELECT * 
FROM world_layoffs.layoffs;



SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, 'date') AS row_num
FROM world_layoffs.layoffs_stagging;

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location,
industry, total_laid_off, percentage_laid_off, `date`, stage
, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_stagging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

SELECT *
FROM world_layoffs.layoffs_stagging
WHERE company = '100 Thieves';

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location,
industry, total_laid_off, percentage_laid_off, `date`, stage
, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_stagging
)
DELETE
FROM duplicate_cte
WHERE row_num > 1;




CREATE TABLE `world_layoffs.layoffs_stagging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SHOW TABLES FROM world_layoffs;

CREATE TABLE `world_layoffs`.`layoffs_stagging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE `world_layoffs`.`layoffs_stagting`;

SHOW TABLES FROM world_layoffs;

SELECT *
FROM world_layoffs.layoffs_stagging2;

INSERT INTO world_layoffs.layoffs_stagging2
SELECT *,
ROW_NUMBER() OVER(
    PARTITION BY company, location, industry, total_laid_off,
                 percentage_laid_off, `date`, stage, country, funds_raised_millions
) AS row_num
FROM world_layoffs.layoffs_stagging;

SELECT *
FROM world_layoffs.layoffs_stagging2
WHERE row_num > 1;

SET SQL_SAFE_UPDATES = 0;
DELETE
FROM world_layoffs.layoffs_stagging2
WHERE row_num > 1;


SELECT *
FROM world_layoffs.layoffs_stagging2;

 -- Standarizing data
 
SELECT company, TRIM(company)
FROM world_layoffs.layoffs_stagging2;

UPDATE world_layoffs.layoffs_stagging2
SET company = TRIM(company);

SELECT DISTINCT industry
FROM world_layoffs.layoffs_stagging2
;

UPDATE world_layoffs.layoffs_stagging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT country, TRIM(trailing '.' FROM country)
FROM world_layoffs.layoffs_stagging2
ORDER BY 1;

UPDATE world_layoffs.layoffs_stagging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


SELECT `date`
FROM world_layoffs.layoffs_stagging2;

UPDATE world_layoffs.layoffs_stagging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE world_layoffs.layoffs_stagging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM world_layoffs.layoffs_stagging2;


SELECT *
FROM world_layoffs.layoffs_stagging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

UPDATE world_layoffs.layoffs_stagging2
SET industry = NULL 
WHERE industry = '';

SELECT *
FROM world_layoffs.layoffs_stagging2
WHERE industry IS NULL 
OR industry = '';


SELECT * 
FROM world_layoffs.layoffs_stagging2
WHERE company = 'Airbnb';

SELECT t1.industry, t2.industry
FROM world_layoffs.layoffs_stagging2 t1
JOIN world_layoffs.layoffs_stagging2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL; 

UPDATE world_layoffs.layoffs_stagging2 t1
JOIN world_layoffs.layoffs_stagging2 T2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL;


SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
       stage, country, funds_raised_millions, COUNT(*) as cnt
FROM world_layoffs.layoffs_stagging2
GROUP BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
         stage, country, funds_raised_millions
HAVING COUNT(*) > 1;

UPDATE world_layoffs.layoffs_stagging2
SET industry = 'Travel'
WHERE company = 'Airbnb';

SELECT COUNT(*) AS total_duplicate_groups
FROM (
    SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
           stage, country, funds_raised_millions
    FROM world_layoffs.layoffs_stagging2
    GROUP BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
             stage, country, funds_raised_millions
    HAVING COUNT(*) > 1
) AS dupes;



ALTER TABLE world_layoffs.layoffs_stagging2
ADD COLUMN row_num2 INT;


CREATE TEMPORARY TABLE temp_row_nums AS
SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
       stage, country, funds_raised_millions,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off,
                        percentage_laid_off, `date`, stage, country, funds_raised_millions
           ORDER BY company
       ) AS rn
FROM world_layoffs.layoffs_stagging2;


RENAME TABLE world_layoffs.layoffs_stagging2 TO world_layoffs.layoffs_stagging2_old;


CREATE TABLE world_layoffs.layoffs_stagging2 AS
SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
       stage, country, funds_raised_millions,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off,
                        percentage_laid_off, `date`, stage, country, funds_raised_millions
       ) AS row_num
FROM world_layoffs.layoffs_stagging2_old;


SET SQL_SAFE_UPDATES = 0;
DELETE FROM world_layoffs.layoffs_stagging2
WHERE row_num > 1;


SELECT COUNT(*) AS total_duplicate_groups
FROM (
    SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
           stage, country, funds_raised_millions
    FROM world_layoffs.layoffs_stagging2
    GROUP BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
             stage, country, funds_raised_millions
    HAVING COUNT(*) > 1
) AS dupes;

SHOW TABLES FROM world_layoffs;
SELECT COUNT(*) FROM world_layoffs.layoffs_stagging2;
SELECT COUNT(*) FROM world_layoffs.layoffs_stagging;

SELECT * FROM world_layoffs.layoffs_stagging2
WHERE company = 'Airbnb';

RENAME TABLE world_layoffs.layoffs_stagging2 TO world_layoffs.layoffs_stagging2_old;

CREATE TABLE world_layoffs.layoffs_stagging2 AS
SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
       stage, country, funds_raised_millions,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off,
                        percentage_laid_off, `date`, stage, country, funds_raised_millions
       ) AS row_num
FROM world_layoffs.layoffs_stagging2_old;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM world_layoffs.layoffs_stagging2
WHERE row_num > 1;

SELECT COUNT(*) AS total_duplicate_groups
FROM (
    SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`,
           stage, country, funds_raised_millions
    FROM world_layoffs.layoffs_stagging2
    GROUP BY company, location, industry, total_laid_off, percentage_laid_off, `date`,
             stage, country, funds_raised_millions
    HAVING COUNT(*) > 1
) AS dupes;


DROP TABLE world_layoffs.layoffs_stagging2_old;
SELECT * FROM world_layoffs.layoffs_stagging2
WHERE company LIKE 'Bally%';


SELECT * 
FROM world_layoffs.layoffs_stagging2;


SELECT *
FROM world_layoffs.layoffs_stagging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;

DELETE
FROM world_layoffs.layoffs_stagging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

 -- Deleted null percentage data as i dont know why they were laid off, information is missing.
 
 
 SELECT *
 FROM world_layoffs.layoffs_stagging2;
 
 
 ALTER TABLE world_layoffs.layoffs_stagging2
 DROP COLUMN row_num;

 -- FIN

