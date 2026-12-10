# INFOMAN1 Week 17 (F5) — Clean Setup, Backup & Safe Restore Instructions

## 1. Clean Installation Order (Maintainer Connection)
1. Create a new empty database (MySQL `8.0.16+` / `26.7.0`, `InnoDB`):
   ```sql
   CREATE DATABASE IF NOT EXISTS petclinic_capstone
     CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
2. Install objects in strict parent-before-child order:
   ```powershell
   mysql -u root -p petclinic_capstone < week17\release\schema.sql
   mysql -u root -p petclinic_capstone < week17\release\seed.sql
   mysql -u root -p petclinic_capstone < week17\release\views.sql
   ```
3. Substitute strong local passwords into a local copy of `week17/release/access_control.sql` (outside Git) and run it as administrator to provision `'petclinic_app'@'localhost'` and `'petclinic_report'@'localhost'`.

## 2. Application Run & Smoke Test (`JOF-WebDev2`)
Export `DB_URL`, `DB_USERNAME=petclinic_app`, `DB_PASSWORD`, `APP_VIEWER_PASSWORD`, `APP_STAFF_PASSWORD` in PowerShell, then run `.\mvnw.cmd clean verify` and `java -jar target\taskmanager-0.0.1-SNAPSHOT.jar`. Verify `GET http://localhost:8080/actuator/health` and sign in at `http://localhost:8080/`.

## 3. Backup & Separate-Target Restore Rehearsal
1. Export only `petclinic_capstone` (no `mysql` system databases, no `CREATE DATABASE` / `USE`):
   ```powershell
   mysqldump -u root -p --single-transaction --no-tablespaces --skip-add-drop-database petclinic_capstone > local_backup.sql
   ```
2. Create a separate empty target database:
   ```sql
   CREATE DATABASE IF NOT EXISTS petclinic_capstone_restore_check
     CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
3. Restore into the separate target, re-apply `'petclinic_app'@'localhost'` grants on `petclinic_capstone_restore_check.*`, verify row counts + `vw_pet_vaccination_report`, and point `DB_URL` to `petclinic_capstone_restore_check` for an application workflow test.
