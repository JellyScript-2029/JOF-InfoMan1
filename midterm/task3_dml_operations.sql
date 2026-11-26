USE eventhub_midterm;

-- 1. Migrate distinct Venues
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat;

-- 2. Migrate distinct Organizers
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat;

-- 3. Migrate distinct Bookings (Events)
INSERT INTO bookings (booking_id, booking_date, event_title, organizer_id, venue_code)
SELECT DISTINCT booking_id, booking_date, event_title, organizer_id, venue_code
FROM event_booking_flat;

-- 4. Migrate Booking Sessions
INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT booking_id, session_code, ticket_category, ticket_price, tickets_booked
FROM event_booking_flat;

-- 5. Populate atomic Speakers
INSERT INTO speakers (speaker_name) VALUES
('Dr. Perez'),
('Engr. Cruz'),
('Prof. Santos'),
('Ms. Lim'),
('Dr. Reyes'),
('Dr. Aquino'),
('Engr. Tan');

-- 6. Populate Session-Speaker Junction Links
INSERT INTO session_speakers (booking_id, session_code, speaker_id) VALUES
(101, 'SESS-A1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Dr. Perez')),
(101, 'SESS-A1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Engr. Cruz')),
(101, 'SESS-A2', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Engr. Cruz')),
(102, 'SESS-B1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Prof. Santos')),
(103, 'SESS-A1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Dr. Perez')),
(103, 'SESS-A1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Ms. Lim')),
(104, 'SESS-C1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Prof. Santos')),
(104, 'SESS-C1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Dr. Reyes')),
(105, 'SESS-D1', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Dr. Aquino')),
(106, 'SESS-D2', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Dr. Aquino')),
(106, 'SESS-D2', (SELECT speaker_id FROM speakers WHERE speaker_name = 'Engr. Tan'));

-- 7. Add new venue V-CAMPUS
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Amphitheater', 'Quezon City', 500);

-- 8. SAFE CHANGE LOOP 1: 10% Price Increase on tickets > 400.00
-- Step 1 & 2: Preview rows and confirm target count (Expected: 4 rows)
SELECT booking_id, session_code, ticket_category, ticket_price,
       ROUND(ticket_price * 1.10, 2) AS projected_price
FROM booking_sessions
WHERE ticket_price > 400.00;

SELECT COUNT(*) AS target_row_count
FROM booking_sessions
WHERE ticket_price > 400.00;

-- Step 3: Execute targeted UPDATE
-- (MySQL Workbench safe-update mode blocks UPDATEs that don't filter on a key column, Error 1175)
SET SQL_SAFE_UPDATES = 0;

UPDATE booking_sessions
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE ticket_price > 400.00;

SET SQL_SAFE_UPDATES = 1;

-- Step 4: Verify changes
SELECT booking_id, session_code, ticket_category, ticket_price
FROM booking_sessions
WHERE ticket_price > 400.00;

-- 9. SAFE CHANGE LOOP 2: Insert & Delete temporary venue 'V-TEMP'
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-TEMP', 'Temporary Pop-Up Tent', 'Makati', 50);

-- Step 1 & 2: Preview target row and confirm count (Expected: 1 row)
SELECT * FROM venues WHERE venue_code = 'V-TEMP';
SELECT COUNT(*) AS target_row_count FROM venues WHERE venue_code = 'V-TEMP';

-- Step 3: Execute DELETE using primary key
DELETE FROM venues WHERE venue_code = 'V-TEMP';

-- Step 4: Verify deletion (Expected: 0 rows)
SELECT * FROM venues WHERE venue_code = 'V-TEMP';

-- 10. CONSTRAINT PROTECTION TEST (Negative Ticket Price)
-- Run this statement separately if your client stops on error, and copy the error output:
INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES (101, 'SESS-ERR', 'Promo', -100.00, 2);