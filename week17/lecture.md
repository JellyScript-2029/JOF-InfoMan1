# INFOMAN1 Week 17 (F5) — Release Architecture, Backup Strategy & Portability

## 1. Release Architecture & Schema/Application Ownership
- The release bundles authoritative DDL (`release/schema.sql`), deterministic fictional seed data (`release/seed.sql`), joined view (`release/views.sql`), sanitized least-privilege provisioning (`release/access_control.sql`), and placeholder application config (`release/application-example.properties`) matching `JOF-WebDev2` (`week17`/`finals` branch) with `spring.jpa.hibernate.ddl-auto=validate`.
- **Ownership:** The maintainer (`root`) installs schema, seed, views, and user grants. The Spring Boot application connects strictly as `'petclinic_app'@'localhost'` (`SELECT, INSERT, UPDATE, DELETE`) and never alters schema at runtime.

## 2. Backup Consistency & Restore Strategy
- **Consistent Snapshot (`--single-transaction`):** Running `mysqldump --single-transaction --no-tablespaces` takes a consistent point-in-time snapshot across `InnoDB` tables (`pet_owner`, `vaccine`, `pet`, `pet_vaccination`) without acquiring global read locks during normal DML, assuming DDL is frozen during the backup window.
- **Source vs. Target Safety:** Restores always target a **new empty** database (`petclinic_capstone_restore_check`) created separately rather than running unconditional `DROP DATABASE` against the working `petclinic_capstone` database.
- **Verification Limits:** A logical dump (`mysqldump`) exports table definitions, rows, and views, **not** MySQL user accounts or `GRANT` privileges; grants must be re-applied from `release/access_control.sql` and verified with row counts, `vw_pet_vaccination_report`, constraint checks, and a live application smoke test.

## 3. Schema & Account Portability Decisions
- **Removing Hardcoded `DEFINER` & `GTID_PURGED`:** Source-specific `DEFINER='root'@'specific_host'` clauses or `SET @@GLOBAL.GTID_PURGED` in raw dumps can fail on another maintainer's MySQL instance. Portable scripts omit `CREATE DATABASE`/`USE` and hardcoded host-bound definers so an authorized maintainer installs cleanly on any target server.
- **Credential Hygiene:** Passwords are excluded from Git (`<LOCAL_APP_PASSWORD>` placeholders) and injected at runtime via environment variables (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`).

## 4. UAT Finding Analysis
- **Finding:** During pre-release review, `week17/backup_petclinic_capstone.sql` reflected `3` pets instead of `4` because earlier manual testing deleted seed pet `#1 (Mochi)` without resetting the disposable dataset, and `maintenance_and_recovery.md` ran `mysqldump` as `petclinic_app` with `--skip-lock-tables`.
- **Resolution:** Standardized backup/restore rehearsal on an authorized maintainer/backup account with `--single-transaction --no-tablespaces`, restored clean seed baseline (`4` pets) for reproducible testing, and added `week17/release/` clean-install scripts.
