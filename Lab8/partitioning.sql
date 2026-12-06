USE rlms_perf;

-- TASK 15 (a): keep PRIMARY KEY (resId) as in the original table
-- Error: ERROR 1503 (HY000): A PRIMARY KEY must include all columns in the
--        table's partitioning function (prefixed columns are not considered).
-- Why: each partition has its own index and MySQL has no global index across
--      partitions. It can only check uniqueness inside the partition where a
--      row lands, so every unique key must contain the partitioning column.
--      Otherwise two rows with the same resId could sit in different
--      partitions and both be accepted.

-- CREATE TABLE ReservationP (
--     resId        INT          NOT NULL,
--     submissionTS TIMESTAMP    NOT NULL,
--     plannedStart DATETIME     NOT NULL,
--     plannedEnd   TIMESTAMP    NOT NULL,
--     purpose      VARCHAR(255) NOT NULL,
--     status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
--     madeByPid    INT          NOT NULL,
--     projectCode  VARCHAR(50)  NOT NULL,
--     approverPid  INT,
--     PRIMARY KEY (resId)
-- )
-- PARTITION BY RANGE COLUMNS (plannedStart) (
--     PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
--     PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
--     PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
--     PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
--     PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
--     PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
--     PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
--     PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
--     PARTITION pmax    VALUES LESS THAN (MAXVALUE)
-- );


-- TASK 15 (b): primary key fixed, but the three foreign keys kept
-- Error: ERROR 1506 (HY000): Foreign keys are not yet supported in
--        conjunction with partitioning
-- Why: InnoDB does not support foreign keys on partitioned tables.
-- Implication for data integrity in partitioned MySQL tables: 
--      in a partitioned MySQL table the database no longer enforces referential integrity. A row could reference a Person
--      or project that does not exist and nothing would stop it.

-- CREATE TABLE ReservationP (
--     resId        INT          NOT NULL,
--     submissionTS TIMESTAMP    NOT NULL,
--     plannedStart DATETIME     NOT NULL,
--     plannedEnd   TIMESTAMP    NOT NULL,
--     purpose      VARCHAR(255) NOT NULL,
--     status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
--     madeByPid    INT          NOT NULL,
--     projectCode  VARCHAR(50)  NOT NULL,
--     approverPid  INT,
--     PRIMARY KEY (resId, plannedStart),
--     FOREIGN KEY (madeByPid)   REFERENCES Person(pid),
--     FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
--     FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
-- )
-- PARTITION BY RANGE COLUMNS (plannedStart) (
--     'the same as (a)'
-- );

-- TASK 15 (c):
CREATE TABLE ReservationP (
    resId        INT          NOT NULL,
    submissionTS TIMESTAMP    NOT NULL,
    plannedStart DATETIME     NOT NULL,
    plannedEnd   TIMESTAMP    NOT NULL,
    purpose      VARCHAR(255) NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
    madeByPid    INT          NOT NULL,
    projectCode  VARCHAR(50)  NOT NULL,
    approverPid  INT,
    PRIMARY KEY (resId, plannedStart)
)
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);

INSERT INTO ReservationP SELECT * FROM Reservation;

-- Task 16:
-- 1:
EXPLAIN SELECT COUNT(*) FROM ReservationP WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';
-- 2:
SELECT COUNT(*) FROM ReservationP WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';
-- 3:
SELECT COUNT(*) FROM Reservation IGNORE INDEX(ix_cover) WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';
-- 4:
EXPLAIN SELECT COUNT(*) FROM ReservationP WHERE MONTH(plannedStart) = 9;
-- partitions: p2025q1,p2025q2,p2025q3,p2025q4,p2026q1,p2026q2,p2026q3,p2026q4,pmax
-- 5: State the rule: what must a predicate look like for pruning to work?
-- for pruning to work, the predicate must compare the bare
-- partitioning column (plannedStart) directly with constants (=, <, <=, >,
-- >=, BETWEEN, IN), with no function around the column.


-- Task 17:

-- Several counts are wrong or zero — why?
-- The TABLE_ROWS column is not an exact count. InnoDB does not count every row in each partition,
-- It looks at a small sample of the index pages and guesses the total from that sample.
-- Which lecture warning about query tuning does this illustrate? 
-- slide 46 [Tuning Queries and Views • If a query runs slower than expected, check if an index 
-- needs to be rebuilt, or if statistics are too old.] 
 

-- Task 18:
-- (a):
DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

INSERT INTO ReservationP SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

SELECT COUNT(*) FROM ReservationP;

-- (b):
SELECT COUNT(*) FROM ReservationP PARTITION (p2025q1);  

ALTER TABLE ReservationP DROP PARTITION p2025q1;

SELECT COUNT(*) FROM ReservationP;

