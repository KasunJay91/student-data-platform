# Pipeline Runbook

## Purpose

This runbook explains how to run, monitor, and troubleshoot the Student Data Platform ETL pipeline.

## Main ETL Package

```sql
gold.pkg_student_platform_etl
```

## Main Procedure

```sql
BEGIN
    gold.pkg_student_platform_etl.run_etl;
END;
/
```

## Scheduler Job

```sql
GOLD.STUDENT_PLATFORM_ETL_JOB
```

## Manual Pipeline Run

Run as GOLD:

```sql
BEGIN
    gold.pkg_student_platform_etl.run_etl;
END;
/
```

## Check ETL Logs

```sql
SELECT *
FROM gold.etl_audit_log
ORDER BY audit_id DESC;
```

## Check Scheduler Job

```sql
SELECT
    owner,
    job_name,
    enabled,
    state,
    repeat_interval
FROM all_scheduler_jobs
WHERE owner = 'GOLD'
  AND job_name = 'STUDENT_PLATFORM_ETL_JOB';
```

## Manually Run Scheduler Job

```sql
BEGIN
    DBMS_SCHEDULER.RUN_JOB(
        job_name => 'GOLD.STUDENT_PLATFORM_ETL_JOB',
        use_current_session => FALSE
    );
END;
/
```

## Check Scheduler Run History

```sql
SELECT
    owner,
    job_name,
    status,
    actual_start_date,
    run_duration,
    error#,
    additional_info
FROM all_scheduler_job_run_details
WHERE owner = 'GOLD'
  AND job_name = 'STUDENT_PLATFORM_ETL_JOB'
ORDER BY actual_start_date DESC;
```

## Common Issues

### Package is invalid

```sql
SHOW ERRORS PACKAGE gold.pkg_student_platform_etl;
SHOW ERRORS PACKAGE BODY gold.pkg_student_platform_etl;
```

### GOLD cannot read BRONZE tables

```sql
GRANT SELECT ON bronze.raw_students TO gold;
```

### GOLD cannot insert into SILVER tables

```sql
GRANT SELECT, INSERT, DELETE ON silver.students TO gold;
```

### No rows inserted into GOLD

```sql
SELECT COUNT(*) FROM bronze.raw_students;
SELECT COUNT(*) FROM silver.students;
SELECT COUNT(*) FROM gold.dim_student;
```
