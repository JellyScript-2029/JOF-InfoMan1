# INFOMAN1 Week 16 (F4) — Database & Integration Test Matrix

**Student:** Jhelianne Figuerres (`JOF-InfoMan1`)  
**Database:** `petclinic_capstone` (MySQL `26.7.0`, `InnoDB`)  
**Linked Application:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/week16`  
**Scope:** 12-Case Database, View, Privilege, Transaction & Query Plan Verification

| Test ID | Requirement / Layer | Preconditions | Input / SQL or API Action | Expected Result | Actual Result | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **DB-01** | Schema & FK Metadata | `petclinic_capstone` initialized via `week13/schema.sql` | Query `information_schema.KEY_COLUMN_USAGE` | 3 FK constraints verified (`fk_pet_owner`, `fk_pv_pet`, `fk_pv_vaccine`) | All 3 FKs present and active | `evidence/01_verification_and_explain.txt` |
| **DB-02** | Duplicate Unique (`uq_pet_microchip`) | Pet with `MC-2025-1002` exists | `INSERT INTO pet` reusing `'MC-2025-1002'` | Rejected with `ERROR 1062 (23000): Duplicate entry` (`409` in API) | `ERROR 1062` returned; 0 rows inserted | `evidence/02_rollback_and_constraints.txt` |
| **DB-03** | Invalid FK (`fk_pet_owner`) | `owner_id = 999999` does not exist | `INSERT INTO pet` with `owner_id = 999999` | Rejected with `ERROR 1452 (23000)` | `ERROR 1452` returned; 0 orphan rows | `evidence/02_rollback_and_constraints.txt` |
| **DB-04** | Delete Restrict (`pet_owner` -> `pet`) | Owner `#1` has linked pets | `DELETE FROM pet_owner WHERE id = 1` | Rejected with `ERROR 1451 (23000)` (`409` in `PetOwnerService.delete`) | `ERROR 1451` returned; owner & pets intact | `evidence/02_rollback_and_constraints.txt` |
| **DB-05** | Atomic Vaccination Commit (API) | Temp unvaccinated pet + `vaccineId = 1` | `POST /api/vaccinations` (`simulateFailureAfterFirstWrite: false`) | `201 Created`; inserts `pet_vaccination` and appends `[Vaccinated]` in `VaccinationService` | Committed cleanly; verified in `Week16SystemVerificationTest` | `JOF-WebDev2` (`tx01`) |
| **DB-06** | Joined Reporting View | `vw_pet_vaccination_report` created (`LEFT JOIN`) | `SELECT * FROM vw_pet_vaccination_report` | Returns all pets including `0`-dose pets (`COUNT(pv.id)`) | Accurate counts & history returned | `week13/evidence/02_view_live_update.txt` |
| **DB-07** | Index & Query Plan (`EXPLAIN`) | Unique index `uk_pet_microchip` & FK index `fk_pet_owner` | Run `EXPLAIN` on microchip lookup & owner-pet join | Optimizer uses `const` (`uk_pet_microchip`) and `ref` (`fk_pet_owner`) | `const` & `ref` index access confirmed | `evidence/01_verification_and_explain.txt` |
| **DB-08** | SQL Explicit Transaction Rollback | Baseline `pet_vaccination` count = `1` | `START TRANSACTION` -> `INSERT INTO pet_vaccination` -> `ROLLBACK` | Post-rollback count matches baseline (`1`) | `count_before (1) == count_after (1)` | `evidence/01_verification_and_explain.txt` |
| **DB-09** | Atomic Post-Write Rollback (API) | Target pet baseline `breed` & vaccination count recorded | `POST /api/vaccinations` (`simulateFailureAfterFirstWrite: true`) | `409 Conflict`; `pet_vaccination` & `pet.breed` match before-state | Rolled back completely; verified in `Week16SystemVerificationTest` | `JOF-WebDev2` (`tx02`) |
| **DB-10** | Least-Privilege App Runtime | Connected as `'petclinic_app'@'localhost'` | `SELECT` vs `EXPLAIN` / `CREATE TABLE` | DML succeeds; DDL/metadata denied (`ERROR 1142` / `1345`) | DML succeeded; DDL denied | `week15/evidence/02_runtime_allowed_and_ddl_denied.txt` |
| **DB-11** | Read-Only Report Account | Connected as `'petclinic_report'@'localhost'` | `SELECT * FROM vw_pet_vaccination_report` vs `SELECT * FROM pet` | View succeeds (`DEFINER` context); base table denied (`ERROR 1142`) | View succeeded; `pet` denied (`1142`) | `week15/evidence/03_report_read_write_denied.txt` |
| **DB-12** | Pagination & Filtering (API) | Multiple pets seeded | `GET /api/pets?page=0&size=2&sort=name,asc` | Deterministic page metadata & sorted slice (`200 OK`) | Returned sorted slice in `Page<PetDTO>` | `JOF-WebDev2` (`PetController`) |
