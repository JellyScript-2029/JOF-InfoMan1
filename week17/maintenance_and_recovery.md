# Database Maintenance, Backup & Recovery Runbook

## 1. Backup Procedure (`mysqldump`)
```bash
mysqldump -u petclinic_app -p --no-tablespaces --skip-lock-tables petclinic_capstone > week17/backup_petclinic_capstone.sql