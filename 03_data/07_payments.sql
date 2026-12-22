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
