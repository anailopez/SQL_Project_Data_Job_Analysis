/*
Question: What are the most in-demand skills for data analysts?
    - Identify the top 5 in-demand skills for data analysts
    - Focus on all job postings
    - Why? Retrieves the top 5 skills with the highest demand in the job market,
        providing insights into the most valuable skills for job seekers
*/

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


