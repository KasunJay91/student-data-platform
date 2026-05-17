-- =====================================================
-- 01_create_schemas.sql
-- Create BRONZE, SILVER, and GOLD users/schemas
-- Run as DBA/admin user such as SYS, SYSTEM, or another DBA user
-- =====================================================

CREATE USER bronze IDENTIFIED BY bronze123;
CREATE USER silver IDENTIFIED BY silver123;
CREATE USER gold IDENTIFIED BY gold123;

GRANT CONNECT, RESOURCE TO bronze;
GRANT CONNECT, RESOURCE TO silver;
GRANT CONNECT, RESOURCE TO gold;

-- Optional for Oracle 12c+ if quota issue occurs
ALTER USER bronze QUOTA UNLIMITED ON USERS;
ALTER USER silver QUOTA UNLIMITED ON USERS;
ALTER USER gold QUOTA UNLIMITED ON USERS;

-- Scheduler privilege for GOLD
GRANT CREATE JOB TO gold;

-- Allow GOLD to create packages/procedures/sequences/tables
GRANT CREATE PROCEDURE TO gold;
GRANT CREATE SEQUENCE TO gold;
GRANT CREATE TABLE TO gold;

-- Allow SILVER to create objects if needed
GRANT CREATE TABLE TO silver;
GRANT CREATE PROCEDURE TO silver;

-- Allow BRONZE to create objects
GRANT CREATE TABLE TO bronze;
