-- 00_begin.sql - opens the load transaction. Run first, same tab throughout.
USE campus_sports_hall;
SET autocommit = 0;
SET @enforce_future = 0;
SET @changed_by = 'seed';
START TRANSACTION;
