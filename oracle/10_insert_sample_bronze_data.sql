-- =====================================================
-- 10_insert_sample_bronze_data.sql
-- Optional sample data
-- Run as BRONZE
-- =====================================================

INSERT INTO bronze.raw_students (
    student_id, first_name, last_name, gender, date_of_birth,
    email, phone, city, state, enrollment_date, status, source_file
)
VALUES (
    1, 'maya', 'chen', 'F', DATE '2002-05-10',
    'MAYA.CHEN@EMAIL.COM', '0400000001', 'sydney', 'nsw',
    DATE '2024-02-01', 'active', 'students.csv'
);

INSERT INTO bronze.raw_students (
    student_id, first_name, last_name, gender, date_of_birth,
    email, phone, city, state, enrollment_date, status, source_file
)
VALUES (
    2, 'daniel', 'smith', 'M', DATE '2001-09-21',
    'DANIEL.SMITH@EMAIL.COM', '0400000002', 'melbourne', 'vic',
    DATE '2024-02-01', 'active', 'students.csv'
);

INSERT INTO bronze.raw_courses (
    course_id, course_code, course_name, department, credits, source_file
)
VALUES (
    101, 'data101', 'introduction to data analytics', 'data', 6, 'courses.csv'
);

INSERT INTO bronze.raw_courses (
    course_id, course_code, course_name, department, credits, source_file
)
VALUES (
    102, 'db201', 'database systems', 'information technology', 6, 'courses.csv'
);

INSERT INTO bronze.raw_instructors (
    instructor_id, first_name, last_name, department, email, source_file
)
VALUES (
    501, 'sarah', 'johnson', 'data', 'SARAH.JOHNSON@TAFE.EDU', 'instructors.csv'
);

INSERT INTO bronze.raw_enrollments (
    enrollment_id, student_id, course_id, instructor_id, term,
    enrollment_date, grade, attendance_pct, source_file
)
VALUES (
    1001, 1, 101, 501, '2024S1', DATE '2024-02-05', 'A', 92, 'enrollments.csv'
);

INSERT INTO bronze.raw_enrollments (
    enrollment_id, student_id, course_id, instructor_id, term,
    enrollment_date, grade, attendance_pct, source_file
)
VALUES (
    1002, 2, 102, 501, '2024S1', DATE '2024-02-05', 'C', 68, 'enrollments.csv'
);

INSERT INTO bronze.raw_payments (
    payment_id, student_id, payment_date, amount,
    payment_method, payment_status, source_file
)
VALUES (
    9001, 1, DATE '2024-02-10', 1200.00, 'card', 'paid', 'payments.csv'
);

INSERT INTO bronze.raw_payments (
    payment_id, student_id, payment_date, amount,
    payment_method, payment_status, source_file
)
VALUES (
    9002, 2, DATE '2024-02-11', 1200.00, 'bank transfer', 'paid', 'payments.csv'
);

COMMIT;
