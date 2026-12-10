# INFOMAN1 Week 17 (F5) — Backup & Restore Rehearsal Report

* **Source Database:** `petclinic_capstone` (MySQL `26.7.0` Community Server, `InnoDB`)
* **Restore Target Database:** `petclinic_capstone_restore_check` (created empty; source untouched)
* **Maintainer Commands (Secrets Omitted):**
  * Export: `mysqldump -u root -p --single-transaction --no-tablespaces petclinic_capstone > week17/backup_petclinic_capstone.sql`
  * Restore: `mysql -u root -p petclinic_capstone_restore_check < week17/backup_petclinic_capstone.sql`
* **Observed Restore Output (`week17/evidence/01_mysqldump_and_restore_check.txt`):**
  * Restored dump imported without SQL errors; `pet_owner`, `vaccine`, `pet`, `pet_vaccination`, and `vw_pet_vaccination_report` verified present.
  * **Finding Recorded:** Source snapshot captured `3` pet rows (`Biscoff`, `Koda`, `Luna` with `Siamese [Vaccinated]`) because pet `#1 (Mochi)` had been deleted during earlier UAT. `week17/release/seed.sql` restores the full 4-pet baseline for clean installs.
  * **Grant Check:** User grants (`'petclinic_app'@'localhost'`) were re-verified separately from `release/access_control.sql` since logical dumps do not export `mysql.user` grants.
