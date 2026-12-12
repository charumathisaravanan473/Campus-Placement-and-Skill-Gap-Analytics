# Campus Placement and Skill-Gap Analytics

This is a SQL project I made to practise MySQL. I picked a placement cell as the example, because
placement data is usually spread across many Excel sheets and it is hard to answer simple questions
from it. Who is eligible for which job? Where do students get rejected? Which skills are they missing?

**Note:** all the data in this project is made up. I generated it with a small Python script
(`tools/generate_data.py`), so there are no real students or real companies. The numbers show that my
queries work. They do not describe real placements.

## ER diagram

![ER diagram](docs/ER_Diagram.png)

## Tables

There are 9 tables:

- `departments`, `students`
- `skills`, `student_skills` (the skill level of each student, from 1 to 5)
- `companies`, `job_roles`
- `role_required_skills` (the skills a job needs)
- `applications`, `round_results` (Aptitude, Technical and HR rounds)

`student_skills` and `role_required_skills` exist because one student has many skills and one skill
belongs to many students. The same goes for roles and skills.

The data has 48 students, 20 skills, 8 companies, 12 job roles, 123 applications and 224 round results.

## What the project uses

- Primary keys, foreign keys, UNIQUE and CHECK constraints
- Joins and LEFT JOIN
- GROUP BY and HAVING
- Sub-queries
- Window functions (RANK, ROW_NUMBER, running total)
- 3 views, 4 indexes and EXPLAIN
- 1 stored procedure and 1 trigger

## Queries

All 13 queries are in `sql/05_queries.sql`, and each one has a comment above it. For example:

- Q2 shows how many students pass each stage of hiring for every role
- Q4 shows which skills students are missing the most
- Q5 ranks departments by offer rate
- Q7 shows the best offer for each student
- Q12 checks if a better skill match leads to more offers

## Procedure and trigger

`sp_student_readiness(student_id)` lists the roles a student can apply for, with the best skill match first.

`trg_check_eligibility` stops an application from being inserted if the student does not meet the
role's CGPA or backlog limit.

```sql
CALL sp_student_readiness(1);
```

## What the data showed

- Aptitude is the hardest round (66% pass), then Technical (60%) and HR (72%)
- SQL is the biggest skill gap: 7 roles need it but only 13 of 48 students are at level 3 or above
- Applications with 75% or more skill match got offers 71% of the time, against 21% for below 50%

The last point is because of how I built the simulated data, so it is not a real finding.
Full output of the queries is in `docs/sample_output.txt`.

## How to run

You need MySQL 8.0 or newer (I also tried it on MariaDB 10.11). Open MySQL Workbench, then open each
file from the `sql` folder and run it in this order:

1. `01_schema.sql`
2. `02_sample_data.sql`
3. `03_views_indexes.sql`
4. `04_procedure_trigger.sql`
5. `05_queries.sql`

## Folders

```
sql/    SQL scripts
tools/  generate_data.py
docs/   ER diagram and sample output
```

## Things I may add later

- A dashboard in Power BI or Streamlit
- Data for more than one year
- A trigger for updates as well as inserts

Author: Charumathi S
