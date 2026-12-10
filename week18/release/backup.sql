-- Sanitized, Portable Logical Backup Snapshot of petclinic_capstone
-- Generated from fictional baseline dataset (zero secrets, zero GTID/CREATE DATABASE/USE, portable view).
-- Restore into an empty target database created separately:
--   mysql -u <maintainer_user> -p petclinic_capstone_restore_check < week18/release/backup.sql

SET NAMES utf8mb4;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;

CREATE TABLE IF NOT EXISTS `pet_owner` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `full_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pet_owner_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vaccine` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `manufacturer` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_vaccine_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pet` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `microchip_number` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `species` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `breed` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pet_microchip` (`microchip_number`),
  KEY `idx_pet_species` (`species`),
  KEY `idx_pet_owner_id` (`owner_id`),
  CONSTRAINT `fk_pet_owner` FOREIGN KEY (`owner_id`) REFERENCES `pet_owner` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pet_vaccination` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `administered_date` date NOT NULL,
  `next_due_date` date DEFAULT NULL,
  `pet_id` bigint NOT NULL,
  `vaccine_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pet_vaccine` (`pet_id`,`vaccine_id`),
  KEY `idx_pv_vaccine_id` (`vaccine_id`),
  CONSTRAINT `fk_pv_pet` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pv_vaccine` FOREIGN KEY (`vaccine_id`) REFERENCES `vaccine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_pv_due_date` CHECK (((`next_due_date` is null) or (`next_due_date` >= `administered_date`)))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `pet_owner` (`id`, `full_name`, `email`) VALUES
(1,'Clarissa Mendoza','clarissa.mendoza@example.test'),
(2,'Rafael Bautista','rafael.bautista@example.test'),
(3,'Bianca Soriano','bianca.soriano@example.test');

INSERT INTO `vaccine` (`id`, `name`, `manufacturer`) VALUES
(1,'Anti-Rabies Core','Zoetis Animal Health'),
(2,'5-in-1 DHPPi','Boehringer Ingelheim'),
(3,'FVRCP Feline Core','Elanco Vet');

INSERT INTO `pet` (`id`, `microchip_number`, `name`, `species`, `breed`, `owner_id`) VALUES
(1,'MC-2025-1001','Mochi','Dog','Shih Tzu',1),
(2,'MC-2025-1002','Biscoff','Cat','British Shorthair',1),
(3,'MC-2025-1003','Koda','Dog','Aspin',2),
(4,'MC-2025-1004','Luna','Cat','Siamese',3);

INSERT INTO `pet_vaccination` (`id`, `administered_date`, `next_due_date`, `pet_id`, `vaccine_id`) VALUES
(1,'2025-02-10','2026-02-10',1,1),
(2,'2025-03-15','2026-03-15',1,2),
(3,'2025-04-01','2026-04-01',2,3),
(4,'2025-05-20','2026-05-20',3,1);

CREATE OR REPLACE SQL SECURITY DEFINER VIEW `vw_pet_vaccination_report` AS
SELECT `p`.`id` AS `pet_id`,
       `p`.`name` AS `pet_name`,
       `p`.`species` AS `species`,
       `p`.`breed` AS `breed`,
       `p`.`microchip_number` AS `microchip_number`,
       `o`.`full_name` AS `owner_name`,
       `o`.`email` AS `owner_email`,
       COUNT(`pv`.`id`) AS `vaccines_received`,
       GROUP_CONCAT(`v`.`name` ORDER BY `pv`.`administered_date` ASC SEPARATOR ', ') AS `vaccine_history`,
       MAX(`pv`.`next_due_date`) AS `latest_next_due_date`
FROM `pet` `p`
LEFT JOIN `pet_owner` `o` ON `p`.`owner_id` = `o`.`id`
LEFT JOIN `pet_vaccination` `pv` ON `p`.`id` = `pv`.`pet_id`
LEFT JOIN `vaccine` `v` ON `pv`.`vaccine_id` = `v`.`id`
GROUP BY `p`.`id`, `p`.`name`, `p`.`species`, `p`.`breed`, `p`.`microchip_number`, `o`.`full_name`, `o`.`email`;

SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
