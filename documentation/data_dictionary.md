# Physical Data Dictionary | TorqueCare Auto Services

Database: `torquecare_aftersales`  
Platform: MySQL 8.0.46; InnoDB; utf8mb4.  
Source: planned synthetic dataset, not external business records. Monetary values use INR.

All ID columns are INT UNSIGNED. Primary-key IDs are AUTO_INCREMENT; reproducible simulation scripts may specify stable explicit IDs. All columns are NOT NULL except `service_jobs.completed_at`, which is NULL for cancelled jobs only.

## customers

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| customer_id | INT UNSIGNED | PK | Customer identifier |
| customer_name | VARCHAR(80) | Nonempty | Synthetic customer display name |
| city | VARCHAR(40) | Delhi, Gurugram, Noida | Customer's recorded city |
| customer_since | DATE | Required; before or on the booking date | Customer registration date |

## workshops

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| workshop_id | INT UNSIGNED | PK | Workshop identity |
| workshop_name | VARCHAR(80) | UNIQUE; nonempty | Fictional workshop name |
| city | VARCHAR(40) | Delhi, Gurugram, Noida | Workshop location |

## vehicles

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| vehicle_id | INT UNSIGNED | PK | Vehicle identifier |
| customer_id | INT UNSIGNED | FK -> customers | Current owner |
| simulated_registration | VARCHAR(24) | UNIQUE; nonempty | Synthetic identifier, not a real vehicle registration |
| make | VARCHAR(40) | Nonempty | Manufacturer |
| model | VARCHAR(60) | Nonempty | Vehicle model |
| vehicle_class | VARCHAR(12) | Hatchback, Sedan, SUV | Vehicle segment |
| fuel_type | VARCHAR(10) | Petrol, Diesel | Modelled fuel types |
| manufacture_year | SMALLINT UNSIGNED | 2012-2026 | Year of manufacture |

## technicians

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| technician_id | INT UNSIGNED | PK | Technician identifier |
| workshop_id | INT UNSIGNED | FK -> workshops | Assigned home workshop |
| technician_name | VARCHAR(80) | Nonempty | Synthetic technician name |
| experience_years | TINYINT UNSIGNED | 0-40 | Experience in completed years |

The pair (technician_id, workshop_id) is additionally unique to serve as a referenced composite key.

## service_types

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| service_type_id | INT UNSIGNED | PK | Catalogue service identifier |
| service_name | VARCHAR(100) | UNIQUE; nonempty | Service name |
| service_category | VARCHAR(30) | Maintenance, Inspection, Diagnostics, Repair | Business grouping |
| standard_price | DECIMAL(10,2) | >=0 INR | Standard unit selling price |
| standard_direct_cost | DECIMAL(10,2) | 0 to standard_price INR | Estimated standard unit direct cost |

## service_jobs

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| job_id | INT UNSIGNED | PK | One service appointment / job |
| vehicle_id | INT UNSIGNED | FK -> vehicles | Vehicle being serviced |
| workshop_id | INT UNSIGNED | FK -> workshops | Selected workshop |
| technician_id | INT UNSIGNED | Composite FK with workshop_id -> technicians | Assigned technician, including planned assignments for cancellations |
| booked_at | DATETIME | Required; <= scheduled_at | Booking timestamp |
| scheduled_at | DATETIME | Required; <= promised_at | Scheduled service start |
| promised_at | DATETIME | Required | Promised completion timestamp |
| completed_at | DATETIME | NULL only if Cancelled; >= scheduled_at when Completed | Actual recorded completion |
| status | VARCHAR(12) | Completed, Cancelled | Closed job outcome |

The timestamps represent modelled local business time, not timezone-aware measurements. Simulation scope is January-June 2026. Booked dates must not precede the customer's registration date; this cross-table rule is verified by SQL rather than a CHECK.

## service_job_items

| Field | MySQL type | Key / domain | Meaning |
|---|---|---|---|
| job_item_id | INT UNSIGNED | PK | Performed-service line identifier |
| job_id | INT UNSIGNED | FK -> service_jobs | Parent completed job |
| service_type_id | INT UNSIGNED | FK -> service_types | Performed service |
| quantity | SMALLINT UNSIGNED | >0; planned simulation uses 1 | Units of service |
| unit_selling_price | DECIMAL(10,2) | >=0 INR | Transaction-level price per service unit |
| unit_direct_cost | DECIMAL(10,2) | 0 to unit_selling_price INR | Transaction-level direct cost per unit |

A unique (job_id, service_type_id) prevents duplicate service types in one job. Values are price/cost snapshots, so a later catalogue change would not rewrite historical line amounts. Line total, margin and elapsed duration are calculated in queries, not redundantly stored. The 1-3 item rule for completed jobs and zero-item rule for cancellations will be validated after insertion.
