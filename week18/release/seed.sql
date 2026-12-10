

SET NAMES utf8mb4;

INSERT INTO pet_owner (full_name, email, phone_number, address)
VALUES
    ('Clara Santos', 'clara.santos@example.org', '+63-900-111-0001', '14 Maple Street, San Fernando, La Union'),
    ('Marco Reyes', 'marco.reyes@example.org', '+63-900-111-0002', '88 Coral Avenue, Bauang, La Union'),
    ('Hannah Lim', 'hannah.lim@example.org', '+63-900-111-0003', '27 Pine Ridge Road, San Juan, La Union')
ON DUPLICATE KEY UPDATE
    full_name = VALUES(full_name),
    phone_number = VALUES(phone_number),
    address = VALUES(address);

INSERT INTO vaccine (code, name, recommended_interval_days, description)
VALUES
    ('RAB-365', 'Rabies Immunization', 365, 'Annual rabies protection booster'),
    ('DHPP-365', 'Canine DHPP Combo', 365, 'Distemper, hepatitis, parainfluenza, and parvovirus'),
    ('FVRCP-365', 'Feline FVRCP Combo', 365, 'Feline viral rhinotracheitis, calicivirus, and panleukopenia')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    recommended_interval_days = VALUES(recommended_interval_days),
    description = VALUES(description);

INSERT INTO pet (owner_id, name, species, breed, birth_date, microchip_number, vaccination_status)
SELECT o.id, 'Mochi', 'Dog', 'Corgi', '2023-04-12', 'MC-2026-0001', 'UP_TO_DATE'
FROM pet_owner o
WHERE o.email = 'clara.santos@example.org'
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    species = VALUES(species),
    breed = VALUES(breed),
    vaccination_status = VALUES(vaccination_status);

INSERT INTO pet (owner_id, name, species, breed, birth_date, microchip_number, vaccination_status)
SELECT o.id, 'Biscuit', 'Cat', 'Domestic Shorthair', '2024-01-20', 'MC-2026-0002', 'PENDING'
FROM pet_owner o
WHERE o.email = 'clara.santos@example.org'
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    species = VALUES(species),
    breed = VALUES(breed),
    vaccination_status = VALUES(vaccination_status);

INSERT INTO pet (owner_id, name, species, breed, birth_date, microchip_number, vaccination_status)
SELECT o.id, 'Koda', 'Dog', 'Golden Retriever', '2022-08-05', 'MC-2026-0003', 'UP_TO_DATE'
FROM pet_owner o
WHERE o.email = 'marco.reyes@example.org'
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    species = VALUES(species),
    breed = VALUES(breed),
    vaccination_status = VALUES(vaccination_status);

INSERT INTO pet (owner_id, name, species, breed, birth_date, microchip_number, vaccination_status)
SELECT o.id, 'Pip', 'Cat', 'Siamese Mix', '2023-11-11', 'MC-2026-0004', 'OVERDUE'
FROM pet_owner o
WHERE o.email = 'hannah.lim@example.org'
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    species = VALUES(species),
    breed = VALUES(breed),
    vaccination_status = VALUES(vaccination_status);

INSERT INTO pet_vaccination (pet_id, vaccine_id, administered_on, next_due_on, administered_by, notes)
SELECT p.id, v.id, '2026-02-10', '2027-02-10', 'Dr. A. Navarro', 'Initial clinic record'
FROM pet p
JOIN vaccine v ON v.code = 'RAB-365'
WHERE p.microchip_number = 'MC-2026-0001'
  AND NOT EXISTS (
      SELECT 1 FROM pet_vaccination pv
      WHERE pv.pet_id = p.id AND pv.vaccine_id = v.id AND pv.administered_on = '2026-02-10'
  );

INSERT INTO pet_vaccination (pet_id, vaccine_id, administered_on, next_due_on, administered_by, notes)
SELECT p.id, v.id, '2026-03-01', '2027-03-01', 'Dr. A. Navarro', 'Annual booster logged'
FROM pet p
JOIN vaccine v ON v.code = 'DHPP-365'
WHERE p.microchip_number = 'MC-2026-0003'
  AND NOT EXISTS (
      SELECT 1 FROM pet_vaccination pv
      WHERE pv.pet_id = p.id AND pv.vaccine_id = v.id AND pv.administered_on = '2026-03-01'
  );