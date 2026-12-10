# INFOMAN1 Week 18 — Setup, Smoke Test & Safe Restore Guide

## Environment Variables (Names Only — No Secret Values)
Configure these environment variables locally before starting `JOF-WebDev2`:
* `DB_URL`
* `DB_USERNAME`
* `DB_PASSWORD`
* `APP_VIEWER_PASSWORD`
* `APP_STAFF_PASSWORD`

## 1. Clean Database Installation (Maintainer Connection)
1. Connect to MySQL (`8.0.16+` / `26.7.0`) as an authorized administrator and create a new empty database (never run unconditional `DROP DATABASE` against an unknown database):
   ```sql
   CREATE DATABASE IF NOT EXISTS petclinic_capstone
     CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
2. Execute the scripts in `week18/release/` in strict order:
   ```powershell
   mysql -u root -p petclinic_capstone < week18\release\schema.sql
   mysql -u root -p petclinic_capstone < week18\release\seed.sql
   mysql -u root -p petclinic_capstone < week18\release\views.sql
   ```
3. Substitute strong local passwords into a local copy of `week18/release/access_control.sql` (outside Git) and run it as administrator to provision `'petclinic_app'@'localhost'` and `'petclinic_report'@'localhost'`.

## 2. Application Startup & Smoke Test (`JOF-WebDev2`, `finals` branch)
1. Export `DB_URL`, `DB_USERNAME=petclinic_app`, `DB_PASSWORD`, `APP_VIEWER_PASSWORD`, and `APP_STAFF_PASSWORD`.
2. Build and run tests / packaged JAR from `JOF-WebDev2`:
   ```powershell
   .\mvnw.cmd clean verify
   java -jar target\taskmanager-0.0.1-SNAPSHOT.jar
   ```
3. Verify `GET http://localhost:8080/actuator/health` returns `UP` and sign in at `http://localhost:8080/` to inspect seeded pets, owners, and `vw_pet_vaccination_report`.

## 3. Backup & Separate-Target Restore Rehearsal
1. Export a consistent InnoDB snapshot from the source database (never export `mysql` system databases or embed passwords on the command line):
   ```powershell
   mysqldump -u root -p --single-transaction --no-tablespaces --skip-add-drop-database petclinic_capstone > local_backup.sql
   ```
   *(A portable sanitized baseline snapshot is included in `week18/release/backup.sql`.)*
2. Create a **new empty** restore target database (do not overwrite `petclinic_capstone`):
   ```sql
   CREATE DATABASE IF NOT EXISTS petclinic_capstone_restore_check
     CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
3. Restore `week18/release/backup.sql` (or `local_backup.sql`) into the restore target:
   ```powershell
   mysql -u root -p petclinic_capstone_restore_check < week18\release\backup.sql
   ```
4. Re-provision `'petclinic_app'@'localhost'` / `'petclinic_report'@'localhost'` grants on `petclinic_capstone_restore_check.*` as needed (logical dumps do not carry user grants), run `week18/release/verify_release.sql` against `petclinic_capstone_restore_check`, and point `DB_URL` at `jdbc:mysql://localhost:3306/petclinic_capstone_restore_check?...` to verify the Spring Boot app operates against the restored database.
