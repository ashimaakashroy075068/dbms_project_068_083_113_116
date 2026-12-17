# Phase 5 — Data quality validation and reconciliation

Database: `torquecare_aftersales` | MySQL Server 8.0.46 | Group 068_083_113_116

## Phase 4 evidence

The exported Workbench output `query_outputs/03_simulated_data_output.csv` records all 12 insertion checks as PASS: 2,000 customers, 2,500 vehicles, 3 workshops, 36 technicians, 10 services, 11,111 jobs, 20,000 performed-service lines, 35,660 total business rows, 10,000 completed jobs, 1,111 cancelled jobs, zero cancelled jobs with items and zero completed jobs with invalid item counts. `query_outputs/05_dml_operations_output.csv` records 1 insert, 1 update, 1 delete, zero demonstration rows remaining and 2,000 final customers. `query_outputs/schema_verification_output.csv` records seven business tables, seven foreign-key constraints and zero remaining demo tables. The original screenshots were replaced in the repository by exported CSV evidence.

## How to run

Confirm the expanded generation transaction was committed and the DML demonstration was completed. Open `sql/06_data_validation.sql` in MySQL Workbench and run the full file. It is read-only and repeatable. It uses the seven existing tables; it does not create or modify records.

The first result grid contains 32 named checks. Export the entire result to `query_outputs/validation_results_output.csv` with column names. All 32 are expected to be PASS. The second grid is the actual baseline for business analysis. Export it to `query_outputs/reconciliation_baseline_output.csv`. The repository uses exported CSV result grids for execution evidence.

Do not treat a target as an observed result. If any check returns FAIL, investigate the affected metric before moving to DQL; do not delete records just to force a PASS.

## Quality checklist

| Checks | Purpose | Expected outcome |
|---|---|---|
| V01–V10 | Record counts, total and status population | Match the documented simulation targets |
| V11–V12 | Primary-key and meaningful unique-key duplicates | Zero duplicate/null key extras |
| V13–V14 | Required values and allowed master data categories | Zero violations |
| V15–V21 | All seven foreign-key relationships, including same-workshop technician assignment | Zero broken references |
| V22–V25 | Job status, timestamp order, study period and customer registration date | Zero violations |
| V26–V28 | Valid INR amounts, quantity, price/cost snapshots | Zero violations |
| V29–V30 | Cancelled jobs have no items; completed jobs have 1–3 distinct items | Zero violations |
| V31–V32 | Catalogue usage and technician rosters | All 10 services used; all three workshops have 12 technicians |

The current schema enforces numeric/date data types, NOT NULL, keys and constraints. V13 tests required fields; a null completed_at is valid for a cancelled job only (V24). The price/cost equality in V28 is a simulation-specific rule; in a real system historical transaction prices may differ from current catalogue prices. Checks that count violations across different tables sum the affected rows or key extras, not distinct people.

## Reconciliation baseline and interpretation

The second grid measures the cleaned population at the appropriate level:
- Closed jobs = completed + cancelled. Expected 11,111 = 10,000 + 1,111.
- On-time + late completed jobs = 10,000; cancellation rate is approximately 10.00% by design.
- Completed service lines = 20,000; quantities sum to 20,000.
- Billed revenue = sum(quantity × unit_selling_price); estimated direct cost = sum(quantity × unit_direct_cost); direct contribution = revenue minus direct cost. This is not net profit or cash collected.
- On-time rate uses completed jobs; cancellation rate uses all closed jobs; elapsed turnaround is scheduled-to-completed hours, not hours worked.
- Repeat service uses distinct completed job IDs per customer in January–June 2026. Denominator = customers with at least one completed job; numerator = those with at least two. It is not long-term retention.
- Grouped outputs in the next phase must reconcile to these totals. Do not sum group percentages or average unweighted workshop rates.

## Actual validation and cleaning log

The student executed `sql/06_data_validation.sql` and supplied both Workbench CSV result grids. The two files were also inspected in the GitHub repository on 2026-12-17.

| Checks | Actual result | Corrective action |
|---|---|---|
| V01–V10 | All ten actual counts matched expected values | None required |
| V11–V14 | Zero duplicate/key, required-field and master-domain violations | None required |
| V15–V21 | Zero broken foreign-key links | None required |
| V22–V25 | Zero job-status and temporal violations | None required |
| V26–V28 | Zero invalid amounts, quantities or snapshot mismatches | None required |
| V29–V30 | Zero cancelled jobs with items and zero completed jobs with invalid item counts | None required |
| V31–V32 | All ten services used; zero workshops with incorrect technician rosters | None required |

**Final result: 32 of 32 checks PASS; zero FAIL.** No corrective cleaning was needed for the conditions tested. Business row count remained 35,660. The checks do not establish real-world representativeness or prove every possible business rule.

## Observed reconciliation totals (January–June 2026)

| Metric | Actual |
|---|---:|
| Closed jobs | 11,111 |
| Completed jobs | 10,000 |
| Cancelled jobs | 1,111 |
| On-time completed jobs | 7,026 |
| Late completed jobs | 2,974 |
| Cancellation rate | 10.00% |
| On-time completion rate | 70.26% |
| Average elapsed turnaround (hours) | 3.62 |
| Completed service lines | 20,000 |
| Service units performed | 20,000 |
| Modelled billed revenue (INR) | 32,482,800.00 |
| Estimated direct cost (INR) | 16,731,990.00 |
| Direct contribution (INR) | 15,750,810.00 |
| Direct contribution margin | 48.49% |
| Registered customers | 2,000 |
| Active customers with at least one completed job | 1,979 |
| Repeat customers with at least two completed jobs | 1,770 |
| Repeat-service rate among active customers | 89.44% |

Reconciled identities: 10,000 + 1,111 = 11,111 closed jobs; 7,026 + 2,974 = 10,000 completed jobs; INR 32,482,800 − 16,731,990 = INR 15,750,810 direct contribution. The 1,770 repeat customers are a subset of 1,979 active customers, who are a subset of 2,000 registered customers. All values are simulated; contribution is not net profit.
