-- DBMS Project 2026 | Group 068_083_113_116
-- EXPANDED EDITION: 20,000 performed-service line items.
-- TorqueCare Auto Services | SQL-only synthetic dataset (MySQL 8.0.46)
-- IMPORTANT: execute only once on the seven EMPTY business tables.
-- First run the empty-table precheck documented in generation_notes.md.
-- This script leaves the transaction open intentionally. Review the final
-- verification grid and Workbench Action Output; COMMIT manually only when
-- all checks pass and no errors occurred. Otherwise ROLLBACK in the same tab.
-- Do not run another script or close the connection before COMMIT/ROLLBACK.

USE torquecare_aftersales;

-- The largest recursive CTE creates 11,111 identifiers.
-- Raise the limit for this connection only; restore it after insertion.
SET @torquecare_previous_cte_depth := @@SESSION.cte_max_recursion_depth;
SET SESSION cte_max_recursion_depth = 15000;

START TRANSACTION;

-- 1. Workshops: fictional locations.
INSERT INTO workshops (workshop_id, workshop_name, city)
VALUES
    (1, 'TorqueCare Delhi', 'Delhi'),
    (2, 'TorqueCare Gurugram', 'Gurugram'),
    (3, 'TorqueCare Noida', 'Noida');

-- 2. Technician roster: twelve technicians per workshop.
INSERT INTO technicians
    (technician_id, workshop_id, technician_name, experience_years)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 36
)
SELECT n,
       FLOOR((n - 1) / 12) + 1,
       CONCAT('Technician ', LPAD(n, 3, '0')),
       1 + MOD(CRC32(CONCAT('experience:', n)), 15)
FROM seq
ORDER BY n;

-- 3. Customers: placeholder names, three cities, registrations before 2026.
INSERT INTO customers (customer_id, customer_name, city, customer_since)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 2000
)
SELECT n,
       CONCAT('Customer ', LPAD(n, 4, '0')),
       ELT(1 + MOD(n - 1, 3), 'Delhi', 'Gurugram', 'Noida'),
       DATE_ADD('2022-01-01',
                INTERVAL MOD(CRC32(CONCAT('customer-since:', n)), 1461) DAY)
FROM seq
ORDER BY n;

-- 4. Vehicles: one for each customer; customers 1-500 get a second.
-- Manufacturer/model/class/fuel combinations are deliberately consistent.
-- Identifiers and ownership histories are entirely fictional.
INSERT INTO vehicles
    (vehicle_id, customer_id, simulated_registration, make, model,
     vehicle_class, fuel_type, manufacture_year)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 2500
),
vehicle_seed AS (
    SELECT n,
           1 + MOD(CRC32(CONCAT('vehicle-model:', n)), 8) AS variant_id,
           2020 + MOD(CRC32(CONCAT('vehicle-year:', n)), 4) AS model_year
    FROM seq
)
SELECT n,
       CASE WHEN n <= 2000 THEN n ELSE n - 2000 END,
       CONCAT('SIM-V-', LPAD(n, 4, '0')),
       ELT(variant_id,
           'Maruti Suzuki', 'Hyundai', 'Honda', 'Hyundai',
           'Tata', 'Tata', 'Mahindra', 'Kia'),
       ELT(variant_id,
           'Swift', 'i20', 'City', 'Verna',
           'Nexon', 'Nexon', 'XUV300', 'Seltos'),
       ELT(variant_id,
           'Hatchback', 'Hatchback', 'Sedan', 'Sedan',
           'SUV', 'SUV', 'SUV', 'SUV'),
       ELT(variant_id,
           'Petrol', 'Petrol', 'Petrol', 'Petrol',
           'Diesel', 'Petrol', 'Diesel', 'Diesel'),
       model_year
FROM vehicle_seed
ORDER BY n;

-- 5. Service catalogue: invented INR prices and estimated direct costs.
-- Basic scheduled maintenance represents a basic inspection/maintenance
-- service, not a package whose other separately listed services are free.
INSERT INTO service_types
    (service_type_id, service_name, service_category,
     standard_price, standard_direct_cost)
VALUES
    (1, 'Basic Scheduled Maintenance', 'Maintenance', 2800.00, 1700.00),
    (2, 'Engine Oil and Filter Replacement', 'Maintenance', 1800.00, 1000.00),
    (3, 'Brake Inspection', 'Inspection', 700.00, 250.00),
    (4, 'Wheel Alignment', 'Maintenance', 1000.00, 400.00),
    (5, 'Tyre Rotation', 'Maintenance', 600.00, 250.00),
    (6, 'AC Servicing', 'Maintenance', 1900.00, 900.00),
    (7, 'Battery Health Check', 'Inspection', 500.00, 180.00),
    (8, 'Diagnostic Scan', 'Diagnostics', 1200.00, 350.00),
    (9, 'Coolant Replacement', 'Maintenance', 1500.00, 700.00),
    (10, 'Minor Suspension Repair', 'Repair', 4200.00, 2600.00);

-- 6. Closed jobs: 11,111 recorded appointments; 10,000 completed, 1,111 cancelled.
-- Every tenth job is cancelled. Branch, technician, dates and duration use
-- distinct stable CRC32 inputs to create reproducible variations.
-- All job timestamps are local business-time simulations, not observations.
INSERT INTO service_jobs
    (job_id, vehicle_id, workshop_id, technician_id,
     booked_at, scheduled_at, promised_at, completed_at, status)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 11111
),
job_seed AS (
    SELECT n AS job_id,
           CASE WHEN n <= 2500 THEN n
                ELSE 1 + MOD(CRC32(CONCAT('job-vehicle:', n)), 1800)
           END AS vehicle_id,
           1 + MOD(CRC32(CONCAT('job-workshop:', n)), 3) AS workshop_id,
           1 + MOD(CRC32(CONCAT('job-technician:', n)), 12) AS local_technician,
           1 + MOD(CRC32(CONCAT('job-booking-days:', n)), 7) AS booking_days,
           TIMESTAMP(
               DATE_ADD('2026-01-08',
                        INTERVAL MOD(CRC32(CONCAT('job-date:', n)), 167) DAY),
               MAKETIME(
                   8 + MOD(CRC32(CONCAT('job-hour:', n)), 5),
                   30 * MOD(CRC32(CONCAT('job-minute:', n)), 2),
                   0
               )
           ) AS scheduled_at,
           1 + MOD(n - 1, 3) AS planned_item_count,
           CASE WHEN MOD(n, 10) = 0 THEN 'Cancelled' ELSE 'Completed' END AS job_status
    FROM seq
),
job_promises AS (
    SELECT job_seed.*,
           120 + 90 * (planned_item_count - 1) AS promised_minutes
    FROM job_seed
),
job_timings AS (
    SELECT job_promises.*,
           CASE
               -- Around three in ten jobs are designed to run late;
               -- actual observed count is determined by the stable hash.
               WHEN MOD(CRC32(CONCAT('job-delay-case:', job_id)), 10) < 3
                   THEN promised_minutes + 30
                        + 15 * MOD(CRC32(CONCAT('job-late:', job_id)), 5)
               ELSE promised_minutes - 30
                    + 15 * MOD(CRC32(CONCAT('job-on-time:', job_id)), 3)
           END AS actual_minutes
    FROM job_promises
)
SELECT job_id,
       vehicle_id,
       workshop_id,
       (workshop_id - 1) * 12 + local_technician,
       DATE_SUB(scheduled_at, INTERVAL booking_days DAY),
       scheduled_at,
       DATE_ADD(scheduled_at, INTERVAL promised_minutes MINUTE),
       CASE WHEN job_status = 'Completed'
            THEN DATE_ADD(scheduled_at, INTERVAL actual_minutes MINUTE)
            ELSE NULL
       END,
       job_status
FROM job_timings
ORDER BY job_id;

-- 7. Performed-service items: one, two or three different services for each
-- completed job; none for cancelled jobs. Copy catalogue amounts to line
-- snapshots; every service has quantity 1. Stable item IDs via ROW_NUMBER.
INSERT INTO service_job_items
    (job_item_id, job_id, service_type_id, quantity,
     unit_selling_price, unit_direct_cost)
WITH item_slots AS (
    SELECT 1 AS item_no UNION ALL SELECT 2 UNION ALL SELECT 3
),
item_seed AS (
    SELECT j.job_id,
           i.item_no,
           1 + MOD(CRC32(CONCAT('job-service:', j.job_id)) + i.item_no - 1, 10)
               AS service_type_id
    FROM service_jobs AS j
    JOIN item_slots AS i ON i.item_no <= 1 + MOD(j.job_id - 1, 3)
    WHERE j.status = 'Completed'
)
SELECT ROW_NUMBER() OVER (ORDER BY x.job_id, x.item_no),
       x.job_id,
       x.service_type_id,
       1,
       st.standard_price,
       st.standard_direct_cost
FROM item_seed AS x
JOIN service_types AS st ON st.service_type_id = x.service_type_id
ORDER BY x.job_id, x.item_no;

-- Restore the original session-only recursion setting.
SET SESSION cte_max_recursion_depth = @torquecare_previous_cte_depth;

-- 8. PRE-COMMIT verification. All status cells must be PASS.
-- This is an actual database query, not a hard-coded output.
WITH counts AS (
    SELECT 1 AS display_order, 'customers' AS metric,
           2000 AS expected, COUNT(*) AS actual FROM customers
    UNION ALL SELECT 2, 'vehicles', 2500, COUNT(*) FROM vehicles
    UNION ALL SELECT 3, 'workshops', 3, COUNT(*) FROM workshops
    UNION ALL SELECT 4, 'technicians', 36, COUNT(*) FROM technicians
    UNION ALL SELECT 5, 'service_types', 10, COUNT(*) FROM service_types
    UNION ALL SELECT 6, 'service_jobs', 11111, COUNT(*) FROM service_jobs
    UNION ALL SELECT 7, 'service_job_items', 20000, COUNT(*) FROM service_job_items
    UNION ALL
    SELECT 8, 'all_business_rows', 35660,
           (SELECT COUNT(*) FROM customers) + (SELECT COUNT(*) FROM vehicles)
           + (SELECT COUNT(*) FROM workshops) + (SELECT COUNT(*) FROM technicians)
           + (SELECT COUNT(*) FROM service_types) + (SELECT COUNT(*) FROM service_jobs)
           + (SELECT COUNT(*) FROM service_job_items)
    UNION ALL SELECT 9, 'completed_jobs', 10000, COUNT(*) FROM service_jobs
        WHERE status = 'Completed'
    UNION ALL SELECT 10, 'cancelled_jobs', 1111, COUNT(*) FROM service_jobs
        WHERE status = 'Cancelled'
    UNION ALL
    SELECT 11, 'cancelled_jobs_with_items', 0, COUNT(DISTINCT j.job_id)
    FROM service_jobs AS j
    JOIN service_job_items AS i ON i.job_id = j.job_id
    WHERE j.status = 'Cancelled'
    UNION ALL
    SELECT 12, 'completed_jobs_with_invalid_item_count', 0, COUNT(*)
    FROM (
        SELECT j.job_id
        FROM service_jobs AS j
        LEFT JOIN service_job_items AS i ON i.job_id = j.job_id
        WHERE j.status = 'Completed'
        GROUP BY j.job_id
        HAVING COUNT(i.job_item_id) NOT BETWEEN 1 AND 3
    ) AS invalid_item_counts
)
SELECT metric, expected, actual,
       CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS result
FROM counts
ORDER BY display_order;

-- AFTER REVIEW, execute COMMIT; separately in the same connection and tab.
-- If ANY statement errored or any verification row failed, execute ROLLBACK;
-- instead. Do not run this whole script again unless all tables are empty.
