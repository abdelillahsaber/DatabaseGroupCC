
USE rlms_perf;

SHOW VARIABLES LIKE 'innodb_file_per_table';

SELECT FILE_NAME FROM information_schema.FILES WHERE FILE_NAME LIKE '%rlms_perf%';

SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%' ORDER BY FILE_SIZE DESC;

SELECT index_name, ROUND(SUM(stat_value)*16384/1048576) AS sizeMB
FROM mysql.innodb_index_stats
WHERE database_name = 'rlms_perf' AND table_name = 'reservation' AND stat_name = 'size'
GROUP BY index_name;


CREATE TABLESPACE rlms_arch
    ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

CREATE TABLE ReservationArchive2025Q1 (
    resId        INT PRIMARY KEY,
    plannedStart DATETIME    NOT NULL,
    plannedEnd   TIMESTAMP   NOT NULL,
    status       VARCHAR(20) NOT NULL,
    madeByPid    INT         NOT NULL
) TABLESPACE rlms_arch;

INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation WHERE plannedStart < '2025-04-01';

SELECT COUNT(*) FROM ReservationArchive2025Q1;    

SELECT NAME, SPACE_TYPE FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';                          

SELECT FILE_NAME, TABLESPACE_NAME FROM information_schema.FILES
WHERE TABLESPACE_NAME = 'rlms_arch';            


ALTER TABLE ReservationP TABLESPACE rlms_arch;
