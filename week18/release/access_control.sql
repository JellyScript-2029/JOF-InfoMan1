-- Sanitized Least-Privilege Provisioning, Verification & Revoke/Restore Template
-- IMPORTANT: Never commit real passwords. Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD>
-- locally outside Git before executing as an authorized MySQL administrator.

-- 1. Provision restricted runtime user (DML only on petclinic_capstone; zero DDL privileges)
CREATE USER IF NOT EXISTS 'petclinic_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON petclinic_capstone.*
    TO 'petclinic_app'@'localhost';

-- 2. Provision read-only reporting user (SELECT on reporting view only; zero base-table access)
CREATE USER IF NOT EXISTS 'petclinic_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT
    ON petclinic_capstone.vw_pet_vaccination_report
    TO 'petclinic_report'@'localhost';

-- 3. Inspect effective grants and view security context
SHOW GRANTS FOR 'petclinic_app'@'localhost';
SHOW GRANTS FOR 'petclinic_report'@'localhost';
SHOW CREATE VIEW petclinic_capstone.vw_pet_vaccination_report;

-- 4. Revoke & Restore Verification Sequence (Run as administrator, testing in a fresh report session between steps)
-- Step A (Admin revokes report view read):
--   REVOKE SELECT ON petclinic_capstone.vw_pet_vaccination_report FROM 'petclinic_report'@'localhost';
-- Step B (Reconnect as 'petclinic_report'@'localhost' and verify denial -> ERROR 1142):
--   SELECT * FROM petclinic_capstone.vw_pet_vaccination_report;
-- Step C (Admin restores intended view read only):
--   GRANT SELECT ON petclinic_capstone.vw_pet_vaccination_report TO 'petclinic_report'@'localhost';
-- Step D (Reconnect as 'petclinic_report'@'localhost' and verify read succeeds again):
--   SELECT * FROM petclinic_capstone.vw_pet_vaccination_report;
