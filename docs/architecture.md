# Student Data Platform Architecture

## Overview

This project implements a layered student data platform using Oracle Database.

The platform follows a Bronze, Silver, and Gold architecture.

```text
Source CSV / Student System Data
        ↓
BRONZE Layer
Raw tables
        ↓
SILVER Layer
Cleaned and standardised tables
        ↓
GOLD Layer
Dimensions, facts, and reporting marts
        ↓
BI / Reporting
Power BI, Argos, Tableau, SQL reports
```

## Layers

### Bronze Layer

The Bronze layer stores raw source data as received.

Tables:

- `bronze.raw_students`
- `bronze.raw_courses`
- `bronze.raw_instructors`
- `bronze.raw_enrollments`
- `bronze.raw_payments`

### Silver Layer

The Silver layer contains cleaned and standardised data.

Examples of transformations:

- Trim whitespace
- Standardise names
- Standardise gender values
- Lowercase email addresses
- Uppercase status values
- Calculate grade points

Tables:

- `silver.students`
- `silver.courses`
- `silver.instructors`
- `silver.enrollments`
- `silver.payments`

### Gold Layer

The Gold layer contains analytics-ready warehouse tables.

Tables:

- `gold.dim_student`
- `gold.dim_course`
- `gold.dim_instructor`
- `gold.fact_enrollment`
- `gold.fact_payment`
- `gold.mart_student_performance`

## Automation

The ETL process is automated using:

- Oracle PL/SQL package: `gold.pkg_student_platform_etl`
- Oracle Scheduler job: `gold.student_platform_etl_job`

## Monitoring

Pipeline runs are logged in:

- `gold.etl_audit_log`

This table records run ID, step name, target table, rows loaded, status, timestamps, and error messages.
