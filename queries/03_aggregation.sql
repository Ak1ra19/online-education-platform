-- ============================================================
-- 03_aggregation.sql — COUNT, SUM, AVG, MIN/MAX, GROUP BY, HAVING
-- ============================================================
SET search_path TO edu;

-- 3.1 Жалпы көрсеткіштер
SELECT (SELECT COUNT(*) FROM students)    AS students,
       (SELECT COUNT(*) FROM courses)     AS courses,
       (SELECT COUNT(*) FROM enrollments) AS enrollments,
       (SELECT COUNT(*) FROM certificates) AS certificates;

-- 3.2 Әр санаттағы курс саны және орташа бағасы
SELECT cat.category_name,
       COUNT(c.course_id)      AS courses_cnt,
       ROUND(AVG(c.price), 0)  AS avg_price
FROM course_categories cat
LEFT JOIN courses c ON c.category_id = cat.category_id
GROUP BY cat.category_name
ORDER BY courses_cnt DESC;

-- 3.3 Әр курсқа жазылғандар саны
SELECT c.title, COUNT(e.enrollment_id) AS enrolled
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.title
ORDER BY enrolled DESC;

-- 3.4 Жазылу статусы бойынша бөліну
SELECT status, COUNT(*) AS cnt,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM enrollments
GROUP BY status
ORDER BY cnt DESC;

-- 3.5 Төлем тәсілі бойынша түсім (тек paid)
SELECT payment_method, COUNT(*) AS payments_cnt, SUM(amount) AS revenue
FROM payments
WHERE status = 'paid'
GROUP BY payment_method
ORDER BY revenue DESC;

-- 3.6 Айлар бойынша түсім
SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month, SUM(amount) AS revenue
FROM payments
WHERE status = 'paid'
GROUP BY TO_CHAR(paid_at, 'YYYY-MM')
ORDER BY month;

-- 3.7 Курстар бойынша орташа рейтинг (кемінде 2 пікірі барлары) — HAVING
SELECT c.title, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(*) AS reviews_cnt
FROM reviews r
JOIN courses c ON c.course_id = r.course_id
GROUP BY c.title
HAVING COUNT(*) >= 2
ORDER BY avg_rating DESC;

-- 3.8 Әр тесттің орташа / ең төменгі / ең жоғары балы
SELECT quiz_id, COUNT(*) AS attempts,
       ROUND(AVG(score), 1) AS avg_score, MIN(score) AS min_score, MAX(score) AS max_score
FROM quiz_attempts
GROUP BY quiz_id
ORDER BY quiz_id
LIMIT 10;

-- 3.9 Студенттер елі бойынша
SELECT country, COUNT(*) AS students_cnt
FROM students
GROUP BY country
ORDER BY students_cnt DESC;

-- 3.10 Бір студент бірнеше курсқа жазылған (HAVING)
SELECT student_id, COUNT(*) AS courses_enrolled
FROM enrollments
GROUP BY student_id
HAVING COUNT(*) >= 3
ORDER BY courses_enrolled DESC, student_id;
