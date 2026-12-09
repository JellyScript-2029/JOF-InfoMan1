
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

SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'petclinic_capstone'
ORDER BY TRIGGER_NAME;

EXPLAIN
SELECT p.id, p.name, p.species, p.breed, p.microchip_number, o.full_name AS owner_name
FROM pet p
JOIN pet_owner o ON p.owner_id = o.id
WHERE p.species = 'Dog'
ORDER BY p.name ASC;

EXPLAIN
SELECT pv.id, p.name AS pet_name, v.name AS vaccine_name, pv.administered_date, pv.next_due_date
FROM pet_vaccination pv
JOIN pet p ON pv.pet_id = p.id
JOIN vaccine v ON pv.vaccine_id = v.id
WHERE pv.pet_id = 1
ORDER BY pv.administered_date DESC;

EXPLAIN
SELECT * FROM vw_pet_vaccination_report WHERE species = 'Cat';

SELECT COUNT(*) AS count_before_rollback FROM pet_vaccination;

START TRANSACTION;
INSERT INTO pet_vaccination (pet_id, vaccine_id, administered_date, next_due_date, veterinarian_name, notes)
VALUES (1, 2, '2026-12-09', '2027-12-09', 'Dr. Santos', 'Rollback verification row');
SELECT COUNT(*) AS count_inside_tx FROM pet_vaccination;
ROLLBACK;

SELECT COUNT(*) AS count_after_rollback FROM pet_vaccination;
