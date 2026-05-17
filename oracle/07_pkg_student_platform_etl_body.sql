-- =====================================================
-- 07_pkg_student_platform_etl_body.sql
-- Package body
-- Run as GOLD
-- =====================================================

CREATE OR REPLACE PACKAGE BODY gold.pkg_student_platform_etl AS

    PROCEDURE write_log (
        p_run_id        IN NUMBER,
        p_step_name     IN VARCHAR2,
        p_target_table  IN VARCHAR2,
        p_rows_loaded   IN NUMBER,
        p_status        IN VARCHAR2,
        p_start_ts      IN TIMESTAMP,
        p_end_ts        IN TIMESTAMP,
        p_error_message IN VARCHAR2 DEFAULT NULL
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO gold.etl_audit_log (
            run_id, step_name, target_table, rows_loaded,
            status, start_ts, end_ts, error_message
        )
        VALUES (
            p_run_id, p_step_name, p_target_table, p_rows_loaded,
            p_status, p_start_ts, p_end_ts, SUBSTR(p_error_message, 1, 4000)
        );

        COMMIT;
    END write_log;


    PROCEDURE test_log IS
    BEGIN
        write_log(
            p_run_id        => 0,
            p_step_name     => 'TEST_LOG',
            p_target_table  => 'GOLD.ETL_AUDIT_LOG',
            p_rows_loaded   => 1,
            p_status        => 'SUCCESS',
            p_start_ts      => SYSTIMESTAMP,
            p_end_ts        => SYSTIMESTAMP,
            p_error_message => NULL
        );
    END test_log;


    PROCEDURE load_bronze_to_silver (
        p_run_id IN NUMBER
    ) AS
        v_start_ts        TIMESTAMP := SYSTIMESTAMP;
        v_end_ts          TIMESTAMP;
        v_students_rows   NUMBER := 0;
        v_courses_rows    NUMBER := 0;
        v_instr_rows      NUMBER := 0;
        v_enrol_rows      NUMBER := 0;
        v_payments_rows   NUMBER := 0;
    BEGIN
        DELETE FROM silver.enrollments;
        DELETE FROM silver.payments;
        DELETE FROM silver.students;
        DELETE FROM silver.courses;
        DELETE FROM silver.instructors;

        INSERT INTO silver.students (
            student_id, first_name, last_name, gender, date_of_birth,
            email, phone, city, state, enrollment_date, status
        )
        SELECT DISTINCT
            student_id,
            INITCAP(TRIM(first_name)),
            INITCAP(TRIM(last_name)),
            CASE
                WHEN UPPER(TRIM(gender)) IN ('M', 'MALE') THEN 'MALE'
                WHEN UPPER(TRIM(gender)) IN ('F', 'FEMALE') THEN 'FEMALE'
                ELSE 'UNKNOWN'
            END,
            date_of_birth,
            LOWER(TRIM(email)),
            TRIM(phone),
            INITCAP(TRIM(city)),
            UPPER(TRIM(state)),
            enrollment_date,
            UPPER(TRIM(status))
        FROM bronze.raw_students
        WHERE student_id IS NOT NULL;
        v_students_rows := SQL%ROWCOUNT;

        INSERT INTO silver.courses (
            course_id, course_code, course_name, department, credits
        )
        SELECT DISTINCT
            course_id,
            UPPER(TRIM(course_code)),
            INITCAP(TRIM(course_name)),
            INITCAP(TRIM(department)),
            credits
        FROM bronze.raw_courses
        WHERE course_id IS NOT NULL;
        v_courses_rows := SQL%ROWCOUNT;

        INSERT INTO silver.instructors (
            instructor_id, first_name, last_name, department, email
        )
        SELECT DISTINCT
            instructor_id,
            INITCAP(TRIM(first_name)),
            INITCAP(TRIM(last_name)),
            INITCAP(TRIM(department)),
            LOWER(TRIM(email))
        FROM bronze.raw_instructors
        WHERE instructor_id IS NOT NULL;
        v_instr_rows := SQL%ROWCOUNT;

        INSERT INTO silver.enrollments (
            enrollment_id, student_id, course_id, instructor_id, term,
            enrollment_date, grade, attendance_pct, grade_points
        )
        SELECT
            enrollment_id,
            student_id,
            course_id,
            instructor_id,
            UPPER(TRIM(term)),
            enrollment_date,
            UPPER(TRIM(grade)),
            attendance_pct,
            CASE UPPER(TRIM(grade))
                WHEN 'A' THEN 4.00
                WHEN 'B' THEN 3.00
                WHEN 'C' THEN 2.00
                WHEN 'D' THEN 1.00
                WHEN 'F' THEN 0.00
                ELSE NULL
            END AS grade_points
        FROM bronze.raw_enrollments
        WHERE enrollment_id IS NOT NULL;
        v_enrol_rows := SQL%ROWCOUNT;

        INSERT INTO silver.payments (
            payment_id, student_id, payment_date, amount, payment_method, payment_status
        )
        SELECT
            payment_id,
            student_id,
            payment_date,
            amount,
            UPPER(TRIM(payment_method)),
            UPPER(TRIM(payment_status))
        FROM bronze.raw_payments
        WHERE payment_id IS NOT NULL;
        v_payments_rows := SQL%ROWCOUNT;

        COMMIT;
        v_end_ts := SYSTIMESTAMP;

        write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER.STUDENTS',    v_students_rows, 'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER.COURSES',     v_courses_rows,  'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER.INSTRUCTORS', v_instr_rows,    'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER.ENROLLMENTS', v_enrol_rows,    'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER.PAYMENTS',    v_payments_rows, 'SUCCESS', v_start_ts, v_end_ts);

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            write_log(p_run_id, 'BRONZE_TO_SILVER', 'SILVER', NULL, 'FAILED', v_start_ts, SYSTIMESTAMP, SQLERRM);
            RAISE;
    END load_bronze_to_silver;


    PROCEDURE load_silver_to_gold (
        p_run_id IN NUMBER
    ) AS
        v_start_ts       TIMESTAMP := SYSTIMESTAMP;
        v_end_ts         TIMESTAMP;
        v_student_rows   NUMBER := 0;
        v_course_rows    NUMBER := 0;
        v_instr_rows     NUMBER := 0;
        v_enrol_rows     NUMBER := 0;
        v_payment_rows   NUMBER := 0;
    BEGIN
        DELETE FROM gold.mart_student_performance;
        DELETE FROM gold.fact_payment;
        DELETE FROM gold.fact_enrollment;
        DELETE FROM gold.dim_student;
        DELETE FROM gold.dim_course;
        DELETE FROM gold.dim_instructor;

        INSERT INTO gold.dim_student (
            student_id, full_name, gender, city, state, status, enrollment_date, age_years
        )
        SELECT
            student_id,
            first_name || ' ' || last_name AS full_name,
            gender,
            city,
            state,
            status,
            enrollment_date,
            FLOOR(MONTHS_BETWEEN(SYSDATE, date_of_birth) / 12) AS age_years
        FROM silver.students;
        v_student_rows := SQL%ROWCOUNT;

        INSERT INTO gold.dim_course (
            course_id, course_code, course_name, department, credits
        )
        SELECT course_id, course_code, course_name, department, credits
        FROM silver.courses;
        v_course_rows := SQL%ROWCOUNT;

        INSERT INTO gold.dim_instructor (
            instructor_id, full_name, department, email
        )
        SELECT instructor_id, first_name || ' ' || last_name, department, email
        FROM silver.instructors;
        v_instr_rows := SQL%ROWCOUNT;

        INSERT INTO gold.fact_enrollment (
            enrollment_id, student_key, course_key, instructor_key,
            term, enrollment_date, grade, attendance_pct, grade_points,
            enrollment_count, pass_flag
        )
        SELECT
            e.enrollment_id,
            s.student_key,
            c.course_key,
            i.instructor_key,
            e.term,
            e.enrollment_date,
            e.grade,
            e.attendance_pct,
            e.grade_points,
            1 AS enrollment_count,
            CASE
                WHEN e.grade IN ('A', 'B', 'C', 'D') THEN 1
                WHEN e.grade = 'F' THEN 0
                ELSE NULL
            END AS pass_flag
        FROM silver.enrollments e
        LEFT JOIN gold.dim_student s ON e.student_id = s.student_id
        LEFT JOIN gold.dim_course c ON e.course_id = c.course_id
        LEFT JOIN gold.dim_instructor i ON e.instructor_id = i.instructor_id;
        v_enrol_rows := SQL%ROWCOUNT;

        INSERT INTO gold.fact_payment (
            payment_id, student_key, payment_date, amount, payment_method, payment_status
        )
        SELECT
            p.payment_id,
            s.student_key,
            p.payment_date,
            p.amount,
            p.payment_method,
            p.payment_status
        FROM silver.payments p
        LEFT JOIN gold.dim_student s ON p.student_id = s.student_id;
        v_payment_rows := SQL%ROWCOUNT;

        COMMIT;
        v_end_ts := SYSTIMESTAMP;

        write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD.DIM_STUDENT',      v_student_rows, 'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD.DIM_COURSE',       v_course_rows,  'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD.DIM_INSTRUCTOR',   v_instr_rows,   'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD.FACT_ENROLLMENT',  v_enrol_rows,   'SUCCESS', v_start_ts, v_end_ts);
        write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD.FACT_PAYMENT',     v_payment_rows, 'SUCCESS', v_start_ts, v_end_ts);

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            write_log(p_run_id, 'SILVER_TO_GOLD', 'GOLD', NULL, 'FAILED', v_start_ts, SYSTIMESTAMP, SQLERRM);
            RAISE;
    END load_silver_to_gold;


    PROCEDURE build_student_performance_mart (
        p_run_id IN NUMBER
    ) AS
        v_start_ts TIMESTAMP := SYSTIMESTAMP;
        v_end_ts   TIMESTAMP;
        v_rows     NUMBER := 0;
    BEGIN
        DELETE FROM gold.mart_student_performance;

        INSERT INTO gold.mart_student_performance (
            student_id, full_name, status, city, state,
            total_enrollments, average_grade_points, average_attendance_pct,
            pass_count, fail_count, risk_category, refreshed_at
        )
        SELECT
            s.student_id,
            s.full_name,
            s.status,
            s.city,
            s.state,
            COUNT(f.enrollment_key) AS total_enrollments,
            ROUND(AVG(f.grade_points), 2) AS average_grade_points,
            ROUND(AVG(f.attendance_pct), 2) AS average_attendance_pct,
            SUM(CASE WHEN f.pass_flag = 1 THEN 1 ELSE 0 END) AS pass_count,
            SUM(CASE WHEN f.pass_flag = 0 THEN 1 ELSE 0 END) AS fail_count,
            CASE
                WHEN AVG(f.attendance_pct) < 60 OR AVG(f.grade_points) < 1.5 THEN 'HIGH RISK'
                WHEN AVG(f.attendance_pct) < 75 OR AVG(f.grade_points) < 2.5 THEN 'MEDIUM RISK'
                ELSE 'LOW RISK'
            END AS risk_category,
            SYSTIMESTAMP
        FROM gold.dim_student s
        LEFT JOIN gold.fact_enrollment f ON s.student_key = f.student_key
        GROUP BY s.student_id, s.full_name, s.status, s.city, s.state;

        v_rows := SQL%ROWCOUNT;
        COMMIT;
        v_end_ts := SYSTIMESTAMP;

        write_log(p_run_id, 'BUILD_MART', 'GOLD.MART_STUDENT_PERFORMANCE', v_rows, 'SUCCESS', v_start_ts, v_end_ts);

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            write_log(p_run_id, 'BUILD_MART', 'GOLD.MART_STUDENT_PERFORMANCE', NULL, 'FAILED', v_start_ts, SYSTIMESTAMP, SQLERRM);
            RAISE;
    END build_student_performance_mart;


    PROCEDURE run_etl AS
        v_run_id NUMBER;
    BEGIN
        SELECT gold.etl_run_seq.NEXTVAL
        INTO v_run_id
        FROM dual;

        load_bronze_to_silver(v_run_id);
        load_silver_to_gold(v_run_id);
        build_student_performance_mart(v_run_id);

    EXCEPTION
        WHEN OTHERS THEN
            write_log(v_run_id, 'RUN_ETL', 'STUDENT_PLATFORM', NULL, 'FAILED', SYSTIMESTAMP, SYSTIMESTAMP, SQLERRM);
            RAISE;
    END run_etl;

END pkg_student_platform_etl;
/

SHOW ERRORS PACKAGE BODY gold.pkg_student_platform_etl;
