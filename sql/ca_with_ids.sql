-- VIEW: every chronic absenteeism row from ca_clean, with ncessch from the 
-- crosswalk where it matches. LEFT JOIN keeps state/district and unmatched rows.
DROP VIEW IF EXISTS ca_with_ids;

CREATE VIEW ca_with_ids AS (
	SELECT 
		ca.org_code, 
		sc.ncessch,
		ca.school_name, 
		ca.end_year,
		ca.school_year,
		ca.row_level,
		ca.ca_rate,
		ca.rate_note
	FROM ca_clean AS ca 
	LEFT JOIN school_id_crosswalk AS sc 
	ON LEFT (ca.org_code, 2) ||'-'|| ca.org_code = sc.seasch
);

-- Make sure we have the same amount of rows (2532, which includes state and district rows) 
SELECT COUNT(*) 
FROM ca_with_ids;

-- find where ncessch is null
-- Expected 17 (14 state/districts rows + 3 unmatched school rows)
SELECT COUNT(*) 
FROM ca_with_ids 
WHERE ncessch IS NULL;