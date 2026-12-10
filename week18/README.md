# INFOMAN1 Week 18 — Final Database Release & Handoff

* **Student:** Jhelianne Figuerres
* **Database:** `petclinic_capstone` (MySQL `8.0.16+` / `26.7.0`, `InnoDB`, `utf8mb4_unicode_ci`)
* **Linked Application:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals`

## Folder Structure
* `release/schema.sql`, `release/seed.sql`, `release/views.sql`, `release/access_control.sql` — Canonical SQL objects matching `JOF-WebDev2` (`finals`) JPA mappings (`ddl-auto=validate`).
* `release/backup.sql` — Portable sanitized logical snapshot for separate-target restore rehearsal.
* `release/verify_release.sql` — Verification, `EXPLAIN`, and `SAVEPOINT` vs. `ROLLBACK` script.
* `release/application-example.properties` — Placeholder configuration listing required environment variable names.
* `setup.md` — Clean installation, startup, smoke test, and safe restore instructions.
* `lecture.md`, `test_matrix.md`, `submission.md`, `readiness.md`, `final_defense_and_reflection.md` — Technical defense, test matrix, submission index, and readiness audit.
