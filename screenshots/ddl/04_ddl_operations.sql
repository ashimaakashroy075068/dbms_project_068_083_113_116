-- DBMS Project 2026 | Safe demonstration of DDL operations.
-- Work only on a dedicated disposable table in torquecare_aftersales.
-- Execute once after 01 and 02, before data insertion. If the demo table
-- already exists, stop and inspect it rather than running later steps blindly.
USE torquecare_aftersales;

-- CREATE a disposable table (not a business entity).
CREATE TABLE ddl_demo_068_083_113_116 (
    demo_id INT UNSIGNED NOT NULL PRIMARY KEY,
    demo_label VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- ALTER adds a column and a default.
ALTER TABLE ddl_demo_068_083_113_116
    ADD COLUMN demo_status VARCHAR(12) NOT NULL DEFAULT 'Pending';

SHOW COLUMNS FROM ddl_demo_068_083_113_116;

-- Two disposable rows, inserted solely to demonstrate TRUNCATE.
INSERT INTO ddl_demo_068_083_113_116 (demo_id, demo_label)
VALUES (1, 'DDL demonstration A'), (2, 'DDL demonstration B');

SELECT COUNT(*) AS rows_before_truncate
FROM ddl_demo_068_083_113_116;

-- TRUNCATE demo rows only. This DDL operation is not rollback-based.
TRUNCATE TABLE ddl_demo_068_083_113_116;

SELECT COUNT(*) AS rows_after_truncate
FROM ddl_demo_068_083_113_116;

-- DROP only the now-empty disposable table.
DROP TABLE ddl_demo_068_083_113_116;

SHOW TABLES LIKE 'ddl_demo_068_083_113_116';

-- Confirm the seven business tables remain.
SHOW TABLES;

SELECT COUNT(*) AS final_business_table_count
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE';
