-- =====================================================
-- 06_pkg_student_platform_etl_spec.sql
-- Package specification
-- Run as GOLD
-- =====================================================

CREATE OR REPLACE PACKAGE gold.pkg_student_platform_etl AS

    PROCEDURE test_log;

    PROCEDURE load_bronze_to_silver (
        p_run_id IN NUMBER
    );

    PROCEDURE load_silver_to_gold (
        p_run_id IN NUMBER
    );

    PROCEDURE build_student_performance_mart (
        p_run_id IN NUMBER
    );

    PROCEDURE run_etl;

END pkg_student_platform_etl;
/

SHOW ERRORS PACKAGE gold.pkg_student_platform_etl;
