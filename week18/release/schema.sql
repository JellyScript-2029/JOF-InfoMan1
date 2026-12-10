-- Authoritative MySQL 8+ (InnoDB) Schema for Pet Clinic Tracker
-- Matches JOF-WebDev2 (finals branch) JPA entities with spring.jpa.hibernate.ddl-auto=validate.
-- Prerequisite: create and select your target database first, e.g.:
--   CREATE DATABASE IF NOT EXISTS petclinic_capstone CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--   USE petclinic_capstone;

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS pet_owner (
    id BIGINT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_pet_owner_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS vaccine (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    manufacturer VARCHAR(100) NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_vaccine_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pet (
    id BIGINT NOT NULL AUTO_INCREMENT,
    microchip_number VARCHAR(50) NOT NULL,
    name VARCHAR(80) NOT NULL,
    species VARCHAR(40) NOT NULL,
    breed VARCHAR(80) NULL,
    owner_id BIGINT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_pet_microchip UNIQUE (microchip_number),
    CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES pet_owner(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pet_vaccination (
    id BIGINT NOT NULL AUTO_INCREMENT,
    administered_date DATE NOT NULL,
    next_due_date DATE NULL,
    pet_id BIGINT NOT NULL,
    vaccine_id BIGINT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uk_pet_vaccine UNIQUE (pet_id, vaccine_id),
    CONSTRAINT fk_pv_pet FOREIGN KEY (pet_id) REFERENCES pet(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_pv_vaccine FOREIGN KEY (vaccine_id) REFERENCES vaccine(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_pv_due_date CHECK (next_due_date IS NULL OR next_due_date >= administered_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_pet_species ON pet (species);
CREATE INDEX idx_pet_owner_id ON pet (owner_id);
CREATE INDEX idx_pv_vaccine_id ON pet_vaccination (vaccine_id);
