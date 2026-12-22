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
