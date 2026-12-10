# INFOMAN1 Week 18 — Final Test Matrix

**Database:** `petclinic_capstone` (MySQL `8.0.16+` / `26.7.0`, `InnoDB`, `utf8mb4`)  
**Student:** Jhelianne Figuerres  
**Related Application Release:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals`

| ID | Category | Test Case & Setup | Expected Result | Evidence File | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TM-01` | Schema & Normalization (`3NF`) | Apply `release/schema.sql` and `release/seed.sql` on a clean `petclinic_capstone` database; inspect `InnoDB` tables, PKs, UNIQUE keys, FKs, and CHECK constraints | All 4 tables (`pet_owner`, `vaccine`, `pet`, `pet_vaccination`) created in `3NF` with exact seed counts (`3, 3, 4, 4`) | `evidence/verification_output.txt` | Ready for Local Run |
| `TM-02` | Unique Constraint Negative | Insert duplicate `email` in `pet_owner` or duplicate `microchip_number` in `pet` | Rejected by MySQL with `ERROR 1062 (23000): Duplicate entry` (HTTP `409` in API) | `evidence/verification_output.txt` | Ready for Local Run |
| `TM-03` | Deletion Policy (`RESTRICT`) | Attempt `DELETE FROM pet_owner WHERE id = 1` while referenced by `pet` rows | Rejected by `fk_pet_owner` `ON DELETE RESTRICT` (`ERROR 1451`); owner and pets intact | `evidence/verification_output.txt` | Ready for Local Run |
| `TM-04` | Joined View / Report | Query `vw_pet_vaccination_report` (`release/views.sql`) before and after base-table vaccination insert (`Luna`, `pet_id = 4`) | `Luna` changes live from `vaccines_received = 0` to `1` without recreating the view | `evidence/verification_output.txt` | Ready for Local Run |
| `TM-05` | Multi-Record Atomic Workflow | Execute `POST /api/vaccinations` (`simulateFailureAfterFirstWrite: false` vs `true`) via `JOF-WebDev2` | Success commits both `pet_vaccination` and `pet.breed`; forced failure rolls back completely (`0` partial rows) | `evidence/restore_app_workflow.txt` | Ready for Local Run |
| `TM-06` | SQL Savepoint Rollback | Execute `verify_release.sql` `START TRANSACTION` -> `UPDATE pet` -> `SAVEPOINT` -> `INSERT pet_vaccination` -> `ROLLBACK TO SAVEPOINT` -> `ROLLBACK` | Savepoint undoes `INSERT` while keeping `UPDATE` inside transaction; final `ROLLBACK` restores pre-tx state | `evidence/sql_transactions_output.txt` | Ready for Local Run |
| `TM-07` | Least Privilege & Revoke | Test `petclinic_app` DML vs denied `CREATE TABLE` (`1142`), `petclinic_report` view read vs denied base-table write (`1142`), and `REVOKE`/`GRANT` cycle | Allowed operations succeed; unauthorized DDL/writes and revoked view reads fail (`ERROR 1142`) | `evidence/mysql_privileges_output.txt` | Ready for Local Run |
| `TM-08` | Restore & App Reconnect | Restore `release/backup.sql` into empty `petclinic_capstone_restore_check`, run `verify_release.sql`, and connect `JOF-WebDev2` (`finals`) | Restored table counts, view output, constraints, and Spring Boot `ddl-auto=validate` workflow succeed | `evidence/restore_verification_output.txt`, `evidence/restore_app_workflow.txt` | Ready for Local Run |
