# INFOMAN1 — Week 13 Checkpoint: Deployed Pet Clinic Schema & Live Read Proof

## 1. Environment & Database Metadata
- **Student:** Jhelianne Figuerres
- **DBMS Version:** MySQL `26.7.0` Community Server (`InnoDB`, `utf8mb4_unicode_ci`)
- **Database Name:** `petclinic_capstone`
- **Repository Folder:** `JOF-InfoMan1/week13/` (`main` branch)

## 2. Artifacts Delivered
- `week13/schema.sql` — Authoritative DDL for `pet_owner`, `vaccine`, `pet`, and `pet_vaccination` with primary keys, unique constraints, foreign keys, and `chk_pv_due_date`.
- `week13/seed.sql` — Reproducible parent-first seed dataset (3 owners, 3 vaccines, 4 pets, 4 vaccination records).
- `week13/views.sql` — Stored reporting view `vw_pet_vaccination_report` aggregating per-pet vaccination counts, ordered vaccine history, and latest due dates.
- `week13/evidence/01_schema_inspection.txt` — `SELECT VERSION()`, `SHOW CREATE TABLE` for all 4 tables, and `SHOW CREATE VIEW vw_pet_vaccination_report`.
- `week13/evidence/02_view_live_update.txt` — Before/after `SELECT` proof showing `Luna` (`pet_id = 4`) updating live from `0` to `1` vaccination upon `INSERT` into `pet_vaccination`, followed by cleanup.
- `week13/evidence/03_constraint_rejections.txt` — Disposable database proof of `ERROR 1062` (duplicate `uq_pet_microchip`) and `ERROR 1452` (invalid `fk_pet_owner`).
- `week13/evidence/04_app_read_vs_sql.txt` — Comparison proving `GET /api/pets` in `JOF-WebDev2` returns the exact 4 seeded records stored in `petclinic_capstone.pet`.

## 3. Verification Summary
1. Executed `schema.sql`, `seed.sql`, and `views.sql` cleanly in MySQL `26.7.0`.
2. Confirmed `SHOW CREATE TABLE` and `SHOW CREATE VIEW` preserve every constraint name and relationship.
3. Verified live view recalculation on `vw_pet_vaccination_report` and restored seed state (`4` pets, `AUTO_INCREMENT = 5`).
4. Confirmed `JOF-WebDev2` starts with `spring.jpa.hibernate.ddl-auto=validate` against `petclinic_capstone` and renders all 4 records in the browser UI.