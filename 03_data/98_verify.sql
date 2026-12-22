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
