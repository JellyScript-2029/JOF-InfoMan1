# INFOMAN1 Week 18 — Final Defense Notes & Retrospective

## 1. Key Technical Takeaways
* **Database-Level Integrity First:** Enforcing `UNIQUE` constraints (`uq_pet_owner_email`, `uq_pet_microchip`, `uk_pet_vaccine`), `CHECK` constraints (`chk_pv_due_date`), and `FOREIGN KEY` rules (`ON DELETE RESTRICT` for `fk_pet_owner`, `fk_pv_pet`, `fk_pv_vaccine`) in MySQL guarantees data consistency even if requests bypass the UI.
* **Principle of Least Privilege:** Separating the administrative maintainer (`root`) from the application runtime user (`'petclinic_app'@'localhost'`, DML only) and reporting user (`'petclinic_report'@'localhost'`, `SELECT` on `vw_pet_vaccination_report` only) limits the blast radius of application bugs or credential compromise.
* **Schema Alignment & Reproducible Recovery:** Ensuring `week18/release/schema.sql` matches `JOF-WebDev2` JPA entities (`ddl-auto=validate`) and rehearsing logical restore into a separate empty database (`petclinic_capstone_restore_check`) prevents `ERROR 1054` / Hibernate validation drift.

## 2. Defense Q&A Preparation
* **Why `ON DELETE RESTRICT` on `pet.owner_id` and `pet_vaccination.pet_id`?** Prevents accidentally deleting an owner who still has registered pets (`ERROR 1451` -> HTTP `409 Conflict`) or erasing a pet's clinical vaccination history, forcing explicit handling first.
* **How are duplicate pets prevented?** `microchip_number` has `CONSTRAINT uq_pet_microchip UNIQUE (microchip_number)`, rejecting duplicates at the storage engine level (`ERROR 1062`) and mapping to HTTP `409 Conflict` in `GlobalExceptionHandler`.
* **How is vaccination history kept consistent?** `VaccinationService.recordVaccination` runs inside `@Transactional`, acquires `SELECT ... FOR UPDATE` on `pet`, inserts into `pet_vaccination`, and updates `pet.breed` atomically—rolling back completely if any check or post-write failure occurs.
