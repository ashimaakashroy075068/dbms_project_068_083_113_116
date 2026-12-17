# Simulated data generation and DML execution

**Database:** torquecare_aftersales  
**MySQL:** 8.0.46  
**Study period:** January-June 2026 (scheduled job dates).  
**Data declaration:** Every project record is simulated. Vehicle make/model labels describe plausible variants but identifiers, customers, vehicles, jobs, prices and costs do not represent real individuals or transactions.

## 1. Precheck: run before insertion

Run the following separately in your SQL editor. All seven tables must be empty. This expanded version supersedes the original 1,975-row seed; do not run both.

```sql
USE torquecare_aftersales;
SELECT
    (SELECT COUNT(*) FROM customers) +
    (SELECT COUNT(*) FROM vehicles) +
    (SELECT COUNT(*) FROM workshops) +
    (SELECT COUNT(*) FROM technicians) +
    (SELECT COUNT(*) FROM service_types) +
    (SELECT COUNT(*) FROM service_jobs) +
    (SELECT COUNT(*) FROM service_job_items) AS existing_business_rows;
```

Expected: 0. If nonzero, stop and investigate; do NOT truncate or drop business tables to make the script run.

## 2. Generate records in SQL

Open `sql/03_simulated_data.sql` in Workbench. Run the complete script once, on the empty database. The script uses MySQL 8.0 recursive CTEs for sequential identifiers (the script raises the session-only recursion depth to 15,000 and then restores the original setting), INSERT ... SELECT, explicit master rows, stable CRC32-based values and a window ROW_NUMBER for line-item identifiers. No external dataset is used.

The inserts are inside one InnoDB transaction. **The script deliberately does not COMMIT automatically.** Inspect the final result grid and Action Output. If every row says PASS and no statement failed, execute `COMMIT;` on its own in the same query tab/connection. If anything failed, execute `ROLLBACK;` rather than committing, then investigate the error. Do not switch to a different connection, execute DDL, close Workbench, or run a second START TRANSACTION until this decision is made.

| Entity | Expected rows |
|---|---:|
| customers | 2,000 |
| vehicles | 2,500 |
| workshops | 3 |
| technicians | 36 |
| service_types | 10 |
| service_jobs | 11,111 |
| service_job_items | 20,000 |
| Total | 35,660 |

Status target: 10,000 completed and 1,111 cancelled (approximately 10% by design). Each non-cancelled job has 1 + MOD(job_id-1,3) performed service types. With 11,111 jobs and every tenth cancelled, the completed groups have 3,333 one-item jobs, 3,334 two-item jobs, and 3,333 three-item jobs: 3,333*1 + 3,334*2 + 3,333*3 = 20,000 items exactly. Cancelled jobs have no items or completed_at timestamp.

## 3. Exact simulation refinements

- Customer names are Customer 0001 through Customer 2000; cities cycle among Delhi, Gurugram and Noida. Customer registration dates fall from 2022 through 2025. Vehicle identifiers use SIM-V-0001 through SIM-V-2500; first 2,000 belong to customers 1-2,000, remaining 500 to customers 1-500.
- Vehicle combinations use eight plausible petrol/diesel variants and model years 2020-2023, within the documented allowed range. Ownership and registration identifiers are synthetic; no real vehicle registration number is used.
- There are three workshop branches and twelve technicians per branch. Technicians have simulated experience of 1-15 years. Independent stable ID-based hashes select workshop and technician within that workshop.
- The first 2,500 jobs cover each vehicle once and the remaining 8,611 select vehicles 1-1,800; this deliberately creates variation in repeat visits.
- Scheduled dates range from 8 January to 23 June 2026; booking occurs 1-7 days earlier. Daytime starts are between 08:00 and 12:30. Promised duration is 120, 210 or 300 minutes based on intended item count. For completed jobs, the stable delay-case hash chooses either a duration 0-30 minutes less than/equal to the promise, or 30-90 minutes more than the promise. Around 30% are intended to be late, with exact observed count established by SQL. Cancelled jobs retain planned technician and promise but no actual completion.
- Catalogue prices and costs are explicit illustrative INR assumptions, not verified market rates. For each completed job, distinct service type IDs are selected via an ID-derived cyclic offset. Quantity equals one, and each line retains its catalogue price/direct-cost snapshot. The basic scheduled-maintenance entry is not an all-inclusive bundle.
- No payments, tax, discounts, overhead, wages, parts inventory or scheduling-capacity measurements are included. These simulation assumptions shape observed comparisons; no real company or causal conclusions are implied.

## 4. DML demonstration

Only after successfully committing the business dataset, execute `sql/05_dml_operations.sql` once. Its temporary customer is ID 2001, a new ID outside the 2,000 planned customers. The script demonstrates INSERT, UPDATE, DELETE, then ROLLBACK for safety. The existing 2,000 customer records are not changed. An AUTO_INCREMENT sequence gap may remain despite rollback, but this does not affect the analytical dataset.

Expected final grid:

| inserted_rows | updated_rows | deleted_rows | demo_rows_remaining | final_customer_count |
|---:|---:|---:|---:|---:|
| 1 | 1 | 1 | 0 | 2,000 |

Stop if the precheck shows ID 2001 already in use or if the count is not 2,000. Do not run UPDATE or DELETE independently against existing business records.

## 5. Evidence to save

- Screenshot of the generation script's final verification grid (all PASS) and Action Output (no statement errors).
- Screenshot of the DML demonstration final grid, showing 1 insert, 1 update, 1 delete, 0 remaining demo records and 2,000 final customers.
- Commit the SQL scripts and evidence to GitHub. These expected figures are targets; actual database results must be obtained from the student's MySQL session.
- Detailed quality checks and business analysis follow in subsequent phases.
