-- ============================================================
-- 01_basic_queries.sql — негізгі SELECT сұраныстары
-- ============================================================
SET search_path TO edu;

-- 1.1 Барлық жарияланған курстар
SELECT course_id, title, price, level
FROM courses
WHERE status = 'published'
ORDER BY course_id;

-- 1.2 Студенттердің аты-жөні, елі және тіркелген күні (алғашқы 10)
SELECT first_name, last_name, country, registered_at
FROM students
ORDER BY registered_at
LIMIT 10;

-- 1.3 Оқытушылар тізімі мамандығымен
SELECT instructor_id, first_name || ' ' || last_name AS full_name, specialization
FROM instructors
ORDER BY last_name;

-- 1.4 Ең қымбат 5 курс
SELECT title, price
FROM courses
ORDER BY price DESC
LIMIT 5;

-- 1.5 Курс санаттары
SELECT category_id, category_name, description
FROM course_categories;

-- 1.6 Әр курстағы бірегей деңгейлер (DISTINCT)
SELECT DISTINCT level FROM courses ORDER BY level;

-- 1.7 Барлық сабақтардың жалпы ұзақтығы (минут және сағат)
SELECT SUM(duration_minutes)               AS total_minutes,
       ROUND(SUM(duration_minutes) / 60.0, 1) AS total_hours
FROM lessons;
