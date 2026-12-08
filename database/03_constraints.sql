-- ============================================================
-- CASE 22: ONLINE EDUCATION PLATFORM
-- 03_constraints.sql — FOREIGN KEY, UNIQUE, CHECK, INDEX
-- (деректер енгізілгеннен кейін қолданылады)
-- ============================================================
SET search_path TO edu;

-- ---------- UNIQUE ----------
ALTER TABLE students           ADD CONSTRAINT uq_students_email      UNIQUE (email);
ALTER TABLE instructors        ADD CONSTRAINT uq_instructors_email   UNIQUE (email);
ALTER TABLE course_categories  ADD CONSTRAINT uq_category_name       UNIQUE (category_name);
ALTER TABLE enrollments        ADD CONSTRAINT uq_enrollment_student_course UNIQUE (student_id, course_id);
ALTER TABLE lesson_progress    ADD CONSTRAINT uq_progress_enr_lesson UNIQUE (enrollment_id, lesson_id);
ALTER TABLE certificates       ADD CONSTRAINT uq_cert_enrollment     UNIQUE (enrollment_id);
ALTER TABLE certificates       ADD CONSTRAINT uq_cert_number         UNIQUE (certificate_number);
ALTER TABLE reviews            ADD CONSTRAINT uq_review_student_course UNIQUE (course_id, student_id);
ALTER TABLE course_discounts   ADD CONSTRAINT uq_promo_code          UNIQUE (promo_code);

-- ---------- FOREIGN KEYS ----------
ALTER TABLE courses ADD CONSTRAINT fk_courses_category
    FOREIGN KEY (category_id) REFERENCES course_categories(category_id);
ALTER TABLE courses ADD CONSTRAINT fk_courses_instructor
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id);

ALTER TABLE course_modules ADD CONSTRAINT fk_modules_course
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE;
ALTER TABLE lessons ADD CONSTRAINT fk_lessons_module
    FOREIGN KEY (module_id) REFERENCES course_modules(module_id) ON DELETE CASCADE;

ALTER TABLE enrollments ADD CONSTRAINT fk_enrollments_student
    FOREIGN KEY (student_id) REFERENCES students(student_id);
ALTER TABLE enrollments ADD CONSTRAINT fk_enrollments_course
    FOREIGN KEY (course_id) REFERENCES courses(course_id);

ALTER TABLE lesson_progress ADD CONSTRAINT fk_progress_enrollment
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id) ON DELETE CASCADE;
ALTER TABLE lesson_progress ADD CONSTRAINT fk_progress_lesson
    FOREIGN KEY (lesson_id) REFERENCES lessons(lesson_id);

ALTER TABLE quizzes ADD CONSTRAINT fk_quizzes_module
    FOREIGN KEY (module_id) REFERENCES course_modules(module_id) ON DELETE CASCADE;
ALTER TABLE quiz_questions ADD CONSTRAINT fk_questions_quiz
    FOREIGN KEY (quiz_id) REFERENCES quizzes(quiz_id) ON DELETE CASCADE;

ALTER TABLE quiz_attempts ADD CONSTRAINT fk_attempts_quiz
    FOREIGN KEY (quiz_id) REFERENCES quizzes(quiz_id);
ALTER TABLE quiz_attempts ADD CONSTRAINT fk_attempts_enrollment
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id) ON DELETE CASCADE;

ALTER TABLE certificates ADD CONSTRAINT fk_cert_enrollment
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id);
ALTER TABLE payments ADD CONSTRAINT fk_payments_enrollment
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id);

ALTER TABLE reviews ADD CONSTRAINT fk_reviews_course
    FOREIGN KEY (course_id) REFERENCES courses(course_id);
ALTER TABLE reviews ADD CONSTRAINT fk_reviews_student
    FOREIGN KEY (student_id) REFERENCES students(student_id);

ALTER TABLE course_discounts ADD CONSTRAINT fk_discounts_course
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE;

-- ---------- CHECK ----------
ALTER TABLE courses ADD CONSTRAINT ck_courses_price  CHECK (price >= 0);
ALTER TABLE courses ADD CONSTRAINT ck_courses_level  CHECK (level IN ('beginner','intermediate','advanced'));
ALTER TABLE courses ADD CONSTRAINT ck_courses_status CHECK (status IN ('draft','published','archived'));
ALTER TABLE lessons ADD CONSTRAINT ck_lessons_duration CHECK (duration_minutes > 0);
ALTER TABLE enrollments ADD CONSTRAINT ck_enroll_status CHECK (status IN ('active','completed','dropped'));
ALTER TABLE enrollments ADD CONSTRAINT ck_enroll_dates  CHECK (completed_at IS NULL OR completed_at >= enrolled_at);
ALTER TABLE quizzes ADD CONSTRAINT ck_quiz_scores CHECK (passing_score BETWEEN 0 AND max_score);
ALTER TABLE quiz_attempts ADD CONSTRAINT ck_attempt_score CHECK (score BETWEEN 0 AND 100);
ALTER TABLE payments ADD CONSTRAINT ck_pay_amount CHECK (amount >= 0);
ALTER TABLE payments ADD CONSTRAINT ck_pay_method CHECK (payment_method IN ('card','kaspi','paypal'));
ALTER TABLE payments ADD CONSTRAINT ck_pay_status CHECK (status IN ('paid','pending','refunded'));
ALTER TABLE reviews  ADD CONSTRAINT ck_review_rating CHECK (rating BETWEEN 1 AND 5);
ALTER TABLE course_discounts ADD CONSTRAINT ck_discount_pct   CHECK (discount_percent BETWEEN 1 AND 90);
ALTER TABLE course_discounts ADD CONSTRAINT ck_discount_dates CHECK (end_date >= start_date);

-- ---------- INDEXES (FK бойынша жылдамдату) ----------
CREATE INDEX idx_courses_category     ON courses(category_id);
CREATE INDEX idx_courses_instructor   ON courses(instructor_id);
CREATE INDEX idx_enrollments_course   ON enrollments(course_id);
CREATE INDEX idx_progress_enrollment  ON lesson_progress(enrollment_id);
CREATE INDEX idx_attempts_enrollment  ON quiz_attempts(enrollment_id);
CREATE INDEX idx_payments_enrollment  ON payments(enrollment_id);
CREATE INDEX idx_reviews_course       ON reviews(course_id);
