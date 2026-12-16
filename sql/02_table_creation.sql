-- DBMS Project 2026 | TorqueCare Auto Services (fictional)
-- Physical schema: create the seven business tables in dependency order.
-- Execute once on the newly created, empty torquecare_aftersales database.
-- No DROP or TRUNCATE of business data is performed by this script.

USE torquecare_aftersales;

-- 1. Customer master
CREATE TABLE customers (
    customer_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_name VARCHAR(80) NOT NULL,
    city VARCHAR(40) NOT NULL,
    customer_since DATE NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT chk_customers_name CHECK (TRIM(customer_name) <> ''),
    CONSTRAINT chk_customers_city
        CHECK (city IN ('Delhi', 'Gurugram', 'Noida'))
) ENGINE=InnoDB;

-- 2. Workshop master
CREATE TABLE workshops (
    workshop_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    workshop_name VARCHAR(80) NOT NULL,
    city VARCHAR(40) NOT NULL,
    PRIMARY KEY (workshop_id),
    CONSTRAINT uq_workshops_name UNIQUE (workshop_name),
    CONSTRAINT chk_workshops_name CHECK (TRIM(workshop_name) <> ''),
    CONSTRAINT chk_workshops_city
        CHECK (city IN ('Delhi', 'Gurugram', 'Noida'))
) ENGINE=InnoDB;

-- 3. Vehicle master
CREATE TABLE vehicles (
    vehicle_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    customer_id INT UNSIGNED NOT NULL,
    simulated_registration VARCHAR(24) NOT NULL,
    make VARCHAR(40) NOT NULL,
    model VARCHAR(60) NOT NULL,
    vehicle_class VARCHAR(12) NOT NULL,
    fuel_type VARCHAR(10) NOT NULL,
    manufacture_year SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (vehicle_id),
    CONSTRAINT uq_vehicles_registration UNIQUE (simulated_registration),
    INDEX idx_vehicles_customer (customer_id),
    CONSTRAINT fk_vehicles_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_vehicles_registration
        CHECK (TRIM(simulated_registration) <> ''),
    CONSTRAINT chk_vehicles_make_model
        CHECK (TRIM(make) <> '' AND TRIM(model) <> ''),
    CONSTRAINT chk_vehicles_class
        CHECK (vehicle_class IN ('Hatchback', 'Sedan', 'SUV')),
    CONSTRAINT chk_vehicles_fuel
        CHECK (fuel_type IN ('Petrol', 'Diesel')),
    CONSTRAINT chk_vehicles_year
        CHECK (manufacture_year BETWEEN 2012 AND 2026)
) ENGINE=InnoDB;

-- 4. Technician master
CREATE TABLE technicians (
    technician_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    workshop_id INT UNSIGNED NOT NULL,
    technician_name VARCHAR(80) NOT NULL,
    experience_years TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (technician_id),
    -- Supports the composite foreign key that enforces same-workshop assignment.
    CONSTRAINT uq_technicians_id_workshop UNIQUE (technician_id, workshop_id),
    INDEX idx_technicians_workshop (workshop_id),
    CONSTRAINT fk_technicians_workshop FOREIGN KEY (workshop_id)
        REFERENCES workshops (workshop_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_technicians_name CHECK (TRIM(technician_name) <> ''),
    CONSTRAINT chk_technicians_experience CHECK (experience_years <= 40)
) ENGINE=InnoDB;

-- 5. Service catalogue
CREATE TABLE service_types (
    service_type_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    service_name VARCHAR(100) NOT NULL,
    service_category VARCHAR(30) NOT NULL,
    standard_price DECIMAL(10,2) NOT NULL,
    standard_direct_cost DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (service_type_id),
    CONSTRAINT uq_service_types_name UNIQUE (service_name),
    CONSTRAINT chk_service_types_name CHECK (TRIM(service_name) <> ''),
    CONSTRAINT chk_service_types_category
        CHECK (service_category IN ('Maintenance', 'Inspection', 'Diagnostics', 'Repair')),
    CONSTRAINT chk_service_types_amounts
        CHECK (standard_price >= 0 AND standard_direct_cost >= 0
           AND standard_direct_cost <= standard_price)
) ENGINE=InnoDB;

-- 6. Closed service jobs
CREATE TABLE service_jobs (
    job_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    vehicle_id INT UNSIGNED NOT NULL,
    workshop_id INT UNSIGNED NOT NULL,
    technician_id INT UNSIGNED NOT NULL,
    booked_at DATETIME NOT NULL,
    scheduled_at DATETIME NOT NULL,
    promised_at DATETIME NOT NULL,
    completed_at DATETIME NULL,
    status VARCHAR(12) NOT NULL,
    PRIMARY KEY (job_id),
    INDEX idx_jobs_vehicle (vehicle_id),
    INDEX idx_jobs_workshop_status (workshop_id, status, scheduled_at),
    INDEX idx_jobs_technician_workshop (technician_id, workshop_id),
    CONSTRAINT fk_jobs_vehicle FOREIGN KEY (vehicle_id)
        REFERENCES vehicles (vehicle_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_jobs_workshop FOREIGN KEY (workshop_id)
        REFERENCES workshops (workshop_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_jobs_technician_workshop
        FOREIGN KEY (technician_id, workshop_id)
        REFERENCES technicians (technician_id, workshop_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_jobs_status CHECK (status IN ('Completed', 'Cancelled')),
    CONSTRAINT chk_jobs_schedule
        CHECK (booked_at <= scheduled_at AND scheduled_at <= promised_at),
    CONSTRAINT chk_jobs_completion
        CHECK (
            (status = 'Completed' AND completed_at IS NOT NULL
             AND completed_at >= scheduled_at)
            OR
            (status = 'Cancelled' AND completed_at IS NULL)
        )
) ENGINE=InnoDB;

-- 7. Performed-service line items
CREATE TABLE service_job_items (
    job_item_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    job_id INT UNSIGNED NOT NULL,
    service_type_id INT UNSIGNED NOT NULL,
    quantity SMALLINT UNSIGNED NOT NULL,
    unit_selling_price DECIMAL(10,2) NOT NULL,
    unit_direct_cost DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (job_item_id),
    CONSTRAINT uq_items_job_service UNIQUE (job_id, service_type_id),
    INDEX idx_items_service_type (service_type_id),
    CONSTRAINT fk_items_job FOREIGN KEY (job_id)
        REFERENCES service_jobs (job_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_items_service_type FOREIGN KEY (service_type_id)
        REFERENCES service_types (service_type_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_items_amounts
        CHECK (unit_selling_price >= 0 AND unit_direct_cost >= 0
           AND unit_direct_cost <= unit_selling_price)
) ENGINE=InnoDB;

-- Schema verification: these are structural checks, not simulated data counts.
SHOW TABLES;

SELECT COUNT(*) AS business_table_count
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE';

SELECT TABLE_NAME AS table_name, ENGINE AS storage_engine
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- FK count counts constraints (not columns); composite technician/workshop
-- foreign key counts as ONE constraint.
SELECT COUNT(*) AS foreign_key_count
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE();

-- Inspect the physical schema including the composite FK and CHECK constraints.
SHOW CREATE TABLE service_jobs;
