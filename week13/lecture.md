# INFOMAN1 — Week 13 Lecture Notes: Relational Schema Deployment, Views, and Application Read Integration

## 1. Six Testable Requirements & Baseline Audit
1. **REQ-01:** Clinic staff can register and list unique pet owners (`pet_owner.email` unique). *(Working in `PetOwner` entity / `schema.sql`)*
2. **REQ-02:** Clinic staff can list and inspect pets by ID or species (`pet.microchip_number` unique). *(Working in `PetController` & `app.js`)*
3. **REQ-03:** A pet record links to an owner via `pet.owner_id -> pet_owner.id`. *(Working FK `fk_pet_owner`)*
4. **REQ-04:** Invalid duplicate microchips or unknown owner IDs are rejected by MySQL constraints. *(Verified via `uq_pet_microchip` & `fk_pet_owner`)*
5. **REQ-05:** A SQL view (`vw_pet_vaccination_report`) joins pets, owners, and vaccinations without duplicating storage. *(Working in `views.sql`)*
6. **REQ-06:** Clinic staff can record a vaccination atomically (`pet_vaccination` + `pet` status update). *(Planned for Week 14 F2)*

## 2. ERD, Functional Dependency & Anomaly Prevention
- **Entities & Cardinality:** `pet_owner (1) --- (0..N) pet (1) --- (0..N) pet_vaccination (0..N) --- (1) vaccine`.
- **Functional Dependency:** `pet.id -> {microchip_number, name, species, breed, owner_id}` and `pet_owner.id -> {full_name, email}`.
- **Anomaly Prevented:** Separating `pet_owner` from `pet` removes transitive dependencies (`owner_id -> full_name, email`), preventing update anomalies when an owner's email changes and insertion anomalies when adding an owner before they register a pet.

## 3. Stored Reporting View vs. Table (`views.sql`)
- `vw_pet_vaccination_report` stores a `SELECT` definition—not a materialized table—so inserting into `pet_vaccination` updates `vaccines_received` live without recreating the view.
- Using `LEFT JOIN` and `COUNT(pv.id)` ensures unvaccinated pets (`Luna`, `id = 4`) appear with `0` rather than disappearing (`INNER JOIN`) or miscounting `1` (`COUNT(*)`).
- Because this view joins multiple tables with `GROUP BY` and aggregates, it is read-only; writes must target the base tables (`pet`, `pet_vaccination`).

## 4. Application Read Trace & Secret Hygiene
- **Read Trace:** Browser `app.js` (`fetch('/api/pets')`) -> Spring `PetController.getAll` -> `PetService.findAll` -> `PetRepository` (Hibernate/JDBC bound query) -> MySQL `petclinic_capstone.pet` -> `PetDTO` -> `Page<PetDTO>` JSON -> safe `.textContent` DOM rendering.
- **Secret Hygiene:** Database host, username, and password are supplied via environment variables (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`) and never hardcoded in Git or browser JavaScript.
