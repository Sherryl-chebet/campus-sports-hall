-- 02_facilities.sql - parent. Four venues; closing always after opening.
INSERT INTO Facilities (facility_id, facility_name, address, capacity, opening_time, closing_time) VALUES
  (1,'Hall A','Sports Centre, Level 1',40,'07:00','22:00'),
  (2,'Squash Court 1','Sports Centre, Level 2',4,'07:00','22:00'),
  (3,'Studio','Sports Centre, Level 2',20,'08:00','21:00'),
  (4,'Outdoor Pitch','North Campus',22,'07:00','19:00');
