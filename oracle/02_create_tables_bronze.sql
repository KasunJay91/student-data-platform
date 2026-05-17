-- =====================================================
-- 02_create_tables_bronze.sql
-- Raw/source tables
-- Run as BRONZE
-- =====================================================

CREATE TABLE bronze.raw_students (
    student_id       NUMBER,
    first_name       VARCHAR2(100),
    last_name        VARCHAR2(100),
    gender           VARCHAR2(20),
    date_of_birth    DATE,
    email            VARCHAR2(150),
    phone            VARCHAR2(50),
    city             VARCHAR2(100),
    state            VARCHAR2(100),
    enrollment_date  DATE,
    status           VARCHAR2(50),
    source_file      VARCHAR2(255),
    ingested_at      TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE bronze.raw_courses (
    course_id     NUMBER,
    course_code   VARCHAR2(50),
    course_name   VARCHAR2(200),
    department    VARCHAR2(100),
    credits       NUMBER,
    source_file   VARCHAR2(255),
    ingested_at   TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE bronze.raw_instructors (
    instructor_id  NUMBER,
    first_name     VARCHAR2(100),
    last_name      VARCHAR2(100),
    department     VARCHAR2(100),
    email          VARCHAR2(150),
    source_file    VARCHAR2(255),
    ingested_at    TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE bronze.raw_enrollments (
    enrollment_id    NUMBER,
    student_id       NUMBER,
    course_id        NUMBER,
    instructor_id    NUMBER,
    term             VARCHAR2(30),
    enrollment_date  DATE,
    grade            VARCHAR2(10),
    attendance_pct   NUMBER,
    source_file      VARCHAR2(255),
    ingested_at      TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE bronze.raw_payments (
    payment_id      NUMBER,
    student_id      NUMBER,
    payment_date    DATE,
    amount          NUMBER(12,2),
    payment_method  VARCHAR2(50),
    payment_status  VARCHAR2(50),
    source_file     VARCHAR2(255),
    ingested_at     TIMESTAMP DEFAULT SYSTIMESTAMP
);

COMMIT;
