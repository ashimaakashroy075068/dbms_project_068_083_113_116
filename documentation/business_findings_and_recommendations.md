# Business findings, managerial recommendations and limitations

**DBMS Project 2026 — Automobile Aftersales Service Management and Business Analytics**  
**Enterprise:** TorqueCare Auto Services (fictional)  
**Group ID:** 068_083_113_116 | MBA, Section L  
**Study period:** January–June 2026, by scheduled service date  
**Database:** torquecare_aftersales (MySQL 8.0.46)  
**Evidence:** Actual Workbench CSV exports in `query_outputs/` on GitHub.

## 1. Executive summary and evidence

The relational database comprises 35,660 business records in seven tables: 2,000 customers, 2,500 vehicles, 3 workshops, 36 technicians, 10 catalogue services, 11,111 closed service jobs (10,000 completed, 1,111 cancelled), and 20,000 performed-service line items. All records are simulated. Phase 5 returned 32 PASS / 0 FAIL, and Phase 6 returned 43 PASS / 0 FAIL. The Phase 6 exports were independently checked against the Phase 5 baseline.

| Network-wide measure | Observed result |
|---|---:|
| Modelled billed revenue | INR 32,482,800 |
| Estimated direct cost | INR 16,731,990 |
| Direct contribution | INR 15,750,810 |
| Contribution margin | 48.49% |
| Completed / closed jobs | 10,000 / 11,111 |
| Cancellation rate | 10.00% (1,111 / 11,111) |
| On-time completion rate | 70.26% (7,026 / 10,000) |
| Late completion rate | 29.74% (2,974 / 10,000) |
| Average elapsed turnaround | 3.62 hours |
| Active / registered customers | 1,979 / 2,000 |
| Repeat-service rate | 89.44% (1,770 / 1,979) |

Source: `query_outputs/reconciliation_baseline_output.csv`, `validation_results_output.csv`, `Q10_analytics_reconciliation_output.csv`.

The following sections distinguish observations from implications, recommended decisions and limitations. Monetary figures are illustrative INR amounts, not actual transactions or verified market prices. A direct contribution margin is not a net profit margin.

## 2. BP01 — Which services and workshops create the greatest direct contribution?

**Stakeholder:** Finance Manager. **Decision:** service portfolio and resource prioritisation.  
**Population:** completed jobs scheduled in January–June 2026; 20,000 performed-service lines.  
**Evidence:** Q01, Q02, Q03 (service, category and workshop profitability exports).

### Observations

| Service category | Service lines | Revenue (INR) | Direct cost (INR) | Direct contribution (INR) | Margin |
|---|---:|---:|---:|---:|---:|
| Maintenance | 12,039 | 19,380,700 | 10,024,900 | 9,355,800 | 48.27% |
| Repair | 1,982 | 8,324,400 | 5,153,200 | 3,171,200 | 38.10% |
| Diagnostics | 1,976 | 2,371,200 | 691,600 | 1,679,600 | 70.83% |
| Inspection | 4,003 | 2,406,500 | 862,290 | 1,544,210 | 64.17% |
| **Total** | **20,000** | **32,482,800** | **16,731,990** | **15,750,810** | **48.49%** |

- Maintenance contributes INR 9,355,800 (93.56 lakh), the largest absolute contribution. It covers six of the ten services and 12,039 of 20,000 lines. Its volume and number of catalogue services should be considered when comparing categories.
- Minor Suspension Repair generates the highest individual service contribution (INR 3,171,200; 1,982 lines), despite a 38.10% margin. Basic Scheduled Maintenance ranks second (INR 2,270,400; 2,064 lines).
- Diagnostic Scan has the highest individual service margin, 70.83%, but lower absolute contribution than Minor Suspension Repair. Inspection also has a high category margin (64.17%). High margin alone does not establish the best use of limited technician or bay time.

| Workshop | Completed jobs | Service lines | Revenue (INR) | Direct contribution (INR) | Margin | Revenue per completed job (INR) |
|---|---:|---:|---:|---:|---:|---:|
| Noida | 3,365 | 6,840 | 11,061,800 | 5,379,790 | 48.63% | 3,287.31 |
| Gurugram | 3,375 | 6,682 | 10,857,000 | 5,255,010 | 48.40% | 3,216.89 |
| Delhi | 3,260 | 6,478 | 10,564,000 | 5,116,010 | 48.43% | 3,240.49 |

Noida leads revenue, contribution, margin and revenue per completed job, even though Gurugram completes ten more jobs. The observed workshop margin spread is only 0.23 percentage points. Branch composition and service mix, not necessarily managerial efficiency, may account for the differences.

### Managerial implications and recommendations

1. Maintain adequate basic maintenance capacity as the largest observed contribution category; first establish actual demand, utilization and stock needs rather than expanding simply because simulated volume is large.
2. Evaluate diagnostic and inspection offerings using both absolute contribution and margin. Only recommend genuinely required services, with transparent customer consent and pricing. Before changing the catalogue/prices, compare real contribution per technician-hour, demand response and customer outcomes.
3. Review Minor Suspension Repair cost components and service quality. Its large absolute contribution justifies cost monitoring, but the observed lower margin does not imply it should be discontinued.
4. Review Noida's service mix, average job value and quality outcomes alongside Gurugram and Delhi. Do not set blanket sales targets from small simulated margin differences. Track monthly billed revenue, direct contribution, margin and average job value; add overhead and payment data before drawing profitability conclusions.

**Limitation:** Price/direct-cost snapshots and service selection are generated from assumptions; service frequency is deliberately distributed across the catalogue. No actual demand, labour hours, discount, tax, inventory, overhead or cash receipt data is included. No real prices or optimal price elasticity can be inferred.

## 3. BP02 — Which workshops have the greatest operational improvement opportunity?

**Stakeholder:** Operations Manager. **Decision:** appointment management and completion reliability.  
**Population:** all 11,111 closed jobs; rates and elapsed turnaround calculated at job grain.  
**Evidence:** Q04, Q05 (workshop operations and monthly operations).

### Observations

| Workshop | Closed jobs | Completed | Cancelled | Cancellation rate | On time | On-time rate | Late | Late rate | Mean elapsed hours |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Gurugram | 3,762 | 3,375 | 387 | 10.29% | 2,372 | 70.28% | 1,003 | 29.72% | 3.59 |
| Delhi | 3,618 | 3,260 | 358 | 9.89% | 2,265 | 69.48% | 995 | 30.52% | 3.61 |
| Noida | 3,731 | 3,365 | 366 | 9.81% | 2,389 | 71.00% | 976 | 29.00% | 3.65 |

Gurugram has the highest cancellation percentage and largest absolute late-job count. Delhi has the highest late completion percentage. Noida has the best on-time percentage even with the longest average elapsed duration; meeting a promise and completing quickly are distinct indicators.

| Scheduled month | Closed jobs | Completed jobs | Cancelled jobs | Cancellation rate | On-time rate | Average elapsed hours |
|---|---:|---:|---:|---:|---:|---:|
| Jan | 1,596 | 1,455 | 141 | 8.83% | 72.44% | 3.53 |
| Feb | 1,800 | 1,646 | 154 | 8.56% | 70.66% | 3.63 |
| Mar | 2,117 | 1,899 | 218 | 10.30% | 70.56% | 3.63 |
| Apr | 2,006 | 1,794 | 212 | 10.57% | 69.96% | 3.61 |
| May | 2,066 | 1,840 | 226 | 10.94% | 69.29% | 3.63 |
| Jun | 1,526 | 1,366 | 160 | 10.48% | 68.74% | 3.68 |

On-time completion declined by 3.70 percentage points from January (72.44%) to June (68.74%); cancellation peaked in May (10.94%) while February was lowest (8.56%). Elapsed turnaround rose from 3.53 to 3.68 hours between January and June. January and June are partial months in the simulation (generated scheduled coverage 8 Jan–23 Jun), so raw monthly volumes are not directly comparable as measures of changes in demand. Cancellation and on-time denominators differ: cancellation = cancelled / all closed; on-time = on-time / completed.

### Managerial implications and recommendations

1. Prioritise delay review in Delhi (highest late rate) and cancellation review in Gurugram (highest cancellation rate). Start with collecting reason codes, job complexity, parts readiness and promised-versus-actual duration.
2. Pilot appointment confirmation reminders, transparent rescheduling, parts/bay readiness checks, and status alerts ahead of missed promises. Evaluate the intervention using matched comparable periods, complete denominators and customer satisfaction, not a before/after comparison alone.
3. Use Noida's workflows as a benchmarking starting point, while controlling for job mix and promise duration. Avoid inferring causes from branch rates.
4. Proposed illustrative pilot targets: network cancellation rate at or below 9.00% (baseline 10.00%) and on-time rate at or above 75.00% (baseline 70.26%) over a subsequent comparable 90-day period. These targets are suggested management objectives, not predicted effects. Track average elapsed hours and service quality as guardrails; never shorten promises unjustifiably or close incomplete jobs.

**Limitation:** The cancellation rule deliberately assigns approximately 10% of jobs as cancelled, and completion delays are determined by synthetic hash-derived inputs. The monthly pattern is descriptive of the simulation, not evidence of seasonality, staffing shortages, deteriorating real demand or a causal effect of any intervention. No cancellation reason, parts availability, workload overlap or actual labor time is captured.

## 4. BP03 — Which customer segments should receive repeat-service initiatives?

**Stakeholder:** Customer Relationship Manager. **Decision:** prioritisation of service follow-up.  
**Population:** 2,000 registered customers; 1,979 had at least one completed job in the observed six months.  
**Evidence:** Q06, Q07 (repeat-service by customer city and vehicle ownership).

### Observations

| Customer city | Registered | Active | Repeat | Single-visit | Inactive | Repeat rate among active |
|---|---:|---:|---:|---:|---:|---:|
| Noida | 666 | 660 | 595 | 65 | 6 | 90.15% |
| Delhi | 667 | 659 | 589 | 70 | 8 | 89.38% |
| Gurugram | 667 | 660 | 586 | 74 | 7 | 88.79% |
| **Total** | **2,000** | **1,979** | **1,770** | **209** | **21** | **89.44%** |

Gurugram customer city has the lowest recorded repeat-service rate and highest number of single-visit customers among cities. The highest-to-lowest spread is 1.36 percentage points, so avoid strong geographic claims.

| Registered ownership | Registered customers | Active | Repeat | Single-visit | Inactive | Repeat rate among active |
|---|---:|---:|---:|---:|---:|---:|
| Two or more vehicles | 500 | 500 | 493 | 7 | 0 | 98.60% |
| One vehicle | 1,500 | 1,479 | 1,277 | 202 | 21 | 86.34% |

Multiple-vehicle customers show a 12.26-percentage-point higher repeat-service rate. The single-vehicle segment accounts for 202 of 209 single-visit customers and all 21 inactive customers. All visits are distinct completed job IDs per customer across their vehicles. City relates to customer residence label, not necessarily the workshop attended.

### Managerial implications and recommendations

1. Prioritise the 202 observed single-visit customers owning one vehicle for a hypothetical consent-based service reminder pilot, respecting recommended service intervals and genuine service needs.
2. Treat the 21 registered but inactive customers as a separate outreach cohort; they are excluded from the repeat-service denominator. In real data, first confirm eligibility and communication consent, and distinguish registration without a completed job from disengagement.
3. Provide convenience-oriented options for multi-vehicle customers (e.g., coordinated booking and consolidated service history) without assuming that multi-vehicle ownership causes loyalty.
4. Track future completed visits among eligible contacted customers, opt-outs, satisfaction and direct contribution. Compare against a comparable control/holdout cohort; do not count unnecessary work or repeated cancellations as successful return visits. Use a defined later observation window before drawing conclusions about retention.

**Limitation:** The generator intentionally creates varying visit opportunities; the first 500 customers have two vehicles and extra job assignments favor the first 1,800 vehicles. A multi-vehicle owner has more opportunities for distinct completed jobs. Repeat-service rates do not prove long-term retention, loyalty, satisfaction, a marketing effect or the causal impact of ownership. No communication history, service due dates or longitudinal customer churn data is included.

## 5. BP04 — How should workshop teams review technician throughput and timeliness?

**Stakeholder:** Service Manager. **Decision:** supportive workflow review and allocation of appointments.  
**Population:** all 36 rostered technicians and 10,000 completed jobs scheduled within the study period.  
**Evidence:** Q08, Q09 (individual performance and workshop technician summary).

### Observations

| Workshop | Roster | Completed jobs | Jobs per rostered technician | Min–max completed jobs | Weighted on-time rate |
|---|---:|---:|---:|---|---:|
| Gurugram | 12 | 3,375 | 281.25 | 257–303 | 70.28% |
| Noida | 12 | 3,365 | 280.42 | 258–300 | 71.00% |
| Delhi | 12 | 3,260 | 271.67 | 243–318 | 69.48% |

Gurugram leads completed-job throughput per rostered technician and Noida leads weighted on-time percentage. All 36 technicians meet the documented descriptive comparison threshold of ten completed jobs. The threshold is not a statistical significance test.

| Workshop | Highest within-workshop on-time rank | Completed jobs | On-time jobs | On-time rate |
|---|---|---:|---:|---:|
| Delhi | Technician 006 | 265 | 216 | 81.51% |
| Gurugram | Technician 024 | 299 | 247 | 82.61% |
| Noida | Technician 028 | 274 | 229 | 83.58% |

The overall highest on-time rate in these exports is Technician 028 at 83.58%; the lowest is Technician 017 (151 / 285, 52.98%). These are fictional identifiers, not real employee assessments. All six highest-ranked technicians at each of the three branches have even-numbered technician IDs, a systematic pattern consistent with an artifact of deterministic hash-derived simulation. The mechanism has not been independently established by an additional SQL test.

### Managerial implications and recommendations

1. Create a balanced operational scorecard displaying completed-job throughput, on-time rate and completed-job denominator. In field use add actual labor hours, job complexity, quality/rework, waiting time and employee availability before comparing individual productivity.
2. Use workshop-level gaps to initiate supportive workflow reviews rather than rewarding or penalising individual staff based on synthetic rankings. Investigate scheduling, parts and complexity; confirm whether a gap persists using actual data.
3. Consider comparing appointment allocations and sharing demonstrably effective work practices across workshops when real, risk-adjusted evidence is available. Do not make staffing changes solely based on completed-job counts or observed experience labels.
4. Improve the simulation design in future work by using independent random streams or explicitly testing for generated associations between IDs, delay labels and allocations. Preserve this dataset and clearly document the pattern rather than altering validated outputs after observing them.

**Limitation:** Actual labor hours, technician shifts, concurrent job schedules and detailed job complexity are absent. Completed-job count measures throughput only, and elapsed turnaround is not direct work time. The artificial ID pattern severely limits individual-level interpretation.

## 6. Integrated managerial action plan (illustrative)

The following are proposed actions for a hypothetical real-world deployment or comparable pilot, not claims that the simulated enterprise implemented them.

| Priority / time horizon | Owner | Proposed action | KPI and reference baseline |
|---|---|---|---|
| 1 / 0–30 days | Operations Manager | Record cancellation and delay reasons; verify appointment, parts and bay readiness | Cancellation 10.00%; on-time 70.26%; mean elapsed 3.62 hours |
| 2 / 30–90 days | Operations Manager | Pilot confirmations, rescheduling and delay alerts, with a comparable test/control design | Suggested targets: cancellation <=9.00%, on-time >=75.00%; monitor quality and turnaround |
| 3 / 30–90 days | CRM Manager | Permission-based reminders targeting eligible single-visit customers; separate inactive cohort | 202 single-visit one-vehicle customers; 21 inactive registrations; measure incremental completed visits in a new window |
| 4 / 30–90 days | Finance Manager | Review catalogue contribution, estimate real cost-to-serve and validate appropriate offerings | Direct contribution INR 15,750,810; margin 48.49%; average job value; future contribution per labor hour |
| 5 / 30–90 days | Service Manager | Set up job-mix-aware throughput/timeliness and quality tracking; review synthetic bias before individual comparisons | 36 technicians; 10,000 jobs; weighted on-time rate 70.26%; collect actual hours and rework |

Proposed time horizons and pilot thresholds are analyst recommendations, not requirements stated by faculty, statistically derived targets or forecasts. In real implementation, monitor counts, rate denominators, safety/service quality and customer consent.

## 7. Overall limitations and scope of conclusions

- Entire dataset is synthetic, deterministic and reproducible; the financial and operational comparisons are not estimates of a real automobile aftersales market or company.
- No causal inference has been performed. Independent-looking generated fields may be correlated; the technician-ID parity pattern is an example. No personnel appraisal is warranted.
- Financial analysis uses catalogue-based transaction snapshot amounts and estimated direct cost. Excludes overhead, actual wages, taxes, discounts, payment status, inventory and cash collections. Direct contribution is not net profit.
- Operations use closed appointments; no open backlog, actual shift/bay utilization, labour hours, scheduling conflicts, cancellation reasons or repair quality. Scheduled-to-completed elapsed time is not productivity.
- Customer repeat service measures at least two distinct completed jobs in one six-month window, not retention or churn across cohorts. More vehicles and the engineered vehicle selection rule influence exposure to visits.
- Results cover January–June 2026 by scheduled date; the actual simulated start/end dates give partial months. Findings should not be extrapolated beyond the window.
- The minimum denominator of ten is a descriptive screening rule, not a confidence interval or inferential test. Variations across categories, branches and individuals can arise from construction of the dataset.
- 32/32 data quality and 43/43 reconciliation checks passing confirms the tested consistency and group-total identities, not external validity, causal interpretation or completeness of every possible business rule.

## 8. Conclusion

The project demonstrates how a normalized MySQL relational schema, reproducible data generation, referential constraints, DDL/DML/DQL, validation and reconciled aggregate queries support managerial analysis. The observed synthetic evidence suggests a portfolio focus on absolute contribution and margin together, reliable service promises, appropriately timed customer follow-up and job-mix-aware performance review. The recommendations are illustrative and require actual data and monitored intervention before adoption.

## Reproducibility and sources

- `sql/07_business_analytics.sql` — numbered SQL statements Q01–Q10.
- `query_outputs/Q01_service_profitability_output.csv`, `Q02_category_profitability_output.csv`, `Q03_workshop_profitability_output.csv` — BP01.
- `query_outputs/Q04_workshop_operations_output.csv`, `Q05_monthly_operations_output.csv` — BP02.
- `query_outputs/Q06_customer_repeat_by_city_output.csv`, `Q07_customer_repeat_by_ownership_output.csv` — BP03.
- `query_outputs/Q08_technician_performance_output.csv`, `Q09_workshop_technician_summary_output.csv` — BP04.
- `query_outputs/Q10_analytics_reconciliation_output.csv`, `validation_results_output.csv`, `reconciliation_baseline_output.csv` — validation and reconciliation.
- `documentation/generation_notes.md` and `documentation/business_logic_document.md` — generation assumptions, business logic and limitations.

GitHub: https://github.com/ashimaakashroy075068/dbms_project_068_083_113_116
