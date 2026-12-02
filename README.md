<h1 align="center">What Should a Data Engineer Learn?</h1>
<p align="center"><b>Pay vs. demand in remote Data Engineer job postings, analysed in SQL</b></p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL-Analysis-blue" alt="SQL">
  <img src="https://img.shields.io/badge/Focus-Remote%20Data%20Engineer%20Jobs-informational" alt="Focus">
  <img src="https://img.shields.io/badge/Method-Median%20%2B%20Log--scaled%20Score-success" alt="Method">
  <img src="https://img.shields.io/badge/Status-Complete-brightgreen" alt="Status">
</p>

<p align="center">
  <img src="Images/00_project_overview.png" alt="From raw postings to ranked skills" width="900">
</p>

> **The question:** every skill costs hours to learn. Which ones are worth it once you weigh what they pay against how often employers actually ask for them?

---

## Contents

[Answer in 30 seconds](#answer-in-30-seconds) · [Results](#results) · [Key findings](#key-findings) · [How I did it](#how-i-did-it) · [Method decisions](#method-decisions-worth-reviewing) · [Limitations](#limitations) · [Next steps](#next-steps) · [Run it](#run-it) · [About me](#about-me)

---

## Answer in 30 seconds

**Terraform.** It has the highest median salary of any skill with meaningful volume (**$184K**) and still ranks **#1** on a blended pay-and-demand score. **SQL and Python** are the demand backbone. **Rust** pays the most on paper but is a thin market.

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

\*Remote Data Engineer postings with a listed annual salary. Run [`03_Optimal_skills.sql`](1_EDA/03_Optimal_skills.sql) for the full top 25.

**Practical read:** build the demand base (SQL, Python, a cloud platform, Airflow, Spark), then add Terraform as the pay differentiator.

---

## Results

### 1. The blended ranking

Skills ranked by a score that rewards both pay and demand.

![Top 15 skills by optimal score](Images/02_optimal_skills.png)

### 2. Pay vs. demand

No skill wins on both axes. Terraform sits alone at the top for pay, while Python and SQL sit far right on volume at the low end of the salary range.

![Median salary vs. postings](Images/03_pay_vs_demand.png)

### 3. Why salary alone misleads

Ranking on median salary alone surfaces Rust, Go and several niche entries. This is why a demand-aware score was needed.

![Top 10 skills by median salary](Images/01_top_paying_skills.png)

---

## Key findings

1. **Pay premiums sit in software and infrastructure skills, not core data tools.** The raw top earners are Rust, Go, Terraform, Spring and GraphQL. SQL, Spark and Snowflake all sit at or below roughly $140K.
2. **Demand and pay are different axes.** Python and SQL rank high on volume while paying near the bottom of the range. Terraform and Kubernetes rank high on pay.
3. **Rust drops out once demand is weighted in.** It tops the raw salary ranking at $210K, but its posting volume is too thin to compete on the blended score. That makes it a niche bet rather than a safe one.
4. **The strategy that follows:** learn the high-volume foundations first, then layer on Terraform for the pay premium.

---

## How I did it

**Question → SQL → ranked answer**, in three scripts:

| Script | Question it answers |
|---|---|
| [`01_top_demanded_skills.sql`](1_EDA/01_top_demanded_skills.sql) | What are the most in-demand skills for remote Data Engineers? |
| [`02_highest_paying_skills.sql`](1_EDA/02_highest_paying_skills.sql) | Which skills have the highest median salary? |
| [`03_Optimal_skills.sql`](1_EDA/03_Optimal_skills.sql) | Which skills best balance demand and salary? |

```mermaid
flowchart LR
    A[job_postings_fact] --> B[skills_job_dim]
    B --> C[skills_dim]
    C --> D{{"Filter: Data Engineer, remote, salary listed"}}
    D --> E["Group by skill: COUNT and MEDIAN"]
    E --> F["HAVING 100+ postings"]
    F --> G["Score = LN(count) x median salary"]
```

**Tech stack:** SQL (joins, aggregation, `MEDIAN`, `HAVING`, log-scaling) · Engine: [TODO: DuckDB / your SQL engine] · Tables: `job_postings_fact`, `skills_job_dim`, `skills_dim`

**Dataset:** [TODO: add source / link here]

### SQL skills demonstrated

| Skill | Where it shows up |
|---|---|
| Multi-table joins | `job_postings_fact` ↔ `skills_job_dim` ↔ `skills_dim`, one-to-many relationships handled correctly |
| Aggregate functions | `MEDIAN` over `salary_year_avg`, `COUNT` for demand, `LN` for log-scaling |
| Post-aggregation filtering | `HAVING` applies the 100+ postings cutoff after `GROUP BY` |
| Custom scoring in SQL | `LN(COUNT(*)) * MEDIAN(salary)`, with the weighting stated in the query comments |
| Query hygiene | Explicit `IS NOT NULL` filters so counts and medians cover the same population |

---

## Method decisions worth reviewing

**Scope.** `job_title_short = 'Data Engineer'`, `job_work_from_home = True`, `salary_year_avg IS NOT NULL`, and at least 100 postings per skill to exclude statistical noise.

**Median, not mean.** Salary data is right-skewed. A handful of very high postings would drag a mean upward and distort the ranking.

**A data-quality bug I caught and fixed.** My first pass computed median salary correctly (`MEDIAN` ignores nulls) but counted demand with `COUNT(*)` across *all* postings, including those with no salary. That inflated demand and made it inconsistent with the salary sample. Airflow showed 9,996 postings before the filter and 386 after. Every number in the final analysis uses a single, consistent population.

**A scoring formula with a stated rationale.**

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

## Next steps

- [ ] Control for seniority by segmenting on title (senior vs. non-senior)
- [ ] Analyse skill co-occurrence to identify high-paying skill bundles
- [ ] Add a time dimension to test whether Terraform's premium is rising or fading
- [ ] Bootstrap confidence intervals on medians for low-volume skills

---

## Run it

```bash
git clone https://github.com/Dhark-knight/SQL-DATA-ENGINEERING.git
cd SQL-DATA-ENGINEERING
# Load the dataset into your SQL engine, then run the scripts in order:
#   1_EDA/01_top_demanded_skills.sql
#   1_EDA/02_highest_paying_skills.sql
#   1_EDA/03_Optimal_skills.sql
```

```
SQL-DATA-ENGINEERING/
├── 1_EDA/
│   ├── 01_top_demanded_skills.sql
│   ├── 02_highest_paying_skills.sql
│   └── 03_Optimal_skills.sql
├── Images/
│   ├── 00_project_overview.png
│   ├── 01_top_paying_skills.png
│   ├── 02_optimal_skills.png
│   └── 03_pay_vs_demand.png
└── README.md
```

---

## About me

**Clinton Chidera Emengini**: licensed pharmacist (B.Pharm, University of Nigeria, Nsukka) moving into data analytics and engineering, with SQL, PostgreSQL, Python (pandas) and Power BI experience. I like questions where a defensible method matters as much as the answer.

[LinkedIn](https://www.linkedin.com/in/clinton-emengini-143bba2b9) · [GitHub](https://github.com/Dhark-knight) · emenginiclinton@gmail.com
