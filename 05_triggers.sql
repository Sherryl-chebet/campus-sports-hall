USE campus_sports_hall;

DELIMITER //

CREATE TRIGGER trg_booking_bi
BEFORE INSERT ON Bookings
FOR EACH ROW
BEGIN
    DECLARE v_rate DECIMAL (8,2);
    DECLARE v_cap SMALLINT;
    DECLARE v_open TIME;
    DECLARE v_close TIME;
    DECLARE v_conflict INT;
    
    SELECT per_hour_rate 
    INTO v_rate 
    FROM Sports 
    WHERE sport_id = NEW.sport_id;
    
    SELECT capacity, opening_time, closing_time  
    INTO v_cap, v_open, v_close 
    FROM Facilities
    WHERE facility_id = NEW.facility_id;

    IF COALESCE(@enforce_future, 1) = 1 AND NEW.booked_date < CURDATE() THEN 
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking date is in the past';
    END IF;

    IF NEW.start_time < v_open OR NEW.end_time > v_close THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking falls outside facility opening hours';
    END IF;

    IF NEW.attendees > v_cap THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Attendees exceed facility capacity';
    END IF;

    IF NEW.status = 'booked' THEN

        SELECT COUNT(*) INTO v_conflict FROM Bookings
        WHERE facility_id = NEW.facility_id AND booked_date =NEW.booked_date
        AND status = 'booked'
        AND NEW.start_time < end_time AND NEW.end_time > start_time;
        
        IF v_conflict > 0 THEN
            SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = 'Time slot overlaps an existing booking';
        END IF;

    END IF;

    SET NEW.total_cost = ROUND(v_rate * (TIME_TO_SEC(TIMEDIFF(NEW.end_time, NEW.start_time)) / 3600), 2);
END //

CREATE TRIGGER trg_booking_bu
BEFORE UPDATE ON Bookings
FOR EACH ROW
BEGIN
    DECLARE v_rate DECIMAL(8,2);
    DECLARE v_cap SMALLINT;
    DECLARE v_open TIME;
    DECLARE v_close TIME;
    DECLARE v_conflict INT;

    IF NOT (NEW.facility_id <=> OLD.facility_id AND NEW.sport_id <=> OLD.sport_id
        AND NEW.start_time <=> OLD.start_time AND NEW.end_time <=> OLD.end_time
        AND NEW.booked_date <=> OLD.booked_date AND NEW.attendees <=> OLD.attendees) THEN

        SELECT per_hour_rate 
        INTO v_rate 
        FROM Sports 
        WHERE sport_id = NEW.sport_id;

        SELECT capacity, opening_time, closing_time 
        INTO v_cap, v_open,v_close
        FROM Facilities
        WHERE facility_id = NEW.facility_id;

        IF NEW.start_time < v_open OR NEW.end_time > v_close THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking falls outside facility opening hours';
        END IF;

        IF NEW.attendees > v_cap THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendees exceed facility capacity';
        END IF;

        IF NEW.status = 'booked' THEN

            SELECT COUNT(*) 
            INTO v_conflict 
            FROM Bookings
            WHERE facility_id = NEW.facility_id AND booked_date = NEW.booked_date
            AND status = 'booked' AND bpoking_id <> OLD.booking_id
            AND NEW.start_time < end_time AND NEW.end_time > start_time;
            
            IF v_conflict > 0 THEN
                SIGNAL SQLSTATE '45000' 
                SET MESSAGE_TEXT = 'Time slot overlaps an existing booking';
            END IF;

        END IF;

        SET NEW.total_cost = ROUND(v_rate * (TIME_TO_SEC(TIMEDIFF(NEW.end_time, NEW.start_time)) / 3600), 2);
    END IF;
END //

CREATE TRIGGER trg_booking_ai
AFTER INSERT ON Bookings
FOR EACH ROW
BEGIN
    INSERT INTO Booking_Log (booking_id, action_type, old_status, new_status, changed_by)
    VALUES (NEW.booking_id, 'created', NULL, NEW.status, COALESCE(@changed_by, 'system'));
END //

CREATE TRIGGER trg_booking_au
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    INSERT INTO Booking_Log (booking_id, action_type, old_status, new_status, changed_by)
    VALUES (NEW.booking_id,
            CASE NEW.status WHEN 'cancelled' THEN 'cancelled'
                            WHEN 'attended'  THEN 'attended'
                            WHEN 'no_show'   THEN 'no_show'
                            ELSE 'updated' END,
            OLD.status, NEW.status, COALESCE(@changed_by, 'system'));
  END IF;
END //

DELIMITER ;