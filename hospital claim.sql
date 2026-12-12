USE claims_leakage_db;

-- 1. Executive Leakage Waterfall (Inpatient vs. Outpatient)
SELECT 
    claim_type,
    COUNT(*) AS total_claims,
    ROUND(SUM(billed_amount), 2) AS total_billed,
    ROUND(SUM(paid_amount), 2) AS total_paid,
    ROUND(SUM(leakage_amount), 2) AS total_leakage,
    ROUND(SUM(leakage_amount) * 100.0 / NULLIF(SUM(billed_amount), 0), 2) AS leakage_rate_pct
FROM fact_claims
GROUP BY claim_type;

-- 2. Leakage Drivers Ranked by Financial Impact
SELECT 
    leakage_reason,
    COUNT(*) AS claim_count,
    ROUND(SUM(leakage_amount), 2) AS disallowed_amount,
    ROUND(SUM(leakage_amount) * 100.0 / SUM(SUM(leakage_amount)) OVER (), 2) AS share_of_total_leakage_pct
FROM fact_claims
GROUP BY leakage_reason
ORDER BY disallowed_amount DESC;

-- 3. Top 10 High-Leakage Hospital Providers
SELECT 
    p.prvdr_num,
    p.hospital_tier,
    COUNT(f.claim_id) AS total_claims,
    ROUND(SUM(f.billed_amount), 2) AS total_billed,
    ROUND(SUM(f.leakage_amount), 2) AS total_leakage,
    ROUND(SUM(f.leakage_amount) * 100.0 / NULLIF(SUM(f.billed_amount), 0), 2) AS leakage_rate_pct
FROM fact_claims f
JOIN dim_providers p ON f.prvdr_num = p.prvdr_num
GROUP BY p.prvdr_num, p.hospital_tier
ORDER BY total_leakage DESC
LIMIT 10;

-- 4. Hospital Tier & State Leakage Matrix
SELECT 
    b.indian_state,
    p.hospital_tier,
    COUNT(f.claim_id) AS claims,
    ROUND(SUM(f.leakage_amount), 2) AS total_leakage,
    ROUND(AVG(f.leakage_amount * 100.0 / NULLIF(f.billed_amount, 0)), 2) AS avg_leakage_pct
FROM fact_claims f
JOIN dim_beneficiaries b 
    ON f.desynpuf_id = b.desynpuf_id AND f.coverage_year = b.coverage_year
JOIN dim_providers p 
    ON f.prvdr_num = p.prvdr_num
GROUP BY b.indian_state, p.hospital_tier
ORDER BY total_leakage DESC;