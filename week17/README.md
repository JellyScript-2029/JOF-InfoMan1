# INFOMAN1 Capstone Week 17 — Final Database Package & Runbook

**Student:** Jhelianne Figuerres  
**Database:** `petclinic_capstone` (MySQL 8+ / InnoDB, `utf8mb4`)  
**Application User:** `petclinic_app` (Least-Privilege DML: `SELECT`, `INSERT`, `UPDATE`, `DELETE`)

## 1. Final Schema Summary
| Table | Primary Key | Unique / Foreign Keys | Purpose |
| :--- | :--- | :--- | :--- |
| `pet_owner` | `id` | `uk_owner_email` (`email`) | Stores pet owner contact records |
| `pet` | `id` | `uk_pet_microchip` (`microchip_number`), `fk_pet_owner` (`owner_id`) | Stores registered pets and vaccination status |
| `vaccine` | `id` | `uk_vaccine_name` (`name`) | Master catalog of available vaccines |
| `pet_vaccination` | `id` | `fk_pv_pet` (`pet_id`), `fk_pv_vaccine` (`vaccine_id`) | Atomic vaccination history log |

## 2. Repository Artifacts (`week17/`)
* `backup_petclinic_capstone.sql` — Reproducible SQL dump of tables and verified seed records.
* `maintenance_and_recovery.md` — Backup, restore, and integrity audit procedures.
* `evidence/01_mysqldump_and_restore_check.txt` — Verification output confirming non-empty dump and row counts.