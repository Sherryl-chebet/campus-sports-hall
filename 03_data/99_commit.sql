-- 99_commit.sql - only after 98_verify passes.
SET @enforce_future = 1;
SET autocommit = 1;
COMMIT;
