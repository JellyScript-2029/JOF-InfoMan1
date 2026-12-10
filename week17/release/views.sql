-- Joined Reporting View (Matches JOF-WebDev2 GET /api/reports/vaccinations)
-- Execute as the schema maintainer after schema.sql and seed.sql.
-- Note: Created without a hardcoded source-host DEFINER so it stays portable across restore targets;
-- MySQL sets DEFINER to the executing maintainer account with SQL SECURITY DEFINER by default.

SET NAMES utf8mb4;

CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_pet_vaccination_report AS
SELECT p.id AS pet_id,
       p.name AS pet_name,
       p.species,
       p.breed,
       p.microchip_number,
       o.full_name AS owner_name,
       o.email AS owner_email,
       COUNT(pv.id) AS vaccines_received,
       GROUP_CONCAT(v.name ORDER BY pv.administered_date SEPARATOR ', ') AS vaccine_history,
       MAX(pv.next_due_date) AS latest_next_due_date
FROM pet p
LEFT JOIN pet_owner o ON p.owner_id = o.id
LEFT JOIN pet_vaccination pv ON p.id = pv.pet_id
LEFT JOIN vaccine v ON pv.vaccine_id = v.id
GROUP BY p.id, p.name, p.species, p.breed, p.microchip_number, o.full_name, o.email;
