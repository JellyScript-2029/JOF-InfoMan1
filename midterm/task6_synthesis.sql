USE eventhub_midterm;

-- 1. Schema Evolution: Add venue_status with NOT NULL, DEFAULT, and CHECK
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'));

-- Verify new column & default across existing venues
SELECT venue_code, venue_name, venue_status FROM venues;

-- 2. Safe Targeted Primary-Key UPDATE ('V-PARK' -> 'RENOVATION')
-- Preview target row
SELECT venue_code, venue_name, venue_status FROM venues WHERE venue_code = 'V-PARK';

-- Execute update using primary key
UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';

-- Verify update
SELECT venue_code, venue_name, venue_status FROM venues WHERE venue_code = 'V-PARK';

-- 3. Constraint Test (Invalid Status - Expected Error 3819)
-- Run separately if client stops on error, and record the MySQL error message:
UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-METRO';

-- 4. Integrated Analytical Report (Weeks 7, 8, 9 Synthesis)
SELECT v.venue_name,
       v.venue_city,
       COUNT(DISTINCT b.booking_id) AS total_bookings_count,
       SUM(bs.tickets_booked) AS total_attendees,
       ROUND(AVG(bs.ticket_price), 2) AS average_ticket_price,
       SUM(bs.tickets_booked * bs.ticket_price) AS total_revenue
FROM venues v
INNER JOIN bookings b ON v.venue_code = b.venue_code
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE v.venue_status = 'ACTIVE'
GROUP BY v.venue_code, v.venue_name, v.venue_city
HAVING AVG(bs.ticket_price) > 300.00
ORDER BY total_revenue DESC;