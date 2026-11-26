USE eventhub_midterm;

-- Query 1: Compound Logical Filtering with Precedence
-- Booking date between '2025-04-10' and '2025-04-20',
-- AND (ticket_category = 'VIP' OR ticket_price > 500.00)
SELECT b.booking_id,
       bs.session_code,
       b.booking_date,
       bs.ticket_category,
       bs.ticket_price,
       bs.tickets_booked
FROM bookings b
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE (b.booking_date BETWEEN '2025-04-10' AND '2025-04-20')
  AND (bs.ticket_category = 'VIP' OR bs.ticket_price > 500.00);

/* OUTPUT (run after the Task 3 price update):
+------------+--------------+--------------+-----------------+--------------+----------------+
| booking_id | session_code | booking_date | ticket_category | ticket_price | tickets_booked |
+------------+--------------+--------------+-----------------+--------------+----------------+
|        101 | SESS-A1      | 2025-04-10   | Standard        |       550.00 |              4 |
|        101 | SESS-A2      | 2025-04-10   | VIP             |      1320.00 |              2 |
|        105 | SESS-D1      | 2025-04-20   | VIP             |      1650.00 |              1 |
+------------+--------------+--------------+-----------------+--------------+----------------+
3 rows in set (0.020 sec)
*/

-- Query 2: Scalar String & Date Functions
SELECT b.booking_id,
       b.event_title,
       CONCAT(o.organizer_name, ' <', o.organizer_email, '>') AS contact_card,
       b.booking_date,
       DATEDIFF('2025-05-01', b.booking_date) AS days_until_may_first
FROM bookings b
INNER JOIN organizers o ON b.organizer_id = o.organizer_id
ORDER BY b.booking_id ASC;

/* OUTPUT:
+------------+-----------------------------+-------------------------------------------------+--------------+----------------------+
| booking_id | event_title                 | contact_card                                    | booking_date | days_until_may_first |
+------------+-----------------------------+-------------------------------------------------+--------------+----------------------+
|        101 | Modern Web & DB Summit      | Tech Forward PH <info@techforward.ph>           | 2025-04-10   |                   21 |
|        102 | Urban Ecology Seminar       | Green Earth Initiative <contact@greenearth.org> | 2025-04-12   |                   19 |
|        103 | AI & Cloud Infrastructure   | Innovate Campus Lab <lead@innovatecampus.edu>   | 2025-04-15   |                   16 |
|        104 | Community Climate Action    | Green Earth Initiative <contact@greenearth.org> | 2025-04-18   |                   13 |
|        105 | Health Informatics 2025     | Digital Health Alliance <care@digitalhealth.ph> | 2025-04-20   |                   11 |
|        106 | Telemedicine Implementation | Digital Health Alliance <care@digitalhealth.ph> | 2025-04-22   |                    9 |
+------------+-----------------------------+-------------------------------------------------+--------------+----------------------+
6 rows in set (0.007 sec)
*/

-- Query 3: Pattern Matching with Wildcards
-- Cities ending in 'City' OR starting with 'M'
SELECT venue_code,
       venue_name,
       venue_city,
       venue_capacity
FROM venues
WHERE venue_city LIKE '%City'
   OR venue_city LIKE 'M%';

/* OUTPUT:
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-BAY      | Bayview Convention Hall | Manila      |            150 |
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
| V-METRO    | Metro Tech Auditorium   | Quezon City |            300 |
+------------+-------------------------+-------------+----------------+
3 rows in set (0.004 sec)
*/

-- Query 4: Grouping & HAVING Summary
-- Total tickets booked & gross revenue by category (having >= 5 tickets)
SELECT ticket_category,
       SUM(tickets_booked) AS total_tickets_booked,
       SUM(tickets_booked * ticket_price) AS gross_revenue
FROM booking_sessions
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY gross_revenue DESC;

/* OUTPUT:
+-----------------+----------------------+---------------+
| ticket_category | total_tickets_booked | gross_revenue |
+-----------------+----------------------+---------------+
| Standard        |                   18 |       8960.00 |
| Student         |                   10 |       2500.00 |
+-----------------+----------------------+---------------+
2 rows in set (0.010 sec)
*/