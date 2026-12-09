# INFOMAN1 Week 15 (F3) — Checkpoint & Access Control Verification

## 1. Repository & Prerequisite Mapping
* **INFOMAN1 Folder:** `week15/` (`main` branch of `JOF-InfoMan1`)
* **Linked WEBDEV2 Application:** `https://github.com/JhelianneFiguerres/JOF-WebDev2/tree/week15` (root Spring Boot + Vanilla JS application)
* **Prerequisite Scripts (Execution Order):**
  1. `week13/schema.sql` — Creates `petclinic_capstone` and InnoDB tables (`pet_owner`, `vaccine`, `pet`, `pet_vaccination`).
  2. `week13/seed.sql` — Populates baseline fictional records.
  3. `week13/views.sql` — Creates `vw_pet_vaccination_report`.
  4. `week15/access_control.sql` — Sanitized template for provisioning `'petclinic_app'@'localhost'` and `'petclinic_report'@'localhost'`.

---

## 2. Runtime Configuration & Schema Ownership
* **Database Server:** MySQL Community Server `26.7.0` (InnoDB)
* **Environment Variables (Redacted — Never Committed to Git):**
  * `DB_USERNAME` = `petclinic_app`
  * `DB_PASSWORD` = `<REDACTED_LOCAL_APP_PASSWORD>`
  * `APP_VIEWER_PASSWORD` = `<REDACTED_LOCAL_VIEWER_PASSWORD>`
  * `APP_STAFF_PASSWORD` = `<REDACTED_LOCAL_STAFF_PASSWORD>`
* **Schema & Migration Ownership:**
  * Owned by local administrator (`root`) via `week13/schema.sql` and `week13/views.sql`.
  * Spring Boot runs with `spring.jpa.hibernate.ddl-auto=validate` so the runtime user (`petclinic_app`) requires zero DDL privileges.

---

## 3. Requirement → Test / Evidence Matrix

| Req / Test ID | Identity (`CURRENT_USER()`) | Operation Tested | Expected Result | Actual Result | Evidence File |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **AC-01** | `'root'@'localhost'` | Provision `petclinic_app` & `petclinic_report` and inspect `SHOW GRANTS` + `SHOW CREATE VIEW` | Both accounts scoped to `@'localhost'` with least-privilege grants; view uses `SQL SECURITY DEFINER` | Passed — exact DML/view grants confirmed | `evidence/01_grants_and_identities.txt` |
| **AC-02** | `'petclinic_app'@'localhost'` | Run `SELECT`, `INSERT`, `UPDATE`, `DELETE` and Spring Boot CRUD + atomic vaccination | All DML and application workflows succeed without `root` | Passed — CRUD & `@Transactional` workflow succeeded | `evidence/02_runtime_allowed_and_ddl_denied.txt` |
| **AC-03** | `'petclinic_app'@'localhost'` | Execute `CREATE TABLE unauthorized_ddl_test (...)` | Denied (`ERROR 1142: CREATE command denied`) | Denied as expected (`ERROR 1142 (42000)`) | `evidence/02_runtime_allowed_and_ddl_denied.txt` |
| **AC-04** | `'petclinic_report'@'localhost'` | Query `SELECT * FROM vw_pet_vaccination_report` | Allowed (`4` joined pet vaccination summary rows returned) | Allowed — returned 4 rows | `evidence/03_report_read_write_denied.txt` |
| **AC-05** | `'petclinic_report'@'localhost'` | Query `SELECT * FROM pet` and `INSERT INTO vaccine ...` | Denied (`ERROR 1142: SELECT/INSERT command denied`) | Denied as expected (`ERROR 1142 (42000)`) | `evidence/03_report_read_write_denied.txt` |
| **AC-06** | `'root'@'localhost'` → `'petclinic_report'@'localhost'` | `REVOKE SELECT ON petclinic_capstone.vw_pet_vaccination_report`, reconnect, and query view | Previously allowed view read is immediately denied (`ERROR 1142`) | Denied as expected (`ERROR 1142 (42000)`) | `evidence/04_revoke_and_restore.txt` |
| **AC-07** | `'root'@'localhost'` → `'petclinic_report'@'localhost'` | Restore `GRANT SELECT ON petclinic_capstone.vw_pet_vaccination_report` and re-query | View read succeeds again without granting base-table access | Restored and verified | `evidence/04_revoke_and_restore.txt` |

---

## 4. Known Issues & Change Log
* **Known Limitations:** Password rotation for MySQL accounts is currently performed manually by the local administrator via `ALTER USER` outside Git.
* **Change Log (Week 15):**
  * Added `week15/access_control.sql` sanitized privilege provisioning and `REVOKE`/restore template.
  * Captured multi-session identity, denial, and revoke/restore logs under `week15/evidence/`.
  * Documented permission matrix, `SQL SECURITY DEFINER` behavior, and environment configuration in `lecture.md` and `checkpoint.md`.