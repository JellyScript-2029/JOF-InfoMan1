# INFOMAN1 Week 17 (F5) — Checkpoint & Week 18 Defense Outline

* **INFOMAN1 Folder:** `https://github.com/JellyScript-2029/JOF-InfoMan1/tree/main/week17`
* **Linked WEBDEV2 Release:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/week17`
* **Database:** `petclinic_capstone` (MySQL `26.7.0`, `InnoDB`, `utf8mb4_unicode_ci`)

## Requirement → Deliverable → Evidence Matrix
| Requirement | Artifact(s) | Evidence |
| :--- | :--- | :--- |
| Clean reproducible schema, seed, view & grants | `week17/release/{schema.sql,seed.sql,views.sql,access_control.sql}` | `week17/setup.md` |
| Backup consistency & separate-target restore | `week17/backup_petclinic_capstone.sql`, `week17/restore_report.md` | `week17/evidence/01_mysqldump_and_restore_check.txt` |
| Least-privilege runtime & secret-free config | `week17/release/application-example.properties`, `access_control.sql` | `week15/evidence/*` |
| Five release UAT scenarios | `week17/uat.md` | `JOF-WebDev2` (`week16`/`week17`) |

## Draft Week 18 Walkthrough Outline
1. Identity, repository/branch links (`finals` + `week18`), and problem domain
2. ERD, `3NF` functional dependency, constraints, and `ON DELETE RESTRICT` policy
3. Two-resource persisted CRUD & negative validation/conflict/delete tests
4. `vw_pet_vaccination_report` live join/aggregate demonstration
5. Atomic vaccination transaction commit, post-write rollback, and SQL `SAVEPOINT`
6. Least-privilege (`petclinic_app`, `petclinic_report`) denials and `REVOKE`/`GRANT`
7. Separate-target restore verification, fixed defects, and known limitations
