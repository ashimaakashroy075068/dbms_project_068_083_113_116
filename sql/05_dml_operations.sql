-- DBMS Project 2026 | DML execution evidence
-- Run ONLY AFTER 03_simulated_data.sql has been verified and committed.
-- Uses a new, unreferenced fictional demonstration customer (ID 2001).
-- The transaction ends with ROLLBACK; committed business records are not changed.
-- An AUTO_INCREMENT sequence gap may remain; business row counts are unchanged.

USE torquecare_aftersales;

-- Precheck: expected customer count = 2000 and demo customer count = 0.
SELECT COUNT(*) AS customer_count_before,
       SUM(CASE WHEN customer_id = 2001 THEN 1 ELSE 0 END) AS demo_id_in_use
FROM customers;

START TRANSACTION;

-- INSERT a dedicated synthetic demonstration customer.
INSERT INTO customers
    (customer_id, customer_name, city, customer_since)
VALUES
    (2001, 'DML Demo Customer', 'Delhi', '2025-12-31');
SET @demo_inserted_rows := ROW_COUNT();

SELECT customer_id, customer_name, city
FROM customers WHERE customer_id = 2001;

-- UPDATE only the newly inserted demo record (indexed primary-key predicate).
UPDATE customers
SET city = 'Gurugram'
WHERE customer_id = 2001
  AND customer_name = 'DML Demo Customer';
SET @demo_updated_rows := ROW_COUNT();

SELECT customer_id, customer_name, city
FROM customers WHERE customer_id = 2001;

-- DELETE only the demo record, never an original planned customer.
DELETE FROM customers
WHERE customer_id = 2001
  AND customer_name = 'DML Demo Customer';
SET @demo_deleted_rows := ROW_COUNT();

-- Return the original committed data state, including if the demo was interrupted.
ROLLBACK;

-- Actual DML evidence and final verification.
SELECT @demo_inserted_rows AS inserted_rows,
       @demo_updated_rows AS updated_rows,
       @demo_deleted_rows AS deleted_rows,
       (SELECT COUNT(*) FROM customers WHERE customer_id = 2001) AS demo_rows_remaining,
       (SELECT COUNT(*) FROM customers) AS final_customer_count;
