-- DBMS Project 2026 | TorqueCare Auto Services | Group 068_083_113_116
-- PHASE 6: business analytics (MySQL Server 8.0.46).
-- Execute AFTER Phase 5 passes. All ten numbered queries are read-only.
-- Study population: jobs scheduled from 2026-01-01 up to (not including) 2026-07-01.
-- Select one query at a time in Workbench if exporting individual grids.
-- Do not re-run insertion scripts. No business data is modified here.

USE torquecare_aftersales;

-- Q01 | BP01 | Financial performance by individual catalogue service.
-- Grain: one service type. Only completed job lines count toward revenue.
-- Export: Q01_service_profitability_output.csv | Expected: 10 rows.
WITH scoped_lines AS (
    SELECT i.service_type_id, i.quantity,
           i.quantity * i.unit_selling_price AS revenue_inr,
           i.quantity * i.unit_direct_cost AS cost_inr
    FROM service_job_items i
    JOIN service_jobs j ON j.job_id = i.job_id
    WHERE j.status = 'Completed'
      AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
),
service_finance AS (
    SELECT s.service_type_id, s.service_name, s.service_category,
           COUNT(l.service_type_id) AS service_lines,
           COALESCE(SUM(l.quantity), 0) AS service_units,
           COALESCE(SUM(l.revenue_inr), 0) AS revenue_inr,
           COALESCE(SUM(l.cost_inr), 0) AS direct_cost_inr
    FROM service_types s
    LEFT JOIN scoped_lines l ON l.service_type_id = s.service_type_id
    GROUP BY s.service_type_id, s.service_name, s.service_category
)
SELECT service_type_id, service_name, service_category, service_lines,
       service_units, revenue_inr, direct_cost_inr,
       revenue_inr - direct_cost_inr AS direct_contribution_inr,
       ROUND(100.0 * (revenue_inr - direct_cost_inr) / NULLIF(revenue_inr, 0), 2)
           AS contribution_margin_pct,
       DENSE_RANK() OVER (ORDER BY revenue_inr - direct_cost_inr DESC)
           AS contribution_rank
FROM service_finance
ORDER BY contribution_rank, service_type_id;

-- Q02 | BP01 | Service category portfolio.
-- Grain: one service category. Use weighted contribution margin, not an
-- arithmetic average of the individual service percentages.
-- Export: Q02_category_profitability_output.csv | Expected: 4 rows.
SELECT s.service_category,
       COUNT(*) AS service_lines,
       SUM(i.quantity) AS service_units,
       COUNT(DISTINCT i.service_type_id) AS distinct_services,
       SUM(i.quantity * i.unit_selling_price) AS revenue_inr,
       SUM(i.quantity * i.unit_direct_cost) AS direct_cost_inr,
       SUM(i.quantity * (i.unit_selling_price - i.unit_direct_cost))
           AS direct_contribution_inr,
       ROUND(100.0 * SUM(i.quantity * (i.unit_selling_price - i.unit_direct_cost))
           / NULLIF(SUM(i.quantity * i.unit_selling_price), 0), 2)
           AS contribution_margin_pct
FROM service_job_items i
JOIN service_jobs j ON j.job_id = i.job_id
JOIN service_types s ON s.service_type_id = i.service_type_id
WHERE j.status = 'Completed'
  AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
GROUP BY s.service_category
ORDER BY direct_contribution_inr DESC, s.service_category;

-- Q03 | BP01 | Financial performance by workshop.
-- Aggregate item rows to job grain before joining to jobs/workshops. The
-- completed-job denominator does not multiply when a job has several items.
-- Export: Q03_workshop_profitability_output.csv | Expected: 3 rows.
WITH job_finance AS (
    SELECT i.job_id, COUNT(*) AS service_lines,
           SUM(i.quantity) AS service_units,
           SUM(i.quantity * i.unit_selling_price) AS revenue_inr,
           SUM(i.quantity * i.unit_direct_cost) AS direct_cost_inr
    FROM service_job_items i
    GROUP BY i.job_id
)
SELECT w.workshop_id, w.workshop_name, w.city,
       COUNT(j.job_id) AS completed_jobs,
       COALESCE(SUM(f.service_lines), 0) AS service_lines,
       COALESCE(SUM(f.service_units), 0) AS service_units,
       COALESCE(SUM(f.revenue_inr), 0) AS revenue_inr,
       COALESCE(SUM(f.direct_cost_inr), 0) AS direct_cost_inr,
       COALESCE(SUM(f.revenue_inr - f.direct_cost_inr), 0) AS direct_contribution_inr,
       ROUND(100.0 * SUM(f.revenue_inr - f.direct_cost_inr)
             / NULLIF(SUM(f.revenue_inr), 0), 2) AS contribution_margin_pct,
       ROUND(COALESCE(SUM(f.revenue_inr), 0) / NULLIF(COUNT(j.job_id), 0), 2)
           AS revenue_per_completed_job_inr
FROM workshops w
LEFT JOIN service_jobs j ON j.workshop_id = w.workshop_id
    AND j.status = 'Completed'
    AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
LEFT JOIN job_finance f ON f.job_id = j.job_id
GROUP BY w.workshop_id, w.workshop_name, w.city
ORDER BY direct_contribution_inr DESC, w.workshop_id;

-- Q04 | BP02 | Workshop operational reliability.
-- Cancellation denominator: all closed jobs. On-time/late denominators:
-- completed jobs. Elapsed turnaround is scheduled-to-completed, not labor time.
-- Export: Q04_workshop_operations_output.csv | Expected: 3 rows.
WITH workshop_jobs AS (
    SELECT w.workshop_id, w.workshop_name, w.city,
           COUNT(j.job_id) AS closed_jobs,
           SUM(CASE WHEN j.status = 'Completed' THEN 1 ELSE 0 END) AS completed_jobs,
           SUM(CASE WHEN j.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_jobs,
           SUM(CASE WHEN j.status = 'Completed' AND j.completed_at <= j.promised_at
                    THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN j.status = 'Completed' AND j.completed_at > j.promised_at
                    THEN 1 ELSE 0 END) AS late_jobs,
           AVG(CASE WHEN j.status = 'Completed'
                    THEN TIMESTAMPDIFF(MINUTE, j.scheduled_at, j.completed_at) / 60.0
               END) AS avg_turnaround_hours
    FROM workshops w
    LEFT JOIN service_jobs j ON j.workshop_id = w.workshop_id
        AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY w.workshop_id, w.workshop_name, w.city
)
SELECT workshop_id, workshop_name, city, closed_jobs, completed_jobs, cancelled_jobs,
       on_time_jobs, late_jobs,
       ROUND(100.0 * cancelled_jobs / NULLIF(closed_jobs, 0), 2) AS cancellation_rate_pct,
       ROUND(100.0 * on_time_jobs / NULLIF(completed_jobs, 0), 2) AS on_time_rate_pct,
       ROUND(100.0 * late_jobs / NULLIF(completed_jobs, 0), 2) AS late_rate_pct,
       ROUND(avg_turnaround_hours, 2) AS avg_turnaround_hours,
       CASE WHEN closed_jobs >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS cancellation_comparison,
       CASE WHEN completed_jobs >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS completion_comparison
FROM workshop_jobs
ORDER BY (closed_jobs >= 10) DESC, cancellation_rate_pct DESC, workshop_id;

-- Q05 | BP02 | Monthly operational trend, network-wide.
-- Month is based on scheduled_at, not booked_at or payment date.
-- Export: Q05_monthly_operations_output.csv | Expected: 6 rows.
WITH monthly_jobs AS (
    SELECT DATE_FORMAT(scheduled_at, '%Y-%m') AS service_month,
           COUNT(*) AS closed_jobs,
           SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_jobs,
           SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_jobs,
           SUM(CASE WHEN status = 'Completed' AND completed_at <= promised_at
                    THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN status = 'Completed' AND completed_at > promised_at
                    THEN 1 ELSE 0 END) AS late_jobs,
           AVG(CASE WHEN status = 'Completed'
                    THEN TIMESTAMPDIFF(MINUTE, scheduled_at, completed_at) / 60.0
               END) AS avg_turnaround_hours
    FROM service_jobs
    WHERE scheduled_at >= '2026-01-01' AND scheduled_at < '2026-07-01'
    GROUP BY DATE_FORMAT(scheduled_at, '%Y-%m')
)
SELECT service_month, closed_jobs, completed_jobs, cancelled_jobs, on_time_jobs, late_jobs,
       ROUND(100.0 * cancelled_jobs / NULLIF(closed_jobs, 0), 2) AS cancellation_rate_pct,
       ROUND(100.0 * on_time_jobs / NULLIF(completed_jobs, 0), 2) AS on_time_rate_pct,
       ROUND(100.0 * late_jobs / NULLIF(completed_jobs, 0), 2) AS late_rate_pct,
       ROUND(avg_turnaround_hours, 2) AS avg_turnaround_hours,
       CASE WHEN closed_jobs >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS cancellation_comparison,
       CASE WHEN completed_jobs >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS completion_comparison
FROM monthly_jobs
ORDER BY service_month;

-- Q06 | BP03 | Repeat service by customer city (not workshop city).
-- HAVING retains customers with >=1 completed visit in the active CTE;
-- LEFT JOIN restores inactive registered customers for correct denominators.
-- Export: Q06_customer_repeat_by_city_output.csv | Expected: 3 rows.
WITH active_visits AS (
    SELECT c.customer_id, COUNT(DISTINCT j.job_id) AS completed_visits
    FROM customers c
    LEFT JOIN vehicles v ON v.customer_id = c.customer_id
    LEFT JOIN service_jobs j ON j.vehicle_id = v.vehicle_id
        AND j.status = 'Completed'
        AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY c.customer_id
    HAVING COUNT(DISTINCT j.job_id) >= 1
),
city_counts AS (
    SELECT c.city AS customer_city, COUNT(*) AS registered_customers,
           COUNT(a.customer_id) AS active_customers,
           SUM(CASE WHEN a.completed_visits >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
           COALESCE(SUM(a.completed_visits), 0) AS completed_visits
    FROM customers c LEFT JOIN active_visits a ON a.customer_id = c.customer_id
    GROUP BY c.city
)
SELECT customer_city, registered_customers, active_customers,
       registered_customers - active_customers AS inactive_customers,
       repeat_customers, active_customers - repeat_customers AS single_visit_customers,
       completed_visits,
       ROUND(100.0 * repeat_customers / NULLIF(active_customers, 0), 2)
           AS repeat_service_rate_pct,
       CASE WHEN active_customers >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS rate_comparison
FROM city_counts
ORDER BY (active_customers >= 10) DESC, repeat_service_rate_pct DESC, customer_city;

-- Q07 | BP03 | Repeat service by vehicle ownership segment.
-- Derive ownership from all registered vehicles, not only vehicles serviced.
-- Pre-aggregate completed visits separately to prevent vehicle/job fan-out.
-- Include a zero-vehicle segment if such customers ever occur.
-- Export: Q07_customer_repeat_by_ownership_output.csv | Expected: 2 rows.
WITH vehicle_counts AS (
    SELECT customer_id, COUNT(*) AS vehicle_count
    FROM vehicles
    GROUP BY customer_id
),
active_visits AS (
    SELECT v.customer_id, COUNT(DISTINCT j.job_id) AS completed_visits
    FROM vehicles v
    JOIN service_jobs j ON j.vehicle_id = v.vehicle_id
    WHERE j.status = 'Completed'
      AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY v.customer_id
),
customer_segments AS (
    SELECT c.customer_id,
           CASE WHEN COALESCE(v.vehicle_count, 0) = 0 THEN 'No registered vehicle'
                WHEN v.vehicle_count = 1 THEN 'One vehicle'
                ELSE 'Two or more vehicles' END AS ownership_segment,
           COALESCE(v.vehicle_count, 0) AS vehicle_count,
           COALESCE(a.completed_visits, 0) AS completed_visits
    FROM customers c LEFT JOIN vehicle_counts v ON v.customer_id = c.customer_id
    LEFT JOIN active_visits a ON a.customer_id = c.customer_id
),
segment_counts AS (
    SELECT ownership_segment, COUNT(*) AS registered_customers,
           SUM(vehicle_count) AS registered_vehicles,
           SUM(CASE WHEN completed_visits >= 1 THEN 1 ELSE 0 END) AS active_customers,
           SUM(CASE WHEN completed_visits >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
           SUM(completed_visits) AS completed_visits
    FROM customer_segments
    GROUP BY ownership_segment
)
SELECT ownership_segment, registered_customers, registered_vehicles, active_customers,
       registered_customers - active_customers AS inactive_customers,
       repeat_customers, active_customers - repeat_customers AS single_visit_customers,
       completed_visits,
       ROUND(100.0 * repeat_customers / NULLIF(active_customers, 0), 2)
           AS repeat_service_rate_pct,
       CASE WHEN active_customers >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS rate_comparison
FROM segment_counts
ORDER BY (active_customers >= 10) DESC, repeat_service_rate_pct DESC, ownership_segment;

-- Q08 | BP04 | Technician throughput and within-workshop on-time rank.
-- Retain all 36 technicians, including those with too few completed jobs.
-- Rank only those with >=10 completed jobs, on unrounded on-time proportions.
-- No labor hours or capacity data, so this is NOT actual labor productivity.
-- Export: Q08_technician_performance_output.csv | Expected: 36 rows.
WITH tech_jobs AS (
    SELECT t.technician_id, t.technician_name, t.workshop_id, t.experience_years,
           COUNT(j.job_id) AS completed_jobs,
           SUM(CASE WHEN j.completed_at <= j.promised_at THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN j.completed_at > j.promised_at THEN 1 ELSE 0 END) AS late_jobs,
           AVG(TIMESTAMPDIFF(MINUTE, j.scheduled_at, j.completed_at) / 60.0)
               AS avg_turnaround_hours
    FROM technicians t
    LEFT JOIN service_jobs j ON j.technician_id = t.technician_id
        AND j.workshop_id = t.workshop_id AND j.status = 'Completed'
        AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY t.technician_id, t.technician_name, t.workshop_id, t.experience_years
),
eligible_ranks AS (
    SELECT technician_id,
           DENSE_RANK() OVER (
               PARTITION BY workshop_id
               ORDER BY CAST(on_time_jobs AS DECIMAL(20,8)) / NULLIF(completed_jobs, 0) DESC
           ) AS within_workshop_on_time_rank
    FROM tech_jobs
    WHERE completed_jobs >= 10
)
SELECT w.workshop_name, t.technician_id, t.technician_name, t.experience_years,
       t.completed_jobs, t.on_time_jobs, t.late_jobs,
       ROUND(100.0 * t.on_time_jobs / NULLIF(t.completed_jobs, 0), 2) AS on_time_rate_pct,
       ROUND(t.avg_turnaround_hours, 2) AS avg_turnaround_hours,
       CASE WHEN t.completed_jobs >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS rate_comparison,
       r.within_workshop_on_time_rank
FROM tech_jobs t
JOIN workshops w ON w.workshop_id = t.workshop_id
LEFT JOIN eligible_ranks r ON r.technician_id = t.technician_id
ORDER BY w.workshop_name, (t.completed_jobs >= 10) DESC,
         r.within_workshop_on_time_rank, t.completed_jobs DESC, t.technician_id;

-- Q09 | BP04 | Technician throughput distribution by workshop.
-- Count all rostered technicians, including zero-job technicians.
-- Workgroup on-time rate is weighted by completed jobs.
-- Export: Q09_workshop_technician_summary_output.csv | Expected: 3 rows.
WITH tech_jobs AS (
    SELECT t.technician_id, t.workshop_id,
           COUNT(j.job_id) AS completed_jobs,
           SUM(CASE WHEN j.completed_at <= j.promised_at THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN j.completed_at > j.promised_at THEN 1 ELSE 0 END) AS late_jobs
    FROM technicians t
    LEFT JOIN service_jobs j ON j.technician_id = t.technician_id
        AND j.workshop_id = t.workshop_id AND j.status = 'Completed'
        AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY t.technician_id, t.workshop_id
)
SELECT w.workshop_name,
       COUNT(t.technician_id) AS rostered_technicians,
       SUM(CASE WHEN t.completed_jobs >= 10 THEN 1 ELSE 0 END) AS rate_eligible_technicians,
       SUM(t.completed_jobs) AS completed_jobs,
       SUM(t.on_time_jobs) AS on_time_jobs,
       SUM(t.late_jobs) AS late_jobs,
       ROUND(AVG(t.completed_jobs), 2) AS completed_jobs_per_rostered_technician,
       MIN(t.completed_jobs) AS min_completed_jobs_per_technician,
       MAX(t.completed_jobs) AS max_completed_jobs_per_technician,
       ROUND(100.0 * SUM(t.on_time_jobs) / NULLIF(SUM(t.completed_jobs), 0), 2)
           AS weighted_on_time_rate_pct,
       CASE WHEN SUM(t.completed_jobs) >= 10 THEN 'Eligible' ELSE 'Small sample' END
           AS rate_comparison
FROM tech_jobs t JOIN workshops w ON w.workshop_id = t.workshop_id
GROUP BY w.workshop_id, w.workshop_name
ORDER BY completed_jobs_per_rostered_technician DESC, w.workshop_name;

-- Q10 | Reconciliation: recompute each result's grouped population and
-- absolute sums, then compare with OBSERVED Phase 5 baseline values.
-- Expected values come from query_outputs/reconciliation_baseline_output.csv
-- and the independently verified 36 technicians / 2,500 vehicles in Phase 5.
-- This checks the group logic, not the bytes of separately exported CSVs.
-- Export: Q10_analytics_reconciliation_output.csv | Expected: 43 PASS rows.
WITH scoped_jobs AS (
    SELECT * FROM service_jobs
    WHERE scheduled_at >= '2026-01-01' AND scheduled_at < '2026-07-01'
),
scoped_lines AS (
    SELECT i.job_id, i.service_type_id, i.quantity,
           i.quantity * i.unit_selling_price AS revenue_inr,
           i.quantity * i.unit_direct_cost AS cost_inr
    FROM service_job_items i JOIN scoped_jobs j ON j.job_id = i.job_id
    WHERE j.status = 'Completed'
),
job_finance AS (
    SELECT job_id, COUNT(*) AS line_count, SUM(quantity) AS unit_count,
           SUM(revenue_inr) AS revenue, SUM(cost_inr) AS cost
    FROM scoped_lines GROUP BY job_id
),
finance_groups AS (
    SELECT 'Q01' AS query_id, COUNT(l.service_type_id) AS line_count,
           COALESCE(SUM(l.quantity), 0) AS unit_count,
           COALESCE(SUM(l.revenue_inr), 0) AS revenue,
           COALESCE(SUM(l.cost_inr), 0) AS cost
    FROM service_types s LEFT JOIN scoped_lines l ON l.service_type_id = s.service_type_id
    GROUP BY s.service_type_id
    UNION ALL
    SELECT 'Q02', COUNT(*), SUM(l.quantity), SUM(l.revenue_inr), SUM(l.cost_inr)
    FROM scoped_lines l JOIN service_types s ON s.service_type_id = l.service_type_id
    GROUP BY s.service_category
    UNION ALL
    SELECT 'Q03', COALESCE(SUM(f.line_count), 0), COALESCE(SUM(f.unit_count), 0),
           COALESCE(SUM(f.revenue), 0), COALESCE(SUM(f.cost), 0)
    FROM workshops w LEFT JOIN scoped_jobs j ON j.workshop_id = w.workshop_id
        AND j.status = 'Completed'
    LEFT JOIN job_finance f ON f.job_id = j.job_id
    GROUP BY w.workshop_id
),
finance_totals AS (
    SELECT query_id, SUM(line_count) AS line_count, SUM(unit_count) AS unit_count,
           SUM(revenue) AS revenue, SUM(cost) AS cost
    FROM finance_groups GROUP BY query_id
),
operational_groups AS (
    SELECT 'Q04' AS query_id,
           COUNT(j.job_id) AS closed_jobs,
           SUM(CASE WHEN j.status = 'Completed' THEN 1 ELSE 0 END) AS completed_jobs,
           SUM(CASE WHEN j.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_jobs,
           SUM(CASE WHEN j.status = 'Completed' AND j.completed_at <= j.promised_at
                    THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN j.status = 'Completed' AND j.completed_at > j.promised_at
                    THEN 1 ELSE 0 END) AS late_jobs
    FROM workshops w LEFT JOIN scoped_jobs j ON j.workshop_id = w.workshop_id
    GROUP BY w.workshop_id
    UNION ALL
    SELECT 'Q05', COUNT(*),
           SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END),
           SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END),
           SUM(CASE WHEN status = 'Completed' AND completed_at <= promised_at THEN 1 ELSE 0 END),
           SUM(CASE WHEN status = 'Completed' AND completed_at > promised_at THEN 1 ELSE 0 END)
    FROM scoped_jobs GROUP BY DATE_FORMAT(scheduled_at, '%Y-%m')
),
operational_totals AS (
    SELECT query_id, SUM(closed_jobs) AS closed_jobs, SUM(completed_jobs) AS completed_jobs,
           SUM(cancelled_jobs) AS cancelled_jobs, SUM(on_time_jobs) AS on_time_jobs,
           SUM(late_jobs) AS late_jobs
    FROM operational_groups GROUP BY query_id
),
vehicle_counts AS (
    SELECT customer_id, COUNT(*) AS vehicle_count FROM vehicles GROUP BY customer_id
),
active_visits AS (
    SELECT v.customer_id, COUNT(DISTINCT j.job_id) AS visit_count
    FROM vehicles v JOIN scoped_jobs j ON j.vehicle_id = v.vehicle_id
        AND j.status = 'Completed'
    GROUP BY v.customer_id
),
customer_base AS (
    SELECT c.customer_id, c.city,
           COALESCE(v.vehicle_count, 0) AS vehicle_count,
           CASE WHEN COALESCE(v.vehicle_count, 0) = 0 THEN 'No registered vehicle'
                WHEN v.vehicle_count = 1 THEN 'One vehicle'
                ELSE 'Two or more vehicles' END AS ownership_segment,
           COALESCE(a.visit_count, 0) AS visit_count
    FROM customers c LEFT JOIN vehicle_counts v ON v.customer_id = c.customer_id
    LEFT JOIN active_visits a ON a.customer_id = c.customer_id
),
customer_groups AS (
    SELECT 'Q06' AS query_id, COUNT(*) AS registered_count,
           SUM(CASE WHEN visit_count >= 1 THEN 1 ELSE 0 END) AS active_count,
           SUM(CASE WHEN visit_count >= 2 THEN 1 ELSE 0 END) AS repeat_count,
           SUM(visit_count) AS visit_count, SUM(vehicle_count) AS vehicle_count
    FROM customer_base GROUP BY city
    UNION ALL
    SELECT 'Q07', COUNT(*), SUM(CASE WHEN visit_count >= 1 THEN 1 ELSE 0 END),
           SUM(CASE WHEN visit_count >= 2 THEN 1 ELSE 0 END), SUM(visit_count), SUM(vehicle_count)
    FROM customer_base GROUP BY ownership_segment
),
customer_totals AS (
    SELECT query_id, SUM(registered_count) AS registered_count, SUM(active_count) AS active_count,
           SUM(repeat_count) AS repeat_count, SUM(visit_count) AS visit_count, SUM(vehicle_count) AS vehicle_count
    FROM customer_groups GROUP BY query_id
),
tech_groups AS (
    SELECT t.technician_id, t.workshop_id,
           COUNT(j.job_id) AS completed_jobs,
           SUM(CASE WHEN j.completed_at <= j.promised_at THEN 1 ELSE 0 END) AS on_time_jobs,
           SUM(CASE WHEN j.completed_at > j.promised_at THEN 1 ELSE 0 END) AS late_jobs
    FROM technicians t LEFT JOIN scoped_jobs j ON j.technician_id = t.technician_id
        AND j.workshop_id = t.workshop_id AND j.status = 'Completed'
    GROUP BY t.technician_id, t.workshop_id
),
workshop_tech_groups AS (
    SELECT w.workshop_id, COUNT(t.technician_id) AS roster,
           SUM(t.completed_jobs) AS completed_jobs, SUM(t.on_time_jobs) AS on_time_jobs,
           SUM(t.late_jobs) AS late_jobs
    FROM workshops w JOIN tech_groups t ON w.workshop_id = t.workshop_id
    GROUP BY w.workshop_id
),
tech_totals AS (
    SELECT 'Q08' AS query_id, COUNT(*) AS roster,
           SUM(completed_jobs) AS completed_jobs, SUM(on_time_jobs) AS on_time_jobs,
           SUM(late_jobs) AS late_jobs
    FROM tech_groups
    UNION ALL
    SELECT 'Q09', SUM(roster), SUM(completed_jobs), SUM(on_time_jobs), SUM(late_jobs)
    FROM workshop_tech_groups
),
checks AS (
    SELECT query_id, 'Service lines' AS metric, 20000 AS expected, line_count AS actual
    FROM finance_totals
    UNION ALL SELECT query_id, 'Service units', 20000, unit_count FROM finance_totals
    UNION ALL SELECT query_id, 'Revenue INR', 32482800.00, revenue FROM finance_totals
    UNION ALL SELECT query_id, 'Direct cost INR', 16731990.00, cost FROM finance_totals
    UNION ALL SELECT query_id, 'Direct contribution INR', 15750810.00, revenue-cost FROM finance_totals
    UNION ALL SELECT 'Q03', 'Completed jobs', 10000, SUM(completed_jobs)
    FROM (
        SELECT w.workshop_id, COUNT(j.job_id) AS completed_jobs
        FROM workshops w LEFT JOIN scoped_jobs j ON j.workshop_id = w.workshop_id
            AND j.status = 'Completed'
        GROUP BY w.workshop_id
    ) AS workshop_job_counts
    UNION ALL SELECT query_id, 'Closed jobs', 11111, closed_jobs FROM operational_totals
    UNION ALL SELECT query_id, 'Completed jobs', 10000, completed_jobs FROM operational_totals
    UNION ALL SELECT query_id, 'Cancelled jobs', 1111, cancelled_jobs FROM operational_totals
    UNION ALL SELECT query_id, 'On-time jobs', 7026, on_time_jobs FROM operational_totals
    UNION ALL SELECT query_id, 'Late jobs', 2974, late_jobs FROM operational_totals
    UNION ALL SELECT query_id, 'Registered customers', 2000, registered_count FROM customer_totals
    UNION ALL SELECT query_id, 'Active customers', 1979, active_count FROM customer_totals
    UNION ALL SELECT query_id, 'Repeat customers', 1770, repeat_count FROM customer_totals
    UNION ALL SELECT query_id, 'Completed visits', 10000, visit_count FROM customer_totals
    UNION ALL SELECT query_id, 'Registered vehicles', 2500, vehicle_count FROM customer_totals
        WHERE query_id = 'Q07'
    UNION ALL SELECT query_id, 'Rostered technicians', 36, roster FROM tech_totals
    UNION ALL SELECT query_id, 'Completed jobs', 10000, completed_jobs FROM tech_totals
    UNION ALL SELECT query_id, 'On-time jobs', 7026, on_time_jobs FROM tech_totals
    UNION ALL SELECT query_id, 'Late jobs', 2974, late_jobs FROM tech_totals
)
SELECT query_id, metric,
       CAST(expected AS DECIMAL(20,2)) AS expected,
       CAST(actual AS DECIMAL(20,2)) AS actual,
       CASE WHEN expected = actual THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY query_id, metric;
