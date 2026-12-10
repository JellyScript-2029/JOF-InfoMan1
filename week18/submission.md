# INFOMAN1 Week 18 — Final Examination Submission

## Identity & Release Location
* **Student / Contributor:** Jhelianne Figuerres (Solo submission)
* **Course:** Information Management 1 (INFOMAN1) — Final Examination (Outcomes CO1–CO3)
* **Database & System:** `petclinic_capstone` (MySQL `8+`, `InnoDB`, `utf8mb4`) integrated with the Pet Clinic Tracker application
* **Repository URL:** `https://github.com/JellyScript-2029/JOF-InfoMan1`
* **Week 18 Folder URL:** `https://github.com/JellyScript-2029/JOF-InfoMan1/tree/main/week18`
* **Application Repository & Branch:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals` (cross-referenced rather than duplicated)

## Unlisted Walkthrough Video & Timestamp Index
* **YouTube Unlisted URL:** `<YOUTUBE_UNLISTED_URL>` (verified in a signed-out/incognito window; no passwords or secrets exposed)
* **Timestamp Index:**
  * `00:00` — 1. Identity and release (student, project, requirements, repository/folder, `JOF-WebDev2` `finals` branch)
  * `01:00` — 2. Data design (ERD, PK/FK cardinalities, constraints, functional dependency/3NF normalization, deletion policy)
  * `02:15` — 3. Running application (CRUD on two principal resources, persistence check, invalid/duplicate rejection, delete-policy behavior)
  * `03:30` — 4. Report and view (SQL view definition, execution with sample rows, reflecting base-data updates)
  * `04:45` — 5. Transactions & savepoints (successful multi-record workflow, failed post-write rollback with zero partial changes, concurrency, SQL `SAVEPOINT` partial vs. full rollback)
  * `06:00` — 6. Access control (restricted runtime account allowed operations, denied schema write in disposable environment, read-only report account & denied write, revoke/restore proof)
  * `07:15` — 7. Verification and recovery (positive/negative tests, fixed defect, restore-target verification & working app connection, known limitations)
  * `08:15` — 8. Individual technical explanation (design, transaction path, access control, bug diagnosis)

## Week 18 Package Contents
* `week18/lecture.md` — Relational design, normalization, view interpretation, ACID/savepoints, privileges, recovery, and diagnosis
* `week18/release/` — Final schema (`01_schema.sql`), seed (`02_seed.sql`), views (`03_views.sql`), sanitized access control (`04_access_control.sql`), config example (`application-example.properties`), sanitized backup (`backup.sql`), and `README.md`
* `week18/setup.md` — Clean installation, startup, smoke-test, and separate-target restore instructions
* `week18/test_matrix.md` and `week18/evidence/` — Final test matrix and verification outputs
* `week18/readiness.md` — Separate Ongoing Assessment 6 release-readiness audit

## Known Limitations
* Tested and verified locally against MySQL `8+` (`InnoDB`) using fictional sample records.
* No passwords, secrets, or real personal records are included anywhere in `week18/`.