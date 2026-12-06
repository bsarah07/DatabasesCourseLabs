-- Lab 8, Part 4: Task 15
USE rlms_perf;

-- Task 15 (a): original primary key (resId) + foreign keys
-- MySQL requires every unique key, including the primary key, to contain the
-- partitioning column: there is no global index across partitions, each partition
-- only enforces uniqueness locally, so two rows with the same resId could end up
-- in different partitions
-- error:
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
--     PRIMARY KEY (resId),
--     FOREIGN KEY (madeByPid)   REFERENCES Person(pid),
--     FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
--     FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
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


-- Task 15 (b): primary key (resId, plannedStart), foreign keys kept
-- partitioned InnoDB tables don't support foreign keys (checking them would need
-- lookups across partitions). Implication: MySQL no longer guarantees referential
-- integrity of madeByPid / projectCode / approverPid, the loading process or the
-- application has to. Also resId alone is no longer guaranteed unique.
-- error:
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


-- Task 15 (c): working version (no foreign keys)
-- plannedStart is DATETIME because RANGE COLUMNS does not accept TIMESTAMP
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

-- record the time of the fill
INSERT INTO ReservationP SELECT * FROM Reservation;


-- Task 16
EXPLAIN SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Task 16
SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Task 16
EXPLAIN SELECT COUNT(*) FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Task 16
SELECT COUNT(*) FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Task 16
EXPLAIN SELECT COUNT(*) FROM ReservationP WHERE MONTH(plannedStart) = 9;

-- Task 17
SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf' AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;

-- Task 17
ANALYZE TABLE ReservationP;

-- Task 17
SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf' AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;

-- Task 18
DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

-- Task 18
INSERT INTO ReservationP
SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

-- Task 18
ALTER TABLE ReservationP DROP PARTITION p2025q1;

