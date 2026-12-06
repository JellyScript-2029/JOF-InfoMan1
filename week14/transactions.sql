
USE petclinic_week14_test;

SELECT id, name, breed FROM pet WHERE id = 4;
SELECT * FROM pet_vaccination WHERE pet_id = 4;

START TRANSACTION;

SELECT id, name, breed FROM pet WHERE id = 4 FOR UPDATE;

INSERT INTO pet_vaccination (administered_date, next_due_date, pet_id, vaccine_id)
VALUES ('2026-12-06', '2027-12-06', 4, 1);
SELECT ROW_COUNT() AS inserted_vaccinations;

UPDATE pet
SET breed = 'Siamese (Vaccinated)'
WHERE id = 4;
SELECT ROW_COUNT() AS updated_pets;

COMMIT;

SELECT id, name, breed FROM pet WHERE id = 4;
SELECT * FROM pet_vaccination WHERE pet_id = 4;
SELECT pet_id, pet_name, vaccines_received, vaccine_history FROM vw_pet_vaccination_report WHERE pet_id = 4;

SELECT id, name, breed FROM pet WHERE id = 3;
SELECT * FROM pet_vaccination WHERE pet_id = 3;

START TRANSACTION;

UPDATE pet SET breed = 'Aspin (Pending Booster)' WHERE id = 3;
SELECT id, name, breed FROM pet WHERE id = 3;

ROLLBACK;

SELECT id, name, breed FROM pet WHERE id = 3;
SELECT * FROM pet_vaccination WHERE pet_id = 3;


SELECT id, name, breed FROM pet WHERE id = 2;
SELECT * FROM pet_vaccination WHERE pet_id = 2;

START TRANSACTION;

UPDATE pet SET breed = 'British Shorthair (Checkup)' WHERE id = 2;
SAVEPOINT after_breed_update;


INSERT INTO pet_vaccination (administered_date, next_due_date, pet_id, vaccine_id)
VALUES ('2026-12-06', '2027-12-06', 2, 2);


SELECT id, name, breed FROM pet WHERE id = 2;
SELECT * FROM pet_vaccination WHERE pet_id = 2;

ROLLBACK TO SAVEPOINT after_breed_update;

SELECT id, name, breed FROM pet WHERE id = 2;
SELECT * FROM pet_vaccination WHERE pet_id = 2;

ROLLBACK;

SELECT id, name, breed FROM pet WHERE id = 2;
SELECT * FROM pet_vaccination WHERE pet_id = 2;