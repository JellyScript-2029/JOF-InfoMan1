-- Sanitized Provisioning, Grant, Revoke & Restore Template
-- Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD> locally outside Git before running as administrator.

CREATE USER IF NOT EXISTS 'petclinic_app'@'localhost'
    IDENTIFIED BY 'AppPass123!';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON petclinic_capstone.*
    TO 'petclinic_app'@'localhost';

CREATE USER IF NOT EXISTS 'petclinic_report'@'localhost'
    IDENTIFIED BY 'PetReportPass123!';

GRANT SELECT
    ON petclinic_capstone.vw_pet_vaccination_report
    TO 'petclinic_report'@'localhost';

SHOW GRANTS FOR 'petclinic_app'@'localhost';
SHOW GRANTS FOR 'petclinic_report'@'localhost';
SHOW CREATE VIEW petclinic_capstone.vw_pet_vaccination_report;

-- Revoke & Restore Verification (execute as administrator; verify in fresh petclinic_report session):
-- 1) Revoke view read:
--    REVOKE SELECT ON petclinic_capstone.vw_pet_vaccination_report FROM 'petclinic_report'@'localhost';
-- 2) Verify denied in report session (expect ERROR 1142):
--    SELECT * FROM petclinic_capstone.vw_pet_vaccination_report;
-- 3) Restore only intended view read:
--    GRANT SELECT ON petclinic_capstone.vw_pet_vaccination_report TO 'petclinic_report'@'localhost';
-- 4) Verify read works again in report session:
--    SELECT * FROM petclinic_capstone.vw_pet_vaccination_report;
