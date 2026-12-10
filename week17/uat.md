# INFOMAN1 Week 17 (F5) — Release User Acceptance Testing (UAT)

**Tester:** Jhelianne Figuerres | **Date:** December 9, 2026 | **Environment:** Local MySQL `26.7.0` + Spring Boot (`petclinic_app`)

| UAT ID | Scenario | Expected Outcome | Actual Outcome | Status |
| :--- | :--- | :--- | :--- | :--- |
| **UAT-17-01** | Clean Schema & Seed Create/Read | Fresh `release/schema.sql` + `seed.sql` + `views.sql` load cleanly; `GET /api/pets` & `GET /api/owners` return seeded rows | Schema validated (`ddl-auto=validate`) and seeded records loaded | **PASS** |
| **UAT-17-02** | Update & Validation Rejection | Updating a pet persists in MySQL; blank required fields or duplicate microchip return `400`/`409` | Valid update persisted; invalid inputs rejected cleanly | **PASS** |
| **UAT-17-03** | Deliberate Delete Policy (`409`) | Deleting an owner with registered pets is rejected with `409 Conflict` (`fk_pet_owner`) | Rejected with `409`; owner & pets remained intact | **PASS** |
| **UAT-17-04** | Joined View Report (`vw_pet_vaccination_report`) | View aggregates `vaccines_received` & `vaccine_history` and reflects base-table changes | View output updated live after vaccination insert | **PASS** |
| **UAT-17-05** | Atomic Workflow & Restricted Runtime | `POST /api/vaccinations` commits both writes or rolls back on failure under least-privilege `petclinic_app` | Commit & post-write rollback verified without `root` access | **PASS** |

## Remaining Limitations
* Rehearsed locally on `localhost` rather than a hosted cloud database; remote hosting is not required for INFOMAN1.
* Snapshot `week17/backup_petclinic_capstone.sql` contains 3 pets due to prior manual delete; clean release installs should use `week17/release/seed.sql` (4 pets).
