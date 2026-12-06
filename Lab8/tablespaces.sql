USE rlms_perf;

-- Task 19
SHOW VARIABLES LIKE 'innodb_file_per_table';

-- Task 19
SELECT FILE_NAME FROM information_schema.FILES
WHERE FILE_NAME LIKE '%rlms_perf%';

-- Task 19
SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%' ORDER BY FILE_SIZE DESC;

-- Task 20
CREATE TABLESPACE rlms_arch
ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

-- Task 20
CREATE TABLE ReservationArchive2025Q1 (
  resId INT PRIMARY KEY,
  plannedStart DATETIME NOT NULL,
  plannedEnd TIMESTAMP NOT NULL,
  status VARCHAR(20) NOT NULL,
  madeByPid INT NOT NULL
) TABLESPACE rlms_arch;

-- Task 20
INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation WHERE plannedStart < '2025-04-01';

-- Task 20
SELECT NAME, SPACE_TYPE
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Task 20
ALTER TABLE ReservationP TABLESPACE rlms_arch;
