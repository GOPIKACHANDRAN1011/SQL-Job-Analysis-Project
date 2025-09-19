--Main job postings table
CREATE TABLE job_postings (
    job_link TEXT PRIMARY KEY,
    last_processed_time TIMESTAMP,
    last_status TEXT,
    got_summary BOOLEAN,
    got_ner BOOLEAN,
    is_being_worked BOOLEAN,
    job_title TEXT,
    company TEXT,
    job_location TEXT,
    first_seen TIMESTAMP,
    search_city TEXT,
    search_country TEXT,
    search_position TEXT,
    job_level TEXT,
    job_type TEXT
);

-- Job skills table
CREATE TABLE job_skills (
    job_link TEXT,
    job_skills TEXT,
    FOREIGN KEY (job_link) REFERENCES job_postings (job_link)
);

-- Job summary table
CREATE TABLE job_summary (
    job_link TEXT,
    job_summary TEXT,
    FOREIGN KEY (job_link) REFERENCES job_postings (job_link)
);

--Total Number of Job Postings
SELECT COUNT(*) AS total_jobs
FROM job_postings;

--Top 10 Companies with Most Job Postings
SELECT company, COUNT(*) AS job_count
FROM job_postings
GROUP BY company
ORDER BY job_count DESC
LIMIT 10;

--Most Common Job Title
SELECT job_title, COUNT(*) AS frequency
FROM job_postings
GROUP BY job_title
ORDER BY frequency DESC
LIMIT 10;

--Job Title with their Summary
SELECT jp.job_title, js.job_summary
FROM job_postings jp
JOIN job_summary js ON jp.job_link = js.job_link
LIMIT 10;

--Jobs in Canada that requires SQL
SELECT jp.job_title, jp.company, jp.job_location
FROM job_postings jp
JOIN job_skills sk ON jp.job_link = sk.job_link
WHERE jp.search_country = 'Canada'
AND sk.job_skills LIKE '%SQL%';

--Comapnies hiring for Remote Jobs
SELECT DISTINCT company
FROM job_postings
WHERE job_type LIKE '%Remote%';

--Count Jobs by Country
SELECT search_country, COUNT(*) AS job_count
FROM job_postings
GROUP BY search_country
ORDER BY job_count DESC;

--Top Job Level
SELECT job_level, COUNT(*) AS count
FROM job_postings
GROUP BY job_level
ORDER BY count DESC;

--Jobs requiring SQL but not Python
SELECT DISTINCT jp.job_title, jp.company
FROM job_postings jp
JOIN job_skills sk ON jp.job_link = sk.job_link
WHERE sk.job_skills LIKE '%SQL%'
 AND NOT EXISTS (
		SELECT 1 
	  	FROM job_skills js
      	WHERE js.job_link = jp.job_link
      	AND js.job_skills LIKE '%Python%'
);

--Top 5 Companies hiring for Data Analyst roles
SELECT company, COUNT(*) AS job_count
FROM job_postings
WHERE job_title LIKE '%Data Analyst%'
GROUP BY company
ORDER BY job_count DESC
LIMIT 5;

--Rank skills by demand within each job level
SELECT job_level, job_skills, demand, 
RANK() OVER (PARTITION BY job_level ORDER BY demand DESC) AS rank
FROM (
    SELECT jp.job_level, sk.job_skills, COUNT(*) AS demand
    FROM job_postings jp
    JOIN job_skills sk ON jp.job_link = sk.job_link
    GROUP BY jp.job_level, sk.job_skills
)t;

--Top 3 skills per company
WITH skill_counts AS (
    SELECT jp.company, sk.job_skills, COUNT(*) AS demand,
    ROW_NUMBER() OVER (PARTITION BY jp.company ORDER BY COUNT(*) DESC) AS rn
    FROM job_postings jp
    JOIN job_skills sk ON jp.job_link = sk.job_link
    GROUP BY jp.company, sk.job_skills
)
SELECT company, job_skills, demand
FROM skill_counts
WHERE rn <= 3;








