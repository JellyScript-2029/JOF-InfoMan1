
SET NAMES utf8mb4;

CREATE OR REPLACE VIEW v_pet_vaccination_summary AS
SELECT
    p.id AS pet_id,
    p.name AS pet_name,
    p.species,
    p.breed,
    p.microchip_number,
    p.vaccination_status,
    po.id AS owner_id,
    po.full_name AS owner_name,
    po.email AS owner_email,
    COUNT(pv.id) AS total_vaccinations,
    MAX(pv.administered_on) AS last_administered_on,
    MIN(pv.next_due_on) AS earliest_next_due_on
FROM pet p
INNER JOIN pet_owner po ON po.id = p.owner_id
LEFT JOIN pet_vaccination pv ON pv.pet_id = p.id
GROUP BY
    p.id,
    p.name,
    p.species,
    p.breed,
    p.microchip_number,
    p.vaccination_status,
    po.id,
    po.full_name,
    po.email;

CREATE OR REPLACE VIEW v_owner_pet_overview AS
SELECT
    po.id AS owner_id,
    po.full_name AS owner_name,
    po.email AS owner_email,
    COUNT(DISTINCT p.id) AS total_pets,
    COUNT(pv.id) AS total_vaccination_records
FROM pet_owner po
LEFT JOIN pet p ON p.owner_id = po.id
LEFT JOIN pet_vaccination pv ON pv.pet_id = p.id
GROUP BY
    po.id,
    po.full_name,
    po.email;