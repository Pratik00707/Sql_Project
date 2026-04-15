create database Job;
use Job;

-- Create Table of job_data
CREATE TABLE job_data (
    job_id INT PRIMARY KEY,
    job_title VARCHAR(50),
    company_size VARCHAR(20),
    industry VARCHAR(50),
    country VARCHAR(50),
    remote_type VARCHAR(20),
    experience_level VARCHAR(20),
    years_experience INT,
    education VARCHAR(20),
    skills_python INT,
    skills_sql INT,
    skills_ml INT,
    skills_deep INT,
    skills_cloud INT,
    salary INT,
    job_posting_duration INT,
    job_posting_year INT,
    hiring_urgency VARCHAR(20),
    job_openings INT
);

-- Add colume "Yearly_salary"--
select * from job_data;
ALTER TABLE job_data 
ADD yearly_salary INT;

UPDATE job_data
SET yearly_salary = salary * 12
WHERE job_id > 0;


-- Salary by Job Role--
SELECT job_title, AVG(YEARLY_salary) AS avg_salary
FROM job_data
GROUP BY job_title
ORDER BY avg_salary DESC;


-- window function --
SELECT job_title, country, yearly_salary as high_salary
FROM (
    SELECT job_title, country, yearly_salary,
           RANK() OVER (PARTITION BY job_title ORDER BY yearly_salary DESC) AS rnk
    FROM job_data
) t
WHERE rnk = 1;

-- To find the average salary based on different education levels.
SELECT education, AVG(YEARLY_salary) AS avg_salary
FROM job_data
GROUP BY education;

-- To analyze how salary varies based on experience level.
SELECT experience_level, AVG(YEARLY_salary) AS avg_salary
FROM job_data
GROUP BY experience_level;


-- To analyze how salary varies based on Skills
SELECT 
    AVG(CASE WHEN skills_python = 1 THEN YEARLY_salary END) AS python_salary,
    AVG(CASE WHEN skills_sql = 1 THEN YEARLY_salary END) AS sql_salary,
    AVG(CASE WHEN skills_ml = 1 THEN YEARLY_salary END) AS ml_salary
FROM job_data;

-- To analyze how salary varies based on remote type.
SELECT remote_type, AVG(YEARLY_salary) as salarys
FROM job_data
GROUP BY remote_type
order by salarys desc;

-- To identify the number of job opening in each job category
CREATE VIEW Vacancies AS
SELECT job_title, COUNT(*) AS total_job_openings
FROM job_data
GROUP BY job_title
ORDER BY total_job_openings DESC;

select job_title, total_job_openings from vacancies;

-- create table of job
CREATE TABLE job_info AS
SELECT job_id, job_title, industry, country, remote_type, hiring_urgency
FROM job_data;
select * from job_info;

-- create table of salary
CREATE TABLE salary_infos AS
SELECT job_id, salary
FROM job_data;
select * from salary_infos;

-- create table of skills
CREATE TABLE skills_info AS
SELECT job_id, skills_python, skills_sql, skills_ml, skills_cloud
FROM job_data;
select * from skills_info;

SELECT j.job_title, j.country, s.salary
FROM job_info j
JOIN salary_infos s ON j.job_id = s.job_id;

-- To Finds salary for Python-skilled jobs
SELECT j.job_title, s.salary
FROM job_info j
inner JOIN salary_infos s ON j.job_id = s.job_id
inner JOIN skills_info sk ON j.job_id = sk.job_id
WHERE sk.skills_python = 1
limit 10;

-- To compare average salary based on different skills (Python, SQL, ML).
SELECT 
    'Python' AS skill, AVG(salary)
FROM job_data WHERE skills_python = 1
UNION
SELECT 'SQL', AVG(salary)
FROM job_data WHERE skills_sql = 1
UNION
SELECT 'ML', AVG(salary)
FROM job_data WHERE skills_ml = 1;

-- To finds top salary in entire dataset
SELECT job_title, country, yearly_salary
FROM job_data
WHERE yearly_salary = (
    SELECT MAX(yearly_salary)
    FROM job_data
);

-- To identify the highest paying country for each job title based on yearly salary.
SELECT job_title, country, yearly_salary
FROM (
    SELECT job_title, country, yearly_salary,
           ROW_NUMBER() OVER (PARTITION BY job_title ORDER BY yearly_salary DESC) AS rn
    FROM job_data
) t
WHERE rn = 1;

-- To identify the highest paying country for each job title based on yearly salary.
SELECT job_title, country, yearly_salary
FROM (
    SELECT job_title, country, yearly_salary,
           RANK() OVER (PARTITION BY job_title ORDER BY yearly_salary DESC) AS rnk
    FROM job_data
) t
WHERE rnk = 1 AND country = 'India';

-- Find the average salary for each job role only in India.
SELECT job_title, AVG(yearly_salary) AS avg_salary
FROM job_data
WHERE country = 'India'
GROUP BY job_title
ORDER BY avg_salary DESC;
