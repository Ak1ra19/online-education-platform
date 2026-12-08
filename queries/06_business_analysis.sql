-- ============================================================
-- 06_business_analysis.sql — аналитикалық есептер (Case 22 талаптары)
--   • Курсты толық аяқтау пайызы (Completion Rate)
--   • Орташа тест балы
--   • Ең табысты автор-оқытушылар
--   + қосымша бизнес-талдау
-- ============================================================
SET search_path TO edu;

-- A1. COMPLETION RATE: әр курс бойынша курсты толық аяқтау пайызы
SELECT c.title,
       COUNT(e.enrollment_id)                                      AS enrolled,
       COUNT(*) FILTER (WHERE e.status = 'completed')              AS completed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE e.status = 'completed')
             / NULLIF(COUNT(e.enrollment_id), 0), 1)               AS completion_rate_pct
FROM courses c
JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.title
ORDER BY completion_rate_pct DESC, enrolled DESC;

-- A2. Платформа бойынша жалпы Completion Rate
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'completed') / COUNT(*), 1) AS overall_completion_rate_pct
FROM enrollments;

-- A3. ОРТАША ТЕСТ БАЛЫ: әр курс бойынша
SELECT c.title,
       COUNT(qa.attempt_id)                        AS attempts,
       ROUND(AVG(qa.score), 1)                     AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN qa.is_passed THEN 1 ELSE 0 END), 1) AS pass_rate_pct
FROM quiz_attempts qa
JOIN quizzes q         ON q.quiz_id       = qa.quiz_id
JOIN course_modules m  ON m.module_id     = q.module_id
JOIN courses c         ON c.course_id     = m.course_id
GROUP BY c.course_id, c.title
ORDER BY avg_score DESC;

-- A4. ЕҢ ТАБЫСТЫ АВТОР-ОҚЫТУШЫЛАР (түсім бойынша; тек paid төлемдер)
SELECT i.first_name || ' ' || i.last_name AS instructor,
       COUNT(DISTINCT c.course_id)        AS courses_cnt,
       COUNT(p.payment_id)                AS sales,
       SUM(p.amount)                      AS revenue,
       RANK() OVER (ORDER BY SUM(p.amount) DESC) AS revenue_rank
FROM instructors i
JOIN courses c      ON c.instructor_id = i.instructor_id
JOIN enrollments e  ON e.course_id     = c.course_id
JOIN payments p     ON p.enrollment_id = e.enrollment_id
WHERE p.status = 'paid'
GROUP BY i.instructor_id, i.first_name, i.last_name
ORDER BY revenue DESC;

-- A5. Оқытушылар: орташа рейтинг және студент саны
SELECT i.first_name || ' ' || i.last_name AS instructor,
       ROUND(AVG(r.rating), 2) AS avg_rating,
       COUNT(r.review_id)      AS reviews_cnt
FROM instructors i
JOIN courses c ON c.instructor_id = i.instructor_id
JOIN reviews r ON r.course_id     = c.course_id
GROUP BY i.instructor_id, i.first_name, i.last_name
ORDER BY avg_rating DESC;

-- A6. Топ-5 курс түсім бойынша
SELECT c.title, SUM(p.amount) AS revenue, COUNT(*) AS sales
FROM payments p
JOIN enrollments e ON e.enrollment_id = p.enrollment_id
JOIN courses c     ON c.course_id     = e.course_id
WHERE p.status = 'paid'
GROUP BY c.course_id, c.title
ORDER BY revenue DESC
LIMIT 5;

-- A7. Санаттар бойынша түсім үлесі
SELECT cat.category_name,
       SUM(p.amount) AS revenue,
       ROUND(100.0 * SUM(p.amount) / SUM(SUM(p.amount)) OVER (), 1) AS revenue_share_pct
FROM payments p
JOIN enrollments e        ON e.enrollment_id = p.enrollment_id
JOIN courses c            ON c.course_id     = e.course_id
JOIN course_categories cat ON cat.category_id = c.category_id
WHERE p.status = 'paid'
GROUP BY cat.category_name
ORDER BY revenue DESC;

-- A8. Студенттердің орташа прогресі (аяқталған сабақ %), белсенді жазылулар
SELECT s.first_name || ' ' || s.last_name AS student, c.title,
       ROUND(100.0 * SUM(CASE WHEN lp.is_completed THEN 1 ELSE 0 END) / COUNT(*), 0) AS progress_pct
FROM enrollments e
JOIN lesson_progress lp ON lp.enrollment_id = e.enrollment_id
JOIN students s         ON s.student_id     = e.student_id
JOIN courses c          ON c.course_id      = e.course_id
WHERE e.status = 'active'
GROUP BY e.enrollment_id, s.first_name, s.last_name, c.title
ORDER BY progress_pct DESC
LIMIT 10;

-- A9. Сертификат алған, бірақ тестті өтпеген студенттер (сапа бақылауы) — CTE
WITH failed_quiz AS (
    SELECT DISTINCT enrollment_id FROM quiz_attempts WHERE is_passed = FALSE
), passed_quiz AS (
    SELECT DISTINCT qa.enrollment_id
    FROM quiz_attempts qa WHERE is_passed = TRUE
)
SELECT cert.certificate_number, cert.enrollment_id
FROM certificates cert
JOIN failed_quiz f ON f.enrollment_id = cert.enrollment_id
WHERE cert.enrollment_id NOT IN (SELECT enrollment_id FROM passed_quiz)
LIMIT 10;

-- A10. Қайтарылған (refunded) төлемдер үлесі және жоғалған түсім
SELECT COUNT(*) FILTER (WHERE status = 'refunded')                        AS refunded_cnt,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'refunded') / COUNT(*), 1) AS refunded_pct,
       COALESCE(SUM(amount) FILTER (WHERE status = 'refunded'), 0)        AS refunded_amount
FROM payments;

-- A11. Ең көп "dropped" болған курстар (оқуды тастау деңгейі)
SELECT c.title,
       COUNT(*) FILTER (WHERE e.status = 'dropped') AS dropped,
       ROUND(100.0 * COUNT(*) FILTER (WHERE e.status = 'dropped') / COUNT(*), 1) AS dropout_rate_pct
FROM courses c
JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.title
HAVING COUNT(*) FILTER (WHERE e.status = 'dropped') > 0
ORDER BY dropout_rate_pct DESC;

-- A12. Сертификаттар саны айлар бойынша
SELECT TO_CHAR(issued_at, 'YYYY-MM') AS month, COUNT(*) AS certificates_issued
FROM certificates
GROUP BY 1
ORDER BY 1;
