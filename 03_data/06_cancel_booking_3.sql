-- 06_cancel_booking_3.sql - triggers the audit log via trg_booking_au.
UPDATE Bookings SET status = 'cancelled' WHERE booking_id = 3;
