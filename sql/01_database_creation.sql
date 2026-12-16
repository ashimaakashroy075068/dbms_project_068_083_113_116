-- DBMS Project 2026 | Group 068_083_113_116
-- Execute in MySQL Workbench against MySQL Server 8.0.46.
-- Non-destructive: does not drop an existing schema.

CREATE DATABASE IF NOT EXISTS torquecare_aftersales
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE torquecare_aftersales;

SELECT VERSION() AS mysql_version,
       DATABASE() AS active_database;

SHOW DATABASES LIKE 'torquecare_aftersales';
