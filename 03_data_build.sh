cat > 03_data/00_begin.sql <<'EOF'
-- 00_begin.sql - opens the load transaction. Run first, same tab throughout.
USE campus_sports_hall;
SET autocommit = 0;
SET @enforce_future = 0;
SET @changed_by = 'seed';
START TRANSACTION;
EOF

cat > 03_data/01_members.sql <<'EOF'
-- 01_members.sql - parent. Five members, no dependencies.
INSERT INTO Members (member_id, full_name, email, phone, joined_on, tier) VALUES
  (1,'Ayesha Khan','ayesha.khan@campus.ac.za','0712345678','2025-02-10','student'),
  (2,'Thabo Nkosi','thabo.nkosi@campus.ac.za','0723456789','2025-01-15','staff'),
  (3,'Lerato Dlamini','lerato.dlamini@campus.ac.za','0734567890','2025-03-01','student'),
  (4,'Sipho Mahlangu','sipho.mahlangu@campus.ac.za','0745678901','2025-01-05','community'),
  (5,'Nadia Patel','nadia.patel@campus.ac.za','0756789012','2025-04-12','student');
EOF

cat > 03_data/02_facilities.sql <<'EOF'
-- 02_facilities.sql - parent. Four venues; closing always after opening.
INSERT INTO Facilities (facility_id, facility_name, address, capacity, opening_time, closing_time) VALUES
  (1,'Hall A','Sports Centre, Level 1',40,'07:00','22:00'),
  (2,'Squash Court 1','Sports Centre, Level 2',4,'07:00','22:00'),
  (3,'Studio','Sports Centre, Level 2',20,'08:00','21:00'),
  (4,'Outdoor Pitch','North Campus',22,'07:00','19:00');
EOF

cat > 03_data/03_sports.sql <<'EOF'
-- 03_sports.sql - parent. Rates are DECIMAL, never float.
INSERT INTO Sports (sport_id, sport_name, per_hour_rate, max_players) VALUES
  (1,'Badminton',120.00,4),
  (2,'Squash',90.00,2),
  (3,'Yoga',80.00,20),
  (4,'5-a-side Football',250.00,10),
  (5,'Table Tennis',60.00,4);
EOF

cat > 03_data/04_facility_sport.sql <<'EOF'
-- 04_facility_sport.sql - junction. Only pairs the venues actually offer.
INSERT INTO Facility_Sport (facility_id, sport_id) VALUES
  (1,1),(2,2),(3,3),(4,4),(1,5),(4,1);
EOF

cat > 03_data/05_bookings.sql <<'EOF'
-- 05_bookings.sql - child of members, facilities, sports, facility_sport.
-- Status omitted so it defaults to 'booked'; total_cost computed by trigger.
INSERT INTO Bookings
  (booking_id, member_id, facility_id, sport_id, booked_date, start_time, end_time, attendees)
VALUES
  (1, 1,1,1,'2025-03-10','18:00','19:00',12),
  (2, 5,1,1,'2025-03-17','17:00','18:00', 8),
  (3, 2,3,3,'2025-02-20','09:00','10:00', 6),
  (4, 3,1,1,CURDATE(),   '14:00','15:00',18),
  (5, 2,2,2,CURDATE(),   '16:00','17:00', 2),
  (6, 4,4,4,'2025-04-02','10:00','11:00',14),
  (7, 1,1,5,'2025-04-05','12:00','13:00',10),
  (8, 4,1,1,'2025-03-22','14:00','15:00',20),
  (9, 5,2,2,CURDATE(),   '08:00','09:00', 3),
  (10,2,3,3,CURDATE(),   '12:00','13:00', 9);
EOF

cat > 03_data/06_cancel_booking_3.sql <<'EOF'
-- 06_cancel_booking_3.sql - triggers the audit log via trg_booking_au.
UPDATE Bookings SET status = 'cancelled' WHERE booking_id = 3;
EOF

cat > 03_data/07_payments.sql <<'EOF'
-- 07_payments.sql - grandchild. Nine rows; booking 3 is cancelled, so no payment.
-- Amounts equal each booking's computed total_cost.
INSERT INTO Payments (payment_id, booking_id, amount, method, paid_on) VALUES
  (1,1,120.00,'card','2025-03-09 20:14:00'),
  (2,2,120.00,'cash','2025-03-16 11:02:00'),
  (3,4,120.00,'transfer','2026-12-19 09:05:00'),
  (4,5, 90.00,'card','2026-12-19 09:10:00'),
  (5,6,250.00,'card','2025-04-01 16:40:00'),
  (6,7, 60.00,'cash','2025-04-04 10:20:00'),
  (7,8,120.00,'transfer','2025-03-21 13:15:00'),
  (8,9, 90.00,'card','2026-12-19 08:40:00'),
  (9,10,80.00,'cash','2026-12-19 11:55:00');
EOF

cat > 03_data/98_verify.sql <<'EOF'
-- 98_verify.sql - inside the transaction. All integrity checks must return 0 rows.
SELECT 'Members' t, COUNT(*) n FROM Members
UNION ALL SELECT 'Facilities', COUNT(*) FROM Facilities
UNION ALL SELECT 'Sports', COUNT(*) FROM Sports
UNION ALL SELECT 'Facility_Sport', COUNT(*) FROM Facility_Sport
UNION ALL SELECT 'Bookings', COUNT(*) FROM Bookings
UNION ALL SELECT 'Payments', COUNT(*) FROM Payments
UNION ALL SELECT 'Booking_Log', COUNT(*) FROM Booking_Log;

SELECT b.booking_id FROM Bookings b
LEFT JOIN Facility_Sport fs ON fs.facility_id=b.facility_id AND fs.sport_id=b.sport_id
WHERE fs.facility_id IS NULL;

SELECT b.booking_id, b.total_cost, p.amount FROM Bookings b
JOIN Payments p ON p.booking_id=b.booking_id WHERE b.total_cost <> p.amount;
EOF

cat > 03_data/99_commit.sql <<'EOF'
-- 99_commit.sql - only after 98_verify passes.
SET @enforce_future = 1;
SET autocommit = 1;
COMMIT;
EOF
