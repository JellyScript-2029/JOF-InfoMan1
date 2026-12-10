# INFOMAN1 Week 18 — Final Defense Notes & Retrospective

## 1. Key Technical Takeaways
* **Database-Level Integrity First:** Enforcing `UNIQUE` constraints (`uk_owner_email`, `uk_pet_microchip`) and `FOREIGN KEY` rules (`ON DELETE RESTRICT` / `CASCADE`) in MySQL guarantees data consistency even if application-layer requests bypass UI checks.
* **Principle of Least Privilege:** Separating the administrative `root` role from the application runtime user (`petclinic_app`) limits the blast radius of credential exposure or application bugs.
* **Reproducible Recovery:** Maintaining a clean `mysqldump` snapshot alongside a tested restore runbook ensures the database can be rebuilt consistently across environments.

## 2. Defense Q&A Preparation
* **Why `ON DELETE RESTRICT` on `pet.owner_id`?** Prevents accidentally deleting an owner who still has registered pets in the clinic system (`ERROR 1451`), forcing explicit reassignment or cleanup first.
* **How are duplicate pets prevented?** `microchip_number` has a `UNIQUE` index (`uk_pet_microchip`), rejecting duplicate inserts at the storage engine level (`ERROR 1062`) and mapping cleanly to `409 Conflict` in the API.
* **How is vaccination history kept consistent?** Both the `pet_vaccination` insert and the `pet` vaccination status update execute inside a single ACID transaction, rolling back completely if either step fails.