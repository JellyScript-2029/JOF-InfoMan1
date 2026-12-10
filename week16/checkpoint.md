# INFOMAN1 Week 16 (F4) Checkpoint — Tested Feature-Complete System

- **Course:** INFOMAN1 — Information Management 1
- **INFOMAN1 Folder:** `https://github.com/JellyScript-2029/JOF-InfoMan1/tree/main/week16`
- **Linked WEBDEV2 Application:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/week16`
- **Database:** `petclinic_capstone` (MySQL `26.7.0`, `InnoDB`, runtime account `'petclinic_app'@'localhost'`)

## Deliverables Verified
1. **`week16/lecture.md`:** Documents three test choices, `vw_pet_vaccination_report` (`LEFT JOIN` + `COUNT(pv.id)`) analysis, cross-layer diagnosis, and `EXPLAIN` / index tradeoff.
2. **`week16/verification.sql`:** Verifies schema metadata, foreign keys, `EXPLAIN` execution plans, reporting view output, and explicit `START TRANSACTION` / `ROLLBACK` atomicity.
3. **`week16/test_matrix.md`:** Documents 12 database and cross-layer integration test cases (`DB-01` through `DB-12`) with preconditions, actions, expected/actual results, and evidence links.
4. **`week16/defects.md`:** Tracks data-layer defects (`DEF-DB-01` through `DEF-DB-03`), root causes, fixes, and regression checks.
5. **`week16/evidence/`:** Contains captured MySQL terminal outputs (`01_verification_and_explain.txt`, `02_rollback_and_constraints.txt`) proving zero-side-effect rollbacks, constraint rejections (`ERROR 1062`, `1452`, `1451`), and indexed query plans.
