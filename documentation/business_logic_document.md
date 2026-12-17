# Business Logic Document (BLD)

**Project:** Automobile Aftersales Service Management and Business Analytics  
**Enterprise:** TorqueCare Auto Services (fictional)  
**Version:** Proposed v2.0 (expanded simulation), to be implemented and verified in MySQL  
**Reporting scope:** Closed service jobs with scheduled service dates in January-June 2026.

## 1. Entities, grain and relationships

| Entity / table | Grain | Primary key | Planned references | Target rows |
|---|---|---|---|---:|
| customers | One simulated customer | customer_id | None | 2,000 |
| vehicles | One registered vehicle | vehicle_id | customer_id -> customers | 2,500 |
| workshops | One service location | workshop_id | None | 3 |
| technicians | One technician at one workshop | technician_id | workshop_id -> workshops | 36 |
| service_types | One catalogue service | service_type_id | None | 10 |
| service_jobs | One closed service appointment/job | job_id | vehicle_id, workshop_id, technician_id | 11,111 |
| service_job_items | One performed service type within a completed job | job_item_id | job_id, service_type_id | 20,000 (target) |

Customers can own many vehicles; vehicles can have many jobs; workshops employ technicians and handle jobs; technicians are assigned many jobs; a job contains zero or more service items; service types can appear in many job items. A completed job must have at least one item while a cancelled job has none; this conditional rule will be checked with SQL. Each job must reference a valid vehicle, workshop and assigned technician. The assigned technician must belong to the job's workshop.

## 2. Planned attributes and constraints

| Table | Proposed attributes (in addition to primary key) |
|---|---|
| customers | customer_name, city, customer_since |
| vehicles | customer_id, simulated_registration, make, model, vehicle_class, fuel_type, manufacture_year |
| workshops | workshop_name, city |
| technicians | workshop_id, technician_name, experience_years |
| service_types | service_name, service_category, standard_price, standard_direct_cost |
| service_jobs | vehicle_id, workshop_id, technician_id, booked_at, scheduled_at, promised_at, completed_at, status |
| service_job_items | job_id, service_type_id, quantity, unit_selling_price, unit_direct_cost |

The physical schema will specify concrete MySQL data types and lengths. Primary keys will use integral IDs. Mandatory fields are NOT NULL; completed_at is nullable only for cancelled jobs. Natural business keys such as simulated_registration, workshop_name and service_name are unique. A unique (job_id, service_type_id) prohibits accidental duplicate line types per job. Foreign keys will prevent orphan child records. An additional unique (technician_id, workshop_id) in technicians supports a composite foreign key in service_jobs, preventing allocation to a different workshop.

Dates are DATETIME for job timestamps and DATE for customer_since. Monetary values are DECIMAL(10,2) in INR (not floating-point). Prices and costs are nonnegative; price is at least direct cost in this simplified simulated catalogue; quantity is a positive integer. Vehicle class is Hatchback, Sedan or SUV; fuel type is Petrol or Diesel. Vehicle manufacture year is within a documented plausible range (2012-2026). Experience years must be nonnegative. No actual registration numbers are used.

## 3. Job lifecycle and temporal rules

Status is Completed or Cancelled only. An assigned technician on a cancelled job represents a planned assignment, not work actually performed.

- Customer registration date precedes or equals their booking dates.
- booked_at <= scheduled_at <= promised_at.
- Completed jobs have completed_at >= scheduled_at.
- Cancelled jobs have completed_at = NULL and no performed-service rows.
- Completed jobs must have between one and three distinct service types.
- Scheduled dates fall within the selected study period, and completion dates stay within it.
- Because each job is assigned to one technician, count completed jobs as technician throughput; do not interpret the model as measured work hours or capacity utilization. Overlapping job assignments are not modelled or prevented.

MySQL CHECK and FOREIGN KEY constraints will encode single-row and key rules. Cross-row status/item-count consistency and customer booking-date consistency will be verified via explicit validation queries. This is a static, closed-job analytical database, not a live scheduling system.

## 4. Simulated data generation plan

Generate records with deterministic SQL in MySQL, without relying on a public dataset or external programming language. Use explicit master records and sequential ID sets; reproducible pseudo-random variations may use the MySQL CRC32 function with field-specific text prefixes and stable IDs. The implementation SQL will document the exact mapping and any adjustments.

| Entity or rule | Planned generation |
|---|---|
| Workshops | Three fictional branches, one each in Delhi, Gurugram and Noida |
| Technicians | Twelve synthetic technicians per workshop (36 total); balanced initial roster |
| Customers | 2,000 placeholder names, such as Customer 0001; city cycling among the three cities; registration dates before Jan 2026 |
| Vehicles | 2,500 synthetic vehicle identifiers like SIM-V-0001; customers 1-2,000 each receive a vehicle; customers 1-500 receive a second; plausible vehicle classes and model years |
| Service types | 10 distinct services with fictional price/cost assumptions, e.g. routine service, oil/filter replacement, wheel alignment, brake inspection, tyre rotation, AC servicing and diagnostics |
| Service jobs | 11,111 IDs; first 2,500 cover every vehicle once, remaining 8,611 preferentially sample vehicles 1-1,800 using a stable hash of job_id. This creates varied repeat-visit frequencies rather than identical visits per customer. |
| Job status | Every tenth job is Cancelled; other jobs Completed. Target: 10,000 Completed, 1,111 Cancelled (approximately 10% cancellation by design). |
| Branch and technician | Choose branch and same-branch technician using independent stable ID-derived values, with no assumption of real staffing behavior |
| Dates and times | Scheduled dates between 8 January and 23 June 2026; booking 1-7 days earlier; scheduled daytime start; positive promised duration and varied actual duration for completed jobs, including some late completion |
| Line items | Completed job receives 1 + MOD(job_id - 1, 3) distinct service types; cancelled job receives none. Target exactly 20,000 items. Choose services by stable ID-derived offset; quantity 1 per item for this simulation. |
| Line amounts | Copy the catalogue selling price and estimated direct cost into transaction-level fields at generation time; these are historical price/cost snapshots. No taxes or discounts. |

These are planned simulation assumptions, not observed results. Status and repeat-visit patterns are intentionally generated. Exact final counts, distributions, and all rule checks will be recorded after executing the SQL scripts. If implementation differs from this plan, update this document and disclose the difference before analysis.

## 5. Derived business metrics

| Metric | Definition |
|---|---|
| Billed service revenue (INR) | Sum(quantity * unit_selling_price) for completed job items |
| Estimated direct cost (INR) | Sum(quantity * unit_direct_cost) for completed job items |
| Direct contribution (INR) | Billed service revenue minus estimated direct cost |
| Direct contribution margin (%) | Direct contribution / billed revenue * 100; null when revenue is zero |
| Completed jobs | Count distinct job_id with status Completed |
| Cancellation rate (%) | Cancelled jobs / all recorded closed jobs * 100 |
| Turnaround hours | TIMESTAMPDIFF(MINUTE, scheduled_at, completed_at) / 60 for completed jobs |
| On-time completion rate (%) | Completed jobs where completed_at <= promised_at / completed jobs * 100 |
| Repeat-service customer rate (%) | Customers with at least two completed jobs / customers with at least one completed job * 100, over the study period |
| Technician throughput | Number of completed jobs assigned to each technician; not measured labor productivity |

Avoid join multiplication: job-level KPIs are computed at job grain, while monetary KPIs are first aggregated from item rows and then joined by job_id. Branch-level rates use summed numerators and denominators, not an unweighted average of subgroup rates. Show raw counts with percentages.

## 6. Required SQL operations and validation evidence

1. CREATE DATABASE and CREATE TABLE with constraints; use explicit table creation order.
2. Demonstrate ALTER, TRUNCATE and DROP only using a dedicated, disposable demonstration table; record before/after results. TRUNCATE and DROP must never target the business dataset.
3. INSERT simulated business rows in parent-before-child order. Demonstrate UPDATE and DELETE using temporary demonstration data or a transaction followed by ROLLBACK, leaving the final business dataset unchanged.
4. Execute SELECT queries, joins, grouping, HAVING, subqueries and other relevant DQL features.
5. Verify target row counts, duplicate business keys, orphan references, same-workshop assignment, monetary ranges, temporal rules, job-status/item-count conditions and metric reconciliation.
6. Preserve actual query outputs and screenshots; distinguish target values from actual observed results.

## 7. Limitations

The data is synthetic; derived trends reflect our simulation rules and do not establish industry relationships or causality. Revenue excludes payment collection, taxes and discounts. Direct costs exclude fixed costs, overhead, payroll and inventory; direct contribution is not net profit. No vehicle transfer history, customer inactivity beyond the period, technician hours or detailed labor scheduling is modelled.

## 8. Expanded volume decision (v2.0)

The group requested a larger dataset covering 20,000 performed service items across the ten distinct catalogue services. The seven-table design, foreign keys and business logic remain unchanged. The planned technician roster was increased to 12 per workshop to make the larger service volume more plausible (approximately 20 completed jobs per workshop per scheduled calendar day across the 167-day scheduled-date window). The simulation is not a capacity or labor-scheduling model and does not measure direct technician working hours.

Planned total: 35,660 business rows, including 11,111 closed jobs and 20,000 service items. Every tenth job is cancelled. Of the remaining 10,000 completed jobs, 3,333 have one item, 3,334 have two, and 3,333 have three; this gives exactly 20,000 line items under the specified generation rule. Catalogue prices and cost assumptions remain illustrative. Actual counts will be verified in MySQL after execution.
