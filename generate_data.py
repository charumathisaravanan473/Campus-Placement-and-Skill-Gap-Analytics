"""Generates sql/02_sample_data.sql with SIMULATED data (fixed seed => repeatable).
Run:  python tools/generate_data.py
"""
import random, datetime as dt
random.seed(2026)

DEPTS = ["Computer Science and Engineering", "Information Technology",
         "Electronics and Communication", "Electrical and Electronics", "Mechanical Engineering"]
DEPT_COUNTS = [14, 12, 10, 6, 6]

FIRST = ["Aarav","Divya","Karthik","Meena","Naveen","Priya","Rahul","Sneha","Vikram","Anjali",
         "Harish","Lakshmi","Manoj","Nithya","Pranav","Revathi","Sanjay","Tamil","Uma","Yuvaraj",
         "Deepak","Gayathri","Ishwarya","Jegan"]
LAST = ["Kumar","Raj","Subramanian","Iyer","Narayanan","Venkatesh","Murugan","Krishnan",
        "Selvam","Balaji","Ramesh","Sundaram"]

SKILLS = [("Python","Programming"),("Java","Programming"),("C++","Programming"),
          ("JavaScript","Web"),("React","Web"),("SQL","Database"),("Data Structures","Core CS"),
          ("Machine Learning","Data"),("Pandas","Data"),("Power BI","Data"),("Excel","Data"),
          ("AWS","Cloud"),("Cloud Fundamentals","Cloud"),("Docker","Cloud"),("Git","Tools"),
          ("Linux","Tools"),("Networking","Core CS"),("Embedded C","Electronics"),
          ("Communication","Soft Skill"),("Problem Solving","Soft Skill")]
SK = {n: i + 1 for i, (n, _) in enumerate(SKILLS)}

AFFINITY = {
 0: ["Python","Java","Data Structures","SQL","JavaScript","Git","Machine Learning","Problem Solving"],
 1: ["Java","SQL","JavaScript","React","Python","Git","Cloud Fundamentals","Data Structures"],
 2: ["Embedded C","C++","Networking","Python","Linux","Problem Solving"],
 3: ["Embedded C","Excel","C++","Problem Solving","Python","Communication"],
 4: ["Excel","Problem Solving","Communication","Python","Power BI"],
}

COMPANIES = [("NovaSoft Technologies","IT Services"),("Brightwave Analytics","Analytics"),
             ("CloudNest Systems","Cloud"),("Finserve Digital","FinTech"),
             ("Voltedge Embedded","Electronics"),("Mechatron Industries","Manufacturing"),
             ("PixelForge Labs","Product"),("DataBridge Consulting","Consulting")]

# (company_id, title, LPA, min_cgpa, max_backlogs, drive_date, [(skill, min_level)])
ROLES = [
 (1,"Programmer Analyst Trainee",4.0,6.5,0,"2026-08-10",[("Java",3),("SQL",3),("JavaScript",2),("Data Structures",3)]),
 (1,"Associate Data Engineer",5.5,7.0,0,"2026-08-10",[("Python",3),("SQL",4),("Pandas",3),("Cloud Fundamentals",2)]),
 (2,"Data Analyst",6.0,7.0,0,"2026-09-02",[("SQL",4),("Excel",3),("Power BI",3),("Python",2),("Communication",3)]),
 (2,"ML Engineer",9.0,8.0,0,"2026-09-02",[("Python",4),("Machine Learning",4),("Pandas",3),("Data Structures",3)]),
 (3,"Cloud Support Associate",4.5,6.0,1,"2026-09-20",[("Cloud Fundamentals",3),("Linux",3),("Networking",3),("AWS",2)]),
 (3,"DevOps Engineer",8.0,7.5,0,"2026-09-20",[("AWS",3),("Docker",3),("Linux",4),("Git",3),("Python",2)]),
 (4,"Backend Developer",7.5,7.5,0,"2026-10-08",[("Java",4),("SQL",3),("Data Structures",4),("Git",3)]),
 (4,"Software Engineer Trainee",4.5,6.5,1,"2026-10-08",[("Java",3),("SQL",2),("Problem Solving",3),("Communication",2)]),
 (5,"Embedded Software Engineer",6.5,6.5,1,"2026-10-25",[("Embedded C",4),("C++",3),("Networking",2),("Problem Solving",3)]),
 (6,"Graduate Engineer Trainee (Digital)",4.2,6.0,1,"2026-11-05",[("Excel",3),("Problem Solving",3),("Communication",3),("Python",2)]),
 (7,"Full Stack Developer",10.0,8.0,0,"2026-12-20",[("JavaScript",4),("React",3),("SQL",3),("Git",3),("Data Structures",3)]),
 (8,"Business Technology Analyst",5.0,7.0,0,"2027-01-10",[("SQL",3),("Excel",4),("Communication",4),("Power BI",2)]),
]
ROUND_NAMES = {1:"Aptitude", 2:"Technical", 3:"HR"}
TODAY = dt.date(2026, 12, 11)

def q(v):
    if v is None: return "NULL"
    if isinstance(v, (int, float)): return str(v)
    return "'" + str(v).replace("'", "''") + "'"
def insert(table, cols, rows):
    out = [f"INSERT INTO {table} ({', '.join(cols)}) VALUES"]
    out.append(",\n".join("  (" + ", ".join(q(x) for x in r) + ")" for r in rows) + ";\n")
    return "\n".join(out)

# ---- students
names = random.sample([f"{f} {l}" for f in FIRST for l in LAST], sum(DEPT_COUNTS))
students, i = [], 0
for d, n in enumerate(DEPT_COUNTS):
    for _ in range(n):
        name = names[i]; i += 1
        cgpa = round(min(9.8, max(6.0, random.gauss(7.7, 0.9))), 2)
        back = random.choices([0,1,2], [80,15,5])[0]
        email = name.lower().replace(" ", ".") + f"{i}@example.edu"
        students.append((i, name, email, d + 1, cgpa, back, 2027))

# ---- student_skills
student_skills, prof = [], {}
for s in students:
    sid, d = s[0], s[3] - 1
    pool = set(random.sample(AFFINITY[d], k=random.randint(4, min(6, len(AFFINITY[d])))))
    pool |= set(random.sample(list(SK), k=random.randint(1, 3)))
    for sk in sorted(pool, key=lambda x: SK[x]):
        p = random.choices([1,2,3,4,5], [8,22,35,25,10])[0]
        student_skills.append((sid, SK[sk], p)); prof[(sid, SK[sk])] = p

# ---- applications + rounds
applications, rounds = [], []
aid = 0
for s in students:
    sid, cgpa, back = s[0], s[4], s[5]
    elig = [(ri + 1, r) for ri, r in enumerate(ROLES) if cgpa >= r[3] and back <= r[4]]
    if random.random() < 0.08 or not elig: continue          # a few never apply
    for rid, r in random.sample(elig, k=min(len(elig), random.randint(2, 5))):
        aid += 1
        drive = dt.date.fromisoformat(r[5])
        applied = drive - dt.timedelta(days=random.randint(5, 20))
        match = sum(prof.get((sid, SK[n]), 0) >= m for n, m in r[6]) / len(r[6])
        if drive > TODAY:
            applications.append((aid, sid, rid, applied.isoformat(), "Applied")); continue
        status, p = "Offered", 0.35 + 0.55 * match
        probs = {1: min(0.95, p + 0.15), 2: p, 3: 0.85}
        for rn in (1, 2, 3):
            roll = random.random()
            res = "Pass" if roll < probs[rn] else ("Absent" if (rn == 1 and roll > 0.93) else "Fail")
            rounds.append((len(rounds) + 1, aid, rn, ROUND_NAMES[rn],
                           res, (drive + dt.timedelta(days=rn - 1)).isoformat()))
            if res != "Pass": status = "Rejected"; break
        applications.append((aid, sid, rid, applied.isoformat(), status))

parts = ["-- Campus Placement and Skill-Gap Analytics | 02_sample_data.sql",
         "-- SIMULATED DATA generated by tools/generate_data.py (seed 2026). Not real students.",
         "USE placement_skill_gap_analytics;\n"]
parts.append(insert("departments", ["dept_name"], [(d,) for d in DEPTS]))
parts.append(insert("students", ["student_id","full_name","email","dept_id","cgpa","backlogs","grad_year"], students))
parts.append(insert("skills", ["skill_name","category"], SKILLS))
parts.append(insert("student_skills", ["student_id","skill_id","proficiency"], student_skills))
parts.append(insert("companies", ["company_name","sector"], COMPANIES))
parts.append(insert("job_roles", ["company_id","role_title","package_lpa","min_cgpa","max_backlogs","drive_date"],
                    [r[:6] for r in ROLES]))
parts.append(insert("role_required_skills", ["role_id","skill_id","min_proficiency"],
                    [(ri + 1, SK[n], m) for ri, r in enumerate(ROLES) for n, m in r[6]]))
parts.append(insert("applications", ["application_id","student_id","role_id","applied_on","final_status"], applications))
parts.append(insert("round_results", ["result_id","application_id","round_no","round_name","result","scored_on"], rounds))
open("sql/02_sample_data.sql", "w").write("\n".join(parts))
print(len(students), "students,", len(applications), "applications,", len(rounds), "round rows")
