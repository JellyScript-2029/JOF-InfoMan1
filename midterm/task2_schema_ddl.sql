USE eventhub_midterm;

-- Drop in reverse dependency order if re-running
DROP TABLE IF EXISTS session_speakers;
DROP TABLE IF EXISTS speakers;
DROP TABLE IF EXISTS booking_sessions;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS organizers;
DROP TABLE IF EXISTS venues;

-- 1. Venues Table
CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    PRIMARY KEY (venue_code),
    CONSTRAINT chk_venue_capacity CHECK (venue_capacity > 0)
);

-- 2. Organizers Table
CREATE TABLE organizers (
    organizer_id INT NOT NULL,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL,
    PRIMARY KEY (organizer_id),
    CONSTRAINT uq_organizer_email UNIQUE (organizer_email)
);

-- 3. Bookings (Events) Table
CREATE TABLE bookings (
    booking_id INT NOT NULL,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_bookings_organizer FOREIGN KEY (organizer_id) REFERENCES organizers(organizer_id),
    CONSTRAINT fk_bookings_venue FOREIGN KEY (venue_code) REFERENCES venues(venue_code)
);

-- 4. Booking Sessions Table (Composite PK)
CREATE TABLE booking_sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_sessions_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0.00),
    CONSTRAINT chk_tickets_booked CHECK (tickets_booked > 0)
);

-- 5. Speakers Table
CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (speaker_id),
    CONSTRAINT uq_speaker_name UNIQUE (speaker_name)
);

-- 6. Session Speakers Junction Table (Many-to-Many)
CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_ss_session FOREIGN KEY (booking_id, session_code) REFERENCES booking_sessions(booking_id, session_code),
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id) REFERENCES speakers(speaker_id)
);

-- Verification commands for answers.md
SHOW TABLES;
DESCRIBE venues;
DESCRIBE organizers;
DESCRIBE bookings;
DESCRIBE booking_sessions;
DESCRIBE speakers;
DESCRIBE session_speakers;