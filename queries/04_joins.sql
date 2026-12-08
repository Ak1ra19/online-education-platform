-- ============================================================
-- 04_joins.sql — INNER / LEFT JOIN, көп кестелі біріктірулер
-- ============================================================
SET search_path TO edu;

-- 4.1 Курс + санат + оқытушы
SELECT c.title, cat.category_name, i.first_name || ' ' || i.last_name AS instructor, c.price
FROM courses c
JOIN course_categories cat ON cat.category_id = c.category_id
JOIN instructors i         ON i.instructor_id = c.instructor_id
ORDER BY cat.category_name, c.title;

-- 4.2 Студент — курс — жазылу күні — статус
SELECT s.first_name || ' ' || s.last_name AS student, c.title, e.enrolled_at, e.status
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses  c ON c.course_id  = e.course_id
ORDER BY e.enrolled_at DESC
LIMIT 15;

-- 4.3 Курс → модуль → сабақ құрылымы (Python for Beginners)
SELECT c.title, m.position AS module_no, m.module_title, l.position AS lesson_no, l.lesson_title, l.duration_minutes
FROM courses c
JOIN course_modules m ON m.course_id = c.course_id
JOIN lessons l        ON l.module_id = m.module_id
WHERE c.course_id = 1
ORDER BY m.position, l.position;

-- 4.4 Бірде-бір студенті жоқ курстар (LEFT JOIN + IS NULL)
SELECT c.course_id, c.title, c.status
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
WHERE e.enrollment_id IS NULL;

-- 4.5 Бірде-бір курсқа жазылмаған студенттер
SELECT s.student_id, s.first_name, s.last_name
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
WHERE e.enrollment_id IS NULL;

-- 4.6 Берілген сертификаттар: студент, курс, нөмір
SELECT cert.certificate_number, s.first_name || ' ' || s.last_name AS student, c.title, cert.issued_at
FROM certificates cert
JOIN enrollments e ON e.enrollment_id = cert.enrollment_id
JOIN students s    ON s.student_id    = e.student_id
JOIN courses c     ON c.course_id     = e.course_id
ORDER BY cert.issued_at DESC
LIMIT 15;

-- 4.7 Төлемдер: студент, курс, сома, тәсіл
SELECT s.last_name, c.title, p.amount, p.payment_method, p.status
FROM payments p
JOIN enrollments e ON e.enrollment_id = p.enrollment_id
JOIN students s    ON s.student_id    = e.student_id
JOIN courses c     ON c.course_id     = e.course_id
ORDER BY p.paid_at DESC
LIMIT 15;

-- 4.8 Пікірлер: курс, студент, рейтинг
SELECT c.title, s.last_name, r.rating, r.comment
FROM reviews r
JOIN courses c  ON c.course_id  = r.course_id
JOIN students s ON s.student_id = r.student_id
ORDER BY r.rating DESC, c.title
LIMIT 15;

-- 4.9 Курстар және оларға тиесілі жеңілдіктер (жеңілдігі жоқ курстар да көрсетіледі)
SELECT c.title, d.promo_code, d.discount_percent,
       ROUND(c.price * (100 - d.discount_percent) / 100.0, 0) AS discounted_price
FROM courses c
LEFT JOIN course_discounts d ON d.course_id = c.course_id
ORDER BY c.course_id;

-- 4.10 Тест әрекеттері: студент, тест, балл
SELECT s.last_name, q.quiz_title, qa.score, qa.is_passed
FROM quiz_attempts qa
JOIN quizzes q      ON q.quiz_id       = qa.quiz_id
JOIN enrollments e  ON e.enrollment_id = qa.enrollment_id
JOIN students s     ON s.student_id    = e.student_id
ORDER BY qa.attempted_at DESC
LIMIT 15;
