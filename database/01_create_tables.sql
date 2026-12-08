-- ============================================================
-- CASE 22: ONLINE EDUCATION PLATFORM (Онлайн білім беру)
-- 01_create_tables.sql — кестелерді құру (PostgreSQL 14+)
-- Сипаттамасы: EdTech онлайн курстар мен сертификация платформасы
-- ============================================================

DROP SCHEMA IF EXISTS edu CASCADE;
CREATE SCHEMA edu;
SET search_path TO edu;

-- 1. students — студенттер
CREATE TABLE students (
    student_id    SERIAL PRIMARY KEY,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    country       VARCHAR(60),
    registered_at DATE         NOT NULL DEFAULT CURRENT_DATE,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 2. instructors — автор-оқытушылар
CREATE TABLE instructors (
    instructor_id SERIAL PRIMARY KEY,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    specialization VARCHAR(100),
    hired_at      DATE         NOT NULL DEFAULT CURRENT_DATE
);

-- 3. course_categories — курс санаттары
CREATE TABLE course_categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL,
    description   TEXT
);

-- 4. courses — курстар
CREATE TABLE courses (
    course_id     SERIAL PRIMARY KEY,
    title         VARCHAR(150) NOT NULL,
    category_id   INT          NOT NULL,
    instructor_id INT          NOT NULL,
    price         NUMERIC(10,2) NOT NULL DEFAULT 0,
    level         VARCHAR(20)  NOT NULL DEFAULT 'beginner',
    status        VARCHAR(20)  NOT NULL DEFAULT 'draft',   -- draft / published / archived
    created_at    DATE         NOT NULL DEFAULT CURRENT_DATE,
    published_at  DATE
);

-- 5. course_modules — курс модульдері
CREATE TABLE course_modules (
    module_id    SERIAL PRIMARY KEY,
    course_id    INT          NOT NULL,
    module_title VARCHAR(150) NOT NULL,
    position     INT          NOT NULL
);

-- 6. lessons — сабақтар (видеосабақтар)
CREATE TABLE lessons (
    lesson_id        SERIAL PRIMARY KEY,
    module_id        INT          NOT NULL,
    lesson_title     VARCHAR(150) NOT NULL,
    video_url        VARCHAR(255),
    duration_minutes INT          NOT NULL DEFAULT 10,
    position         INT          NOT NULL
);

-- 7. enrollments — курсқа жазылу
CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT         NOT NULL,
    course_id     INT         NOT NULL,
    enrolled_at   DATE        NOT NULL DEFAULT CURRENT_DATE,
    status        VARCHAR(20) NOT NULL DEFAULT 'active',   -- active / completed / dropped
    completed_at  DATE
);

-- 8. lesson_progress — сабақ бойынша прогресс
CREATE TABLE lesson_progress (
    progress_id   SERIAL PRIMARY KEY,
    enrollment_id INT     NOT NULL,
    lesson_id     INT     NOT NULL,
    is_completed  BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at  DATE
);

-- 9. quizzes — тесттер
CREATE TABLE quizzes (
    quiz_id       SERIAL PRIMARY KEY,
    module_id     INT          NOT NULL,
    quiz_title    VARCHAR(150) NOT NULL,
    passing_score INT          NOT NULL DEFAULT 60,
    max_score     INT          NOT NULL DEFAULT 100
);

-- 10. quiz_questions — тест сұрақтары
CREATE TABLE quiz_questions (
    question_id    SERIAL PRIMARY KEY,
    quiz_id        INT  NOT NULL,
    question_text  TEXT NOT NULL,
    correct_answer VARCHAR(200) NOT NULL,
    points         INT  NOT NULL DEFAULT 10
);

-- 11. quiz_attempts — тест тапсыру әрекеттері (бағалау)
CREATE TABLE quiz_attempts (
    attempt_id    SERIAL PRIMARY KEY,
    quiz_id       INT  NOT NULL,
    enrollment_id INT  NOT NULL,
    score         INT  NOT NULL,
    attempted_at  DATE NOT NULL DEFAULT CURRENT_DATE,
    is_passed     BOOLEAN NOT NULL DEFAULT FALSE
);

-- 12. certificates — сертификаттар
CREATE TABLE certificates (
    certificate_id     SERIAL PRIMARY KEY,
    enrollment_id      INT         NOT NULL,
    certificate_number VARCHAR(30) NOT NULL,
    issued_at          DATE        NOT NULL DEFAULT CURRENT_DATE
);

-- 13. payments — төлемдер
CREATE TABLE payments (
    payment_id    SERIAL PRIMARY KEY,
    enrollment_id INT           NOT NULL,
    amount        NUMERIC(10,2) NOT NULL,
    payment_method VARCHAR(30)  NOT NULL,   -- card / kaspi / paypal
    status        VARCHAR(20)   NOT NULL DEFAULT 'paid',  -- paid / pending / refunded
    paid_at       DATE          NOT NULL DEFAULT CURRENT_DATE
);

-- 14. reviews — пікірлер
CREATE TABLE reviews (
    review_id  SERIAL PRIMARY KEY,
    course_id  INT  NOT NULL,
    student_id INT  NOT NULL,
    rating     INT  NOT NULL,
    comment    TEXT,
    created_at DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 15. course_discounts — жеңілдіктер
CREATE TABLE course_discounts (
    discount_id      SERIAL PRIMARY KEY,
    course_id        INT          NOT NULL,
    discount_percent INT          NOT NULL,
    start_date       DATE         NOT NULL,
    end_date         DATE         NOT NULL,
    promo_code       VARCHAR(30)
);
