# Healthcare-Claims-Leakage-Revenue-Recovery-Analytics
An end-to-end Business Intelligence and SQL data warehousing project analyzing **857,495 health insurance claims** across **343,644 beneficiary records** and **6,801 healthcare providers** to quantify financial disallowances, pinpoint billing root causes, and identify high-leakage hospital tiers.
<img width="1203" height="671" alt="Screenshot 2026-12-12 161347" src="https://github.com/user-attachments/assets/7563b66f-e1a0-4750-8900-7187dad21d0e" />
## Executive Summary & Key Findings

* **Total Billed Volume:** `$1.27M` across Inpatient and Outpatient claims (`2008–2010` coverage cohorts)
* **Total Approved Paid Amount:** `$1.03M` (`$102.56K` patient deductible)
* **Total Revenue Leakage (Disallowed):** `$247.39K` (**`19.43%` overall leakage rate**)
* **Primary Leakage Drivers:** Tariff/package overbilling and non-payable consumables account for the largest share of disallowed claim value, followed by duplicate/unbundled billing and pre-existing condition (PED) exclusions.
* **Provider & Claim-Type Segmentation:** Dynamic slicing across **Tier-1 Corporate**, **Tier-2 Multi-Specialty**, and **Nursing Home / Clinic** facilities isolates structural overbilling patterns between Inpatient and Outpatient episodes.

---

## Data Architecture & Star Schema

The analytical database (`claims_leakage_db`) is structured as a normalized **Star Schema** in MySQL and modeled in Power BI Desktop:

* **Fact Table (`fact_claims` — 857,495 rows):** Claim-level financial metrics (`billed_amount`, `paid_amount`, `deductible_amt`, `leakage_amount`), clinical codes (`primary_icd9`, `drg_code`), `length_of_stay`, `claim_type`, `claim_status`, and `leakage_reason`.
* **Dimension Table (`dim_beneficiaries` — 343,644 rows):** Patient demographics (`age`, `gender`, `indian_state`), `coverage_year`, and chronic comorbidity flags (`has_diabetes`, `has_chf`, `has_ckd`, `chronic_condition_count`).
* **Dimension Table (`dim_providers` — 6,801 rows):** Facility identifiers (`prvdr_num`), `hospital_tier`, and historical `total_claim_volume`.

### Data Engineering & Modeling Highlights
1. **MySQL Database Hardening:** Enforced primary/foreign key constraints (`fk_claims_provider`, `fk_claims_beneficiary`), handled null/zero date anomalies, and built a unified analytical view (`vw_claims_leakage_master`).
2. **Power Query (M) ETL:** Preserved alphanumeric provider ID formatting (`Text` type) and constructed a concatenated surrogate join key (`bene_year_key = [desynpuf_id] & "_" & Text.From([coverage_year])`) to link beneficiary-year records cleanly in a `1:*` Star Schema.
3. **DAX KPI Layer:** Built a dedicated `_Measures` table housing reusable financial measures (`Total Billed`, `Total Paid`, `Total Deductible`, `Total Leakage`, `Leakage Rate %`).

---

## Tech Stack

* **Database & Querying:** MySQL 9.x, MySQL Workbench (DDL, Bulk Ingestion, Window Functions, Views)
* **BI & Visualization:** Power BI Desktop, Power Query (M), DAX
* **Data Preprocessing:** Python (`pandas`, `NumPy`)

---

## Repository Structure

```text
├── sql/
│   ├── 01_schema_and_load.sql          # Star schema DDL and bulk CSV ingestion
│   └── 02_leakage_audit_and_view.sql   # Referential constraints, audit queries & master view
├── powerbi/
│   └── hospital_insurance_claim_leakage.pbix
├── assets/
│   └── executive_summary_dashboard.png
└── README.md
