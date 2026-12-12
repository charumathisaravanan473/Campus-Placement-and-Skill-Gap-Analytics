-- Campus Placement and Skill-Gap Analytics | 04_procedure_trigger.sql
USE placement_skill_gap_analytics;
DROP PROCEDURE IF EXISTS sp_student_readiness;
DROP TRIGGER IF EXISTS trg_check_eligibility;

DELIMITER //

-- Procedure: for one student, list the roles they are eligible for, best match first,
-- plus how many skills short they are.
CREATE PROCEDURE sp_student_readiness(IN p_student_id INT)
BEGIN
  SELECT m.company_name, m.role_title, m.match_pct,
         m.skills_required - m.skills_met AS skills_short,
         r.package_lpa, r.drive_date
  FROM v_student_role_match m
  JOIN job_roles r ON r.role_id = m.role_id
  WHERE m.student_id = p_student_id AND m.meets_academic_criteria = 1
  ORDER BY m.match_pct DESC, r.package_lpa DESC;
END //

-- Trigger: block applications from students who fail the role's CGPA/backlog rules
CREATE TRIGGER trg_check_eligibility
BEFORE INSERT ON applications
FOR EACH ROW
BEGIN
  DECLARE v_cgpa DECIMAL(3,2);
  DECLARE v_back INT;
  DECLARE v_min  DECIMAL(3,2);
  DECLARE v_max  INT;
  SELECT cgpa, backlogs INTO v_cgpa, v_back FROM students WHERE student_id = NEW.student_id;
  SELECT min_cgpa, max_backlogs INTO v_min, v_max FROM job_roles WHERE role_id = NEW.role_id;
  IF v_cgpa < v_min OR v_back > v_max THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Student does not meet the CGPA/backlog criteria for this role';
  END IF;
END //

DELIMITER ;

-- Try it:
-- CALL sp_student_readiness(1);
-- INSERT INTO applications (student_id, role_id, applied_on) VALUES (<low-CGPA student>, 4, CURDATE());  -- raises error
