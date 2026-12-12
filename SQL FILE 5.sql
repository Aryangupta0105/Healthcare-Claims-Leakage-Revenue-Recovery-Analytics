USE claims_leakage_db;

SET SESSION sql_mode = '';
SET SQL_SAFE_UPDATES = 0;

UPDATE fact_claims
SET 
    claim_from_dt = NULLIF(claim_from_dt, '0000-00-00'),
    claim_thru_dt = NULLIF(claim_thru_dt, '0000-00-00')
WHERE claim_from_dt = '0000-00-00' OR claim_thru_dt = '0000-00-00';

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE fact_claims
    ADD CONSTRAINT fk_claims_provider
        FOREIGN KEY (prvdr_num) REFERENCES dim_providers(prvdr_num),
    ADD CONSTRAINT fk_claims_beneficiary
        FOREIGN KEY (desynpuf_id, coverage_year) REFERENCES dim_beneficiaries(desynpuf_id, coverage_year);
        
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