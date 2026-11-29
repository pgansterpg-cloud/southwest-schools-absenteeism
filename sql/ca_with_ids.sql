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
