
CREATE USER IF NOT EXISTS 'petclinic_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON petclinic_capstone.*
    TO 'petclinic_app'@'localhost';

CREATE USER IF NOT EXISTS 'petclinic_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT
    ON petclinic_capstone.vw_pet_vaccination_report
    TO 'petclinic_report'@'localhost';


SHOW GRANTS FOR 'petclinic_app'@'localhost';
SHOW GRANTS FOR 'petclinic_report'@'localhost';
SHOW CREATE VIEW petclinic_capstone.vw_pet_vaccination_report;

