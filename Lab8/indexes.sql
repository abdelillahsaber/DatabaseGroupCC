
USE rlms_perf;

-- Task 8
CREATE INDEX ix_status ON Reservation (status);

-- Task 9
DROP INDEX ix_status ON Reservation;

-- Task 10
CREATE INDEX ix_status_start ON Reservation (status, plannedStart);

-- Task 10
DROP INDEX ix_status_start ON Reservation;

-- Task 10
CREATE INDEX ix_start_status ON Reservation (plannedStart, status);

-- Task 10
DROP INDEX ix_start_status ON Reservation;

-- Task 11
CREATE INDEX ix_cover ON Reservation (status, plannedStart, plannedEnd);
