# INFOMAN1 Week 18 — Relational Design, ACID, Access Control & Recovery

## 1. Data Design, Normalization & Deletion Policy
The `petclinic_capstone` schema (`week18/release/schema.sql`) models four clinic entities in `InnoDB` matching `JOF-WebDev2` (`finals` branch) JPA entities (`spring.jpa.hibernate.ddl-auto=validate`):
* `pet_owner (id PK, full_name, email UNIQUE uq_pet_owner_email)`
* `vaccine (id PK, name UNIQUE uq_vaccine_name, manufacturer)`
* `pet (id PK, microchip_number UNIQUE uq_pet_microchip, name, species, breed, owner_id FK fk_pet_owner)`
* `pet_vaccination (id PK, administered_date, next_due_date, pet_id FK fk_pv_pet, vaccine_id FK fk_pv_vaccine, UNIQUE uk_pet_vaccine(pet_id, vaccine_id), CHECK chk_pv_due_date)`

### Normalization (`3NF`), Functional Dependency & Anomaly Prevention
* **Functional Dependency:** In `pet`, `id -> {microchip_number, name, species, breed, owner_id}`. Separating owner details (`full_name`, `email`) into `pet_owner` ensures `owner_id -> {full_name, email}` does not create a transitive dependency inside `pet`.
* **Prevented Anomaly:** Updating Clarissa Mendoza's email requires editing **one** row in `pet_owner` rather than updating every pet row (preventing update anomalies), and inserting an owner without pets yet does not require dummy pet fields (preventing insertion anomalies).
* **Deletion Policy (`ON DELETE RESTRICT`):** Both `fk_pet_owner` and `fk_pv_pet` use `ON DELETE RESTRICT` (enforced by MySQL `ERROR 1451` and mapped to HTTP `409 Conflict` in `PetOwnerService.delete` and `PetService.delete`), preventing accidental erasure of registered pets or clinical vaccination history. *(Walkthrough timestamp `01:00`.)*

## 2. Joined View / Report Interpretation
`week18/release/views.sql` defines `vw_pet_vaccination_report` (`SQL SECURITY DEFINER`) using `LEFT JOIN` from `pet` to `pet_owner`, `pet_vaccination`, and `vaccine`, grouped by `pet.id` and non-aggregated pet/owner columns.
* **Why `LEFT JOIN` + `COUNT(pv.id)`:** Using `LEFT JOIN` preserves pets with zero vaccinations (`Luna`, `pet_id = 4` in `seed.sql`), and `COUNT(pv.id)` returns `0` rather than `1` (whereas `COUNT(*)` would miscount unmatched rows as `1`).
* **Live Base-Data Reflection:** Exposed in `JOF-WebDev2` via `GET /api/reports/vaccinations`, any committed `INSERT` into `pet_vaccination` or `UPDATE` on `pet` immediately recalculates `vaccines_received`, `vaccine_history`, and `latest_next_due_date` without recreating the view. *(Walkthrough timestamp `03:30`.)*

## 3. ACID Transactions, Savepoints & Concurrency
* **Application Transaction Boundary (`VaccinationService.recordVaccination`):** Annotated with `@Transactional`, the service validates `nextDueDate >= administeredDate`, locks the parent `pet` row (`PetRepository.findByIdForUpdate` -> `SELECT ... FOR UPDATE`), inserts the `pet_vaccination` row (`saveAndFlush`), and updates `pet.breed` with `[Vaccinated]`. If `simulateFailureAfterFirstWrite` triggers a `ConflictException` after the first write, Spring/MySQL rolls back both changes so zero partial rows persist.
* **SQL `SAVEPOINT` vs. Full `ROLLBACK` (`week18/release/verify_release.sql`):** Inside a single `START TRANSACTION`, `SAVEPOINT after_pet_update` marks the position after updating `pet.breed`. `ROLLBACK TO SAVEPOINT after_pet_update` undoes only the subsequent `INSERT INTO pet_vaccination` while keeping the `UPDATE pet` visible inside the transaction; the final `ROLLBACK` undoes everything back to before `START TRANSACTION`.
* **Concurrency Control:** Pessimistic row locking (`SELECT ... FOR UPDATE` on `pet`) serializes concurrent vaccination requests for the same pet, backed by `UNIQUE KEY uk_pet_vaccine (pet_id, vaccine_id)` in InnoDB. *(Walkthrough timestamp `04:45`.)*

## 4. Least Privilege, Recovery & Root-Cause Diagnosis
* **Restricted Identities (`week18/release/access_control.sql`):** `'petclinic_app'@'localhost'` receives only `SELECT, INSERT, UPDATE, DELETE` on `petclinic_capstone.*` (zero DDL), while `'petclinic_report'@'localhost'` receives only `SELECT` on `vw_pet_vaccination_report`. Because the view uses `SQL SECURITY DEFINER`, `petclinic_report` can query the aggregated report while base-table `SELECT`/`INSERT` on `pet` is denied with `ERROR 1142`. `REVOKE SELECT` immediately blocks report access until `GRANT SELECT` restores it.
* **Backup & Separate-Target Restore (`week18/setup.md`, `week18/release/backup.sql`):** Logical backup via `mysqldump --single-transaction --no-tablespaces` is restored into a separate empty database (`petclinic_capstone_restore_check`) without touching the source database, followed by grant provisioning and `verify_release.sql` checks.
* **Root-Cause Schema Alignment Diagnosis:** Earlier `week18/release/schema.sql` introduced mismatched columns (`phone_number`, `address`, `administered_on`) that conflicted with `week13/schema.sql`, `JOF-WebDev2` JPA entities (`administered_date`, `next_due_date`), and caused `ERROR 1054 (42S22): Unknown column 'phone_number' in 'field list'` during verification. Realigning `week18/release/schema.sql`, `seed.sql`, `views.sql`, and `backup.sql` to the canonical `petclinic_capstone` schema eliminated both `ERROR 1054` and Hibernate `ddl-auto=validate` mismatches. *(Walkthrough timestamps `06:00`–`08:15`.)*
