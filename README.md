# Introduction
This project focuses on most in-demand skills, the highest paying jobs, and the intersection of in-demand skills and high paying jobs specifically in regards to data analyst roles.

SQL queries used in this project here: [project_sql folder](/project_sql/)

# Background
The questions I wanted to answer through my SQL queries were:
1. What are the top paying data analyst jobs?
2. What skills are required for the top paying analyst jobs?
3. What are the most in-demand skills for data analysts?
4. What are the top skills based on salary?
5. What are the most optimal skills to learn? (AKA what skills are in high demand AND high paying?)

# Tools I Used
In this project, the tools I used to dive into the data analyst job market are as follows:
- **SQL:** Allowed me to query the database in order to collect critical insights for my analysis
- **PostgreSQL:** My chosen database management system

# The Analysis
Here is how I utilized queries to approach each question I sought to answer:

### 1. What are the top paying data analyst jobs?
To identify the highest-paying jobs, I filtered job postings by data analyst positions that are either remote or in the Los Angeles area. I then filtered by the highest average yearly salary.

```sql
SELECT 
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date,
    name AS company_name
FROM
    job_postings_fact
LEFT JOIN company_dim ON
    job_postings_fact.company_id = company_dim.company_id
WHERE 
    (job_location LIKE '%Los Angeles%' OR
    job_work_from_home = TRUE ) AND
    salary_year_avg IS NOT NULL AND
    job_title_short = 'Data Analyst'
ORDER BY 
    salary_year_avg DESC
LIMIT 10;
```
Here's the breakdown of my findings:
- **Wide salary range:** The top ten highest paying data analyst jobs have yearly salaries that span from $184,000 to $650,000, indicating significant salary potential.
- **Diverse employers:** Companies such as TikTok, Meta, and AT&T are among those offering the highest salaries, indicating available positions among a variety of industries.
- **Job title variety:** Job titles varied from those such as 'Data Analyst' to those such as 'Director of Analytics', indicating a variety of positions with the field of data analytics.

### 2. What skills are required for the top paying analyst jobs?
To identify the skills required for the highest earning data analyst jobs, I first filtered for jobs with the highest average yearly salary located either in the Los Angeles area or fully remote and saved that data set as a CTE. Then I proceeded to use that CTE to identify which skills are listed within the job postings of the high-earning jobs.

```sql
WITH top_paying_jobs AS (
    SELECT 
        job_id,
        job_title,
        job_location,
        salary_year_avg,
        name AS company_name
    FROM
        job_postings_fact
    LEFT JOIN company_dim ON
        job_postings_fact.company_id = company_dim.company_id
    WHERE 
        (job_location LIKE '%Los Angeles%' OR
        job_work_from_home = TRUE ) AND
        salary_year_avg IS NOT NULL AND
        job_title_short = 'Data Analyst'
    ORDER BY 
        salary_year_avg DESC
    LIMIT 10
)

SELECT 
    top_paying_jobs.*,
    skills_dim.skills AS skill_name,
    skills_dim.type AS skill_type
FROM
    top_paying_jobs
INNER JOIN skills_job_dim ON
    top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON
    skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY 
        salary_year_avg DESC;
```

Here's the breakdown of my findings:
- **Programming languages:** Among the highest-paying jobs, SQL and Python were commonly listed as essential skills, suggesting a foundation of programming languages is required.
- **Visualization tools**: Tableau and Power BI are also among the most commonly listed skills, suggesting that experience with visualization tools is essential. 

### 3. What are the most in-demand skills for data analysts?
To identify the most in-demand skills, I filtered by the skills mentioned in each job posting, identifying the top 5 skills are most commonly listed.

```sql
SELECT 
    skills_dim.skill_id AS id,
    skills AS skill_name,
    type AS skill_type,
    COUNT(skills_job_dim.job_id) AS num_of_postings
FROM skills_job_dim
INNER JOIN skills_dim ON
    skills_job_dim.skill_id = skills_dim.skill_id
INNER JOIN job_postings_fact ON
    skills_job_dim.job_id = job_postings_fact.job_id
WHERE job_postings_fact.job_title_short = 'Data Analyst'
GROUP BY
    id
ORDER BY 
    num_of_postings DESC
LIMIT 5;
```

Here's the breakdown of my findings:
- Among the highest-paying jobs, SQL and Python were commonly listed as essential skills, indicating a foundation of programming languages is required.
- Excel, Tableau, and Power BI are also among the most commonly listed skills, indicating the importance of these skills for data storytelling and decision support. 

### 4. What are the top skills based on salary?
To identify the top skills based on salary, I first filtered by job postings with the highest average yearly salaries and then identified which skills those postings most commonly listed.

```sql
SELECT 
    ROUND(AVG(job_postings_fact.salary_year_avg), 2) AS yearly_salary,
    skills_dim.skills AS skill_name,
    skills_dim.type AS skill_type
FROM job_postings_fact 
INNER JOIN skills_job_dim ON
    job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON
    skills_job_dim.skill_id = skills_dim.skill_id
WHERE job_postings_fact.salary_year_avg IS NOT NULL AND
    job_postings_fact.job_title_short = 'Data Analyst'
GROUP BY 
    skills_dim.skill_id
ORDER BY
    yearly_salary DESC
LIMIT 25;
```

Here's the breakdown of my findings:
- **High demand for Big Data and ML skills:** Jobs with the highest salaries require skills based in big data technologies (PySpark, Touchbase) and machine learning tools (DataRobot, Jupyter), reflecting the industry's emphasis on data processing and predictive modeling capabilities.
- **Software development and deployment proficiency**: The jobs with the highest salaries displayed a need for knowledge in development and deployment tools (GitLab, Kubernetes, Airflow), indicating a crossover between data analysis and engineering 
- **Cloud tools and technologies:** Familiarity with cloud and data engineering tools such as Databricks indicates that cloud-based proficiency boosts earning potential.


### 5. What are the most optimal skills to learn?
To identify which skills are most optimal, I utilized two CTEs: one to determine which skills are most in demand and one to establish the highest-paying skills. I then joined the two data sets created by both CTEs and filtered by the highest salary and the total amount of job postings that reference each skill.

```sql

WITH skills_demand AS (
    SELECT 
        skills_dim.skill_id AS id,
        skills AS skill_name,
        type AS skill_type,
        COUNT(skills_job_dim.job_id) AS num_of_postings
    FROM skills_job_dim
    INNER JOIN skills_dim ON
        skills_job_dim.skill_id = skills_dim.skill_id
    INNER JOIN job_postings_fact ON
        skills_job_dim.job_id = job_postings_fact.job_id
    WHERE job_postings_fact.job_title_short = 'Data Analyst' AND
        job_postings_fact.salary_year_avg IS NOT NULL AND
        job_postings_fact.job_work_from_home = TRUE
    GROUP BY
        id
),
top_paying_skills AS (
    SELECT 
        skills_dim.skill_id AS id,
        ROUND(AVG(job_postings_fact.salary_year_avg), 2) AS yearly_salary,
        skills_dim.skills AS skill_name,
        skills_dim.type AS skill_type
    FROM job_postings_fact 
    INNER JOIN skills_job_dim ON
        job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON
        skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_postings_fact.salary_year_avg IS NOT NULL AND
        job_postings_fact.job_title_short = 'Data Analyst' AND
        job_postings_fact.job_work_from_home = TRUE
    GROUP BY 
        id
)

SELECT 
    skills_demand.id,
    skills_demand.skill_name,
    skills_demand.num_of_postings AS demand_count,
    top_paying_skills.yearly_salary AS avg_salary
FROM skills_demand
INNER JOIN top_paying_skills ON
    skills_demand.id = top_paying_skills.id
WHERE
    skills_demand.num_of_postings > 10
ORDER BY 
    avg_salary DESC,
    demand_count DESC
LIMIT 25;
```

Here's the breakdown of my findings:
- **High demand for programming langauges:** Python and R are both highly in demand among the highest-paying skills, indicating that proficiency in these programming languages is in high demand.
- **Business inteligence and visualization tools:** Tableau is highly in demand, indicating the critical role of data visualization
- **Cloud computing expertise:** Snowflake, Azure, and AWS are commonly listed, indicating the importance of cloud platforms in data analytics.
