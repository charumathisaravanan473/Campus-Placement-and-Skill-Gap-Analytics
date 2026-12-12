-- Campus Placement and Skill-Gap Analytics | 05_queries.sql
USE placement_skill_gap_analytics;

-- Q1. Top 10 eligible students for 'Programmer Analyst Trainee' by skill match
-- (view + filter + ORDER BY/LIMIT)
SELECT student_id, full_name, dept_name, skills_met, skills_required, match_pct
FROM v_student_role_match
WHERE role_title = 'Programmer Analyst Trainee' AND meets_academic_criteria = 1
ORDER BY match_pct DESC, full_name
LIMIT 10;

-- Q2. Hiring funnel per role: applied -> aptitude -> technical -> offers
-- (LEFT JOIN + conditional aggregation)
SELECT c.company_name, r.role_title,
       COUNT(DISTINCT a.application_id)                                   AS applied,
       COUNT(DISTINCT CASE WHEN rr.round_no = 1 AND rr.result = 'Pass' THEN a.application_id END) AS cleared_aptitude,
       COUNT(DISTINCT CASE WHEN rr.round_no = 2 AND rr.result = 'Pass' THEN a.application_id END) AS cleared_technical,
       COUNT(DISTINCT CASE WHEN a.final_status = 'Offered' THEN a.application_id END)             AS offers
FROM job_roles r
JOIN companies c ON c.company_id = r.company_id
LEFT JOIN applications a   ON a.role_id = r.role_id
LEFT JOIN round_results rr ON rr.application_id = a.application_id
GROUP BY c.company_name, r.role_id, r.role_title
ORDER BY offers DESC, applied DESC;

-- Q3. Pass rate in each interview round
-- (GROUP BY + HAVING)
SELECT round_name,
       COUNT(*) AS attended,
       SUM(result = 'Pass') AS passed,
       ROUND(100 * SUM(result = 'Pass') / COUNT(*), 1) AS pass_rate_pct
FROM round_results
GROUP BY round_no, round_name
HAVING COUNT(*) > 10
ORDER BY round_no;

-- Q4. Most common skill gaps across roles (what should the college train on?)
-- (aggregation on a view)
SELECT skill_name, COUNT(*) AS student_role_gaps, ROUND(AVG(gap), 2) AS avg_levels_short
FROM v_skill_gap
GROUP BY skill_name
ORDER BY student_role_gaps DESC
LIMIT 8;

-- Q5. Rank departments by offer rate
-- (window function RANK + derived table)
SELECT dept_name, applications, offers,
       ROUND(100 * offers / applications, 1) AS offer_rate_pct,
       RANK() OVER (ORDER BY offers / applications DESC) AS dept_rank
FROM (
  SELECT dept_name, COUNT(*) AS applications, SUM(final_status = 'Offered') AS offers
  FROM v_application_summary
  WHERE final_status <> 'Applied'
  GROUP BY dept_name
) t
ORDER BY dept_rank;

-- Q6. Students whose CGPA is above their own department's average
-- (correlated sub-query)
SELECT s.full_name, d.dept_name, s.cgpa
FROM students s
JOIN departments d ON d.dept_id = s.dept_id
WHERE s.cgpa > (SELECT AVG(s2.cgpa) FROM students s2 WHERE s2.dept_id = s.dept_id)
ORDER BY d.dept_name, s.cgpa DESC
LIMIT 12;

-- Q7. Best (highest-package) offer for each student
-- (window function ROW_NUMBER)
SELECT full_name, dept_name, company_name, role_title, package_lpa
FROM (
  SELECT full_name, dept_name, company_name, role_title, package_lpa,
         ROW_NUMBER() OVER (PARTITION BY student_id ORDER BY package_lpa DESC) AS rn
  FROM v_application_summary
  WHERE final_status = 'Offered'
) t
WHERE rn = 1
ORDER BY package_lpa DESC, full_name;

-- Q8. Students who have not applied to any role
-- (anti-join: LEFT JOIN ... IS NULL)
SELECT s.student_id, s.full_name, d.dept_name, s.cgpa, s.backlogs
FROM students s
JOIN departments d ON d.dept_id = s.dept_id
LEFT JOIN applications a ON a.student_id = s.student_id
WHERE a.application_id IS NULL;

-- Q9. Skill demand (roles needing it) vs supply (students at level 3+)
-- (derived tables + COALESCE)
SELECT sk.skill_name,
       COALESCE(dm.roles_needing, 0)   AS roles_needing,
       COALESCE(sp.students_ready, 0)  AS students_ready
FROM skills sk
LEFT JOIN (SELECT skill_id, COUNT(*) AS roles_needing
           FROM role_required_skills GROUP BY skill_id) dm ON dm.skill_id = sk.skill_id
LEFT JOIN (SELECT skill_id, COUNT(*) AS students_ready
           FROM student_skills WHERE proficiency >= 3 GROUP BY skill_id) sp ON sp.skill_id = sk.skill_id
ORDER BY roles_needing DESC, students_ready;

-- Q10. Cumulative offers over drive dates
-- (running total with SUM() OVER)
SELECT drive_date, offers_that_day,
       SUM(offers_that_day) OVER (ORDER BY drive_date) AS cumulative_offers
FROM (
  SELECT r.drive_date, SUM(a.final_status = 'Offered') AS offers_that_day
  FROM job_roles r
  JOIN applications a ON a.role_id = r.role_id
  WHERE r.drive_date <= '2026-12-11'
  GROUP BY r.drive_date
) t
ORDER BY drive_date;

-- Q11. Upcoming-drive applicants with less than 75% skill match
-- (multi-table JOIN with a view)
SELECT m.company_name, m.role_title, m.full_name, m.match_pct
FROM applications a
JOIN job_roles r ON r.role_id = a.role_id
JOIN v_student_role_match m ON m.student_id = a.student_id AND m.role_id = a.role_id
WHERE r.drive_date > '2026-12-11' AND m.match_pct < 75
ORDER BY m.match_pct, m.full_name;

-- Q12. Does skill match affect offer rate?
-- (CASE bands + GROUP BY)
SELECT CASE WHEN m.match_pct >= 75 THEN '75-100%'
            WHEN m.match_pct >= 50 THEN '50-74%'
            ELSE 'below 50%' END AS match_band,
       COUNT(*) AS applications,
       ROUND(100 * SUM(a.final_status = 'Offered') / COUNT(*), 1) AS offer_rate_pct
FROM applications a
JOIN v_student_role_match m ON m.student_id = a.student_id AND m.role_id = a.role_id
WHERE a.final_status <> 'Applied'
GROUP BY match_band
ORDER BY MIN(m.match_pct) DESC;

-- Q13. Check that the index is used
-- (EXPLAIN)
EXPLAIN SELECT * FROM applications WHERE role_id = 1 AND final_status = 'Offered';
