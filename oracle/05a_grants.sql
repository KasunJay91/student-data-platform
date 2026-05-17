-- =====================================================
-- 05a_grants.sql
-- Cross-schema grants required for the GOLD ETL package
-- Run each section as the object owner or as DBA
-- =====================================================

-- Run as BRONZE or DBA
GRANT SELECT ON bronze.raw_students TO gold;
GRANT SELECT ON bronze.raw_courses TO gold;
GRANT SELECT ON bronze.raw_instructors TO gold;
GRANT SELECT ON bronze.raw_enrollments TO gold;
GRANT SELECT ON bronze.raw_payments TO gold;

-- Run as SILVER or DBA
GRANT SELECT, INSERT, DELETE ON silver.students TO gold;
GRANT SELECT, INSERT, DELETE ON silver.courses TO gold;
GRANT SELECT, INSERT, DELETE ON silver.instructors TO gold;
GRANT SELECT, INSERT, DELETE ON silver.enrollments TO gold;
GRANT SELECT, INSERT, DELETE ON silver.payments TO gold;
