USE campus_sports_hall;

CREATE INDEX idx_bookings_date ON Bookings (booked_date, facility_id);
CREATE INDEX idx_bookings_member ON Bookings (member_id, booked_date);
CREATE INDEX idx_bookings_status ON Bookings (status, booked_date);
CREATE INDEX idx_payments_paid_on ON Payments (paid_on);
CREATE INDEX idx_payments_method ON Payments (method, paid_on);
CREATE INDEX idx_facilities_cap ON Facilities (capacity);
CREATE INDEX idx_log_booking ON Booking_Log (booking_id, changed_at);