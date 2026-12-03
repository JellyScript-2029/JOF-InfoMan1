CREATE DATABASE IF NOT EXISTS petclinic_capstone
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE petclinic_capstone;


CREATE TABLE IF NOT EXISTS pet_owner (
    id BIGINT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_pet_owner_email UNIQUE (email)
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS vaccine (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    manufacturer VARCHAR(100) NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_vaccine_name UNIQUE (name)
) ENGINE=InnoDB;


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
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS pet_vaccination (
    id BIGINT NOT NULL AUTO_INCREMENT,
    administered_date DATE NOT NULL,
    next_due_date DATE NULL,
    pet_id BIGINT NOT NULL,
    vaccine_id BIGINT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uk_pet_vaccine UNIQUE (pet_id, vaccine_id),
    CONSTRAINT fk_pv_pet FOREIGN KEY (pet_id) REFERENCES pet(id),
    CONSTRAINT fk_pv_vaccine FOREIGN KEY (vaccine_id) REFERENCES vaccine(id),
    CONSTRAINT chk_pv_due_date CHECK (next_due_date IS NULL OR next_due_date >= administered_date)
) ENGINE=InnoDB;