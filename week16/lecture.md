# INFOMAN1 Week 16 (F4) — Test Strategy, Report Interpretation, Diagnosis & EXPLAIN

## 1. Three Meaningful Test Choices
1. **Constraint Rejection Directly in MySQL (`DB-02`, `DB-03`, `DB-04`):** Testing duplicate `microchip_number` (`ERROR 1062`), unknown `owner_id` (`ERROR 1452`), and parent `pet_owner` deletion (`ERROR 1451`) directly against InnoDB proves integrity guardrails hold even if clients bypass the Spring Boot API.
2. **Post-Write Service Rollback (`DB-08`, `DB-09`):** Forcing a failure *after* `INSERT INTO pet_vaccination` (both via manual `START TRANSACTION ... ROLLBACK` and `VaccinationService.recordVaccination` with `simulateFailureAfterFirstWrite = true`) proves real InnoDB rollback rather than merely testing pre-write validation.
3. **Session-Isolated Privilege Checks (`DB-10`, `DB-11`):** Testing `'petclinic_app'@'localhost'` and `'petclinic_report'@'localhost'` in separate connections confirms runtime DML works without `root` while DDL (`CREATE`/`DROP`) and base-table report writes fail with `ERROR 1142`.

## 2. Report Interpretation (`vw_pet_vaccination_report`)
- The view starts from `pet p` and uses `LEFT JOIN` to `pet_owner`, `pet_vaccination`, and `vaccine`.
- **Why `COUNT(pv.id)` instead of `COUNT(*)`:** A pet with zero vaccination records (`Luna`, `pet_id = 4`) still produces one `LEFT JOIN` output row with `pv.id = NULL`. `COUNT(pv.id)` ignores `NULL` and accurately returns `0`, whereas `COUNT(*)` would return `1`. Filtering child rows in `WHERE` (instead of `ON`) would turn the `LEFT JOIN` into an `INNER JOIN` and hide unvaccinated pets.

## 3. Cross-Layer Diagnosis
- **Symptom:** Running `Week16SystemVerificationTest` after manual Week 15 testing showed baseline pet count dropped from `4` to `3` (`pet #1 Mochi` missing).
- **Trace:** `PetService` -> `PetRepository.deleteById(1)` -> `MySQL DELETE` succeeded during manual UI testing on seeded record `#1`.
- **Fix:** Restored the seeded baseline (`Mochi`) and standardized automated integration tests (`tx01`, `tx02`) to create and delete dedicated temporary entities instead of mutating seed records.

## 4. `EXPLAIN` Result & Index Tradeoff
- Running `EXPLAIN SELECT id, name, species, breed FROM pet WHERE microchip_number = 'MC-2025-1002'` produced `type = const`, `key = uk_pet_microchip`, `rows = 1`, because the `UNIQUE` index resolves the row in a single index lookup.
- Running `EXPLAIN` on the owner-to-pet join (`JOIN pet p ON p.owner_id = o.id WHERE o.id = 1`) produced `type = const` on `o` (`PRIMARY`) and `type = ref` on `p` (`fk_pet_owner`), scanning only the matching owner's pets.
- **Tradeoff:** Keeping indexes on `microchip_number` (unique) and `owner_id` (FK) accelerates lookups and joins, while avoiding unnecessary indexes on low-selectivity columns (`species` on a 4-row table) saves extra index maintenance overhead on `INSERT`/`UPDATE`/`DELETE`.
