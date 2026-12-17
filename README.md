# DBMS Project 2026

## Automobile Aftersales Service Management and Business Analytics

**Enterprise:** TorqueCare Auto Services (fictional)  
**Programme:** MBA | **Section:** L  
**Group ID:** 068_083_113_116  
**Database:** `torquecare_aftersales` | MySQL Server 8.0.46  
**Study period:** January–June 2026 (scheduled service dates)

## Group members

| Name | Roll Number |
|---|---|
| Ashim Aakash Roy | 075068 |
| Kartik Sagar | 075083 |
| Yash Soni | 075113 |
| Aanchal Chopra | 075116 |

## Project overview

A normalized relational database for simulated automobile aftersales operations supports customer/vehicle registration, workshop and technician allocation, closed service jobs and performed-service transactions. The project demonstrates entity/process mapping, conceptual and physical ERDs, business logic, DDL, DML, reproducible SQL-only simulation, data quality checks, DQL, reconciled business metrics and managerial interpretation.

## Dataset and verification

| Business table | Verified rows |
|---|---:|
| customers | 2,000 |
| vehicles | 2,500 |
| workshops | 3 |
| technicians | 36 |
| service_types | 10 |
| service_jobs | 11,111 |
| service_job_items | 20,000 |
| **Total** | **35,660** |

Data validation: **32 PASS / 0 FAIL**. Analytical reconciliation: **43 PASS / 0 FAIL**. All records, customer/vehicle identifiers, prices and costs are simulated.

## Business problems and headline results

| ID | Focus | Observed synthetic finding |
|---|---|---|
| BP01 | Finance | INR 32,482,800 modelled revenue; INR 15,750,810 direct contribution; 48.49% margin |
| BP02 | Operations | 10.00% cancellation rate; 70.26% on-time completion; 3.62 hours mean elapsed turnaround |
| BP03 | Customer repeat service | 1,770 repeat customers out of 1,979 active (89.44%); one-vehicle segment 86.34%, multi-vehicle segment 98.60% |
| BP04 | Technician performance | 10,000 completed jobs among 36 technicians; Gurugram leads throughput and Noida leads weighted on-time rate |

See [findings, recommendations and limitations](documentation/business_findings_and_recommendations.md). Findings illustrate a decision process rather than evidence about a real company or employee. Direct contribution is not net profit, repeat service is not long-term retention, and throughput is not labor utilization.

## Repository structure

- `diagrams/` — conceptual ERD, physical ERD and MySQL Workbench model.
- `documentation/` — business context, BLD, data dictionary, problem statements, physical schema, generation/validation notes, analytics guide, findings and AI prompt log.
- `sql/` — reproducible MySQL DDL, DML, validation and DQL scripts.
- `query_outputs/` — actual CSV evidence from MySQL Workbench, including 10 analytical outputs.

## Reproduction (MySQL Workbench, on an empty project schema only)

1. Read [generation notes](documentation/generation_notes.md) and the comments in the SQL scripts.
2. Execute `01_database_creation.sql`, then `02_table_creation.sql`, then `04_ddl_operations.sql` (disposable DDL demonstration).
3. Verify that all seven business tables are empty before executing `03_simulated_data.sql` once. Review its 12 checks and Action Output. The script does not commit automatically: use COMMIT only if all checks pass and no errors occurred, otherwise ROLLBACK, in the same session.
4. Execute `05_dml_operations.sql` after successful commit. The demonstration leaves business customer records unchanged.
5. Execute `06_data_validation.sql` for validation and baseline, then `07_business_analytics.sql` for Q01–Q10. These two scripts are read-only and safe to repeat.
6. Export actual results with headers and compare to the repository baselines. Never rerun data insertion against a populated schema just to recreate outputs.

## Project status

Phases 1–6 executed and verified. Phase 7 findings and recommendations documented. Final academic project report and contribution appendix are the next submission milestone.

**Tools:** MySQL, MySQL Workbench, SQL and GitHub. No external data-generation or analytical programming language is required.
