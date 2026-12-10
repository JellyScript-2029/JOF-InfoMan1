# INFOMAN1 Capstone Week 18 — Final Defense & Retrospective

**Student:** Jhelianne Figuerres  
**Course:** Information Management 1 (INFOMAN1)  
**Database System:** `petclinic_capstone` (MySQL 8+ / InnoDB, `utf8mb4`)  
**Repository:** `https://github.com/JellyScript-2029/JOF-InfoMan1`

## 1. Capstone Database Summary (Weeks 9–18)
* **Normalized Schema (`3NF`):** Four relational InnoDB tables (`pet_owner`, `pet`, `vaccine`, `pet_vaccination`) enforcing domain, entity, and referential integrity (`PRIMARY KEY`, `UNIQUE`, `FOREIGN KEY`).
* **Least-Privilege Security:** Application user `petclinic_app` is restricted strictly to DML operations (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) on `petclinic_capstone.*`, preventing unauthorized schema modification or metadata exposure.
* **Performance & Verification:** Query execution verified via `EXPLAIN` index scans, constraint violation tests (`ERROR 1062`, `1451`, `1452`), atomic transaction rollbacks, and a reproducible `mysqldump` backup (`week17/backup_petclinic_capstone.sql`).

## 2. Final Artifacts
* `final_defense_and_reflection.md` — Final architecture summary, key lessons learned, and defense Q&A notes.