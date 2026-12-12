-- Campus Placement and Skill-Gap Analytics | 03_views_indexes.sql
USE placement_skill_gap_analytics;

-- View 1: every student x role pair with academic eligibility and skill-match %
CREATE OR REPLACE VIEW v_student_role_match AS
SELECT s.student_id, s.full_name, d.dept_name,
       r.role_id, r.role_title, c.company_name,
       (s.cgpa >= r.min_cgpa AND s.backlogs <= r.max_backlogs) AS meets_academic_criteria,
       COUNT(rrs.skill_id) AS skills_required,
       SUM(CASE WHEN ss.proficiency >= rrs.min_proficiency THEN 1 ELSE 0 END) AS skills_met,
       ROUND(100 * SUM(CASE WHEN ss.proficiency >= rrs.min_proficiency THEN 1 ELSE 0 END)
                 / COUNT(rrs.skill_id)) AS match_pct
FROM students s
CROSS JOIN job_roles r
JOIN departments d ON d.dept_id = s.dept_id
JOIN companies c   ON c.company_id = r.company_id
JOIN role_required_skills rrs ON rrs.role_id = r.role_id
LEFT JOIN student_skills ss   ON ss.student_id = s.student_id AND ss.skill_id = rrs.skill_id
GROUP BY s.student_id, s.full_name, d.dept_name, s.cgpa, s.backlogs,
         r.role_id, r.role_title, r.min_cgpa, r.max_backlogs, c.company_name;

-- View 2: the skills a student is missing (or is too weak in) for each role
CREATE OR REPLACE VIEW v_skill_gap AS
SELECT s.student_id, s.full_name, r.role_id, r.role_title, sk.skill_name,
       rrs.min_proficiency AS required_level,
       COALESCE(ss.proficiency, 0) AS current_level,
       rrs.min_proficiency - COALESCE(ss.proficiency, 0) AS gap
FROM students s
CROSS JOIN job_roles r
JOIN role_required_skills rrs ON rrs.role_id = r.role_id
JOIN skills sk ON sk.skill_id = rrs.skill_id
LEFT JOIN student_skills ss ON ss.student_id = s.student_id AND ss.skill_id = rrs.skill_id
WHERE COALESCE(ss.proficiency, 0) < rrs.min_proficiency;

-- View 3: one readable row per application, with rounds cleared
CREATE OR REPLACE VIEW v_application_summary AS
SELECT a.application_id, s.student_id, s.full_name, d.dept_name,
       c.company_name, r.role_title, r.package_lpa, r.drive_date, a.final_status,
       COALESCE(SUM(rr.result = 'Pass'), 0) AS rounds_cleared
FROM applications a
JOIN students s   ON s.student_id = a.student_id
JOIN departments d ON d.dept_id = s.dept_id
JOIN job_roles r  ON r.role_id = a.role_id
JOIN companies c  ON c.company_id = r.company_id
LEFT JOIN round_results rr ON rr.application_id = a.application_id
GROUP BY a.application_id, s.student_id, s.full_name, d.dept_name,
         c.company_name, r.role_title, r.package_lpa, r.drive_date, a.final_status;

-- Indexes for the lookups the queries use most
CREATE INDEX idx_students_dept_cgpa     ON students (dept_id, cgpa);
CREATE INDEX idx_applications_role_stat ON applications (role_id, final_status);
CREATE INDEX idx_student_skills_skill   ON student_skills (skill_id, proficiency);
CREATE INDEX idx_job_roles_drive        ON job_roles (drive_date);
