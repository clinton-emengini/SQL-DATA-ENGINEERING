/*
Question: What are the most optimal skills for data engineers, balancing both demand and salary?
- Create a ranking column that combines demand count and median salary to identify the most valuable skills.
- Focus only on remote Data Engineer positions with specified annual salaries.
- Why?
    - This approach highlights skills that balance market demand and financial reward. It weights core skills appropriately instead of letting rare, outlier skills with high salaries dominate the results.
*/
SELECT
    sk.skills,
    ROUND(MEDIAN(j.salary_year_avg), 0) AS median_salary,
    COUNT(*) as demand_count,
    ROUND(LN(COUNT(*)), 1) AS ln_demand_count,
    ROUND(LN(COUNT(*)) * MEDIAN(j.salary_year_avg) / 1000000, 2) AS optimal_score
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS s
    ON j.job_id = s.job_id
INNER JOIN skills_dim AS sk
    ON sk.skill_id = s.skill_id
WHERE j.job_title_short = 'Data Engineer'
  AND j.job_work_from_home = 'True'
  AND j.salary_year_avg IS NOT NULL
GROUP BY sk.skills
HAVING COUNT(*) > 100
ORDER BY optimal_score DESC
LIMIT 25;


/*

/*
Optimal skills for remote Data Engineers (salary-listed postings, 100+ demand):

Key Insights:
- Terraform ranks #1 (score 0.97) on pay alone: $184K median, the highest in the
  list, with only 193 postings. Strong pay can outweigh modest demand.
- Python (0.95) and SQL (0.91) rank high because of demand, not pay. They have
  the most postings (1,133 and 1,128) but sit near the bottom of the salary range
  ($135K and $130K). They are the safe baseline skills.
- Pipeline and cloud tools fill the top 10: AWS, Airflow, Spark, Kafka, Snowflake.
  All pay $135K-$150K with 290-780 postings.
- Kubernetes pays the most after Terraform ($150.5K) but has just 147 postings,
  so it falls to 13th. Good pay, but a narrower market.
- Salaries are tightly clustered ($128K-$150K for almost everything except
  Terraform), so demand does most of the ranking work in the middle of the list.
- Rust and Golang, the top earners in the raw salary query, no longer lead.
  Rust drops off the list entirely, and Go falls to 22nd (0.66).

Takeaway: Learn SQL and Python for demand, add Airflow, Spark and a cloud
platform (AWS) to cover the core pipeline stack, and use Terraform as the
high-pay differentiator. Caveat: counts now include only postings with a listed
salary, so samples are smaller (Terraform's 193 is thin), and the score
(ln(demand) x median salary) is one of several reasonable weightings.
*/
┌────────────┬───────────────┬──────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ demand_count │ ln_demand_count │ optimal_score │
│  varchar   │    double     │    int64     │     double      │    double     │
├────────────┼───────────────┼──────────────┼─────────────────┼───────────────┤
│ terraform  │      184000.0 │          193 │             5.3 │          0.97 │
│ python     │      135000.0 │         1133 │             7.0 │          0.95 │
│ aws        │      137320.0 │          783 │             6.7 │          0.91 │
│ sql        │      130000.0 │         1128 │             7.0 │          0.91 │
│ airflow    │      150000.0 │          386 │             6.0 │          0.89 │
│ spark      │      140000.0 │          503 │             6.2 │          0.87 │
│ kafka      │      145000.0 │          292 │             5.7 │          0.82 │
│ snowflake  │      135500.0 │          438 │             6.1 │          0.82 │
│ azure      │      128000.0 │          475 │             6.2 │          0.79 │
│ java       │      135000.0 │          303 │             5.7 │          0.77 │
│ scala      │      137290.0 │          247 │             5.5 │          0.76 │
│ git        │      140000.0 │          208 │             5.3 │          0.75 │
│ kubernetes │      150500.0 │          147 │             5.0 │          0.75 │
│ databricks │      132750.0 │          266 │             5.6 │          0.74 │
│ redshift   │      130000.0 │          274 │             5.6 │          0.73 │
│ gcp        │      136000.0 │          196 │             5.3 │          0.72 │
│ nosql      │      134415.0 │          193 │             5.3 │          0.71 │
│ hadoop     │      135000.0 │          198 │             5.3 │          0.71 │
│ pyspark    │      140000.0 │          152 │             5.0 │           0.7 │
│ docker     │      135000.0 │          144 │             5.0 │          0.67 │
│ mongodb    │      135750.0 │          136 │             4.9 │          0.67 │
│ go         │      140000.0 │          113 │             4.7 │          0.66 │
│ r          │      134775.0 │          133 │             4.9 │          0.66 │
│ github     │      135000.0 │          127 │             4.8 │          0.65 │
│ bigquery   │      135000.0 │          123 │             4.8 │          0.65 │
/*