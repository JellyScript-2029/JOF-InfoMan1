
SET NAMES utf8mb4;

CREATE USER IF NOT EXISTS 'petclinic_app'@'localhost'
    IDENTIFIED BY '<REPLACE_WITH_LOCAL_APP_PASSWORD>';

GRANT USAGE ON *.* TO 'petclinic_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON `petclinic_capstone`.* TO 'petclinic_app'@'localhost';

CREATE USER IF NOT EXISTS 'petclinic_report'@'localhost'
    IDENTIFIED BY '<REPLACE_WITH_LOCAL_REPORT_PASSWORD>';

GRANT USAGE ON *.* TO 'petclinic_report'@'localhost';
GRANT SELECT ON `petclinic_capstone`.`v_pet_vaccination_summary` TO 'petclinic_report'@'localhost';


FLUSH PRIVILEGES;