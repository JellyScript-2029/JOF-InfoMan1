# INFOMAN1 Week 16 (F4) — Database & Integration Test Matrix

**Student:** Jhelianne Figuerres (`JOF-InfoMan1`)  
**Database:** `petclinic_capstone` (MySQL 26.7.0)  
**Scope:** 12-Case End-to-End Database, Trigger, View, Privilege, Transaction & Query Plan Verification

| Test ID | Layer / Feature | Preconditions | Input / SQL or API Action | Expected Result | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **DB-01** | Schema & FK Metadata | `petclinic_capstone` migrated | Query `information_schema.KEY_COLUMN_USAGE` | 3 FK constraints verified (`pet.owner_id`, `pet_vaccination.pet_id`, `pet_vaccination.vaccine_id`) | All 3 FKs present and active | **PASS** |
| **DB-02** | Unique Constraint (`microchip_number`) | Pet with `MC-2025-1001` exists | `INSERT INTO pet` with duplicate `MC-2025-1001` | Rejected with `ERROR 1062 (23000): Duplicate entry` (HTTP `409` in API) | `ERROR 1062` returned; no row inserted | **PASS** |
| **DB-03** | Foreign Key Referential Integrity | `owner_id = 99999` does not exist | `INSERT INTO pet` referencing `owner_id = 99999` | Rejected with `ERROR 1452 (23000): Cannot add or update a child row` | `ERROR 1452` returned; no orphan row | **PASS** |
| **DB-04** | Cascade Delete (`pet_owner` -> `pet`) | Owner with linked pets exists | Delete temporary owner via `DELETE FROM pet_owner` | Linked child `pet` and `pet_vaccination` rows cascade cleanly | All child rows removed without orphan records | **PASS** |
| **DB-05** | After-Insert Vaccination Trigger | Unvaccinated pet exists | Insert valid row into `pet_vaccination` | Trigger appends `[Vaccinated]` marker once to `pet.breed` | `[Vaccinated]` appended idempotently | **PASS** |
| **DB-06** | Reporting View Aggregation | `vw_pet_vaccination_report` created | `SELECT * FROM vw_pet_vaccination_report` | Aggregated pet, owner, `vaccines_received`, `vaccine_history`, `latest_next_due_date` | Accurate counts and concatenated history returned | **PASS** |
| **DB-07** | Index & Query Plan (`EXPLAIN`) | Indexes on `species`, `owner_id`, `pet_id` | Run `EXPLAIN` on filtered pet & vaccination queries | Optimizer uses index/ref lookups rather than unindexed full scans | `ref` / `eq_ref` index access confirmed | **PASS** |
| **DB-08** | Explicit Transaction Rollback | `pet_vaccination` baseline count known | `START TRANSACTION` -> `INSERT` -> `ROLLBACK` | Row count returns to exact pre-transaction baseline | Count matched before and after `ROLLBACK` | **PASS** |
| **DB-09** | Atomic Multi-Step Rollback (API) | Invalid `vaccineId = 99999` | `POST /api/pets/{id}/vaccinations` with invalid `vaccineId` | Service throws `404`, rolls back transaction; `pet.breed` unchanged | `404 Not Found` returned; zero partial writes | **PASS** |
| **DB-10** | Least-Privilege App Runtime | Connected as `petclinic_app` | Execute `SELECT/INSERT/UPDATE/DELETE` vs `CREATE TABLE` | DML succeeds; DDL fails with `ERROR 1142` | DML succeeded; `CREATE TABLE` denied (`1142`) | **PASS** |
| **DB-11** | Read-Only Report Account | Connected as `petclinic_report` | `SELECT` from view vs `SELECT` from base table `pet` | View read succeeds (`DEFINER` context); base table fails (`ERROR 1142`) | View returned 4 rows; `pet` denied (`1142`) | **PASS** |
| **DB-12** | Pagination & Deterministic Ordering | 4+ pets in `pet` table | `GET /api/pets?page=0&size=2&sort=name,asc` | Deterministic page metadata (`totalElements`, `totalPages`, sorted slice) | Sorted 2-item page returned with exact metadata | **PASS** |