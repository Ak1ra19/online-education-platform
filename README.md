# Case 22 — Online Education Platform (Онлайн білім беру)

EdTech онлайн курстар мен сертификация платформасының реляциялық дерекқоры (PostgreSQL).

## Жоба құрылымы

```
online-education-platform/
├── README.md
├── docs/
│   ├── project_brief.md            # жобаның қысқаша сипаттамасы
│   ├── database_documentation.md   # кестелер, бағандар, байланыстар
│   ├── erd.png                     # ER-диаграмма
│   └── final_report.pdf            # қорытынды есеп
├── database/
│   ├── 01_create_tables.sql        # 15 кесте
│   ├── 02_insert_data.sql          # тест деректері
│   └── 03_constraints.sql          # FK, UNIQUE, CHECK, INDEX
├── queries/
│   ├── 01_basic_queries.sql
│   ├── 02_filtering.sql
│   ├── 03_aggregation.sql
│   ├── 04_joins.sql
│   ├── 05_case_update_delete.sql
│   └── 06_business_analysis.sql
├── results/
│   ├── query_results/              # әр файлдың шығыс нәтижесі
│   └── analysis_summary.md
└── presentation/
    └── final_presentation.pdf
```

## Міндетті кестелер (15)

`students`, `instructors`, `course_categories`, `courses`, `course_modules`, `lessons`,
`enrollments`, `lesson_progress`, `quizzes`, `quiz_questions`, `quiz_attempts`,
`certificates`, `payments`, `reviews`, `course_discounts`

## Бизнес функциялар және оларды қамтитын кестелер

| Функция | Кестелер |
|---|---|
| Курс дайындау | `courses`, `course_modules`, `course_categories`, `instructors` |
| Видеосабақтар қосу | `lessons` (`video_url`, `duration_minutes`) |
| Тест тапсырмаларын бағалау | `quizzes`, `quiz_questions`, `quiz_attempts` |
| Сертификат генерациялау | `certificates` (бірегей `certificate_number`) |
| Төлем қабылдау | `payments`, `course_discounts` |

## Аналитикалық есептер (`queries/06_business_analysis.sql`)

- **Completion Rate** — курсты толық аяқтау пайызы (A1, A2)
- **Орташа тест балы** — курс бойынша (A3)
- **Ең табысты автор-оқытушылар** — түсім бойынша рейтинг (A4, A5)

## Іске қосу

Талап: PostgreSQL 14+.

```bash
createdb edu_platform
psql -d edu_platform -f database/01_create_tables.sql
psql -d edu_platform -f database/02_insert_data.sql
psql -d edu_platform -f database/03_constraints.sql

# сұраныстар
psql -d edu_platform -f queries/06_business_analysis.sql
```

Барлық объектілер `edu` схемасында жасалады (`SET search_path TO edu;`).
`01_create_tables.sql` схеманы қайта жасайды (`DROP SCHEMA ... CASCADE`), сондықтан скриптті қайталап іске қосуға болады.

## Деректер көлемі

| Кесте | Жол саны |
|---|---|
| students | 60 |
| instructors | 8 |
| courses | 16 (15 published, 1 draft) |
| enrollments | 150 |
| lesson_progress | 1 350 |
| quiz_attempts | 258 |
| certificates | 49 |
| payments | 150 |
| reviews | 33 |

Деректер — синтетикалық (seed = 22), бірақ өзара үйлесімді: сертификат тек `completed` жазылуға беріледі,
төлем сомасы курс бағасына тең, әр студент бір курсқа бір рет жазылады.
