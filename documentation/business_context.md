# Automobile Aftersales Service Management and Business Analytics

## Project information

- Programme: MBA, Section L
- Course: Database Management Systems (DBMS), 2026
- Group ID: 068_083_113_116
- Platform: MySQL (SQL; Workbench for implementation and evidence)
- Repository: https://github.com/ashimaakashroy075068/dbms_project_068_083_113_116

| Member | Roll number |
|---|---|
| Ashim Aakash Roy | 075068 |
| Kartik Sagar | 075083 |
| Yash Soni | 075113 |
| Aanchal Chopra | 075116 |

The group has four members; the student confirmed that four members are permitted.

## Business enterprise

TorqueCare Auto Services is the fictional enterprise for this academic project. It represents a multi-workshop automobile aftersales company with planned locations in Delhi, Gurugram and Noida. The workshops offer routine maintenance, diagnostics, inspections and mechanical servicing for petrol and diesel passenger vehicles.

All customers, vehicles, employees, jobs, prices and costs are simulated. No real customer contact details, registrations, company financial statements or actual service histories are used. The proposed six-month study period is January-June 2026.

## Business process

1. Register a synthetic customer, then register one or more vehicles owned by that customer.
2. Maintain a workshop and technician roster and service catalogue.
3. Book a vehicle service job at a selected workshop; allocate an eligible technician from that workshop.
4. Record the scheduled start and promised completion. The job either completes or is cancelled before service.
5. For completed jobs, record one or more distinct services performed, each with its transaction-level unit selling price and estimated direct cost. Cancelled jobs contain no performed-service items.
6. Record actual completion time when a job completes. Derive revenue, direct contribution, turnaround and on-time indicators from stored transaction fields.
7. Use SQL to analyse workshop results, service demand, customer repeat visits and technician throughput.

## Objectives

- Map entities and business processes to a normalized relational schema.
- Implement primary keys, unique keys, foreign keys, meaningful checks and referential integrity in MySQL.
- Generate a deterministic synthetic dataset using reproducible SQL.
- Demonstrate DDL (CREATE, ALTER, DROP and TRUNCATE), DML (INSERT, UPDATE and DELETE) and DQL.
- Verify data integrity and reconcile query totals before interpreting results.
- Develop actionable but appropriately qualified recommendations for financial, operational, marketing and strategic decisions.

## Scope boundaries

The dataset models completed and cancelled service jobs, not an exhaustive appointment calendar. No live inventory, spare-parts supply chain, payment transactions, taxes, warranties, payroll, capacity scheduling or fixed overhead are included. Completed service line amounts represent simulated billed revenue, not cash receipts. Direct contribution is not net profit. Analysis is a demonstration using assumptions built into the simulated data, not real-world evidence about the named cities or automotive industry.

Refer to the Business Logic Document for generation rules, constraints and target volumes.
