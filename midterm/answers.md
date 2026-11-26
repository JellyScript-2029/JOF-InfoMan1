# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** Jhelianne O. Figuerres  
**Student ID:** 2510465  
**Repository URL:** https://github.com/JellyScript-2029/JOF-InfoMan1  
**Date Submitted:** 11/26/2026  

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach
I inspected the columns and sample rows of `event_booking_flat` in `eventhub_seed.sql` to identify repeating groups, composite key dependencies, and repeated entity attributes. First, I noticed `speaker_list` stored comma-separated names, violating 1NF atomicity. Next, I checked which attributes depended on the entire composite primary key `(booking_id, session_code)` versus only `booking_id` (notably, `SESS-A1` appears in both Booking 101 and Booking 103 for different events, confirming sessions are scoped to a booking). Finally, I separated non-key descriptive attributes for venues and organizers into their own entity tables to achieve 3NF without losing any relationships.

### 1. Data Anomalies in `event_booking_flat`

- **Update Anomaly:** Venue details (`venue_name`, `venue_city`, `venue_capacity`) and organizer details (`organizer_name`, `organizer_email`) are duplicated across multiple rows. For example, `V-METRO` (`Metro Tech Auditorium`, `Quezon City`, capacity `300`) repeats across three rows (Bookings `101` and `103`), and `Green Earth Initiative` (`organizer_id = 2`) repeats across Bookings `102` and `104`. If `Metro Tech Auditorium` changes its capacity from `300` to `350`, all three rows must be updated simultaneously; missing one creates contradictory venue capacity records.
- **Insertion Anomaly:** The primary key is `(booking_id, session_code)`, and the venue, organizer, event, and ticket columns are all defined as `NOT NULL` (only `speaker_list` is nullable). Therefore, a new partner venue (such as `V-CAMPUS`) or a new organizer cannot be recorded unless a complete booking and session row exists for it. A new speaker cannot be stored on its own either, because speakers only exist inside `speaker_list` on a booking-session row.
- **Deletion Anomaly:** In row 6 (`booking_id = 105`, `session_code = 'SESS-D1'`), the event `Health Informatics 2025` appears only once. If that booking is canceled and deleted from the table, the only record that this event ever existed is permanently lost. (The venue `V-PARK` survives only by luck, because Booking `106` also uses it. A venue with a single booking would vanish together with that booking, and this is exactly the problem.)

### 2. Functional Dependencies
- `(booking_id, session_code) -> ticket_category, ticket_price, tickets_booked, speaker_list`
- `booking_id -> booking_date, event_title, organizer_id, organizer_name, organizer_email, venue_code, venue_name, venue_city, venue_capacity`
- `organizer_id -> organizer_name, organizer_email`
- `venue_code -> venue_name, venue_city, venue_capacity`

### 3. Normalization Progression

- **First Normal Form (1NF):** Removed the multi-valued comma-separated `speaker_list` column so every cell holds a single atomic value. Modeled speakers as a distinct `speakers` entity (`speaker_id`, `speaker_name`) and created a junction table `session_speakers` (`booking_id`, `session_code`, `speaker_id`) so each speaker assignment is stored as its own atomic row.
- **Second Normal Form (2NF):** Eliminated partial functional dependencies on the composite key `(booking_id, session_code)`. Moved booking-level attributes (`booking_date`, `event_title`, `organizer_id`, `organizer_name`, `organizer_email`, `venue_code`, `venue_name`, `venue_city`, `venue_capacity`) into a `bookings` table keyed by `booking_id`, leaving `booking_sessions` with only attributes dependent on the full composite key (`ticket_category`, `ticket_price`, `tickets_booked`).
- **Third Normal Form (3NF):** Eliminated transitive dependencies where non-key columns depended on other non-key columns. Extracted `organizer_name` and `organizer_email` into `organizers` (keyed by `organizer_id`), and extracted `venue_name`, `venue_city`, and `venue_capacity` into `venues` (keyed by `venue_code`), leaving `organizer_id` and `venue_code` as foreign keys in `bookings`.

### 4. Final Relational Schema Notation

Primary keys are underlined, and foreign keys are tagged `[FK]`.

- venues(<u>venue_code</u>, venue_name, venue_city, venue_capacity)
- organizers(<u>organizer_id</u>, organizer_name, organizer_email)
- bookings(<u>booking_id</u>, booking_date, event_title, booking_status, organizer_id [FK], venue_code [FK])
- booking_sessions(<u>booking_id</u> [FK], <u>session_code</u>, ticket_category, ticket_price, tickets_booked)
- speakers(<u>speaker_id</u>, speaker_name)
- session_speakers(<u>booking_id</u> [FK], <u>session_code</u> [FK], <u>speaker_id</u> [FK])

Foreign key targets: `bookings.organizer_id` → `organizers`, `bookings.venue_code` → `venues`, `booking_sessions.booking_id` → `bookings`, `session_speakers.speaker_id` → `speakers`. In `session_speakers`, `(booking_id, session_code)` together form one composite FK → `booking_sessions`.

**Note on `booking_status`:** This column is not part of the original flat table. It was added in the Task 2 schema as a new attribute of `bookings` (default `'CONFIRMED'`) and depends only on `booking_id`, so it does not affect the 3NF decomposition.

---

## Task 2: Schema Implementation (DDL)

Script: `task2_schema_ddl.sql`

**Output of `SHOW TABLES;`:**

```
+----------------------------+
| Tables_in_eventhub_midterm |
+----------------------------+
| booking_sessions           |
| bookings                   |
| event_booking_flat         |
| organizers                 |
| session_speakers           |
| speakers                   |
| venues                     |
+----------------------------+
7 rows in set (0.040 sec)
```

(`event_booking_flat` is the original seed table. The six normalized tables are the new ones.)

**`DESCRIBE venues;`**

```
+----------------+--------------+------+-----+---------+-------+
| Field          | Type         | Null | Key | Default | Extra |
+----------------+--------------+------+-----+---------+-------+
| venue_code     | varchar(20)  | NO   | PRI | NULL    |       |
| venue_name     | varchar(100) | NO   |     | NULL    |       |
| venue_city     | varchar(50)  | NO   |     | NULL    |       |
| venue_capacity | int          | NO   |     | NULL    |       |
+----------------+--------------+------+-----+---------+-------+
4 rows in set (0.064 sec)
```

**`DESCRIBE organizers;`**

```
+-----------------+--------------+------+-----+---------+-------+
| Field           | Type         | Null | Key | Default | Extra |
+-----------------+--------------+------+-----+---------+-------+
| organizer_id    | int          | NO   | PRI | NULL    |       |
| organizer_name  | varchar(100) | NO   |     | NULL    |       |
| organizer_email | varchar(100) | NO   | UNI | NULL    |       |
+-----------------+--------------+------+-----+---------+-------+
3 rows in set (0.018 sec)
```

**`DESCRIBE bookings;`**

```
+----------------+--------------+------+-----+-----------+-------+
| Field          | Type         | Null | Key | Default   | Extra |
+----------------+--------------+------+-----+-----------+-------+
| booking_id     | int          | NO   | PRI | NULL      |       |
| booking_date   | date         | NO   |     | NULL      |       |
| event_title    | varchar(150) | NO   |     | NULL      |       |
| booking_status | varchar(20)  | NO   |     | CONFIRMED |       |
| organizer_id   | int          | NO   | MUL | NULL      |       |
| venue_code     | varchar(20)  | NO   | MUL | NULL      |       |
+----------------+--------------+------+-----+-----------+-------+
6 rows in set (0.021 sec)
```

**`DESCRIBE booking_sessions;`**

```
+-----------------+--------------+------+-----+---------+-------+
| Field           | Type         | Null | Key | Default | Extra |
+-----------------+--------------+------+-----+---------+-------+
| booking_id      | int          | NO   | PRI | NULL    |       |
| session_code    | varchar(20)  | NO   | PRI | NULL    |       |
| ticket_category | varchar(50)  | NO   |     | NULL    |       |
| ticket_price    | decimal(8,2) | NO   |     | NULL    |       |
| tickets_booked  | int          | NO   |     | NULL    |       |
+-----------------+--------------+------+-----+---------+-------+
5 rows in set (0.026 sec)
```

**`DESCRIBE speakers;`**

```
+--------------+--------------+------+-----+---------+----------------+
| Field        | Type         | Null | Key | Default | Extra          |
+--------------+--------------+------+-----+---------+----------------+
| speaker_id   | int          | NO   | PRI | NULL    | auto_increment |
| speaker_name | varchar(100) | NO   | UNI | NULL    |                |
+--------------+--------------+------+-----+---------+----------------+
2 rows in set (0.027 sec)
```

**`DESCRIBE session_speakers;`**

```
+--------------+-------------+------+-----+---------+-------+
| Field        | Type        | Null | Key | Default | Extra |
+--------------+-------------+------+-----+---------+-------+
| booking_id   | int         | NO   | PRI | NULL    |       |
| session_code | varchar(20) | NO   | PRI | NULL    |       |
| speaker_id   | int         | NO   | PRI | NULL    |       |
+--------------+-------------+------+-----+---------+-------+
3 rows in set (0.024 sec)
```

**Brief explanation:** Primary keys, foreign keys (including the composite FK from `session_speakers` to `booking_sessions`), `NOT NULL`, `UNIQUE` (`organizer_email`, `speaker_name`), `DEFAULT` (`booking_status = 'CONFIRMED'`), and `CHECK` constraints (`venue_capacity > 0`, `ticket_price >= 0.00`, `tickets_booked > 0`) enforce the integrity rules of the 3NF design. The CHECK rules are confirmed by the rejected insert in Task 3.

---

## Task 3: Data Migration & Safe Changes (DML)

Script: `task3_dml_operations.sql`

**Row counts after migration (including the new `V-CAMPUS` venue):**

```
+--------+------------+----------+------------------+----------+------------------+
| venues | organizers | bookings | booking_sessions | speakers | session_speakers |
+--------+------------+----------+------------------+----------+------------------+
|      4 |          4 |        6 |                7 |        7 |               11 |
+--------+------------+----------+------------------+----------+------------------+
1 row in set (0.215 sec)
```

### Safe Change Loop 1: 10% price increase on tickets priced above 400.00

**Step 1: Preview the target rows**

```
+------------+--------------+-----------------+--------------+-----------------+
| booking_id | session_code | ticket_category | ticket_price | projected_price |
+------------+--------------+-----------------+--------------+-----------------+
|        101 | SESS-A1      | Standard        |       500.00 |          550.00 |
|        101 | SESS-A2      | VIP             |      1200.00 |         1320.00 |
|        105 | SESS-D1      | VIP             |      1500.00 |         1650.00 |
|        106 | SESS-D2      | Standard        |       600.00 |          660.00 |
+------------+--------------+-----------------+--------------+-----------------+
4 rows in set (0.007 sec)
```

**Step 2: Confirm the row count**

```
+------------------+
| target_row_count |
+------------------+
|                4 |
+------------------+
1 row in set (0.010 sec)
```

**Step 3: Execute the UPDATE**

```
Query OK, 4 rows affected (0.023 sec)
Rows matched: 4  Changed: 4  Warnings: 0
```

**Step 4: Verify**

```
+------------+--------------+-----------------+--------------+
| booking_id | session_code | ticket_category | ticket_price |
+------------+--------------+-----------------+--------------+
|        101 | SESS-A1      | Standard        |       550.00 |
|        101 | SESS-A2      | VIP             |      1320.00 |
|        105 | SESS-D1      | VIP             |      1650.00 |
|        106 | SESS-D2      | Standard        |       660.00 |
+------------+--------------+-----------------+--------------+
4 rows in set (0.004 sec)
```

The preview showed 4 rows, the UPDATE matched and changed exactly 4, and the verification shows the new prices.

### Safe Change Loop 2: Insert and delete the temporary venue `V-TEMP`

**Steps 1 and 2: Preview the row and confirm the count (1 row)**

```
+------------+-----------------------+------------+----------------+
| venue_code | venue_name            | venue_city | venue_capacity |
+------------+-----------------------+------------+----------------+
| V-TEMP     | Temporary Pop-Up Tent | Makati     |             50 |
+------------+-----------------------+------------+----------------+
1 row in set (0.009 sec)

+------------------+
| target_row_count |
+------------------+
|                1 |
+------------------+
1 row in set (0.005 sec)
```

**Step 3: Execute the DELETE using the primary key**

```
Query OK, 1 row affected (0.024 sec)
```

**Step 4: Verify (0 rows)**

```
Empty set (0.005 sec)
```

### Constraint protection test (negative ticket price)

Statement: `INSERT INTO booking_sessions (...) VALUES (101, 'SESS-ERR', 'Promo', -100.00, 2);`

```
ERROR 3819 (HY000): Check constraint 'chk_ticket_price' is violated.
```

The database rejected the insert, so the CHECK constraint protects the table from invalid prices.

---

## Task 4: Analytical Queries

Script: `task4_analytics.sql`

Note: these queries ran after the Task 3 price update, so prices reflect the 10% increase.

### Query 1: Compound filter with precedence

Parentheses group `VIP OR price > 500` so the AND with the date range applies to both conditions.

```
+------------+--------------+--------------+-----------------+--------------+----------------+
| booking_id | session_code | booking_date | ticket_category | ticket_price | tickets_booked |
+------------+--------------+--------------+-----------------+--------------+----------------+
|        101 | SESS-A1      | 2025-04-10   | Standard        |       550.00 |              4 |
|        101 | SESS-A2      | 2025-04-10   | VIP             |      1320.00 |              2 |
|        105 | SESS-D1      | 2025-04-20   | VIP             |      1650.00 |              1 |
+------------+--------------+--------------+-----------------+--------------+----------------+
3 rows in set (0.020 sec)
```

### Query 2: Scalar functions

`CONCAT` builds the contact card and `DATEDIFF` computes the days from each booking date until May 1, 2025.

```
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
```

### Query 3: Wildcards

`LIKE '%City'` OR `LIKE 'M%'` matches cities ending in "City" or starting with "M".

```
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-BAY      | Bayview Convention Hall | Manila      |            150 |
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
| V-METRO    | Metro Tech Auditorium   | Quezon City |            300 |
+------------+-------------------------+-------------+----------------+
3 rows in set (0.004 sec)
```

### Query 4: GROUP BY / HAVING

`HAVING SUM(tickets_booked) >= 5` filters categories after aggregation, which `WHERE` cannot do because `WHERE` runs before the groups exist. The VIP category (only 3 tickets in total) is filtered out.

```
+-----------------+----------------------+---------------+
| ticket_category | total_tickets_booked | gross_revenue |
+-----------------+----------------------+---------------+
| Standard        |                   18 |       8960.00 |
| Student         |                   10 |       2500.00 |
+-----------------+----------------------+---------------+
2 rows in set (0.010 sec)
```

---

## Task 5: Joins

Script: `task5_joins.sql`

### Query 1: 4-table INNER JOIN

Joins `bookings`, `organizers`, `venues`, and `booking_sessions` using primary key to foreign key `ON` conditions. It returns all 7 session rows, so the flat data is rebuilt without loss.

```
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| booking_id | session_code | event_title                 | organizer_name          | venue_name                   | ticket_category | tickets_booked | total_price |
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
|        101 | SESS-A1      | Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | Standard        |              4 |     2200.00 |
|        101 | SESS-A2      | Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | VIP             |              2 |     2640.00 |
|        102 | SESS-B1      | Urban Ecology Seminar       | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              5 |     1750.00 |
|        103 | SESS-A1      | AI & Cloud Infrastructure   | Innovate Campus Lab     | Metro Tech Auditorium        | Student         |             10 |     2500.00 |
|        104 | SESS-C1      | Community Climate Action    | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              3 |     1050.00 |
|        105 | SESS-D1      | Health Informatics 2025     | Digital Health Alliance | Greenfield Innovation Center | VIP             |              1 |     1650.00 |
|        106 | SESS-D2      | Telemedicine Implementation | Digital Health Alliance | Greenfield Innovation Center | Standard        |              6 |     3960.00 |
+------------+--------------+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
7 rows in set (0.020 sec)
```

### Query 2: Unbooked venues (LEFT JOIN ... IS NULL)

`LEFT JOIN ... WHERE b.booking_id IS NULL` keeps every venue, then filters to the ones with no matching booking. Only `V-CAMPUS` is idle.

```
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
+------------+-------------------------+-------------+----------------+
1 row in set (0.005 sec)
```

### Query 3: The "Silent Inner Join" trap

**Version A (flawed): `WHERE bs.ticket_category = 'VIP'`**

```
+------------+------------------------------+------------+--------------+-----------------+--------------+
| venue_code | venue_name                   | booking_id | session_code | ticket_category | ticket_price |
+------------+------------------------------+------------+--------------+-----------------+--------------+
| V-METRO    | Metro Tech Auditorium        |        101 | SESS-A2      | VIP             |      1320.00 |
| V-PARK     | Greenfield Innovation Center |        105 | SESS-D1      | VIP             |      1650.00 |
+------------+------------------------------+------------+--------------+-----------------+--------------+
2 rows in set (0.006 sec)
```

**Version B (correct): `AND bs.ticket_category = 'VIP'` inside the `ON` clause**

```
+------------+------------------------------+------------+--------------+-----------------+--------------+
| venue_code | venue_name                   | booking_id | session_code | ticket_category | ticket_price |
+------------+------------------------------+------------+--------------+-----------------+--------------+
| V-BAY      | Bayview Convention Hall      |        102 | NULL         | NULL            |         NULL |
| V-BAY      | Bayview Convention Hall      |        104 | NULL         | NULL            |         NULL |
| V-CAMPUS   | University Amphitheater      |       NULL | NULL         | NULL            |         NULL |
| V-METRO    | Metro Tech Auditorium        |        101 | SESS-A2      | VIP             |      1320.00 |
| V-METRO    | Metro Tech Auditorium        |        103 | NULL         | NULL            |         NULL |
| V-PARK     | Greenfield Innovation Center |        105 | SESS-D1      | VIP             |      1650.00 |
| V-PARK     | Greenfield Innovation Center |        106 | NULL         | NULL            |         NULL |
+------------+------------------------------+------------+--------------+-----------------+--------------+
7 rows in set (0.010 sec)
```

**Explanation of the difference:** Version A returned 2 rows (`V-METRO` and `V-PARK`), while Version B returned 7 rows covering all 4 venues. In a LEFT JOIN, venues with no match get NULL in the right-side columns. In Version A, the `WHERE` clause runs after the join, and `NULL = 'VIP'` is not true, so every NULL-extended row is thrown away. This removes `V-BAY` (no VIP sessions) and `V-CAMPUS` (no bookings at all), and the LEFT JOIN silently behaves like an INNER JOIN. In Version B, the VIP condition sits in the `ON` clause, so it only decides which sessions match. Venues without a VIP match are still preserved with NULLs, including `V-CAMPUS`. The rule: put conditions on the optional (right) side in `ON` when you need to keep the unmatched left rows, and use `WHERE` only when you intend to remove them.

---

## Task 6: Synthesis

Script: `task6_synthesis.sql`

### 1. Schema evolution

Added `venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'` and the constraint `chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'))` using `ALTER TABLE`.

```
Query OK, 4 rows affected (0.818 sec)
Records: 4  Duplicates: 0  Warnings: 0
```

Existing venues received the default value:

```
+------------+------------------------------+--------------+
| venue_code | venue_name                   | venue_status |
+------------+------------------------------+--------------+
| V-BAY      | Bayview Convention Hall      | ACTIVE       |
| V-CAMPUS   | University Amphitheater      | ACTIVE       |
| V-METRO    | Metro Tech Auditorium        | ACTIVE       |
| V-PARK     | Greenfield Innovation Center | ACTIVE       |
+------------+------------------------------+--------------+
4 rows in set (0.004 sec)
```

### 2. Targeted update using the primary key

Before:

```
+------------+------------------------------+--------------+
| venue_code | venue_name                   | venue_status |
+------------+------------------------------+--------------+
| V-PARK     | Greenfield Innovation Center | ACTIVE       |
+------------+------------------------------+--------------+
1 row in set (0.004 sec)
```

Update:

```
Query OK, 1 row affected (0.045 sec)
Rows matched: 1  Changed: 1  Warnings: 0
```

After:

```
+------------+------------------------------+--------------+
| venue_code | venue_name                   | venue_status |
+------------+------------------------------+--------------+
| V-PARK     | Greenfield Innovation Center | RENOVATION   |
+------------+------------------------------+--------------+
1 row in set (0.005 sec)
```

### 3. Constraint test (invalid status `'CLOSED'`)

```
ERROR 3819 (HY000): Check constraint 'chk_venue_status' is violated.
```

### 4. Integrated analytical report

Joins `venues`, `bookings`, and `booking_sessions`, filters to `ACTIVE` venues (so `V-PARK` is excluded after the renovation update), groups by venue, and uses `HAVING AVG(ticket_price) > 300.00`. `total_bookings_count` uses `COUNT(DISTINCT b.booking_id)` so it counts bookings rather than sessions.

```
+-------------------------+-------------+----------------------+-----------------+----------------------+---------------+
| venue_name              | venue_city  | total_bookings_count | total_attendees | average_ticket_price | total_revenue |
+-------------------------+-------------+----------------------+-----------------+----------------------+---------------+
| Metro Tech Auditorium   | Quezon City |                    2 |              16 |               706.67 |       7340.00 |
| Bayview Convention Hall | Manila      |                    2 |               8 |               350.00 |       2800.00 |
+-------------------------+-------------+----------------------+-----------------+----------------------+---------------+
2 rows in set (0.037 sec)
```

---

## Task 7: Self-Review & Reflection

### Self-Audit Checklist

- [x] Task 1: All 3 anomalies shown with examples from the flat table
- [x] Task 1: Functional dependencies fully listed; 1NF → 2NF → 3NF explained
- [x] Task 1: Final schema has PKs underlined and FKs tagged
- [x] Task 2: `task2_schema_ddl.sql` runs without errors (PK, FK, NOT NULL, UNIQUE, DEFAULT, CHECK)
- [x] Task 2: `SHOW TABLES` and `DESCRIBE` output captured
- [x] Task 3: Data migrated, including speakers and the junction table
- [x] Task 3: 4-step Safe Change Loop done for both the UPDATE and the DELETE
- [x] Task 3: Negative price insert rejected and the error message recorded
- [x] Task 4: All 4 queries run, with output saved in `task4_analytics.sql`
- [x] Task 5: 4-table INNER JOIN, `LEFT JOIN ... IS NULL` and Version A vs B written
- [x] Task 5: Explanation of the silent inner join trap included
- [x] Task 6: `ALTER TABLE` with DEFAULT and CHECK, `V-PARK` update, and `'CLOSED'` error recorded
- [x] Task 6: Integrated report runs
- [x] Repo: `midterm/` folder with all files, at least one commit per task, URL submitted to Moodle

### Reflection 1: Tradeoffs between the flat table and the 3NF schema

The flat table is simple to query. Everything is in one row, so a report needs no joins. But it costs integrity: `Metro Tech Auditorium` and its capacity of 300 were repeated across three rows, so one capacity change meant three edits. The 3NF schema stores each venue once in `venues`, so a change touches one row. A new venue like `V-CAMPUS` could be inserted on its own, which the flat table could not allow. The price is more tables and more joins. Task 5 needs a 4-table INNER JOIN to rebuild what one `SELECT` returned before.

### Reflection 2: Decisions that mattered most

Splitting `speaker_list` into `speakers` and `session_speakers` made the many-to-many link queryable, because each speaker is now one row instead of text to be parsed. Constraints such as `CHECK (ticket_price >= 0.00)` and `chk_venue_status` pushed data quality into the database, and the rejected negative price insert and the `'CLOSED'` update (Error 3819) showed this working. The Safe Change Loop, especially previewing the 4 target rows before the 10% price update, prevented unintended changes. In Task 5, Version B (condition in `ON`) kept `V-CAMPUS` visible, while Version A silently lost it.