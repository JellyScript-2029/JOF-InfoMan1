# INFOMAN1 — Week 13 Checkpoint: Deployed Pet Clinic Schema & Live Read Proof

## 1. Environment & Database Metadata
- **Student:** Jhelianne Figuerres
- **DBMS Version:** MySQL `26.7.0` Community Server (`InnoDB`, `utf8mb4_unicode_ci`)
- **Database Name:** `petclinic_capstone`
- **INFOMAN1 Folder:** `https://github.com/JellyScript-2029/JOF-InfoMan1/tree/main/week13`
- **Linked WEBDEV2 Application:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/week13` (root Spring Boot + Vanilla JS application)

## 2. Execution Order & Configuration Variables
1. Create database: `CREATE DATABASE IF NOT EXISTS petclinic_capstone CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
2. `week13/schema.sql` — Creates `pet_owner`, `vaccine`, `pet`, `pet_vaccination` in parent-before-child order.
3. `week13/seed.sql` — Inserts fictional deterministic records (3 owners, 3 vaccines, 4 pets, 4 vaccinations).
4. `week13/views.sql` — Creates `vw_pet_vaccination_report`.
- **Environment Variable Names (values omitted):** `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`

## 3. Requirement → Feature/File → Evidence Table
| Requirement | Feature / File | Evidence / Verification |
| :--- | :--- | :--- |
| **REQ-01** Reproducible 3+ table schema with constraints | `week13/schema.sql` | 4 InnoDB tables (`pet_owner`, `vaccine`, `pet`, `pet_vaccination`) with PKs, UNIQUEs, FKs, and `chk_pv_due_date` |
| **REQ-02** Deterministic parent-first seed | `week13/seed.sql` | 3 owners, 3 vaccines, 4 pets, 4 vaccinations |
| **REQ-03** Useful joined SQL view | `week13/views.sql` | `vw_pet_vaccination_report` (`LEFT JOIN` + `COUNT(pv.id)` + `GROUP_CONCAT`) |
| **REQ-04** Application reads MySQL rows | `JOF-WebDev2` (`week13`) `PetController`, `app.js` | `week13/evidence/03_api_read_vs_sql.txt`, `04_app_read_vs_sql.txt`, `01_browser_list_detail.png`, `02_empty_and_error_states.png` |

## 4. Known Issues & Change Log
- **Known Note:** `JOF-WebDev2` `week13` `application.properties` used `ddl-auto=none` and `${DB_USERNAME:root}` fallback; Week 15 transitions runtime to least-privilege `petclinic_app` and `ddl-auto=validate`.
- **Change Log:** Created `schema.sql`, `seed.sql`, `views.sql`, and verified browser/API read parity against MySQL `petclinic_capstone.pet`.
