# INFOMAN1 Week 18 — Final Test Matrix

**Database:** `petclinic_capstone` (MySQL 8+, `InnoDB`, `utf8mb4`)  
**Student:** Jhelianne Figuerres  
**Related Application Release:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals`

| ID | Category | Test Case & Setup | Expected Result | Evidence File | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TM-01` | Schema & Normalization (`3NF`) | Apply `release/01_schema.sql` and `release/02_seed.sql` on a clean `petclinic_capstone` database; inspect `InnoDB` tables, primary keys, unique constraints, and foreign keys | All tables (`pet_owner`, `pet`, `vaccine`, `pet_vaccination`) created in `3NF` with seed rows populated | `evidence/verification_output.txt` | Planned / Run |
| `TM-02` | Unique Constraint Negative | Insert duplicate `email` in `pet_owner` or duplicate `microchip_number` in `pet` | Rejected by MySQL with unique constraint error (`ERROR 1062`); no duplicate row inserted | `evidence/verification_output.txt` | Planned / Run |
| `TM-03` | Deletion Policy (`RESTRICT`) | Attempt to delete a `pet_owner` row referenced by existing `pet` rows | Rejected by MySQL foreign key `ON DELETE RESTRICT` (`ERROR 1451`); owner and pets remain intact | `evidence/verification_output.txt` | Planned / Run |
| `TM-04` | Joined View / Report | Query `release/03_views.sql` views before and after updating or inserting base rows (`pet`, `pet_vaccination`, `pet_owner`) | Joined/aggregated view output reflects current base-table data accurately | `evidence/verification_output.txt` | Planned / Run |
| `TM-05` | Multi-Record Atomic Workflow | Run multi-record vaccination workflow (success path) vs. forced post-write failure path | Success commits both related changes; failure rolls back completely leaving zero partial rows | `evidence/sql_transactions_output.txt`, `evidence/restore_app_workflow.txt` | Planned / Run |
| `TM-06` | SQL Savepoint Rollback | Execute `START TRANSACTION`, insert row, create `SAVEPOINT`, perform second write, `ROLLBACK TO SAVEPOINT`, then `COMMIT` | Post-savepoint write is undone while pre-savepoint work is preserved upon commit | `evidence/sql_transactions_output.txt` | Planned / Run |
| `TM-07` | Least Privilege & Revoke | Run allowed DML as `petclinic_app`, test denied DDL/write on restricted/read-only account, and verify `REVOKE`/privilege grants | Authorized DML succeeds; unauthorized DDL/write operations are denied (`ERROR 1142`) | `evidence/mysql_privileges_output.txt` | Planned / Run |
| `TM-08` | Restore & App Reconnect | Restore backup into a separate target database (`petclinic_capstone_restore_check`) and connect application using `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | Restored database passes table/row/constraint checks and application connects cleanly | `evidence/restore_verification_output.txt`, `evidence/restore_app_workflow.txt` | Planned / Run |