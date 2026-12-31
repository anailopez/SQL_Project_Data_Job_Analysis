/*
Question: What are the most optimal skills to learn? (AKA what skills are in high demand AND high paying?)
    - Identify skills in high demand and associated with high average salaries for Data Analyst roles
    - Concentrates on remote positions with specified salaries
    - Why? Targets skills that offer job security (high demand) and financial benefits (high salaries),
        offering strategic insights for career development in data analysis
*/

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
