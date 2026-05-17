-- =====================================================
-- 04_create_tables_gold.sql
-- Gold warehouse/reporting tables
-- Run as GOLD
-- =====================================================

CREATE TABLE gold.dim_student (
    student_key      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id       NUMBER UNIQUE,
    full_name        VARCHAR2(250),
    gender           VARCHAR2(20),
    city             VARCHAR2(100),
    state            VARCHAR2(100),
    status           VARCHAR2(50),
    enrollment_date  DATE,
    age_years        NUMBER,
    created_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE gold.dim_course (
    course_key    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id     NUMBER UNIQUE,
    course_code   VARCHAR2(50),
    course_name   VARCHAR2(200),
    department    VARCHAR2(100),
    credits       NUMBER,
    created_at    TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at    TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE gold.dim_instructor (
    instructor_key  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    instructor_id   NUMBER UNIQUE,
    full_name       VARCHAR2(250),
    department      VARCHAR2(100),
    email           VARCHAR2(150),
    created_at      TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at      TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE gold.fact_enrollment (
    enrollment_key   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id    NUMBER UNIQUE,
    student_key      NUMBER,
    course_key       NUMBER,
    instructor_key   NUMBER,
    term             VARCHAR2(30),
    enrollment_date  DATE,
    grade            VARCHAR2(10),
    attendance_pct   NUMBER,
    grade_points     NUMBER(4,2),
    enrollment_count NUMBER DEFAULT 1,
    pass_flag        NUMBER,
    created_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE gold.fact_payment (
    payment_key      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id       NUMBER UNIQUE,
    student_key      NUMBER,
    payment_date     DATE,
    amount           NUMBER(12,2),
    payment_method   VARCHAR2(50),
    payment_status   VARCHAR2(50),
    created_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
    updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE gold.mart_student_performance (
    student_id              NUMBER,
    full_name               VARCHAR2(250),
    status                  VARCHAR2(50),
    city                    VARCHAR2(100),
    state                   VARCHAR2(100),
    total_enrollments       NUMBER,
    average_grade_points    NUMBER(6,2),
    average_attendance_pct  NUMBER(6,2),
    pass_count              NUMBER,
    fail_count              NUMBER,
    risk_category           VARCHAR2(50),
    refreshed_at            TIMESTAMP DEFAULT SYSTIMESTAMP
);

COMMIT;
