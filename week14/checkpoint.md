# INFOMAN1 — Week 14 Checkpoint: Two-Resource CRUD & Atomic Workflow (`F2`)

## 1. Repository & Prerequisite Links
- **Student:** Jhelianne Figuerres
- **DBMS:** MySQL `26.7.0` (`InnoDB`, `utf8mb4_unicode_ci`)
- **Prerequisite Scripts (F1):** `week13/schema.sql`, `week13/seed.sql`, `week13/views.sql`
- **Application Repository & Branch:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/week14` (root Spring Boot + Vanilla JS project)

## 2. CRUD & Delete Policy Summary
- **Resource 1 — `PetOwner` (`/api/owners`):** Full `GET` list/detail, `POST` create, `PUT` update, and `DELETE` with referential protection—attempting to delete an owner with existing pets returns `409 Conflict` (`"Cannot delete owner ... because they still have ... registered pet(s)."`), preserving historical pet records.
- **Resource 2 — `Pet` (`/api/pets`):** Full `GET` paginated/filtered list & detail, `POST` create, `PUT` update, and `DELETE` (`204 No Content`), verifying `owner_id` existence and `uq_pet_microchip` uniqueness.
- **Atomic Business Workflow (`/api/vaccinations`):** Locks target `Pet` (`FOR UPDATE`), creates `PetVaccination`, and updates `Pet` status in one `@Transactional` service call.

## 3. Verification & Evidence Matrix
| Case | Operation | Expected Result | Actual Result | Evidence File |
| :--- | :--- | :--- | :--- | :--- |
| T1 | Create & Update `PetOwner` + `Pet` via UI | Persisted in MySQL; reload shows new rows | Verified via `SELECT` on `pet_owner` & `pet` | `evidence/01_crud_persistence.txt` |
| T2 | Delete `PetOwner` with active pets | Rejected with `409 Conflict`; row intact | Returned `409`; owner still in MySQL | `evidence/01_crud_persistence.txt` |
| T3 | Atomic vaccination workflow (commit) | `pet_vaccination` inserted + `pet` updated | Both rows committed together | `evidence/02_workflow_commit.txt` |
| T4 | Post-write failure in `@Transactional` | Full rollback; zero partial writes | Both tables matched before-state | `evidence/03_workflow_rollback.txt` |
| T5 | `ROLLBACK TO SAVEPOINT` vs `ROLLBACK` | Savepoint undoes 2nd write only; full undoes all | Verified intermediate & final rows | `evidence/04_savepoint_vs_rollback.txt` |