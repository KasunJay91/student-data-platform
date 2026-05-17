# Data Dictionary

## Bronze Tables

### `bronze.raw_students`

| Column | Description |
|---|---|
| student_id | Source student identifier |
| first_name | Raw first name |
| last_name | Raw last name |
| gender | Raw gender value |
| date_of_birth | Student date of birth |
| email | Student email |
| phone | Student phone |
| city | Student city |
| state | Student state |
| enrollment_date | Initial enrollment date |
| status | Raw student status |
| source_file | Source file name |
| ingested_at | Load timestamp |

## Silver Tables

### `silver.students`

Cleaned student records.

| Column | Description |
|---|---|
| student_id | Student identifier |
| first_name | Cleaned first name |
| last_name | Cleaned last name |
| gender | Standardised gender |
| date_of_birth | Date of birth |
| email | Lowercase email |
| phone | Phone number |
| city | Standardised city |
| state | Uppercase state |
| enrollment_date | Enrollment date |
| status | Standardised status |

### `silver.enrollments`

Cleaned enrollment records.

| Column | Description |
|---|---|
| enrollment_id | Enrollment identifier |
| student_id | Student identifier |
| course_id | Course identifier |
| instructor_id | Instructor identifier |
| term | Academic term |
| enrollment_date | Enrollment date |
| grade | Standardised grade |
| attendance_pct | Attendance percentage |
| grade_points | Numeric grade points |

## Gold Tables

### `gold.dim_student`

Student dimension table.

| Column | Description |
|---|---|
| student_key | Surrogate key |
| student_id | Natural student ID |
| full_name | Student full name |
| gender | Gender |
| city | City |
| state | State |
| status | Student status |
| enrollment_date | Enrollment date |
| age_years | Calculated age |

### `gold.fact_enrollment`

Enrollment fact table.

| Column | Description |
|---|---|
| enrollment_key | Surrogate key |
| enrollment_id | Source enrollment ID |
| student_key | Link to dim_student |
| course_key | Link to dim_course |
| instructor_key | Link to dim_instructor |
| term | Academic term |
| enrollment_date | Enrollment date |
| grade | Grade |
| attendance_pct | Attendance percentage |
| grade_points | Grade points |
| enrollment_count | Always 1 for counting enrollments |
| pass_flag | 1 if passed, 0 if failed |

### `gold.mart_student_performance`

Reporting mart for student performance and risk analysis.
