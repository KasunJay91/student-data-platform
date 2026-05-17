-- =====================================================
-- 03_create_tables_silver.sql
-- Cleaned/staging tables
-- Run as SILVER
-- =====================================================

CREATE TABLE silver.students (
    student_id       NUMBER PRIMARY KEY,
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
    updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE silver.courses (
    course_id     NUMBER PRIMARY KEY,
    course_code   VARCHAR2(50),
    course_name   VARCHAR2(200),
    department    VARCHAR2(100),
    credits       NUMBER,
    updated_at    TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE silver.instructors (
    instructor_id  NUMBER PRIMARY KEY,
    first_name     VARCHAR2(100),
    last_name      VARCHAR2(100),
    department     VARCHAR2(100),
    email          VARCHAR2(150),
    updated_at     TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE silver.enrollments (
    enrollment_id    NUMBER PRIMARY KEY,
    student_id       NUMBER,
    course_id        NUMBER,
    instructor_id    NUMBER,
    term             VARCHAR2(30),
    enrollment_date  DATE,
    grade            VARCHAR2(10),
    attendance_pct   NUMBER,
    grade_points     NUMBER(4,2),
    updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE silver.payments (
    payment_id      NUMBER PRIMARY KEY,
    student_id      NUMBER,
    payment_date    DATE,
    amount          NUMBER(12,2),
    payment_method  VARCHAR2(50),
    payment_status  VARCHAR2(50),
    updated_at      TIMESTAMP DEFAULT SYSTIMESTAMP
);

COMMIT;
