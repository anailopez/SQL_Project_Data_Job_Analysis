/*
Question: What are the top skills based on salary?
    - Look at the average salary associated with each skill for Data Analyst positions
    - Focuses on roles with specified salaries, regardless of location
    - Why? It reveals how different skills impact salary levels for Data Analysts and 
        helps identify the most financially rewarding skills to acquire or improve
*/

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

