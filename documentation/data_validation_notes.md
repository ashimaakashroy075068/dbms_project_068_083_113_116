# Phase 5 — Data quality validation and reconciliation

Database: `torquecare_aftersales` | MySQL Server 8.0.46 | Group 068_083_113_116

## Phase 4 evidence

The student's MySQL Workbench generation screenshot shows these seven visible rows: service jobs 11,111; performed-service line items 20,000; all business rows 35,660; completed jobs 10,000; cancelled jobs 1,111; cancelled jobs with items 0; completed jobs with invalid item counts 0. All seven displayed PASS. The DML screenshot shows 1 inserted, 1 updated, 1 deleted, 0 demonstration rows remaining and 2,000 final customers. The new validation script independently rechecks the population and relationships.

## How to run

Confirm the expanded generation transaction was committed and the DML demonstration was completed. Open `sql/06_data_validation.sql` in MySQL Workbench and run the full file. It is read-only and repeatable. It uses the seven existing tables; it does not create or modify records.

The first result grid contains 32 named checks. Export the entire result to `outputs/validation_results.csv` with column names. All 32 are expected to be PASS. The second grid is the actual baseline for business analysis. Export it to `outputs/reconciliation_baseline.csv`. Save screenshots if useful in `screenshots/validation/`.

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

Pending execution of 06_data_validation.sql and receipt of the two exported result grids. Record actual check results, any issues found, any corrections taken and the repeat-check results here. If every check passes, report that no corrective cleaning was necessary for the simulated records checked. No corrective cleaning has been performed in this phase yet.
