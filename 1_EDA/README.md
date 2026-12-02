# What Should a Data Engineer Learn? Pay vs. Demand in Remote Job Postings
![Project 1 Overview](../Images/00_project_overview.png)
**SQL exploratory analysis of remote Data Engineer postings that answers one question: which skills are worth learning once you weigh salary against how often employers ask for them?**

---

## Executive Summary

**Short answer:** Terraform. It has the highest median salary of any skill with meaningful volume ($184K) and still ranks #1 on a blended pay-and-demand score. SQL and Python are the demand backbone. Rust pays the most but is a thin market.

| Rank | Skill | Median salary | Postings* | Score |
|---|---|---|---|---|
| 1 | Terraform | $184,000 | 193 | 0.97 |
| 2 | Python | $135,000 | 1,133 | 0.95 |
| 3 | AWS | $137,320 | 783 | 0.91 |
| 4 | SQL | $130,000 | 1,128 | 0.91 |
| 5 | Airflow | $150,000 | 386 | 0.89 |
| 6 | Spark | $140,000 | 503 | 0.87 |
| 7 | Kafka | $145,000 | 292 | 0.82 |
| 8 | Snowflake | $135,500 | 438 | 0.82 |

\*Remote Data Engineer postings with a listed annual salary. Full top-25 is in  

[Top Demanded Skills Query](../1_EDA/01_top_demanded_skills.sql)


---

## Problem & Context

Choosing which skills to learn next is a time-allocation problem: every skill costs hours, and job-board hype doesn't say which ones actually pay. This project treats it as a data question — instead of ranking skills by salary alone or by posting volume alone, I combine both into a single score and rank accordingly. The dataset is [add source / link here].

---

## Tech Stack

- **SQL** — aggregation, multi-table joins, `MEDIAN`, log-scaled scoring
- **Engine:** [DuckDB / your SQL engine]
- **Tables:** `job_postings_fact`, `skills_job_dim`, `skills_dim`

---

## Analysis Overview

| Script | Question |
|---|---|
| `01_top_demanded_skills.sql` | What are the most in-demand skills for remote Data Engineers? |
| `02_top_paying_skills.sql` | Which skills have the highest median salary? |
| `03_optimal_skills.sql` | Which skills best balance demand and salary? |

![Top 15 skills by optimal score](../Images/02_optimal_skills.png)

---

## Key Findings

1. **Pay premiums sit in software and infrastructure skills, not core data tools.** The raw top earners are Rust, Go, Terraform, Spring and GraphQL. SQL, Spark and Snowflake all sit at or below roughly $140K.
2. **Demand and pay are different axes.** Python and SQL rank high on volume while paying near the bottom of the range. Terraform and Kubernetes rank high on pay.
3. **Rust drops out entirely once demand is weighted in.** It tops the raw salary ranking at $210K but has only 232 postings — a niche bet rather than a safe one.
4. **Practical read:** build the demand base (SQL, Python, a cloud platform, Airflow, Spark), then add Terraform as the pay differentiator.

### Pay vs. demand

No skill wins on both axes. Terraform sits alone at the top for pay, while Python and SQL sit far right on volume at the low end of the salary range.

![Median salary vs. postings](images/03_pay_vs_demand.png)

### Raw salary ranking (before weighting demand)

Ranking on salary alone surfaces Rust, Go and several niche entries. This is why a demand-aware score was needed.

![Top 10 skills by median salary](../Images/03_pay_vs_demand.png)

---

## SQL Skills Demonstrated

- **Multi-table joins** — `job_postings_fact` ↔ `skills_job_dim` ↔ `skills_dim` (one-to-many relationships handled correctly)
- **Aggregate functions** — `MEDIAN` over `salary_year_avg`, `COUNT` for demand, `LN` for log-scaling
- **`HAVING` for post-aggregation filtering** — the 100+ postings cutoff applied after `GROUP BY`
- **A custom scoring formula in SQL** — `LN(COUNT(*)) * MEDIAN(salary)`, with the weighting chosen deliberately and stated in the query comments
- **Query hygiene** — explicit `IS NOT NULL` filters so counts and medians cover the same population

---

## Method & Decisions Worth Reviewing

**Scope:** `job_title_short = 'Data Engineer'`, `job_work_from_home = True`, `salary_year_avg IS NOT NULL`, and at least 100 postings per skill to exclude statistical noise.

**Median, not mean.** Salary data is right-skewed. A handful of very high postings would drag a mean upward and distort the ranking.

**A data-quality bug I caught and fixed.** My first pass computed median salary correctly (`MEDIAN` ignores nulls) but counted demand with `COUNT(*)` across *all* postings, including those with no salary. That inflated demand and made it inconsistent with the salary sample. Airflow showed 9,996 postings before the filter and 386 after. Every number in the final analysis uses a single, consistent population.

**A scoring formula with a stated rationale:**

```sql
ROUND(LN(COUNT(*)) * MEDIAN(j.salary_year_avg) / 1000000, 2) AS optimal_score
```

- Raw demand would let high-volume skills win on volume alone, so I log-scale it. A skill with 3,000 postings is not treated as 13x more valuable than one with 230.
- Multiplying by median salary keeps pay a first-class factor.
- This is one defensible weighting among several. `SQRT(COUNT(*))` gives demand more influence. The conclusions above hold qualitatively under both, but exact ranks shift.

---

## Limitations

- **Salary disclosure bias.** Only postings that list a salary are included, which skews toward employers that disclose pay.
- **Small samples at the top.** Terraform's 193 postings is enough to rank, but not enough to be precise.
- **Seniority is a confounder.** Senior roles list more skills and pay more, so part of a skill's premium may reflect seniority rather than the skill itself. I have not controlled for this yet.
- **Co-occurrence is ignored.** Skills appear together (Terraform with AWS and Kubernetes). Each is scored independently.
- **Single dataset, single snapshot.** No time dimension, so no trend claims.

## Next Steps

- Control for seniority by segmenting on title (senior vs. non-senior).
- Analyze skill co-occurrence to identify high-paying skill bundles.
- Add a time dimension to test whether Terraform's premium is rising or fading.
- Bootstrap confidence intervals on medians for low-volume skills.

---

## Run It

```bash
git clone [your-repo-url]
cd [your-repo-name]
# Load the dataset into your SQL engine, then run the scripts in order:
#   1_EDA/01_top_demanded_skills.sql -> 1_EDA/02_top_paying_skills.sql -> 1_EDA/03_optimal_skills.sql
```

## Repo Structure

```
1_EDA/
  01_top_demanded_skills.sql
  02_top_paying_skills.sql
  03_optimal_skills.sql
images/
  00_project_overview.png
  01_top_paying_skills.png
  02_optimal_skills.png
  03_pay_vs_demand.png
README.md
```

---

## About Me

**Clinton Chidera Emengini**: licensed pharmacist (B.Pharm, University of Nigeria, Nsukka) moving into data analytics and engineering, with SQL, PostgreSQL, Python (pandas) and Power BI experience. I like questions where a defensible method matters as much as the answer.