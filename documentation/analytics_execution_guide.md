# Phase 6 — DQL and business analytics

**Project:** Automobile Aftersales Service Management and Business Analytics  
**Database:** `torquecare_aftersales` | **Server:** MySQL 8.0.46  
**Group:** 068_083_113_116  
**Study period:** January–June 2026, based on scheduled service dates.  
**Data:** Entirely simulated. Actual Phase 5 result: 32/32 validation checks passed.

## Run and export

1. Open `sql/07_business_analytics.sql` in MySQL Workbench and run the full script. The script is read-only and uses the existing validated database.
2. There are ten numbered SELECT result grids. Export each grid using CSV format with column names to the existing `query_outputs/` folder. The table below identifies each result by its query ID and expected row count (not by guessed result-tab names).
3. If you prefer, execute the USE statement first, then select one complete query (including its WITH clause if present, through its ending semicolon) and use the execute-selected-SQL lightning bolt. Alternatively place the cursor within that statement and execute the current statement.
4. Ensure the Action Output contains no errors, and Q10 has 43 rows, all PASS. Do not re-run generation or DML scripts to force a match. Investigate any discrepancy.
5. Commit the script, this guide, the updated AI prompt log and actual exported grids. No screenshot or chart is required for this phase. Share the CSV outputs for the analysis/interpretation and report phase.

## Query inventory

| ID | Problem | Result grain | Expected rows | Export filename |
|---|---|---|---:|---|
| Q01 | BP01 Finance | Individual catalogue service | 10 | Q01_service_profitability_output.csv |
| Q02 | BP01 Finance | Service category | 4 | Q02_category_profitability_output.csv |
| Q03 | BP01 Finance | Workshop | 3 | Q03_workshop_profitability_output.csv |
| Q04 | BP02 Operations | Workshop | 3 | Q04_workshop_operations_output.csv |
| Q05 | BP02 Operations | Scheduled month (network-wide) | 6 | Q05_monthly_operations_output.csv |
| Q06 | BP03 CRM | Customer city | 3 | Q06_customer_repeat_by_city_output.csv |
| Q07 | BP03 CRM | Registered vehicle ownership segment | 2 | Q07_customer_repeat_by_ownership_output.csv |
| Q08 | BP04 Service management | Technician (ranked within assigned workshop) | 36 | Q08_technician_performance_output.csv |
| Q09 | BP04 Service management | Workshop technician summary | 3 | Q09_workshop_technician_summary_output.csv |
| Q10 | Reconciliation | Query and metric | 43 | Q10_analytics_reconciliation_output.csv |

Expected rows are based on the documented synthetic population and scope; confirm against actual results. Q06 and Q07 use all 2,000 registered customers; the repeat-rate denominator includes only active customers. Q07 is expected to show One vehicle and Two or more vehicles; the SQL can retain a No registered vehicle category if it exists.

## DQL techniques and metrics

- **Q01–Q03:** JOIN, GROUP BY, aggregate functions, CTEs, arithmetic, ranking with DENSE_RANK (Q01). The job-level CTE in Q03 prevents counting a multi-service job repeatedly. Revenue and contribution are in INR, based on historical line price/cost snapshots. Contribution margin = (revenue - estimated direct cost) / revenue × 100. Zero denominator yields NULL, not 0%.
- **Q04–Q05:** Conditional aggregation (CASE WHEN), DATE_FORMAT, TIMESTAMPDIFF, filtering and sorting. Cancellation denominator = all closed jobs. On-time/late denominator = completed jobs. Mean elapsed turnaround = average scheduled-to-completed time in hours. January and June are partial months of the actual generated date coverage (8 January – 23 June); do not interpret raw differences in volume as demand changes without noting coverage.
- **Q06–Q07:** LEFT JOIN and HAVING to separate active/inactive customers, distinct completed jobs, separate vehicle and visit aggregation, CASE-based segmentation. Repeat rate = two-or-more completed-job customers / at-least-one completed-job customers × 100. Q06 uses customer city, not workshop city.
- **Q08–Q09:** CTEs, window ranking, group aggregation and conditional sums. Count each completed job once at technician grain. Rank on-time proportion only within each workshop and only when completed jobs >=10; retain small groups with no rank and an explicit label. Q09 averages completed-job counts over all rostered technicians and calculates a weighted on-time rate from summed counts. These are throughput and timeliness indicators, not utilization or labor productivity.
- The minimum rate-comparison denominator of 10 in BP02–BP04 is a pragmatic descriptive screen documented in the business problem statements, not a significance test. Financial contribution rankings are absolute INR amounts, not rate rankings. Every rate is accompanied by its relevant denominator or volume. A ranking does not establish causality.

## Observed baseline for reconciliation

Phase 5 actual exports on GitHub: `query_outputs/reconciliation_baseline_output.csv` and `query_outputs/validation_results_output.csv`.

| Measure | Actual baseline |
|---|---:|
| Closed jobs | 11,111 |
| Completed jobs | 10,000 |
| Cancelled jobs | 1,111 |
| On-time jobs | 7,026 |
| Late jobs | 2,974 |
| Overall cancellation rate | 10.00% |
| Overall on-time rate | 70.26% |
| Average elapsed turnaround (hours) | 3.62 |
| Service lines / service units | 20,000 each |
| Modelled billed revenue (INR) | 32,482,800.00 |
| Estimated direct cost (INR) | 16,731,990.00 |
| Direct contribution (INR) | 15,750,810.00 |
| Contribution margin | 48.49% |
| Registered customers | 2,000 |
| Active customers | 1,979 |
| Repeat customers | 1,770 |
| Repeat-service rate | 89.44% |
| Registered vehicles | 2,500 |
| Rostered technicians | 36 |

Q10 recomputes the group-level sums for Q01–Q09 and compares their absolute counts and amounts to these verified baselines. It checks 43 query/metric pairs: 16 finance (including Q03 completed jobs), 10 operations, 9 customer metrics and 8 technician metrics. It does not read exported CSV files or prove that the correct grid was selected during export. Check the actual exported files separately. Reconstruct overall percentages by summing numerators and denominators, not by averaging subgroup percentages; the rounded subgroup average turnaround values need not reconstruct the exact unrounded baseline.

## Interpretation and limitations

Record the actual leading and lagging groups only after execution. Each problem will have findings, a managerial implication, a supported recommendation and limitations. Because the source is simulated, comparisons illustrate the decision workflow and do not measure actual industry performance. Prices, direct costs and service mix are simulation assumptions; contribution is not net profit or cash collected. The generated cancellation and timing mechanisms do not establish branch or technician causality. Vehicle ownership and service selection rules influence repeat-service rates; six-month repeat service is not a long-term retention measure.

**Execution status (2026-12-17):** Complete. The student executed the SQL in Workbench and exported Q01–Q10. All ten files were reviewed, their row counts matched the inventory, and Q10 contained 43 PASS / 0 FAIL. Independently summed exported financial, operational, customer and technician totals matched the Phase 5 baseline. See `business_findings_and_recommendations.md` for interpretation, proposed actions and limitations.
