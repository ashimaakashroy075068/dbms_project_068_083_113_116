# Business problem statements

All questions use the simulated six-month service period (January-June 2026), unless explicitly stated. Findings will be written only after actual SQL execution. Show counts, metric denominators, and limitations.

| ID | Stakeholder | Decision | Business question | Measures and relevant tables |
|---|---|---|---|---|
| BP01 | Finance Manager | Prioritise profitable service categories and workshops | Which services and branches generate the most modelled billed revenue and direct contribution? | Revenue, direct cost, direct contribution, margin %; completed service_jobs, service_job_items, service_types, workshops |
| BP02 | Operations Manager | Improve turnaround and service reliability | Which workshops have the highest cancellation and late completion rates? | Closed jobs, completed jobs, cancellation rate, average turnaround hours, on-time rate; service_jobs, workshops |
| BP03 | Customer Relationship Manager | Prioritise retention initiatives | How many customers return for additional completed service visits, and how does this vary across customer segments? | Distinct customers with >=1 completed job; distinct customers with >=2 completed jobs; repeat-service rate; customers, vehicles, service_jobs |
| BP04 | Service Manager | Allocate and review technician assignments | How do completed-job throughput and on-time completion compare across technicians and workshops? | Completed job counts, average turnaround, on-time completion rate; technicians, workshops, service_jobs |

## Analysis rules

- **BP01:** Only completed jobs are included in billed revenue. Sum line amounts, not duplicated job-level totals. Direct contribution is not net profit.
- **BP02:** The cancellation denominator is every closed job, whereas on-time and turnaround calculations use completed jobs only. Identify numerator and denominator separately.
- **BP03:** Count distinct completed job IDs by customer (join vehicles). Use customers with at least one completed job as the denominator; two or more visits define repeat service in the observed window, not long-term retention. Analyse by city and optionally vehicle ownership patterns where sample counts are adequate.
- **BP04:** Use completed jobs only for measured throughput and on-time rate. Do not claim actual labor productivity or utilization because hours and overlapping schedules are not modelled.
- Present group sizes with every rate; use a practical threshold of at least 10 relevant denominator records for comparative rankings, and explicitly label smaller groups rather than silently excluding them.
- Reconcile all grouped totals to the base population. Distinguish findings from explanations and recommendations. Because data is simulated, conclusions illustrate decision-making rather than real industry evidence.

The four analytical sections support the project report. Individual responsibilities and actual contributions will be recorded separately after the work is performed.
