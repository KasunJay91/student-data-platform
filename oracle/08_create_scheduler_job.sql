-- =====================================================
-- 08_create_scheduler_job.sql
-- Create Oracle Scheduler job
-- Run as GOLD
-- =====================================================

BEGIN
    DBMS_SCHEDULER.DROP_JOB(
        job_name => 'GOLD.STUDENT_PLATFORM_ETL_JOB',
        force    => TRUE
    );
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -27475 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'GOLD.STUDENT_PLATFORM_ETL_JOB',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'GOLD.PKG_STUDENT_PLATFORM_ETL.RUN_ETL',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=DAILY;BYHOUR=7;BYMINUTE=0;BYSECOND=0',
        enabled         => TRUE,
        comments        => 'Daily ETL job for Student Data Platform'
    );
END;
/

SELECT
    owner,
    job_name,
    enabled,
    state,
    repeat_interval
FROM all_scheduler_jobs
WHERE owner = 'GOLD'
  AND job_name = 'STUDENT_PLATFORM_ETL_JOB';
