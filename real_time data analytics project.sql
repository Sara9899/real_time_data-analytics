create database sql_mentor_db;
USE sql_mentor_db;

CREATE TABLE user_submissions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    question_id INT,
    points INT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    username VARCHAR(50)
);
select * from user_submissions;


-- List all distinct users and their overall performance statistics.Return:
  -- user_name
  -- total_submissions
   -- total_points_earned
	-- 	correct_submissions
	-- incorrect_submissions
select
     USERNAME,
     COUNT(ID) AS TOTAL_SUBMISSIONS, 
     SUM(POINTS) AS POINTS_EARNED 
from user_submissions
GROUP BY USERNAME
ORDER BY TOTAL_SUBMISSIONS DESC;

-- CALCULATE THE DAILY AVERAGE POINTS FOR EACH USERS.
-- EACH DAY
-- EACH USER AND THEIR DAILY AVG POINTS
-- GROUP BY DAY AND USER
SELECT * FROM USER_SUBMISSIONS;
WITH daily_user_points AS (
    SELECT 
        DATE(submitted_at) AS day,
        username,
        SUM(points) AS total_points
    FROM user_submissions
    GROUP BY DATE(submitted_at), username
),
ranked AS (
    SELECT
        day,
        username,
        total_points,
        DENSE_RANK() OVER (
            PARTITION BY day
            ORDER BY total_points DESC
        ) AS rnk
    FROM daily_user_points
)
SELECT *
FROM ranked
WHERE rnk <= 3
ORDER BY day, rnk;


-- find the top 5 users with highest number of incorrect submission

SELECT
    username,
    COUNT(*) AS incorrect_count
FROM user_submissions
WHERE points < 0
GROUP BY username
ORDER BY incorrect_count DESC
LIMIT 5;

show tables;


-- find the top 10 performers for each week
WITH weekly_points AS (
    SELECT
        YEAR(submitted_at) AS yr,
        WEEK(submitted_at) AS wk,
        username,
        SUM(points) AS total_points
    FROM user_submissions
    GROUP BY
        YEAR(submitted_at),
        WEEK(submitted_at),
        username
),
ranked_users AS (
    SELECT
        yr,
        wk,
        username,
        total_points,
        DENSE_RANK() OVER (
            PARTITION BY yr, wk
            ORDER BY total_points DESC
        ) AS rnk
    FROM weekly_points
)
SELECT
    yr,
    wk,
    username,
    total_points
FROM ranked_users
WHERE rnk <= 10
ORDER BY yr, wk, rnk;