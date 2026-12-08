-- ============================================================
-- 05_case_update_delete.sql — CASE, UPDATE, DELETE, INSERT
-- Бұл файлдағы өзгерістер транзакция ішінде жасалып, ROLLBACK арқылы қайтарылады,
-- сондықтан деректер бұзылмайды. Нақты өзгерту үшін ROLLBACK -> COMMIT деп ауыстырыңыз.
-- ============================================================
SET search_path TO edu;

-- ---------- CASE ----------
-- 5.1 Курс бағасының санаты
SELECT title, price,
       CASE WHEN price < 15000 THEN 'Арзан'
            WHEN price < 30000 THEN 'Орташа'
            ELSE 'Қымбат' END AS price_tier
FROM courses
ORDER BY price;

-- 5.2 Тест нәтижесінің бағасы
SELECT attempt_id, score,
       CASE WHEN score >= 90 THEN 'Excellent'
            WHEN score >= 75 THEN 'Good'
            WHEN score >= 60 THEN 'Pass'
            ELSE 'Fail' END AS grade
FROM quiz_attempts
ORDER BY score DESC
LIMIT 10;

-- 5.3 Статус бойынша жазылулар (CASE ішіндегі агрегат)
SELECT course_id,
       COUNT(*) FILTER (WHERE status = 'completed') AS completed,
       SUM(CASE WHEN status = 'active'  THEN 1 ELSE 0 END) AS active,
       SUM(CASE WHEN status = 'dropped' THEN 1 ELSE 0 END) AS dropped
FROM enrollments
GROUP BY course_id
ORDER BY course_id;

BEGIN;

-- ---------- UPDATE ----------
-- 5.4 Курс жариялау: draft -> published
UPDATE courses
SET status = 'published', published_at = CURRENT_DATE
WHERE status = 'draft';

-- 5.5 Advanced деңгейлі курстарға бағаны 10% көтеру
UPDATE courses
SET price = ROUND(price * 1.10, 2)
WHERE level = 'advanced';

-- 5.6 Күтудегі төлемдерді "paid" деп белгілеу
UPDATE payments
SET status = 'paid'
WHERE status = 'pending';

-- 5.7 Белсенді емес студенттердің белсенді жазылуларын "dropped" ету
UPDATE enrollments
SET status = 'dropped'
WHERE status = 'active'
  AND student_id IN (SELECT student_id FROM students WHERE is_active = FALSE);

-- ---------- INSERT ----------
-- 5.8 Жаңа студент пен жаңа жазылу
INSERT INTO students (first_name, last_name, email, country)
VALUES ('Жаңа', 'Студент', 'new.student@mail.kz', 'Kazakhstan');

INSERT INTO enrollments (student_id, course_id)
SELECT student_id, 1 FROM students WHERE email = 'new.student@mail.kz';

-- ---------- DELETE ----------
-- 5.9 Мерзімі өткен жеңілдіктерді жою (2025 жылдың басындағылар)
DELETE FROM course_discounts
WHERE end_date < DATE '2025-02-01';

-- 5.10 Жаңадан қосылған тест студентті жою (алдымен тәуелді жазба)
DELETE FROM enrollments
WHERE student_id IN (SELECT student_id FROM students WHERE email = 'new.student@mail.kz');
DELETE FROM students WHERE email = 'new.student@mail.kz';

-- Өзгерістерді тексеру
SELECT status, COUNT(*) FROM courses GROUP BY status;

ROLLBACK;   -- нақты қолдану үшін COMMIT
