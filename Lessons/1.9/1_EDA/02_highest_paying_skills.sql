/*
 IDentify the Top-paying skills (remote Data Engineers) as well as:
Median yearly salary by skill, keeping only skills with 100+ postings.

## Key Insights
- **Software and infrastructure skills pay most.** Rust ($210k), Golang and Terraform ($184k) lead.
- **Terraform balances pay and demand.** $184k median across 3,248 postings.
- **Airflow is the only skill in both the top 10 for demand and top 25 for pay.**
- **Core skills (SQL, Python, AWS, Spark) don't appear.** They're common baselines, so they don't set pay apart.
- **Some entries (GDPR, Zoom, Atlassian) likely reflect role or seniority, not the skill.**

## Limitations
- Median uses only postings with a listed salary, so samples for niche skills may be small.
- Skills co-occur in postings, so pay can't be attributed to a single skill.
*/


SELECT 
    sk.skills,
    ROUND(MEDIAN(j.salary_year_avg), 0)as median_salary,
    COUNT(*) AS demand_count
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS s 
    ON j.job_id = s.job_id
INNER JOIN skills_dim AS sk 
    ON sk.skill_id = s.skill_id
WHERE j.job_title_short = 'Data Engineer'
  AND j.job_work_from_home = 'True'
GROUP BY sk.skills
HAVING 
    COUNT(*) > 100
ORDER BY median_salary DESC
LIMIT 25 ;






/*


/*
Highest-paying skills for remote Data Engineers (skills with 100+ postings):

Key Insights:
- Rust is the top-paying skill at $210K median, but demand is thin (232 postings).
- Terraform and Golang tie at $184K. Terraform has far stronger demand (3,248 postings vs. 912).
- Other high-paying skills with solid demand:
  - Spring: $175.5K median salary (364 postings)
  - Neo4j: $170K median salary (277 postings)
  - GDPR: $169.6K median salary (582 postings)
  - GraphQL: $167.5K median salary (445 postings)
  - Kubernetes: $150.5K median salary (4,202 postings)
  - Airflow: $150K median salary (9,996 postings)
- The core data tools (SQL, Python, Spark) don't appear in the top 25 for pay.
  The premium goes to software and infrastructure skills.

Takeaway: Terraform is the best balance of pay and demand. Airflow and
Kubernetes are the safest high-volume skills but pay less. Rust pays the most
but is a niche bet. Medians only cover postings that list a salary, so they may
skew toward companies that disclose pay.
*/
│   skills   │ median_salary │ demand_count │
│  varchar   │    double     │    int64     │
├────────────┼───────────────┼──────────────┤
│ rust       │      210000.0 │          232 │
│ golang     │      184000.0 │          912 │
│ terraform  │      184000.0 │         3248 │
│ spring     │      175500.0 │          364 │
│ neo4j      │      170000.0 │          277 │
│ gdpr       │      169616.0 │          582 │
│ zoom       │      168438.0 │          127 │
│ graphql    │      167500.0 │          445 │
│ mongo      │      162250.0 │          265 │
│ fastapi    │      157500.0 │          204 │
│ bitbucket  │      155000.0 │          478 │
│ django     │      155000.0 │          265 │
│ crystal    │      154224.0 │          129 │
│ c          │      151500.0 │          444 │
│ atlassian  │      151500.0 │          249 │
│ typescript │      151000.0 │          388 │
│ kubernetes │      150500.0 │         4202 │
│ ruby       │      150000.0 │          736 │
│ node       │      150000.0 │          179 │
│ airflow    │      150000.0 │         9996 │
│ css        │      150000.0 │          262 │
│ redis      │      149000.0 │          605 │
│ vmware     │      148798.0 │          136 │
│ ansible    │      148798.0 │          475 │
│ jupyter    │      147500.0 │          400 │
└────────────┴───────────────┴──────────────┘
  25 rows                         3 columns

*/