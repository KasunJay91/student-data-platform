-- =====================================================
-- 05_create_etl_audit_log.sql
-- ETL audit log and sequence
-- Run as GOLD
-- =====================================================

CREATE TABLE gold.etl_audit_log (
    audit_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_id         NUMBER,
    step_name      VARCHAR2(100),
    target_table   VARCHAR2(100),
    rows_loaded    NUMBER,
    status         VARCHAR2(30),
    start_ts       TIMESTAMP,
    end_ts         TIMESTAMP,
    error_message  VARCHAR2(4000),
    created_at     TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE SEQUENCE gold.etl_run_seq
START WITH 1
INCREMENT BY 1
NOCACHE;

COMMIT;
