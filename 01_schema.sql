-- ============================================================
-- Campus Placement and Skill-Gap Analytics  |  01_schema.sql
-- Target: MySQL 8.0+ (also runs on MariaDB 10.5+)
-- ============================================================
DROP DATABASE IF EXISTS placement_skill_gap_analytics;
CREATE DATABASE placement_skill_gap_analytics CHARACTER SET utf8mb4;
USE placement_skill_gap_analytics;

CREATE TABLE departments (
  dept_id    INT PRIMARY KEY AUTO_INCREMENT,
  dept_name  VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE students (
  student_id INT PRIMARY KEY AUTO_INCREMENT,
  full_name  VARCHAR(80)  NOT NULL,
  email      VARCHAR(100) NOT NULL UNIQUE,
  dept_id    INT NOT NULL,
  cgpa       DECIMAL(3,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10),
  backlogs   INT NOT NULL DEFAULT 0 CHECK (backlogs >= 0),
  grad_year  SMALLINT NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE skills (
  skill_id   INT PRIMARY KEY AUTO_INCREMENT,
  skill_name VARCHAR(50) NOT NULL UNIQUE,
  category   VARCHAR(30) NOT NULL
);

-- Many-to-many: which student knows which skill, and how well (1-5)
CREATE TABLE student_skills (
  student_id  INT NOT NULL,
  skill_id    INT NOT NULL,
  proficiency TINYINT NOT NULL CHECK (proficiency BETWEEN 1 AND 5),
  PRIMARY KEY (student_id, skill_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (skill_id)   REFERENCES skills(skill_id)
);

CREATE TABLE companies (
  company_id   INT PRIMARY KEY AUTO_INCREMENT,
  company_name VARCHAR(80) NOT NULL UNIQUE,
  sector       VARCHAR(40)
);

CREATE TABLE job_roles (
  role_id      INT PRIMARY KEY AUTO_INCREMENT,
  company_id   INT NOT NULL,
  role_title   VARCHAR(80) NOT NULL,
  package_lpa  DECIMAL(4,1) NOT NULL,
  min_cgpa     DECIMAL(3,2) NOT NULL,
  max_backlogs INT NOT NULL DEFAULT 0,
  drive_date   DATE NOT NULL,
  FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

-- Many-to-many: skills a role needs and the minimum level required
CREATE TABLE role_required_skills (
  role_id         INT NOT NULL,
  skill_id        INT NOT NULL,
  min_proficiency TINYINT NOT NULL CHECK (min_proficiency BETWEEN 1 AND 5),
  PRIMARY KEY (role_id, skill_id),
  FOREIGN KEY (role_id)  REFERENCES job_roles(role_id),
  FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
);

CREATE TABLE applications (
  application_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id     INT NOT NULL,
  role_id        INT NOT NULL,
  applied_on     DATE NOT NULL,
  final_status   VARCHAR(10) NOT NULL DEFAULT 'Applied'
                 CHECK (final_status IN ('Applied','Offered','Rejected')),
  UNIQUE (student_id, role_id),            -- one application per role
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (role_id)    REFERENCES job_roles(role_id)
);

-- One row per round a candidate attended (1 Aptitude, 2 Technical, 3 HR)
CREATE TABLE round_results (
  result_id      INT PRIMARY KEY AUTO_INCREMENT,
  application_id INT NOT NULL,
  round_no       TINYINT NOT NULL CHECK (round_no BETWEEN 1 AND 3),
  round_name     VARCHAR(20) NOT NULL,
  result         VARCHAR(10) NOT NULL CHECK (result IN ('Pass','Fail','Absent')),
  scored_on      DATE NOT NULL,
  UNIQUE (application_id, round_no),
  FOREIGN KEY (application_id) REFERENCES applications(application_id)
);
