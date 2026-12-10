-- Deterministic Fictional Seed Dataset (Parent-Before-Child Order)
-- Execute after release/schema.sql inside the selected target database.

SET NAMES utf8mb4;

INSERT INTO pet_owner (id, full_name, email) VALUES
(1, 'Clarissa Mendoza', 'clarissa.mendoza@example.test'),
(2, 'Rafael Bautista', 'rafael.bautista@example.test'),
(3, 'Bianca Soriano', 'bianca.soriano@example.test');

INSERT INTO vaccine (id, name, manufacturer) VALUES
(1, 'Anti-Rabies Core', 'Zoetis Animal Health'),
(2, '5-in-1 DHPPi', 'Boehringer Ingelheim'),
(3, 'FVRCP Feline Core', 'Elanco Vet');

INSERT INTO pet (id, microchip_number, name, species, breed, owner_id) VALUES
(1, 'MC-2025-1001', 'Mochi', 'Dog', 'Shih Tzu', 1),
(2, 'MC-2025-1002', 'Biscoff', 'Cat', 'British Shorthair', 1),
(3, 'MC-2025-1003', 'Koda', 'Dog', 'Aspin', 2),
(4, 'MC-2025-1004', 'Luna', 'Cat', 'Siamese', 3);

INSERT INTO pet_vaccination (id, administered_date, next_due_date, pet_id, vaccine_id) VALUES
(1, '2025-02-10', '2026-02-10', 1, 1),
(2, '2025-03-15', '2026-03-15', 1, 2),
(3, '2025-04-01', '2026-04-01', 2, 3),
(4, '2025-05-20', '2026-05-20', 3, 1);
