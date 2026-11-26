USE eventhub_midterm;

-- Query 1: Lossless Multi-Table INNER JOIN (4 Tables)
SELECT b.booking_id,
       bs.session_code,
       b.event_title,
       o.organizer_name,
       v.venue_name,
       bs.ticket_category,
       bs.tickets_booked,
       (bs.tickets_booked * bs.ticket_price) AS total_price
FROM bookings b
INNER JOIN organizers o ON b.organizer_id = o.organizer_id
INNER JOIN venues v ON b.venue_code = v.venue_code
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
ORDER BY b.booking_id ASC, bs.session_code ASC;

-- Query 2: Outer Join Missing-Record Diagnostic (Unbooked Venues)
-- Preserve-then-filter pattern: LEFT JOIN + WHERE right_key IS NULL
SELECT v.venue_code,
       v.venue_name,
       v.venue_city,
       v.venue_capacity
FROM venues v
LEFT JOIN bookings b ON v.venue_code = b.venue_code
WHERE b.booking_id IS NULL;

-- Query 3: The "Silent Inner Join" Trap Comparison

-- Version A (Flawed: WHERE filter on right-side column drops unbooked venues)
SELECT v.venue_code,
       v.venue_name,
       b.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN bookings b ON v.venue_code = b.venue_code
LEFT JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE bs.ticket_category = 'VIP';

-- Version B (Correct: Condition placed inside ON preserves all venues)
SELECT v.venue_code,
       v.venue_name,
       b.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN bookings b ON v.venue_code = b.venue_code
LEFT JOIN booking_sessions bs
       ON b.booking_id = bs.booking_id
      AND bs.ticket_category = 'VIP'
ORDER BY v.venue_code ASC;