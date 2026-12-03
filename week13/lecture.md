# INFOMAN1 — Week 13 Lecture Notes: Relational Schema Deployment, Views, and Application Read Integration

## 1. Authoritative Relational Schema (`schema.sql`)
- **Database & Engine:** Deployed `petclinic_capstone` on MySQL `26.7.0` using the `InnoDB` storage engine and `utf8mb4` character set (`utf8mb4_unicode_ci`) so foreign keys, row-level locking, and `CHECK` constraints are actively enforced.
- **Core Entities & Keys:**
  - `pet_owner(id, full_name, email)` — Primary key `id` (`BIGINT AUTO_INCREMENT`) and unique business key `uq_pet_owner_email` on `email`.
  - `vaccine(id, name, manufacturer)` — Primary key `id` and unique catalog key `uq_vaccine_name` on `name`.
  - `pet(id, microchip_number, name, species, breed, owner_id)` — Primary key `id`, unique natural identifier `uq_pet_microchip` on `microchip_number`, and foreign key `fk_pet_owner` referencing `pet_owner(id)`.
  - `pet_vaccination(id, administered_date, next_due_date, pet_id, vaccine_id)` — Primary key `id`, composite unique constraint `uk_pet_vaccine (pet_id, vaccine_id)`, foreign keys `fk_pv_pet` and `fk_pv_vaccine`, and `CHECK` constraint `chk_pv_due_date (next_due_date IS NULL OR next_due_date >= administered_date)`.
- **Idempotency & Execution Order:** `schema.sql` drops child tables (`pet_vaccination`, `pet`) before parent tables (`vaccine`, `pet_owner`) and recreates parents before children so repeated executions run cleanly without foreign-key dependency errors.

## 2. Reproducible Seed Data (`seed.sql`)
- `seed.sql` populates `petclinic_capstone` in parent-before-child order: 3 owners (`pet_owner`), 3 vaccines (`vaccine`), 4 registered pets (`Mochi`, `Biscoff`, `Koda`, `Luna` in `pet`), and 4 vaccination events (`pet_vaccination`).
- Keeping `schema.sql` and `seed.sql` separated from application startup ensures the relational database acts as the single source of truth rather than relying on ORM auto-DDL (`ddl-auto=update`) to guess column lengths or omit `CHECK` constraints.

## 3. Stored Reporting View (`views.sql`)
- **View Definition:** `vw_pet_vaccination_report` joins `pet` with `pet_owner`, `pet_vaccination`, and `vaccine` using `LEFT JOIN` so pets with zero vaccinations (`Luna`, `pet_id = 4`) remain visible in clinic reports with `vaccines_received = 0` and `NULL` history/due dates.
- **Live Query Evaluation:** Because MySQL evaluates standard views dynamically against base tables on every `SELECT`, inserting a vaccination record for `Luna` immediately updated `vaccines_received` from `0` to `1` (`Anti-Rabies Core`, `latest_next_due_date = 2026-06-01`) without recreating the view.

## 4. Database-Level Constraint Enforcement
- Testing against a temporary MySQL database confirmed that invalid writes fail directly at the storage layer before bad data can persist:
  - Inserting a duplicate `microchip_number` (`'MC-DUP-01'`) triggered `ERROR 1062 (23000): Duplicate entry 'MC-DUP-01' for key 'pet.uq_pet_microchip'`.
  - Inserting a `pet` referencing a non-existent `owner_id` (`999`) triggered `ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails`.

## 5. End-to-End Application Read Consistency
- Connecting the `JOF-WebDev2` Spring Boot REST API (`GET /api/pets` and `GET /api/pets/{id}`) to `petclinic_capstone` with `spring.jpa.hibernate.ddl-auto=validate` verified that all 4 seeded rows (`Mochi`, `Biscoff`, `Koda`, `Luna`) match SQL query results identically across database, API JSON, and browser UI layers.