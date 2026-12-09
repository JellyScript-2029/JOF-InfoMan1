# INFOMAN1 Week 15 (F3) — Database Accounts and Least Privilege

## 1. Permission Matrix & Separation of Responsibilities

To eliminate root database access during normal runtime and separate administrative, operational, and analytical duties, privileges on `petclinic_capstone` are partitioned across three distinct MySQL identities:

| MySQL Identity | Host Scope | `pet_owner` | `pet` | `vaccine` | `pet_vaccination` | `vw_pet_vaccination_report` | DDL (`CREATE`/`ALTER`/`DROP`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`root` (Schema Maintainer)** | `localhost` | ALL | ALL | ALL | ALL | ALL | Allowed (`schema.sql`, `views.sql`) |
| **`petclinic_app` (Runtime User)** | `localhost` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | **Denied** |
| **`petclinic_report` (Reporting User)** | `localhost` | **Denied** | **Denied** | **Denied** | **Denied** | `SELECT` only | **Denied** |

### Why Delete Privileges Are Scoped Carefully
* `petclinic_app` holds `DELETE` on `petclinic_capstone.*` to support controlled REST API deletions (`DELETE /api/pets/{id}` and `DELETE /api/owners/{id}` when `petCount == 0`), while `petclinic_report` has zero write or delete privileges on any object.
* Neither `petclinic_app` nor `petclinic_report` holds `CREATE`, `ALTER`, `DROP`, `GRANT OPTION`, or `SUPER`, preventing SQL injection or compromised application code from altering schema definitions or escalating database privileges.

---

## 2. Database Identities vs. Application End Users

* **Database Identity (`'petclinic_app'@'localhost'`):** Authenticates the **Spring Boot backend service** to MySQL over JDBC. All HTTP requests share the HikariCP connection pool authenticated as `petclinic_app`. MySQL enforces *object-level* boundaries (e.g., blocking DDL statements or unauthorized reporting writes).
* **Application End Users (`viewer`, `staff`):** Authenticate to the **Spring Boot REST API** via HTTP sessions and BCrypt password verification. Spring Security enforces *role-level* authorization (`ROLE_VIEWER` read-only vs. `ROLE_STAFF` full CRUD and vaccination workflow).
* **Defense in Depth:** Disabling a Delete button in HTML/JS is purely UX convenience. Even if a logged-in `viewer` crafts a direct `DELETE /api/pets/1` request with a valid CSRF token, Spring Security rejects it with `403 Forbidden` before reaching the database; and even if the backend itself is misused to emit `CREATE TABLE` or `DROP TABLE`, MySQL rejects it with `ERROR 1142 (42000)` because `petclinic_app` lacks DDL grants.

---

## 3. Rationale for Least Privilege & Host Scope (`'user'@'localhost'`)

* **Host Restriction (`'localhost'` vs. `'%'`):** MySQL identifies accounts by the `(username, host)` pair. Binding `'petclinic_app'@'localhost'` and `'petclinic_report'@'localhost'` restricts authentication strictly to local socket/loopback connections on the host machine rather than exposing the accounts across arbitrary network interfaces (`'%'`).
* **Migration vs. Runtime Separation:** Schema installation (`week13/schema.sql`, `week13/views.sql`) is owned exclusively by the local administrator (`root`). In `JOF-WebDev2`, `spring.jpa.hibernate.ddl-auto` is set to `validate` (instead of `update` or `create`), ensuring Hibernate verifies entity-to-column alignment at startup without attempting `ALTER TABLE` statements that would fail under `petclinic_app`.

---

## 4. View Security Context (`DEFINER` vs. `INVOKER`)

Inspecting `SHOW CREATE VIEW petclinic_capstone.vw_pet_vaccination_report` confirms the view defaults to `ALGORITHM=UNDEFINED DEFINER='root'@'localhost' SQL SECURITY DEFINER`:
* **How `SQL SECURITY DEFINER` Protects Base Tables:** When `'petclinic_report'@'localhost'` runs `SELECT * FROM vw_pet_vaccination_report`, MySQL verifies that `petclinic_report` has `SELECT` privilege on the **view itself**, and then executes the underlying join across `pet`, `pet_owner`, `pet_vaccination`, and `vaccine` using the privileges of the view's definer (`root`).
* **Why This Matters:** `petclinic_report` can query aggregated patient immunization summaries without holding `SELECT` on underlying base tables (`SELECT * FROM pet` is denied with `ERROR 1142`). Conversely, if the view used `SQL SECURITY INVOKER`, `petclinic_report` would require base-table `SELECT` privileges on all four tables, defeating column/join encapsulation.

---

## 5. Diagnosis of a Real Privilege & Configuration Issue

* **Symptom:** When switching Spring Boot from `root` to `'petclinic_app'@'localhost'`, startup initially failed with `org.hibernate.exception.AuthException: Unable to obtain isolated JDBC connection [Access denied for user 'petclinic_app'@'localhost' (using password: YES)]` (MySQL Error `1045`, SQLState `28000`).
* **Root Cause:** The environment variable `DB_PASSWORD` still held the literal placeholder string (`<YOUR_LOCAL_APP_PASSWORD>`) instead of the local password provisioned in MySQL, and `DB_USERNAME` had not yet been exported in the active PowerShell session.
* **Fix:** Provisioned `'petclinic_app'@'localhost'` in MySQL using a locally generated password, configured `application.properties` to read `${DB_USERNAME:petclinic_app}` and `${DB_PASSWORD}` from environment variables with `spring.jpa.hibernate.ddl-auto=validate`, and exported the matching local environment variables before launching `./mvnw spring-boot:run`.