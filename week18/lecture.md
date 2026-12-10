# INFOMAN1 Week 18 — Relational Design, ACID, Access Control & Recovery

## 1. Data Design, Normalization & Deletion Policy
The `petclinic_capstone` schema models core clinic entities (`pet_owner`, `pet`, `vaccine`, `pet_vaccination`) in `InnoDB` using Third Normal Form (`3NF`):
* Every non-key attribute depends solely on the primary key (`PRIMARY KEY`), eliminating transitive and repeating-group anomalies.
* Uniqueness constraints (`UNIQUE`) on owner email and pet microchip number prevent duplicate records at the database layer.
* Foreign keys enforce referential integrity: `ON DELETE RESTRICT` on owner-to-pet references prevents deleting an owner with active pet records, while child vaccination logs link cleanly to their parent `pet` and `vaccine` records. *(See walkthrough timestamp `01:00`.)*

## 2. Joined View / Report Interpretation
Database views (`week18/release/03_views.sql`) join `pet_owner`, `pet`, `vaccine`, and `pet_vaccination` to summarize pet vaccination status and counts per owner/pet. When underlying rows are inserted, updated, or deleted in base tables, querying the view immediately reflects the updated joined/aggregated state. *(See walkthrough timestamp `03:30`.)*

## 3. ACID Transactions, Savepoints & Concurrency
* **Multi-Record Application Workflow:** Recording a vaccination updates/inserts related rows across vaccination history and pet status within a single transaction. If a post-write failure occurs, the transaction rolls back so no partial write persists.
* **SQL Savepoints (`SAVEPOINT` / `ROLLBACK TO SAVEPOINT`):** Savepoints allow rolling back statements after a named savepoint (partial rollback) while preserving earlier statements in the same transaction until `COMMIT` or full `ROLLBACK`.
* **Concurrency Control:** `InnoDB` row-level locking, transaction isolation, and unique/foreign-key constraints prevent lost updates and race-condition duplicates. *(See walkthrough timestamp `04:45`.)*

## 4. Least Privilege, Recovery & Bug Diagnosis
* **Restricted Identities:** Runtime application access uses a restricted account (`petclinic_app`) limited to required DML privileges on `petclinic_capstone`, avoiding `root` at runtime. Read-only reporting/inspection uses restricted read privileges, and `REVOKE`/`GRANT` controls privilege scope.
* **Backup & Restore:** `week18/release/backup.sql` and `week18/setup.md` provide a reproducible backup and restore workflow verified against a separate target database.
* **Root-Cause Diagnosis:** Resolving the MySQL authentication/privilege mismatch (`Access denied` / `ErrorCode: 1045`) for `petclinic_app` on `localhost` ensured consistent database connectivity between MySQL and the application layer. *(See walkthrough timestamps `06:00`–`08:15`.)*