# INFOMAN1 — Week 14 Lecture Notes: CRUD Integrity, Atomic Transactions, and Concurrency Control

## 1. Business Invariant and Transaction Boundary
- **Business Invariant:** Every recorded pet vaccination must reference an existing locked `pet` and `vaccine`, obey `next_due_date >= administered_date`, satisfy uniqueness `(pet_id, vaccine_id)`, and update the pet's clinical status (`pet.breed` / vaccination state) atomically so a pet never shows a vaccination status update without its corresponding `pet_vaccination` audit row (or vice versa)[cite: 17].
- **Transaction Boundary:** Starts at the entry of `VaccinationService.recordVaccination(...)` (`@Transactional`), acquires a pessimistic row lock (`SELECT ... FOR UPDATE`) on the target `pet`, writes the `pet_vaccination` row, updates the `pet` record, and commits only when all database constraints and domain rules succeed[cite: 17, 18]. Any runtime or data-integrity exception triggers full rollback[cite: 18].

## 2. ACID Properties in the Pet Clinic Workflow
- **Atomicity:** Both the `INSERT INTO pet_vaccination` and `UPDATE pet` execute inside one InnoDB transaction (`@Transactional`). If the second write fails (e.g., duplicate `(pet_id, vaccine_id)` or simulated post-write failure), MySQL rolls back the first write so no partial state persists[cite: 17, 18].
- **Consistency:** Database guardrails (`fk_pv_pet`, `fk_pv_vaccine`, `uk_pet_vaccine`, `chk_pv_due_date`, `uq_pet_microchip`, and `fk_pet_owner`) ensure every committed transaction transitions `petclinic_capstone` from one valid state to another[cite: 17].
- **Isolation:** InnoDB `REPEATABLE READ` combined with `SELECT ... FOR UPDATE` on `pet` prevents two concurrent clinic staff requests from reading stale vaccination state and racing to insert duplicate booster records for the same pet[cite: 18].
- **Durability:** Once `COMMIT` completes, InnoDB flushes redo logs to disk so the new vaccination and updated pet status survive server restarts[cite: 17].

## 3. Full `ROLLBACK` vs. `ROLLBACK TO SAVEPOINT`
- **`ROLLBACK TO SAVEPOINT <name>`:** Reverts only statements executed *after* the named savepoint while keeping earlier mutations inside the same transaction active and retaining held row locks[cite: 18]. It does not end or commit the transaction[cite: 18].
- **Full `ROLLBACK`:** Terminates the active transaction, reverts *all* mutations back to `START TRANSACTION`, and releases all row locks[cite: 18].

## 4. Concurrency Risk and Safe CRUD Policies
- **Concurrency Race Risk:** Without row locking, two simultaneous requests to administer the same vaccine to `Pet #4 (Luna)` can both pass an application-level `existsByPetIdAndVaccineId` check before either commits, causing an unhandled race or inconsistent pet status[cite: 18].
- **Chosen Control:** Lock the parent `pet` row (`@Lock(LockModeType.PESSIMISTIC_WRITE)` -> `SELECT ... FOR UPDATE`) at the start of the transaction so concurrent requests serialize cleanly, backed by the composite `UNIQUE KEY uk_pet_vaccine (pet_id, vaccine_id)` in MySQL[cite: 18].
- **Deliberate Delete Policy:** Deleting a `PetOwner` who still owns rows in `pet` is explicitly rejected with HTTP `409 Conflict` (`fk_pet_owner` RESTRICT behavior) rather than silently cascade-deleting pet medical histories[cite: 17, 51]. All queries use JPA/JDBC bound parameters to prevent SQL injection[cite: 8, 16].