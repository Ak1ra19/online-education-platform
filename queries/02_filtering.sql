-- ============================================================
-- 02_filtering.sql — WHERE, LIKE, IN, BETWEEN, IS NULL
-- ============================================================
SET search_path TO edu;

-- 2.1 Бағасы 15 000 – 25 000 тг аралығындағы курстар
SELECT title, price
FROM courses
WHERE price BETWEEN 15000 AND 25000
ORDER BY price;

-- 2.2 Атауында "Python" бар курстар
SELECT course_id, title
FROM courses
WHERE title LIKE '%Python%';

-- 2.3 Қазақстан және Өзбекстан студенттері
SELECT student_id, first_name, last_name, country
FROM students
WHERE country IN ('Kazakhstan', 'Uzbekistan')
ORDER BY country, last_name
LIMIT 15;

-- 2.4 Әлі жарияланбаған (published_at IS NULL) курстар
SELECT course_id, title, status
FROM courses
WHERE published_at IS NULL;

-- 2.5 Аяқталған (completed) жазылулар, 2025 жылы
SELECT enrollment_id, student_id, course_id, completed_at
FROM enrollments
WHERE status = 'completed'
  AND completed_at >= DATE '2025-01-01'
ORDER BY completed_at
LIMIT 15;

-- 2.6 Тесттен өте алмаған әрекеттер (score < passing)
SELECT attempt_id, quiz_id, enrollment_id, score
FROM quiz_attempts
WHERE is_passed = FALSE
ORDER BY score
LIMIT 15;

-- 2.7 Қайтарылған немесе күтудегі төлемдер
SELECT payment_id, enrollment_id, amount, status
FROM payments
WHERE status IN ('refunded', 'pending')
ORDER BY status, payment_id;

-- 2.8 5 жұлдызды пікірлер
SELECT review_id, course_id, student_id, comment
FROM reviews
WHERE rating = 5;

-- 2.9 Қазір белсенді жеңілдіктер (ағымдағы күні)
SELECT promo_code, discount_percent, start_date, end_date
FROM course_discounts
WHERE CURRENT_DATE BETWEEN start_date AND end_date;

-- 2.10 Белсенді емес студенттер
SELECT student_id, first_name, last_name, email
FROM students
WHERE is_active = FALSE;
