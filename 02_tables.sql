USE campus_sports_hall;

CREATE TABLE Members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    joined_on DATE NOT NULL DEFAULT (CURRENT_DATE),
    tier ENUM('student','staff','community') NOT NULL DEFAULT 'student',
    member_status ENUM('active','suspended','closed') NOT NULL DEFAULT 'active',
    CONSTRAINT uq_member_email UNIQUE (email),
    CONSTRAINT chk_member_email CHECK (email LIKE '%_@_%:__%'),
    CONSTRAINT chk_member_phone CHECK (phone REGEXP '^0[0-9]{9}$')
) ENGINE=InnoDB;

CREATE TABLE Facilities(
    facility_id INT AUTO_INCREMENT PRIMARY KEY,
    facility_name VARCHAR(60) NOT NULL,
    address VARCHAR(120) NOT NULL,
    capacity SMALLINT NOT NULL,
    opening_time TIME NOT NULL,
    closing_time TIME NOT NULL,
    facility_status ENUM('open','maintenance','closed') NOT NULL DEFAULT 'open',
    CONSTRAINT uq_facility_name UNIQUE (facility_name),
    CONSTRAINT chk_capacity CHECK (capacity BETWEEN 1 AND 500),
    CONSTRAINT chk_facility_hours CHECK (closing_time > opening_time)
) ENGINE=InnoDB;

CREATE TABLE Sports (
    sport_id INT AUTO_INCREMENT PRIMARY KEY,
    sport_name VARCHAR(60) NOT NULL,
    per_hour_rate DECIMAL(8,2) NOT NULL,
    max_players SMALLINT NOT NULL,
    CONSTRAINT uq_sport_name UNIQUE (sport_name),
    CONSTRAINT chk_rate CHECK (per_hour_rate >= 0),
    CONSTRAINT chk_players CHECK (max_players BETWEEN 1 AND 40)
) ENGINE=InnoDB;

CREATE TABLE Facility_Sport (
    facility_id INT NOT NULL,
    sport_id INT NOT NULL,
    PRIMARY KEY (facility_id, sport_id),
    CONSTRAINT fk_fs_facility FOREIGN KEY (facility_id)
    REFERENCES Facilities (facility_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_fs_sport FOREIGN KEY (sport_id)
    REFERENCES Sports (sport_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    facility_id INT NOT NULL,
    sport_id INT NOT NULL,
    booked_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    attendees SMALLINT NOT NULL DEFAULT 1,
    status ENUM('booked','cancelled','attended','no_show') NOT NULL DEFAULT 'booked',
    total_cost DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_bk_facility_sport (facility_id, sport_id),
    CONSTRAINT chk_booking_times CHECK (end_time > start_time),
    CONSTRAINT chk_attendees CHECK (attendees BETWEEN 1 AND 500),
    CONSTRAINT fk_bk_member FOREIGN KEY (member_id)
    REFERENCES Members (member_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bk_facility FOREIGN KEY (facility_id)
    REFERENCES Facilities (facility_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bk_sport FOREIGN KEY (sport_id)
    REFERENCES Sports (sport_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bk_fs FOREIGN KEY (facility_id, sport_id)
    REFERENCES Facility_Sport (facility_id, sport_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    method ENUM('card','cash','trasfer','eft') NOT NULL,
    payment_status ENUM('pending','paid','refunded') NOT NULL DEFAULT 'paid',
    paid_on DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_pay_booking UNIQUE (booking_id),
    CONSTRAINT chk_amount CHECK (amount > 0),
    CONSTRAINT fk_pay_booking FOREIGN KEY (booking_id)
    REFERENCES Bookings (booking_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Booking_Log (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    action_type ENUM('created','cancelled','updated','attended','no_show') NOT NULL,
    old_status ENUM('created','cancelled','updated','attended','no_show') NULL,
    new_status ENUM('created','cancelled','updated','attended','no_show') NULL,
    changed_by VARCHAR(100) NOT NULL DEFAULT 'system',
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_log_transition CHECK (new_status IS NULL OR new_status <> old_status)
) ENGINE=InnoDB;