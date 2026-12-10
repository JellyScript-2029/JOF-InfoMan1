# INFOMAN1 Week 18 — Release-Readiness Audit (Ongoing Assessment 6)

> Note: This document records administrative release readiness for Ongoing Assessment 6 and is separate from Final Exam rubric scoring.

## 1. File & Source Manifest
* **Repository:** `https://github.com/JellyScript-2029/JOF-InfoMan1` (`main` branch, folder `week18/`)
* **Linked Application Repository & Branch:** `https://github.com/JellyScript-2029/JOF-WebDev2/tree/finals`
* **Deliverables in `week18/`:**
  * `submission.md`
  * `lecture.md`
  * `setup.md`
  * `test_matrix.md`
  * `readiness.md`
  * `final_defense_and_reflection.md`
  * `README.md`
  * `release/schema.sql`
  * `release/seed.sql`
  * `release/views.sql`
  * `release/access_control.sql`
  * `release/application-example.properties`
  * `release/backup.sql`
  * `release/verify_release.sql`
  * `evidence/` (`mysql_privileges_output.txt`, `sql_transactions_output.txt`, `restore_verification_output.txt`, `restore_app_workflow.txt`, `verification_output.txt`)

## 2. Requirement-to-Document & Video Timestamp Map
| INFOMAN1 Requirement | Document & Timestamp Reference |
| :--- | :--- |
| Identity, release & cross-referenced app | `week18/submission.md` (`00:00`) |
| Relational design, 3NF normalization, keys & deletion policy | `week18/lecture.md`, `week18/release/schema.sql` (`01:00`) |
| Application CRUD, reload persistence & negative/delete tests | `week18/test_matrix.md`, `week18/evidence/restore_app_workflow.txt` (`02:15`) |
| Joined view/report & live base-data update check | `week18/release/views.sql`, `week18/evidence/verification_output.txt` (`03:30`) |
| Multi-record transaction, rollback & SQL savepoints | `week18/lecture.md`, `week18/evidence/sql_transactions_output.txt` (`04:45`) |
| Restricted runtime/report users, denied ops & revoke/restore | `week18/release/access_control.sql`, `week18/evidence/mysql_privileges_output.txt` (`06:00`) |
| Verification, fixed defect, separate restore & known limitations | `week18/setup.md`, `week18/test_matrix.md`, `week18/evidence/restore_verification_output.txt` (`07:15`) |
| Individual technical explanation | `week18/lecture.md`, `week18/submission.md` (`08:15`) |

## 3. Ownership, Security & Video Playback Check
* **Contributor Declaration:** Jhelianne Figuerres — full ownership of deliverables, individual explanations, and known limitations documented in `week18/submission.md` and `week18/lecture.md`.
* **Repository & Secret Check:** Verified repository paths and files contain no real passwords, tokens, or private personal data.
* **Unlisted Video Check:** Pending final recording against the aligned `week18/release/` and `JOF-WebDev2/finals` release; upload as **Unlisted**, replace `<YOUTUBE_UNLISTED_URL>` in `week18/submission.md`, and verify signed-out playback before submitting.
