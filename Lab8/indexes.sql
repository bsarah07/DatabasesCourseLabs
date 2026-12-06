-- Lab 8, Part 3: Tasks 10-11
USE rlms_perf;

# task 8 / 9
CREATE INDEX ix_status ON Reservation ( status ) ;

#W1 EXPLAIN 
EXPLAIN
SELECT *
FROM Reservation
WHERE resId = 654321;

#W2 EXPLAIN
EXPLAIN FORMAT=TRADITIONAL
SELECT COUNT(*),
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd))
FROM Reservation 
WHERE status = 'Completed' 
  AND plannedStart >= '2026-09-01'
  AND plannedStart < '2026-10-01';

#W2 EXPLAIN ANALYZE
EXPLAIN ANALYZE
SELECT COUNT(*),
AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd))
FROM Reservation
WHERE status = 'Completed'
AND plannedStart >= '2026-09-01 00:00:00'
AND plannedStart < '2026-10-01 00:00:00';




-- we then decided to drop the index for reasons stated in the report
DROP INDEX ix_status ON Reservation ;


-- Task 10: two candidate orders for W2 (equality on status, range on plannedStart)
-- rule: equality columns first, then the range column. With (status, plannedStart)
-- the index is already narrowed to status = 'Completed' and the date range is one
-- contiguous slice inside it. With (plannedStart, status) the scan covers the whole
-- date range and status can only be checked entry by entry.
-- (check against your EXPLAIN / EXPLAIN ANALYZE)

-- Task 10: composite index (status, plannedStart)
CREATE INDEX ix_status_start ON Reservation (status, plannedStart);

EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

EXPLAIN ANALYZE
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- 3 runs
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

DROP INDEX ix_status_start ON Reservation;


-- Task 10: composite index (plannedStart, status)
CREATE INDEX ix_start_status ON Reservation (plannedStart, status);

EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

EXPLAIN ANALYZE
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- 3 runs
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

DROP INDEX ix_start_status ON Reservation;


-- Task 11: covering index
-- W2 only uses status, plannedStart and plannedEnd, which are all in the index,
-- so it can be answered from the index alone (no lookup in the base table).
-- Without plannedEnd, every matching entry would need one lookup to read it.
CREATE INDEX ix_cover ON Reservation (status, plannedStart, plannedEnd);

EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

EXPLAIN ANALYZE
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- 3 runs
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- Task 12: is the index on disk or in memory?
-- compare the buffer pool size with the size of the Reservation tablespace
SELECT @@innodb_buffer_pool_size / 1048576 AS bufferPoolMB;

SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%' ORDER BY FILE_SIZE DESC;

SELECT index_name,
       ROUND(SUM(stat_value) * 16384 / 1048576) AS sizeMB
FROM mysql.innodb_index_stats
WHERE database_name = 'rlms_perf'
  AND table_name    = 'Reservation'
  AND stat_name     = 'size'
GROUP BY index_name;

-- restart the MySQL server here (manual, it empties the buffer pool), then reconnect
USE rlms_perf;

-- pages of ix_cover in memory before W2
SELECT COUNT(*) FROM information_schema.INNODB_BUFFER_PAGE
WHERE INDEX_NAME = 'ix_cover';

-- W2 cold: its pages are read from disk into the buffer pool
-- W2 only touches the part of ix_cover for 'Completed' in September 2026,
-- so it loads a small fraction of the index pages
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- pages after the cold run
SELECT COUNT(*) FROM information_schema.INNODB_BUFFER_PAGE
WHERE INDEX_NAME = 'ix_cover';

-- W2 warm (2 runs): the pages are already in the buffer pool, read from memory
-- on a magnetic disk the cold run would be slower (seek time on each random read)
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';


-- Task 13: effect of the indexes on W3
-- on Reservation W3 only needs resId, status and plannedStart, and an InnoDB
-- secondary index also stores the primary key, so ix_cover can serve that side
-- of the join
-- compare the plan with the W3 baseline from Part 2
EXPLAIN
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

EXPLAIN ANALYZE
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

-- 3 runs
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;


-- Task 14: W3 (joins) vs W4 (nested IN subqueries)
-- look for semijoin operators in the W4 plan: if they appear, the optimizer
-- rewrote the subqueries into joins (the lecture advises avoiding nested queries)
EXPLAIN
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

EXPLAIN
SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

EXPLAIN FORMAT=TREE
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

EXPLAIN FORMAT=TREE
SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

EXPLAIN ANALYZE
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

EXPLAIN ANALYZE
SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

-- W3, 3 runs
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

-- W4, 3 runs
SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

