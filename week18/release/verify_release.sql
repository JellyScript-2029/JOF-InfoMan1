-- Week 18 Verification Script (Run against a disposable or restore-check database, e.g. petclinic_capstone_restore_check)
-- Matches week18/release/schema.sql columns exactly.

SELECT VERSION() AS mysql_version;

-- 1. Table & Constraint Metadata
SELECT TABLE_NAME, ENGINE, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME;

SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- 2. Restored Row Counts & Joined View Report
SELECT 'pet_owner' AS table_name, COUNT(*) AS row_count FROM pet_owner
UNION ALL SELECT 'vaccine', COUNT(*) FROM vaccine
UNION ALL SELECT 'pet', COUNT(*) FROM pet
UNION ALL SELECT 'pet_vaccination', COUNT(*) FROM pet_vaccination;

SELECT * FROM vw_pet_vaccination_report ORDER BY pet_id ASC;

-- 3. EXPLAIN Query Plan Check (run as maintainer with metadata privilege)
EXPLAIN
SELECT p.id, p.name, p.species, p.breed, p.microchip_number, o.full_name AS owner_name
FROM pet p
JOIN pet_owner o ON p.owner_id = o.id
WHERE p.species = 'Dog'
ORDER BY p.name ASC;

-- 4. Transaction & Savepoint Partial vs Full Rollback Proof (leaves seeded baseline untouched)
SELECT id, name, breed FROM pet WHERE id = 4;
SELECT COUNT(*) AS vaccinations_before FROM pet_vaccination WHERE pet_id = 4;

START TRANSACTION;
SELECT id, name, breed FROM pet WHERE id = 4 FOR UPDATE;
UPDATE pet SET breed = 'Siamese (Savepoint Check)' WHERE id = 4;
SAVEPOINT after_pet_update;
INSERT INTO pet_vaccination (administered_date, next_due_date, pet_id, vaccine_id)
VALUES ('2026-12-10', '2027-12-10', 4, 1);
SELECT COUNT(*) AS vaccinations_after_second_write FROM pet_vaccination WHERE pet_id = 4;

ROLLBACK TO SAVEPOINT after_pet_update;
SELECT id, name, breed FROM pet WHERE id = 4;
SELECT COUNT(*) AS vaccinations_after_savepoint_rollback FROM pet_vaccination WHERE pet_id = 4;

ROLLBACK;
SELECT id, name, breed FROM pet WHERE id = 4;
SELECT COUNT(*) AS vaccinations_after_full_rollback FROM pet_vaccination WHERE pet_id = 4;
