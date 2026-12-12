SELECT constraint_name, table_name, referenced_table_name
FROM information_schema.referential_constraints
WHERE constraint_schema = 'claims_leakage_db';

USE claims_leakage_db;

CREATE OR REPLACE VIEW vw_claims_leakage_master AS
SELECT 
    f.claim_id,
    f.desynpuf_id,
    CONCAT(f.desynpuf_id, '_', f.coverage_year) AS bene_year_key,
    f.prvdr_num,
    f.coverage_year,
    f.claim_type,
    f.claim_from_dt,
    f.claim_thru_dt,
    f.length_of_stay,
    f.primary_icd9,
    f.drg_code,
    f.billed_amount,
    f.paid_amount,
    f.deductible_amt,
    f.leakage_amount,
    f.claim_status,
    f.leakage_reason,
    p.hospital_tier,
    p.total_claim_volume AS provider_claim_volume,
    b.age AS beneficiary_age,
    b.gender,
    b.indian_state,
    b.chronic_condition_count,
    b.has_diabetes,
    b.has_chf,
    b.has_ckd
FROM fact_claims f
LEFT JOIN dim_providers p 
    ON f.prvdr_num = p.prvdr_num
LEFT JOIN dim_beneficiaries b 
    ON f.desynpuf_id = b.desynpuf_id AND f.coverage_year = b.coverage_year;