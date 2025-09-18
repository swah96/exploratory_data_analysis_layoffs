-- ============================================================
--  EXPLORATORY DATA ANALYSIS (EDA) - LAYOFFS DATASET
-- ============================================================
-- This script explores patterns and insights in the layoffs_staging2 table.
-- Key analyses include:
--   ✔ Timeframe of dataset
--   ✔ Aggregations by company, industry, stage, and year
--   ✔ Monthly trends with rolling totals
--   ✔ Top 5 companies with most layoffs each year
-- ============================================================

-- 1️. Preview the dataset
SELECT *
FROM layoffs_staging2;

-- 2️. Maximum layoffs and percentage laid off
SELECT 
    MAX(total_laid_off) AS max_laid_off, 
    MAX(percentage_laid_off) AS max_percentage_laid_off
FROM layoffs_staging2;

-- 3️.  Companies with 100% layoffs (entire workforce laid off)
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- 4️. Time period covered by the dataset
SELECT 
    MIN(`date`) AS start_date, 
    MAX(`date`) AS end_date
FROM layoffs_staging2;

-- 5️. Total layoffs by company
SELECT 
    company, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY total_laid_off DESC;

-- 6️. Total layoffs by industry
SELECT 
    industry, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY total_laid_off DESC;

-- 7️. Total layoffs by year
SELECT 
    YEAR(`date`) AS year, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 2 DESC;

-- 8️. Total layoffs by company stage
SELECT 
    stage, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY stage
ORDER BY total_laid_off DESC;

-- 9️. Total layoffs by month
SELECT 
    SUBSTRING(`date`, 1, 7) AS `month`, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `month`
ORDER BY `month` ASC;

-- 10.  Rolling total of layoffs by month
WITH Rolling_total AS (
    SELECT 
        SUBSTRING(`date`, 1, 7) AS `month`, 
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
    GROUP BY `month`
    ORDER BY `month` ASC
)
SELECT 
    `month`,
    total_off, 
    SUM(total_off) OVER(ORDER BY `month`) AS rolling_total
FROM Rolling_total;

-- 1️1. Total layoffs by company each year
SELECT 
    company, 
    YEAR(`date`) AS year, 
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY company ASC;

-- 1️2. Top 5 companies with most layoffs each year
WITH Company_Year AS (
    SELECT 
        company, 
        YEAR(`date`) AS years, 
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
), Company_Year_Rank AS (
    SELECT 
        *, 
        DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
    FROM Company_Year
    WHERE years IS NOT NULL
)
SELECT *
FROM Company_Year_Rank
WHERE ranking <= 5;