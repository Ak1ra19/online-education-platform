# Database Documentation — Online Education Platform

Схема: `edu` · СУБД: PostgreSQL 14+ · Кесте саны: 15

## Байланыстар (қысқаша)

```
course_categories 1──* courses *──1 instructors
courses 1──* course_modules 1──* lessons
course_modules 1──* quizzes 1──* quiz_questions
students 1──* enrollments *──1 courses            (M:N students ↔ courses)
enrollments 1──* lesson_progress *──1 lessons
enrollments 1──* quiz_attempts *──1 quizzes
enrollments 1──1 certificates
enrollments 1──* payments
courses 1──* reviews *──1 students
courses 1──* course_discounts
```

## Кестелер

### students
| Баған | Түрі | Шектеу |
|---|---|---|
| student_id | SERIAL | PK |
| first_name, last_name | VARCHAR(50) | NOT NULL |
| email | VARCHAR(120) | NOT NULL, UNIQUE |
| country | VARCHAR(60) | |
| registered_at | DATE | NOT NULL, default today |
| is_active | BOOLEAN | NOT NULL, default TRUE |

### instructors
| Баған | Түрі | Шектеу |
|---|---|---|
| instructor_id | SERIAL | PK |
| first_name, last_name | VARCHAR(50) | NOT NULL |
| email | VARCHAR(120) | NOT NULL, UNIQUE |
| specialization | VARCHAR(100) | |
| hired_at | DATE | NOT NULL |

### course_categories
| Баған | Түрі | Шектеу |
|---|---|---|
| category_id | SERIAL | PK |
| category_name | VARCHAR(80) | NOT NULL, UNIQUE |
| description | TEXT | |

### courses
| Баған | Түрі | Шектеу |
|---|---|---|
| course_id | SERIAL | PK |
| title | VARCHAR(150) | NOT NULL |
| category_id | INT | FK → course_categories |
| instructor_id | INT | FK → instructors |
| price | NUMERIC(10,2) | CHECK ≥ 0 |
| level | VARCHAR(20) | CHECK beginner / intermediate / advanced |
| status | VARCHAR(20) | CHECK draft / published / archived |
| created_at, published_at | DATE | published_at NULL, егер draft |

### course_modules
| Баған | Түрі | Шектеу |
|---|---|---|
| module_id | SERIAL | PK |
| course_id | INT | FK → courses (ON DELETE CASCADE) |
| module_title | VARCHAR(150) | NOT NULL |
| position | INT | NOT NULL |

### lessons
| Баған | Түрі | Шектеу |
|---|---|---|
| lesson_id | SERIAL | PK |
| module_id | INT | FK → course_modules (CASCADE) |
| lesson_title | VARCHAR(150) | NOT NULL |
| video_url | VARCHAR(255) | |
| duration_minutes | INT | CHECK > 0 |
| position | INT | NOT NULL |

### enrollments
| Баған | Түрі | Шектеу |
|---|---|---|
| enrollment_id | SERIAL | PK |
| student_id | INT | FK → students |
| course_id | INT | FK → courses |
| enrolled_at | DATE | NOT NULL |
| status | VARCHAR(20) | CHECK active / completed / dropped |
| completed_at | DATE | CHECK ≥ enrolled_at |
| | | UNIQUE (student_id, course_id) |

### lesson_progress
| Баған | Түрі | Шектеу |
|---|---|---|
| progress_id | SERIAL | PK |
| enrollment_id | INT | FK → enrollments (CASCADE) |
| lesson_id | INT | FK → lessons |
| is_completed | BOOLEAN | default FALSE |
| completed_at | DATE | |
| | | UNIQUE (enrollment_id, lesson_id) |

### quizzes
| Баған | Түрі | Шектеу |
|---|---|---|
| quiz_id | SERIAL | PK |
| module_id | INT | FK → course_modules (CASCADE) |
| quiz_title | VARCHAR(150) | NOT NULL |
| passing_score, max_score | INT | CHECK 0 ≤ passing ≤ max |

### quiz_questions
| Баған | Түрі | Шектеу |
|---|---|---|
| question_id | SERIAL | PK |
| quiz_id | INT | FK → quizzes (CASCADE) |
| question_text | TEXT | NOT NULL |
| correct_answer | VARCHAR(200) | NOT NULL |
| points | INT | default 10 |

### quiz_attempts
| Баған | Түрі | Шектеу |
|---|---|---|
| attempt_id | SERIAL | PK |
| quiz_id | INT | FK → quizzes |
| enrollment_id | INT | FK → enrollments (CASCADE) |
| score | INT | CHECK 0–100 |
| attempted_at | DATE | NOT NULL |
| is_passed | BOOLEAN | |

### certificates
| Баған | Түрі | Шектеу |
|---|---|---|
| certificate_id | SERIAL | PK |
| enrollment_id | INT | FK → enrollments, UNIQUE |
| certificate_number | VARCHAR(30) | UNIQUE (`CERT-YYYY-NNNNN`) |
| issued_at | DATE | NOT NULL |

### payments
| Баған | Түрі | Шектеу |
|---|---|---|
| payment_id | SERIAL | PK |
| enrollment_id | INT | FK → enrollments |
| amount | NUMERIC(10,2) | CHECK ≥ 0 |
| payment_method | VARCHAR(30) | CHECK card / kaspi / paypal |
| status | VARCHAR(20) | CHECK paid / pending / refunded |
| paid_at | DATE | NOT NULL |

### reviews
| Баған | Түрі | Шектеу |
|---|---|---|
| review_id | SERIAL | PK |
| course_id | INT | FK → courses |
| student_id | INT | FK → students |
| rating | INT | CHECK 1–5 |
| comment | TEXT | |
| created_at | DATE | NOT NULL |
| | | UNIQUE (course_id, student_id) |

### course_discounts
| Баған | Түрі | Шектеу |
|---|---|---|
| discount_id | SERIAL | PK |
| course_id | INT | FK → courses (CASCADE) |
| discount_percent | INT | CHECK 1–90 |
| start_date, end_date | DATE | CHECK end ≥ start |
| promo_code | VARCHAR(30) | UNIQUE |

## Индекстер
`courses(category_id)`, `courses(instructor_id)`, `enrollments(course_id)`, `lesson_progress(enrollment_id)`,
`quiz_attempts(enrollment_id)`, `payments(enrollment_id)`, `reviews(course_id)`.

## Дизайн шешімдері
- **Нормализация (3NF):** курс құрылымы `courses → modules → lessons` деп бөлінген; студент ↔ курс байланысы `enrollments` арқылы шешілген.
- **Прогресс, төлем, сертификат** — `enrollments`-ке байланған, сондықтан әр құжат нақты студент пен курсқа тиесілі.
- **Қайталануды болдырмау:** бір студент бір курсқа бір рет жазылады; бір жазылуға бір сертификат.
- **Ескерту:** `payments.amount` курс бағасының көшірмесі (баға кейін өзгерсе де тарих сақталады).
