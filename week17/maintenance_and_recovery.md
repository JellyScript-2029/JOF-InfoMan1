# Database Maintenance, Backup & Recovery Runbook

## 1. Backup Procedure (`mysqldump`)
Run as an authorized maintainer or backup account (never grant backup/lock-table privileges to `petclinic_app`):
```powershell
mysqldump -u root -p --single-transaction --no-tablespaces --skip-add-drop-database petclinic_capstone > local_backup.sql
```

## 2. Separate-Target Restore Procedure
Create a fresh empty target database rather than overwriting `petclinic_capstone`:
```sql
CREATE DATABASE IF NOT EXISTS petclinic_capstone_restore_check
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```
Import the backup and re-apply least-privilege grants from `week17/release/access_control.sql` (substituting local passwords outside Git):
```powershell
mysql -u root -p petclinic_capstone_restore_check < week17\backup_petclinic_capstone.sql
```

## 3. Post-Restore Integrity Checks
1. Verify table row counts (`pet_owner`, `vaccine`, `pet`, `pet_vaccination`) match the source baseline.
2. Query `SELECT * FROM vw_pet_vaccination_report ORDER BY pet_id;` to confirm the reporting view evaluates cleanly.
3. Point `DB_URL` at `petclinic_capstone_restore_check` and run a smoke read/write workflow with `petclinic_app` (`ddl-auto=validate`).
