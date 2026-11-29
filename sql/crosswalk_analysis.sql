SELECT COUNT(cw.ncessch)
FROM school_id_crosswalk AS cw 
JOIN schools_clean AS sc 
ON cw.ncessch = sc.ncessch;

-- how many schools are in ccsd 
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
--Both opened after 2022, the year out Urban crosswalk directory is from 
SELECT ca.school_name, ca.school_year, ca.org_code
FROM ca_clean AS ca 
LEFT JOIN school_id_crosswalk AS sc
ON LEFT (ca.org_code, 2) ||'-'|| ca.org_code = sc.seasch
WHERE sc.seasch IS NULL AND ca.row_level = 'school';




