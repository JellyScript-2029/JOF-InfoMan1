# INFOMAN1 Week 16 (F4) Checkpoint — Tested Feature-Complete System

- **Course:** INFOMAN1 — Information Management 1
- **Repository:** `https://github.com/JhelianneFiguerres/JOF-InfoMan1/tree/main/week16`
- **Database:** `petclinic_capstone` (MySQL 26.7.0)

## Deliverables Verified
1. **`week16/verification.sql`:** Verifies schema metadata, foreign keys, triggers, `EXPLAIN` execution plans, explicit `START TRANSACTION` / `ROLLBACK` atomicity, and unique/FK constraint rejections (`ERROR 1062` / `ERROR 1452`).
2. **`week16/test_matrix.md`:** Documents all 12 database and cross-layer integration test cases (`DB-01` through `DB-12`) with preconditions, actions, expected results, and pass statuses.
3. **`week16/defects.md`:** Tracks discovered data-layer defects (`DEF-DB-01` through `DEF-DB-03`), root causes, fixes, and regression verification.
4. **`week16/evidence/`:** Contains captured MySQL terminal outputs (`01_verification_and_explain.txt`, `02_rollback_and_constraints.txt`) proving zero-side-effect rollbacks and indexed query plans.