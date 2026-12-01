/* Question: What are the most in_demand skills for data engneers?
    a. identify the top 10 in-demand skills for data engineers
    b. Focus on the remote job postings 
        c. Why? retrieves the top !0 skills woth the highest demand in the remote job mrket , providing insights into the most valuable skills for data engineers seeking remote work
*/
SELECT 
    sk.skills,
    COUNT(*) AS skill_count
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS s 
    ON j.job_id = s.job_id
INNER JOIN skills_dim AS sk 
    ON sk.skill_id = s.skill_id
WHERE j.job_title_short = 'Data Engineer'
  AND j.job_work_from_home = 'True'
GROUP BY sk.skills
ORDER BY skill_count DESC
LIMIT 10 ;


/*


┌────────────┬─────────────┐
│   skills   │ skill_count │
│  varchar   │    int64    │
├────────────┼─────────────┤
│ sql        │       29221 │
│ python     │       28776 │
│ aws        │       17823 │
│ azure      │       14143 │
│ spark      │       12799 │
│ airflow    │        9996 │
│ snowflake  │        8639 │
│ databricks │        8183 │
│ java       │        7267 │
│ gcp        │        6446 │
└────────────┴─────────────┘

*/

/*Question 2 : Calculate the percentage of remote Data Engineer job postings that mention each skill, 
then return the top 10 by that percentage.*/

WITH total_remote_jobs AS (
    SELECT COUNT(*) AS total_count
    FROM job_postings_fact
    WHERE job_title_short = 'Data Engineer'
      AND job_work_from_home = 'True'
)
SELECT 
    sk.skills,
    COUNT(j.job_id) AS skill_count,
    ROUND(COUNT(j.job_id) * 100.0 / (SELECT total_count FROM total_remote_jobs), 2) AS percentage
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS s 
    ON j.job_id = s.job_id
INNER JOIN skills_dim AS sk 
    ON sk.skill_id = s.skill_id
WHERE j.job_title_short = 'Data Engineer'
  AND j.job_work_from_home = 'True'
GROUP BY sk.skills
ORDER BY percentage DESC
LIMIT 10;


/*## Key Insights
- **SQL and Python are the baseline.Each appears in about 2 of every 3 remote postings.
- Cloud separates candidates.There is a ~25-point drop from Python to AWS. AWS leads, followed by Azure, with GCP further behind.
- The modern data stack shows up clearly.Spark, Airflow, Snowflake and Databricks cover processing, orchestration and warehousing.
- Even at this day and age Java still matters.At 16.6%, it appears more often than GCP.
- Percentages give context to raw counts. The ranking is the same in both queries, but "2 in 3 postings" 
    is easier to act on than "29,221 mentions."

## Limitations
- Percentages sum to over 100% because postings list multiple skills.
- The denominator includes postings with no skills listed, so percentages may be slightly understated.
- Postings reflect what employers ask for, not necessarily day-to-day work.
- Remote-only scope; on-site roles may differ.



┌────────────┬─────────────┬────────────┐
│   skills   │ skill_count │ percentage │
│  varchar   │    int64    │   double   │
├────────────┼─────────────┼────────────┤
│ sql        │       29221 │      66.63 │
│ python     │       28776 │      65.62 │
│ aws        │       17823 │      40.64 │
│ azure      │       14143 │      32.25 │
│ spark      │       12799 │      29.19 │
│ airflow    │        9996 │      22.79 │
│ snowflake  │        8639 │       19.7 │
│ databricks │        8183 │      18.66 │
│ java       │        7267 │      16.57 │
│ gcp        │        6446 │       14.7 │
└────────────┴─────────────┴────────────┘
*/



