# Student Data Platform

## Project Overview

This project demonstrates an end-to-end student data platform using Oracle Database.

It uses a Bronze, Silver, and Gold architecture to ingest, clean, transform, and serve student data for analytics and reporting.

## Business Problem

Educational institutions need trusted student data for reporting on:

- Student enrollment
- Student performance
- Attendance
- Payments
- Student risk

Raw data is often inconsistent and not immediately suitable for reporting. This project creates a structured ETL pipeline to turn raw data into analytics-ready tables.

## Architecture

```text
Raw Source Data
        ↓
BRONZE
Raw tables
        ↓
SILVER
Cleaned/staged tables
        ↓
GOLD
Dimensions, facts, and marts
        ↓
Reporting / BI
```

## Technology Used

- Oracle Database
- Oracle SQL Developer
- PL/SQL Packages
- Oracle DBMS_SCHEDULER
- SQL
- Dimensional modeling

## Project Structure

```text
student-data-platform/
│
├── oracle/
│   ├── 01_create_schemas.sql
│   ├── 02_create_tables_bronze.sql
│   ├── 03_create_tables_silver.sql
│   ├── 04_create_tables_gold.sql
│   ├── 05_create_etl_audit_log.sql
│   ├── 05a_grants.sql
│   ├── 06_pkg_student_platform_etl_spec.sql
│   ├── 07_pkg_student_platform_etl_body.sql
│   ├── 08_create_scheduler_job.sql
│   ├── 09_test_etl_pipeline.sql
│   └── 10_insert_sample_bronze_data.sql
│
├── docs/
│   ├── architecture.md
│   ├── data_dictionary.md
│   └── pipeline_runbook.md
│
└── README.md
```

## Layers

### Bronze

Stores raw source data.

### Silver

Stores cleaned and standardised data.

### Gold

Stores analytics-ready data warehouse tables:

- Dimensions
- Facts
- Reporting marts

## ETL Automation

The ETL pipeline is implemented in:

```sql
gold.pkg_student_platform_etl
```

Main procedure:

```sql
gold.pkg_student_platform_etl.run_etl
```

The pipeline is scheduled using Oracle Scheduler:

```sql
GOLD.STUDENT_PLATFORM_ETL_JOB
```

## ETL Steps

1. Load Bronze to Silver
2. Clean and standardise data
3. Load Silver to Gold
4. Build dimensions and facts
5. Build student performance mart
6. Write audit logs

## Execution Order

1. `oracle/01_create_schemas.sql`
2. `oracle/02_create_tables_bronze.sql`
3. `oracle/03_create_tables_silver.sql`
4. `oracle/04_create_tables_gold.sql`
5. `oracle/05_create_etl_audit_log.sql`
6. `oracle/05a_grants.sql`
7. `oracle/06_pkg_student_platform_etl_spec.sql`
8. `oracle/07_pkg_student_platform_etl_body.sql`
9. `oracle/10_insert_sample_bronze_data.sql`
10. `oracle/09_test_etl_pipeline.sql`
11. `oracle/08_create_scheduler_job.sql`

## Monitoring

ETL runs are logged in:

```sql
gold.etl_audit_log
```

This table stores:

- Run ID
- Step name
- Target table
- Rows loaded
- Status
- Start timestamp
- End timestamp
- Error message

## How to Run

Run as GOLD:

```sql
BEGIN
    gold.pkg_student_platform_etl.run_etl;
END;
/
```

## How to Check Results

```sql
SELECT *
FROM gold.etl_audit_log
ORDER BY audit_id DESC;

SELECT *
FROM gold.mart_student_performance
FETCH FIRST 20 ROWS ONLY;
```

## Portfolio Value

This project demonstrates:

- Layered data architecture
- ETL automation
- PL/SQL package development
- Oracle Scheduler usage
- Data warehouse modeling
- Fact and dimension design
- Reporting mart creation
- Data pipeline logging
