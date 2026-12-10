-- INFOMAN1 Week 16 Verification Script (Aligned with week13/schema.sql)
-- Execute as administrator (or maintainer) for metadata/EXPLAIN, and petclinic_app for DML rollback checks.

USE petclinic_capstone;

SELECT TABLE_NAME, ENGINE, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'petclinic_capstone'
ORDER BY TABLE_NAME;

SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'petclinic_capstone'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

EXPLAIN
SELECT id, name, species, breed
FROM pet
WHERE microchip_number = 'MC-2025-1002';

EXPLAIN
SELECT o.full_name, p.name, p.species
FROM pet_owner o
JOIN pet p ON p.owner_id = o.id
WHERE o.id = 1;

SELECT * FROM vw_pet_vaccination_report ORDER BY pet_id ASC;

-- Explicit Transaction Rollback Verification (uses existing schema columns only)
SELECT COUNT(*) AS count_before_rollback FROM pet_vaccination;

START TRANSACTION;
INSERT INTO pet_vaccination (pet_id, vaccine_id, administered_date, next_due_date)
VALUES (2, 1, '2026-12-09', '2027-12-09');
SELECT COUNT(*) AS count_inside_tx FROM pet_vaccination;
ROLLBACK;

SELECT COUNT(*) AS count_after_rollback FROM pet_vaccination;
