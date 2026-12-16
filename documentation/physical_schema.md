# Physical schema design and DDL evidence

Database: `torquecare_aftersales`. Seven business tables use InnoDB with six domain relationship types plus the same-workshop technician allocation constraint. The SQL defines seven foreign-key constraints in total: vehicle-to-customer, technician-to-workshop, job-to-vehicle, job-to-workshop, job-to-technician/workshop, item-to-job and item-to-service-type.

## Physical relational schema

- customers (PK customer_id)
- workshops (PK workshop_id, unique workshop_name)
- vehicles (PK vehicle_id, FK customer_id, unique simulated_registration)
- technicians (PK technician_id, FK workshop_id, unique technician_id + workshop_id)
- service_types (PK service_type_id, unique service_name)
- service_jobs (PK job_id, FK vehicle_id, FK workshop_id, composite FK technician_id + workshop_id)
- service_job_items (PK job_item_id, FK job_id, FK service_type_id, unique job_id + service_type_id)

## Normalization and design decisions

The schema uses separate master tables and atomic attributes (1NF). It resolves the many-to-many job-to-catalogue-service relationship through service_job_items. Descriptive customer, vehicle, workshop, technician and catalogue attributes are not copied into transactional tables, reducing redundancy and update anomalies. Most attributes depend on the corresponding logical key, consistent with the aim of 3NF.

There is a deliberate controlled redundancy: service_jobs stores workshop_id for the booked branch as well as technician_id. Technicians have a single home workshop, and a composite foreign key prevents a job from pointing to a technician at another workshop. This trades strict removal of that functional dependency for an explicit booking branch and a schema-enforced consistency rule. Transaction-level price and cost snapshots are independent historical facts rather than copies that should change with the current catalogue.

The design uses keys and CHECK constraints for structural integrity, while cross-table and conditional row-count rules (such as completed jobs having 1-3 items) are tested by queries. The model does not enforce appointment scheduling capacity or prevent overlapping technician allocations.

## DDL execution order and expected evidence

1. Run `sql/01_database_creation.sql`: active database = torquecare_aftersales; reported server version should be 8.0.46 on the student's installation.
2. Run `sql/02_table_creation.sql` once on the new schema: seven tables, seven foreign-key constraints, all using InnoDB. Inspect SHOW CREATE TABLE service_jobs.
3. Run `sql/04_ddl_operations.sql`: ALTER adds demo_status, two rows before TRUNCATE, zero after, then DROP removes only the dedicated demo table. The final business table count remains seven.
4. Reverse engineer torquecare_aftersales in MySQL Workbench and save/export the EER diagram. This exposes the actual physical tables, keys and foreign-key relationships. The conceptual ERD is retained as the original design evidence.

No simulated business data has been inserted yet. Expected outputs are not evidence of successful execution until the student runs the scripts. Keep actual screenshots in the repository.
