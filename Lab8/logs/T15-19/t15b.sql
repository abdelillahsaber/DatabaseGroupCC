USE rlms_perf;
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
    PRIMARY KEY (resId, plannedStart),
    FOREIGN KEY (madeByPid)   REFERENCES Person(pid),
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
    FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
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