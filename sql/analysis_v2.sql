-- ===== CROSSWALK VALIDATION =====

-- 748 of 733 Nevada schools match v1's schools_clean
SELECT COUNT(cw.ncessch)
FROM school_id_crosswalk AS cw 
JOIN schools_clean AS sc 
ON cw.ncessch = sc.ncessch;

-- list all CCSD schools (387)
SELECT *
FROM school_id_crosswalk 
WHERE seasch LIKE '02-%';

--Matches the org_code with the ncessch over the years
SELECT ca.org_code, ca.school_name, ca.school_year, sc.ncessch
FROM ca_clean AS ca 
JOIN school_id_crosswalk AS sc 
ON LEFT(ca.org_code, 2) ||'-'|| ca.org_code = sc.seasch;

--Finds CA school rows with no match in the crosswalk (LEFT JOIN + IS NULL) 
--result: 3 rows, 2 schools
--Both opened after 2022, the year our Urban crosswalk directory is from 
SELECT ca.school_name, ca.school_year, ca.org_code
FROM ca_clean AS ca 
LEFT JOIN school_id_crosswalk AS sc
ON LEFT (ca.org_code, 2) ||'-'|| ca.org_code = sc.seasch
WHERE sc.seasch IS NULL AND ca.row_level = 'school';

-- ===== FINDINGS =====

-- Clark's rate, the state's rate and the gap
-- Clark's chronic absenteeism peaked at 40.6%
-- Clark's rate fell to 27% by 2025-26
-- Clark is still above pre-pandemic levels (21.9%)
SELECT 
	s.end_year AS year,
	d.ca_rate AS clark_rate,
	s.ca_rate AS state_rate, 
	(d.ca_rate - s.ca_rate) AS gap
FROM ca_with_ids AS s
JOIN ca_with_ids AS d 
ON s.end_year = d.end_year
WHERE d.row_level = 'district' AND s.row_level = 'state'
ORDER BY d.end_year; 

-- Create a view with the same query as above
DROP VIEW IF EXISTS ca_trend; 

CREATE VIEW ca_trend AS (
SELECT 
	s.end_year AS year,
	d.ca_rate AS clark_rate,
	s.ca_rate AS state_rate, 
	(d.ca_rate - s.ca_rate) AS gap
FROM ca_with_ids AS s
JOIN ca_with_ids AS d 
ON s.end_year = d.end_year
WHERE d.row_level = 'district' AND s.row_level = 'state'
ORDER BY d.end_year
);

-- Find the peak (2022) and current (2026) rate of chronic absenteeism and the change between them 
SELECT
	p.school_name,
	p.org_code,
	p.ca_rate AS peak_rate_2022,
	n.ca_rate AS current_rate_2026,
	(n.ca_rate - p.ca_rate) AS change
FROM ca_with_ids AS p 
JOIN ca_with_ids AS n 
ON p.org_code = n.org_code
WHERE p.end_year = 2022 
AND n.end_year = 2026 
AND p.row_level = 'school'
AND p.ca_rate IS NOT NULL
AND n.ca_rate IS NOT NULL
ORDER BY change;

--Create a view with the same query as above 
DROP VIEW IF EXISTS ca_change;

CREATE VIEW ca_change AS (
SELECT
	p.school_name,
	p.org_code,
	n.ncessch, 
	p.ca_rate AS peak_rate_2022,
	n.ca_rate AS current_rate_2026,
	(n.ca_rate - p.ca_rate) AS change
FROM ca_with_ids AS p 
JOIN ca_with_ids AS n 
ON p.org_code = n.org_code
WHERE p.end_year = 2022 
AND n.end_year = 2026 
AND p.row_level = 'school'
AND p.ca_rate IS NOT NULL
AND n.ca_rate IS NOT NULL 
);

-- One row with total schools how many improved and how many got worse 
-- also how many improved by 10 plus points
-- 342 of 351 schools(97%) improved from the 2022 peak to 2026.
-- Only 9 got worse 
-- 248 schools (71%) dropped 10 or more points 
-- The average school fell 14.1 points.
SELECT 
	COUNT(*) AS total_schools, 
	COUNT(*) FILTER (WHERE change < 0) AS improvement,
	COUNT(*) FILTER (WHERE change > 0) AS worse,
	COUNT(*) FILTER (WHERE change <= -10) AS big_improvement,
	ROUND(AVG(change), 1) AS avg_change 
FROM ca_change;

-- Find the top 10 schools that have the most improvement 
SELECT 
	ca.school_name,
	sc.school_level,
	ca.peak_rate_2022, 
	ca.current_rate_2026,
	ca.change  
FROM ca_change AS ca
JOIN schools_clean AS sc
ON ca.ncessch = sc.ncessch
WHERE sc.school_type = 'Regular school'
ORDER BY ca.change, ca.current_rate_2026 DESC 
LIMIT 10;

-- Find the avg rate of change given the school level 
SELECT 
	sc.school_level AS school_level,
	COUNT(*) AS schools,
	ROUND(AVG(ca.change), 1) AS avg_change, 
	ROUND(AVG(ca.current_rate_2026), 1) AS avg_rate_2026
FROM ca_change AS ca
JOIN schools_clean AS sc
ON ca.ncessch = sc.ncessch
WHERE sc.school_type = 'Regular school'
GROUP BY sc.school_level
ORDER BY avg_change;

-- top 10 schools with the lowest rate of chronic absenteeism 
SELECT 
	ca.school_name, 
	sc.school_level,
	ca.peak_rate_2022,
	ca.current_rate_2026,
	ca.change
FROM ca_change AS ca 
JOIN schools_clean AS sc 
ON ca.ncessch = sc.ncessch 
WHERE sc.school_type = 'Regular school'
ORDER BY ca.current_rate_2026 ASC
LIMIT 10;

-- top 10 schools with the highest rate of chronic absenteeism 
SELECT 
	ca.school_name, 
	sc.school_level,
	ca.peak_rate_2022,
	ca.current_rate_2026,
	ca.change
FROM ca_change AS ca 
JOIN schools_clean AS sc 
ON ca.ncessch = sc.ncessch 
WHERE sc.school_type = 'Regular school'
ORDER BY ca.current_rate_2026 DESC 
LIMIT 10;

--Improvement was broad, but uneven: elementary and middle schools dropped the most about 15 points
--while high school dropped the least with about 11 points 
--With the highest absenteeism schools in the district being mostly high schools.

	

	
