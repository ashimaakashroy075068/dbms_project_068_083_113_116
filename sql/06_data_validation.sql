-- DBMS Project 2026 | TorqueCare Auto Services
-- PHASE 5: read-only validation and reconciliation (MySQL Server 8.0.46).
-- Run after committing the expanded Phase 4 dataset. Safe to repeat.
-- Two result grids: validation_results (32 checks) and reconciliation_baseline.
-- No inserts, updates, deletes, schema changes or transaction commits.

USE torquecare_aftersales;

-- V01-V32: compare observed results to the documented simulation and schema.
WITH item_counts AS (
    SELECT j.job_id, j.status, COUNT(i.job_item_id) AS item_count
    FROM service_jobs AS j
    LEFT JOIN service_job_items AS i ON i.job_id = j.job_id
    GROUP BY j.job_id, j.status
),
required_field_violations AS (
    SELECT COUNT(*) AS n FROM customers
    WHERE customer_id IS NULL OR customer_name IS NULL
       OR city IS NULL OR customer_since IS NULL
    UNION ALL SELECT COUNT(*) FROM workshops
    WHERE workshop_id IS NULL OR workshop_name IS NULL OR city IS NULL
    UNION ALL SELECT COUNT(*) FROM vehicles
    WHERE vehicle_id IS NULL OR customer_id IS NULL OR simulated_registration IS NULL
       OR make IS NULL OR model IS NULL OR vehicle_class IS NULL
       OR fuel_type IS NULL OR manufacture_year IS NULL
    UNION ALL SELECT COUNT(*) FROM technicians
    WHERE technician_id IS NULL OR workshop_id IS NULL
       OR technician_name IS NULL OR experience_years IS NULL
    UNION ALL SELECT COUNT(*) FROM service_types
    WHERE service_type_id IS NULL OR service_name IS NULL
       OR service_category IS NULL OR standard_price IS NULL
       OR standard_direct_cost IS NULL
    UNION ALL SELECT COUNT(*) FROM service_jobs
    WHERE job_id IS NULL OR vehicle_id IS NULL OR workshop_id IS NULL
       OR technician_id IS NULL OR booked_at IS NULL OR scheduled_at IS NULL
       OR promised_at IS NULL OR status IS NULL
    UNION ALL SELECT COUNT(*) FROM service_job_items
    WHERE job_item_id IS NULL OR job_id IS NULL OR service_type_id IS NULL
       OR quantity IS NULL OR unit_selling_price IS NULL OR unit_direct_cost IS NULL
),
duplicate_pk_extras AS (
    SELECT COUNT(*) - COUNT(DISTINCT customer_id) AS n FROM customers
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT vehicle_id) FROM vehicles
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT workshop_id) FROM workshops
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT technician_id) FROM technicians
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT service_type_id) FROM service_types
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT job_id) FROM service_jobs
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT job_item_id) FROM service_job_items
),
duplicate_business_keys AS (
    SELECT COUNT(*) - COUNT(DISTINCT simulated_registration) AS n FROM vehicles
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT workshop_name) FROM workshops
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT service_name) FROM service_types
    UNION ALL SELECT COUNT(*) - COUNT(DISTINCT job_id, service_type_id) FROM service_job_items
),
master_domain_violations AS (
    SELECT COUNT(*) AS n FROM customers
    WHERE TRIM(customer_name) = ''
       OR CAST(city AS BINARY) NOT IN ('Delhi','Gurugram','Noida')
       OR customer_since NOT BETWEEN '2022-01-01' AND '2025-12-31'
    UNION ALL SELECT COUNT(*) FROM workshops
    WHERE TRIM(workshop_name) = ''
       OR CAST(city AS BINARY) NOT IN ('Delhi','Gurugram','Noida')
    UNION ALL SELECT COUNT(*) FROM vehicles
    WHERE TRIM(simulated_registration) = '' OR TRIM(make) = '' OR TRIM(model) = ''
       OR CAST(vehicle_class AS BINARY) NOT IN ('Hatchback','Sedan','SUV')
       OR CAST(fuel_type AS BINARY) NOT IN ('Petrol','Diesel')
       OR manufacture_year NOT BETWEEN 2012 AND 2026
    UNION ALL SELECT COUNT(*) FROM technicians
    WHERE TRIM(technician_name) = '' OR experience_years NOT BETWEEN 0 AND 40
    UNION ALL SELECT COUNT(*) FROM service_types
    WHERE TRIM(service_name) = ''
       OR CAST(service_category AS BINARY) NOT IN ('Maintenance','Inspection','Diagnostics','Repair')
),
checks AS (
    SELECT 1 AS check_no, 'Customer count' AS metric, 2000 AS expected,
           COUNT(*) AS actual FROM customers
    UNION ALL SELECT 2, 'Vehicle count', 2500, COUNT(*) FROM vehicles
    UNION ALL SELECT 3, 'Workshop count', 3, COUNT(*) FROM workshops
    UNION ALL SELECT 4, 'Technician count', 36, COUNT(*) FROM technicians
    UNION ALL SELECT 5, 'Catalogue service count', 10, COUNT(*) FROM service_types
    UNION ALL SELECT 6, 'Service job count', 11111, COUNT(*) FROM service_jobs
    UNION ALL SELECT 7, 'Service line count', 20000, COUNT(*) FROM service_job_items
    UNION ALL SELECT 8, 'All business rows', 35660,
           (SELECT COUNT(*) FROM customers) + (SELECT COUNT(*) FROM vehicles)
           + (SELECT COUNT(*) FROM workshops) + (SELECT COUNT(*) FROM technicians)
           + (SELECT COUNT(*) FROM service_types) + (SELECT COUNT(*) FROM service_jobs)
           + (SELECT COUNT(*) FROM service_job_items)
    UNION ALL SELECT 9, 'Completed jobs', 10000, COUNT(*) FROM service_jobs
        WHERE status = 'Completed'
    UNION ALL SELECT 10, 'Cancelled jobs', 1111, COUNT(*) FROM service_jobs
        WHERE status = 'Cancelled'
    UNION ALL SELECT 11, 'Duplicate or null primary key extras', 0, SUM(n) FROM duplicate_pk_extras
    UNION ALL SELECT 12, 'Duplicate business key extras', 0, SUM(n) FROM duplicate_business_keys
    UNION ALL SELECT 13, 'Rows missing required fields', 0, SUM(n) FROM required_field_violations
    UNION ALL SELECT 14, 'Invalid master fields or categories', 0, SUM(n) FROM master_domain_violations
    UNION ALL SELECT 15, 'Vehicles without a customer', 0, COUNT(*)
        FROM vehicles v LEFT JOIN customers c ON c.customer_id = v.customer_id
        WHERE c.customer_id IS NULL
    UNION ALL SELECT 16, 'Technicians without a workshop', 0, COUNT(*)
        FROM technicians t LEFT JOIN workshops w ON w.workshop_id = t.workshop_id
        WHERE w.workshop_id IS NULL
    UNION ALL SELECT 17, 'Jobs without a vehicle', 0, COUNT(*)
        FROM service_jobs j LEFT JOIN vehicles v ON v.vehicle_id = j.vehicle_id
        WHERE v.vehicle_id IS NULL
    UNION ALL SELECT 18, 'Jobs without a workshop', 0, COUNT(*)
        FROM service_jobs j LEFT JOIN workshops w ON w.workshop_id = j.workshop_id
        WHERE w.workshop_id IS NULL
    UNION ALL SELECT 19, 'Jobs with invalid technician-workshop link', 0, COUNT(*)
        FROM service_jobs j LEFT JOIN technicians t
          ON t.technician_id = j.technician_id AND t.workshop_id = j.workshop_id
        WHERE t.technician_id IS NULL
    UNION ALL SELECT 20, 'Items without a job', 0, COUNT(*)
        FROM service_job_items i LEFT JOIN service_jobs j ON j.job_id = i.job_id
        WHERE j.job_id IS NULL
    UNION ALL SELECT 21, 'Items without a catalogue service', 0, COUNT(*)
        FROM service_job_items i LEFT JOIN service_types s ON s.service_type_id = i.service_type_id
        WHERE s.service_type_id IS NULL
    UNION ALL SELECT 22, 'Invalid job statuses', 0, COUNT(*) FROM service_jobs
        WHERE CAST(status AS BINARY) NOT IN ('Completed','Cancelled')
    UNION ALL SELECT 23, 'Invalid booking, promise or study-period dates', 0, COUNT(*)
        FROM service_jobs
        WHERE booked_at > scheduled_at OR scheduled_at > promised_at
           OR scheduled_at < '2026-01-01' OR scheduled_at >= '2026-07-01'
    UNION ALL SELECT 24, 'Invalid completion date or status', 0, COUNT(*)
        FROM service_jobs WHERE
            (status = 'Completed' AND (completed_at IS NULL OR completed_at < scheduled_at))
         OR (status = 'Cancelled' AND completed_at IS NOT NULL)
    UNION ALL SELECT 25, 'Jobs booked before customer registration', 0, COUNT(*)
        FROM service_jobs j JOIN vehicles v ON v.vehicle_id = j.vehicle_id
        JOIN customers c ON c.customer_id = v.customer_id
        WHERE c.customer_since > DATE(j.booked_at)
    UNION ALL SELECT 26, 'Invalid catalogue prices or costs', 0, COUNT(*)
        FROM service_types WHERE standard_price < 0 OR standard_direct_cost < 0
           OR standard_direct_cost > standard_price
    UNION ALL SELECT 27, 'Invalid item quantities, prices or costs', 0, COUNT(*)
        FROM service_job_items WHERE quantity <> 1 OR unit_selling_price < 0
           OR unit_direct_cost < 0 OR unit_direct_cost > unit_selling_price
    UNION ALL SELECT 28, 'Item price/cost snapshot mismatches', 0, COUNT(*)
        FROM service_job_items i JOIN service_types s ON s.service_type_id = i.service_type_id
        WHERE i.unit_selling_price <> s.standard_price OR i.unit_direct_cost <> s.standard_direct_cost
    UNION ALL SELECT 29, 'Cancelled jobs with items', 0, COUNT(*) FROM item_counts
        WHERE status = 'Cancelled' AND item_count > 0
    UNION ALL SELECT 30, 'Completed jobs with invalid item counts', 0, COUNT(*) FROM item_counts
        WHERE status = 'Completed' AND item_count NOT BETWEEN 1 AND 3
    UNION ALL SELECT 31, 'Catalogue services used', 10, COUNT(DISTINCT service_type_id)
        FROM service_job_items
    UNION ALL SELECT 32, 'Workshops without exactly 12 technicians', 0, COUNT(*)
        FROM (
            SELECT w.workshop_id
            FROM workshops w LEFT JOIN technicians t ON t.workshop_id = w.workshop_id
            GROUP BY w.workshop_id HAVING COUNT(t.technician_id) <> 12
        ) AS invalid_rosters
)
SELECT CONCAT('V', LPAD(check_no, 2, '0')) AS check_id,
       metric, expected, actual,
       CASE WHEN expected = actual THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY check_no;

-- BASELINE: independent aggregates at appropriate grains.
-- Do not combine job-level counts and line-level revenue in a single raw join:
-- a job with multiple services would be counted multiple times.
-- Amounts are in illustrative INR; duration is elapsed hours, not labor hours.
WITH job_totals AS (
    SELECT COUNT(*) AS closed_jobs,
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
),
line_totals AS (
    SELECT COUNT(*) AS completed_service_lines,
           COALESCE(SUM(i.quantity), 0) AS services_performed,
           COALESCE(SUM(i.quantity * i.unit_selling_price), 0) AS revenue_inr,
           COALESCE(SUM(i.quantity * i.unit_direct_cost), 0) AS direct_cost_inr
    FROM service_job_items i
    JOIN service_jobs j ON j.job_id = i.job_id
    WHERE j.status = 'Completed'
      AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
),
customer_visits AS (
    SELECT v.customer_id, COUNT(DISTINCT j.job_id) AS completed_visits
    FROM service_jobs j JOIN vehicles v ON v.vehicle_id = j.vehicle_id
    WHERE j.status = 'Completed'
      AND j.scheduled_at >= '2026-01-01' AND j.scheduled_at < '2026-07-01'
    GROUP BY v.customer_id
),
customer_totals AS (
    SELECT COUNT(*) AS active_customers,
           COALESCE(SUM(CASE WHEN completed_visits >= 2 THEN 1 ELSE 0 END), 0) AS repeat_customers
    FROM customer_visits
),
baseline AS (
    SELECT 1 AS display_order, 'Closed jobs' AS metric, closed_jobs AS metric_value,
           'jobs' AS unit FROM job_totals
    UNION ALL SELECT 2, 'Completed jobs', completed_jobs, 'jobs' FROM job_totals
    UNION ALL SELECT 3, 'Cancelled jobs', cancelled_jobs, 'jobs' FROM job_totals
    UNION ALL SELECT 4, 'On-time completed jobs', on_time_jobs, 'jobs' FROM job_totals
    UNION ALL SELECT 5, 'Late completed jobs', late_jobs, 'jobs' FROM job_totals
    UNION ALL SELECT 6, 'Cancellation rate', ROUND(100.0 * cancelled_jobs / NULLIF(closed_jobs, 0), 2), '%' FROM job_totals
    UNION ALL SELECT 7, 'On-time completion rate', ROUND(100.0 * on_time_jobs / NULLIF(completed_jobs, 0), 2), '%' FROM job_totals
    UNION ALL SELECT 8, 'Average elapsed turnaround', ROUND(avg_turnaround_hours, 2), 'hours' FROM job_totals
    UNION ALL SELECT 9, 'Completed service lines', completed_service_lines, 'lines' FROM line_totals
    UNION ALL SELECT 10, 'Service units performed', services_performed, 'units' FROM line_totals
    UNION ALL SELECT 11, 'Modelled billed revenue', revenue_inr, 'INR' FROM line_totals
    UNION ALL SELECT 12, 'Estimated direct cost', direct_cost_inr, 'INR' FROM line_totals
    UNION ALL SELECT 13, 'Direct contribution', revenue_inr - direct_cost_inr, 'INR' FROM line_totals
    UNION ALL SELECT 14, 'Direct contribution margin', ROUND(100.0 * (revenue_inr - direct_cost_inr) / NULLIF(revenue_inr, 0), 2), '%' FROM line_totals
    UNION ALL SELECT 15, 'Registered customers', COUNT(*), 'customers' FROM customers
    UNION ALL SELECT 16, 'Active customers with >=1 completed job', active_customers, 'customers' FROM customer_totals
    UNION ALL SELECT 17, 'Repeat customers with >=2 completed jobs', repeat_customers, 'customers' FROM customer_totals
    UNION ALL SELECT 18, 'Repeat-service rate among active customers', ROUND(100.0 * repeat_customers / NULLIF(active_customers, 0), 2), '%' FROM customer_totals
)
SELECT metric, CAST(metric_value AS DECIMAL(20,2)) AS metric_value, unit
FROM baseline
ORDER BY display_order;
