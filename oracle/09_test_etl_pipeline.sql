-- =====================================================
-- 09_test_etl_pipeline.sql
-- Test the full ETL pipeline
-- Run as GOLD
-- =====================================================

BEGIN
    gold.pkg_student_platform_etl.test_log;
END;
/

BEGIN
    gold.pkg_student_platform_etl.run_etl;
END;
/

SELECT *
FROM gold.etl_audit_log
ORDER BY audit_id DESC;

SELECT COUNT(*) AS silver_students_count FROM silver.students;
SELECT COUNT(*) AS silver_courses_count FROM silver.courses;
SELECT COUNT(*) AS silver_instructors_count FROM silver.instructors;
SELECT COUNT(*) AS silver_enrollments_count FROM silver.enrollments;
SELECT COUNT(*) AS silver_payments_count FROM silver.payments;

SELECT COUNT(*) AS gold_dim_student_count FROM gold.dim_student;
SELECT COUNT(*) AS gold_dim_course_count FROM gold.dim_course;
SELECT COUNT(*) AS gold_dim_instructor_count FROM gold.dim_instructor;
SELECT COUNT(*) AS gold_fact_enrollment_count FROM gold.fact_enrollment;
SELECT COUNT(*) AS gold_fact_payment_count FROM gold.fact_payment;
SELECT COUNT(*) AS mart_student_performance_count FROM gold.mart_student_performance;

SELECT *
FROM gold.mart_student_performance
FETCH FIRST 20 ROWS ONLY;
