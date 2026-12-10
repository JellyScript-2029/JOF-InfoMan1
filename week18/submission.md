# INFOMAN1 Week 18 — Final Examination Submission

## Identity & Release Location
* **Student / Contributor:** Jhelianne Figuerres (Solo submission)
* **Course:** Information Management 1 (INFOMAN1) — Final Examination (Outcomes CO1–CO3)
* **Database & System:** `petclinic_capstone` (MySQL `8.0.16+` / `26.7.0`, `InnoDB`, `utf8mb4`) integrated with the Pet Clinic Tracker application
* **Repository URL:** `https://github.com/JellyScript-2029/JOF-InfoMan1`
* **Week 18 Folder URL:** `https://github.com/JellyScript-2029/JOF-InfoMan1/tree/main/week18`
* **Application Repository & Branch:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals` (cross-referenced rather than duplicated)

## Unlisted Walkthrough Video & Timestamp Index
* **YouTube Unlisted URL:** `<YOUTUBE_UNLISTED_URL>` *(Replace with unlisted URL after recording final verified release and testing signed-out playback; no credentials or secrets shown)*
* **Timestamp Index:**
  * `00:00` — 1. Identity and release (student, project, requirements, repository/folder, `JOF-WebDev2` `finals` branch)
  * `01:00` — 2. Data design (ERD, PK/FK cardinalities, constraints, functional dependency/3NF normalization, deletion policy)
  * `02:15` — 3. Running application (CRUD on two principal resources, persistence check, invalid/duplicate rejection, delete-policy behavior)
  * `03:30` — 4. Report and view (`vw_pet_vaccination_report` definition, execution with sample rows, reflecting base-data updates)
  * `04:45` — 5. Transactions & savepoints (successful multi-record workflow, failed post-write rollback with zero partial changes, concurrency, SQL `SAVEPOINT` partial vs. full rollback)
  * `06:00` — 6. Access control (`petclinic_app` allowed DML & denied DDL in disposable environment, `petclinic_report` read-only view & denied base-table write, revoke/restore proof)
  * `07:15` — 7. Verification and recovery (positive/negative tests, fixed schema-alignment defect, restore-target verification & working app connection, known limitations)
  * `08:15` — 8. Individual technical explanation (design, transaction path, access control, bug diagnosis)

## Week 18 Package Contents
* `week18/lecture.md` — Relational design, normalization, view interpretation, ACID/savepoints, privileges, recovery, and diagnosis
* `week18/release/` — Final compatible `schema.sql`, `seed.sql`, `views.sql`, sanitized `access_control.sql`, `application-example.properties`, portable sanitized `backup.sql`, and `verify_release.sql`
* `week18/setup.md` — Clean installation, startup, smoke-test, and separate-target restore instructions
* `week18/test_matrix.md` and `week18/evidence/` — Final test matrix and verification outputs
* `week18/readiness.md` — Separate Ongoing Assessment 6 release-readiness audit

## Known Limitations
* Tested locally against MySQL `8+` / `26.7.0` (`InnoDB`) using fictional `.test` sample records; public cloud MySQL hosting is out of scope.
* No passwords, secrets, or real personal records are included anywhere in `week18/`.
