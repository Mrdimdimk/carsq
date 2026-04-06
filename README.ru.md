# Career-Ops (QA) -- Руководство по настройке и использованию

> AI-конвейер для поиска работы в QA на базе Claude Code. Оценка вакансий, генерация резюме, сканирование порталов, отслеживание откликов -- всё через ИИ-агентов.

---

## Оглавление

- [Что это](#что-это)
- [Быстрый старт](#быстрый-старт)
- [Структура проекта](#структура-проекта)
- [Настройка профиля](#настройка-профиля)
- [Настройка целевых должностей и архетипов](#настройка-целевых-должностей-и-архетипов)
- [Настройка навыков и опыта](#настройка-навыков-и-опыта)
- [Настройка зарплатных ожиданий](#настройка-зарплатных-ожиданий)
- [Настройка сканера порталов](#настройка-сканера-порталов)
- [Настройка CV-шаблона](#настройка-cv-шаблона)
- [Режимы работы](#режимы-работы)
- [Статусы заявок](#статусы-заявок)
- [Скрипты и утилиты](#скрипты-и-утилиты)
- [Dashboard (терминальная панель)](#dashboard-терминальная-панель)
- [Частые сценарии настройки](#частые-сценарии-настройки)

---

## Что это

Career-Ops превращает Claude Code в центр управления поиском работы. Вместо ручного ведения таблиц вы получаете ИИ-конвейер, который:

- **Оценивает вакансии** по структурированной системе A-F (10 взвешенных параметров)
- **Генерирует PDF-резюме**, адаптированные под каждую вакансию (ATS-оптимизация)
- **Сканирует порталы** автоматически (Greenhouse, Ashby, Lever, карьерные страницы компаний)
- **Верифицирует вакансии** -- проверяет, что вакансия ещё открыта, перед добавлением в pipeline
- **Пакетная обработка** -- оценка 10+ вакансий параллельно через суб-агентов
- **Отслеживает всё** в единой таблице с проверками целостности

Текущая конфигурация: **QA Engineer / QA Lead** -- поиск Senior/Lead QA позиций в Польше и удалённо.

> **Важно: это НЕ инструмент для массовой рассылки.** Цель -- подавать заявки только туда, где есть реальное совпадение. Система оценки помогает сфокусироваться на подходящих вакансиях. Всегда проверяйте перед отправкой.

---

## Быстрый старт

```bash
# 1. Клонировать и установить
git clone https://github.com/santifer/career-ops.git
cd career-ops && npm install
npx playwright install chromium   # Для генерации PDF и верификации вакансий

# 2. Запустить Claude Code
claude

# 3. Claude проведёт онбординг автоматически:
#    - Попросит CV (вставить текст, LinkedIn URL или рассказать об опыте)
#    - Создаст config/profile.yml с вашими данными
#    - Настроит portals.yml под ваши целевые роли
#    - Создаст трекер applications.md
```

Или вручную:

```bash
cp config/profile.example.yml config/profile.yml   # Заполнить свои данные
cp templates/portals.example.yml portals.yml        # Настроить компании
# Создать cv.md в корне проекта
```

---

## Структура проекта

```
career-ops/
├── cv.md                        # Ваше резюме в Markdown (ОБЯЗАТЕЛЬНО)
├── MyCV.md                      # Дополнительная версия CV
├── config/
│   ├── profile.yml              # Ваш профиль (ОБЯЗАТЕЛЬНО)
│   └── profile.example.yml      # Шаблон профиля
├── portals.yml                  # Конфигурация сканера (ОБЯЗАТЕЛЬНО)
├── modes/
│   ├── _shared.md               # Общий контекст: архетипы, навыки, правила
│   ├── oferta.md                # Режим оценки вакансии
│   ├── pdf.md                   # Режим генерации PDF
│   ├── scan.md                  # Режим сканирования порталов
│   ├── batch.md                 # Пакетная обработка
│   ├── auto-pipeline.md         # Автоматический конвейер
│   ├── contacto.md              # LinkedIn-сообщения
│   ├── deep.md                  # Глубокий анализ компании
│   ├── training.md              # Оценка курсов/сертификатов
│   ├── project.md               # Оценка проектов для портфолио
│   ├── tracker.md               # Просмотр статуса заявок
│   ├── apply.md                 # Помощь с заполнением форм
│   ├── pipeline.md              # Обработка очереди URL
│   └── ofertas.md               # Сравнение нескольких вакансий
├── templates/
│   ├── cv-template.html         # HTML-шаблон для PDF-резюме
│   ├── portals.example.yml      # Шаблон конфигурации сканера
│   └── states.yml               # Канонические статусы заявок
├── batch/
│   ├── batch-prompt.md          # Промпт для воркеров
│   └── batch-runner.sh          # Скрипт-оркестратор
├── dashboard/                   # Go TUI -- терминальная панель
├── data/
│   ├── applications.md          # Таблица отслеживания заявок
│   ├── pipeline.md              # Очередь URL для оценки
│   ├── scan-history.tsv         # История сканирования (дедупликация)
│   └── scan-logs/               # JSON-логи каждого сканирования
├── reports/                     # Отчёты об оценке вакансий
├── output/                      # Сгенерированные PDF-резюме
├── jds/                         # Сохранённые описания вакансий
├── interview-prep/
│   └── story-bank.md            # Банк STAR-историй для интервью
├── fonts/                       # Шрифты Space Grotesk + DM Sans
├── generate-pdf.mjs             # Скрипт генерации PDF
├── merge-tracker.mjs            # Слияние TSV-записей в трекер
├── dedup-tracker.mjs            # Удаление дубликатов
├── normalize-statuses.mjs       # Нормализация статусов
├── verify-pipeline.mjs          # Проверка целостности
└── cv-sync-check.mjs            # Проверка синхронизации CV
```

---

## Настройка профиля

**Файл:** `config/profile.yml`

Единственный источник правды о ваших персональных данных. Все режимы читают его.

### Секция `candidate` -- личные данные

```yaml
candidate:
  full_name: "Dzmitry Vashkevich"          # Полное имя (для PDF и заявок)
  email: "dzmitry.vashkevich@gmail.com"     # Email
  phone: "+48515432843"                      # Телефон (опционально)
  location: "Warsaw, Poland"                 # Город и страна
  linkedin: "https://www.linkedin.com/in/..." # LinkedIn профиль
  # portfolio_url: ""                        # Сайт-портфолио (если есть)
  # github: ""                               # GitHub (если есть)
```

**Что менять:** все поля -- ваши реальные данные. Они подставляются в PDF-резюме, сопроводительные письма и шаблоны сообщений.

### Секция `location` -- местоположение

```yaml
location:
  country: "Poland"
  city: "Warsaw"
  timezone: "CET (UTC+1)"
  visa_status: "Legal resident in Poland, no sponsorship needed"
```

**Что менять:**
- `country`, `city` -- влияют на оценку параметра "Remote/Location" в вакансиях. Hybrid-вакансии в вашем городе получают высокую оценку
- `timezone` -- для определения совместимости с часовыми поясами компании
- `visa_status` -- текст для заявок, если спрашивают про визу / разрешение на работу

---

## Настройка целевых должностей и архетипов

Два файла работают вместе: `config/profile.yml` задаёт целевые роли, `modes/_shared.md` описывает как фреймировать опыт под каждую.

### В `config/profile.yml` -- секция `target_roles`

```yaml
target_roles:
  primary:                             # Главные роли (используются сканером)
    - "Senior QA Engineer"
    - "Lead QA Engineer"

  archetypes:                          # Детальные архетипы для системы оценки
    - name: "Lead QA Engineer"         # Название архетипа
      level: "Senior/Lead"             # Ваш уровень
      fit: "primary"                   # primary = мечта, secondary = хорошо, adjacent = рядом
    - name: "Senior QA Engineer"
      level: "Senior"
      fit: "primary"
    - name: "QA Manager / Head of QA"
      level: "Head"
      fit: "secondary"
    - name: "Hardware QA / Embedded QA Engineer"
      level: "Senior"
      fit: "adjacent"
    - name: "AI/ML QA Engineer"
      level: "Mid-Senior"
      fit: "adjacent"
```

**Что менять:**
- `primary` -- список должностей для поиска. Сканер ищет именно эти роли
- `archetypes[].name` -- название архетипа. Система сопоставляет каждую вакансию с ближайшим архетипом
- `archetypes[].level` -- ваш текущий уровень в этом направлении (Junior / Mid / Senior / Lead / Head)
- `archetypes[].fit` -- степень интереса:
  - `primary` -- идеальная роль, максимальный приоритет
  - `secondary` -- хорошее совпадение, рассмотрю
  - `adjacent` -- смежная область, интересно при хороших условиях

### В `modes/_shared.md` -- таблица North Star

Файл `modes/_shared.md` содержит детальное описание каждого архетипа. Это главный файл, определяющий как система фреймирует ваш опыт.

#### Таблица архетипов

```markdown
| Archetype | Thematic axes | What they buy |
|-----------|---------------|---------------|
| **Lead QA Engineer** | QA strategy, team mentoring, process design | Someone who builds and leads QA |
| **Senior QA Engineer** | Test design, regression, API & web testing | Someone who owns quality end-to-end |
| **Hardware / Embedded QA** | Firmware, IoT, sensors, serial production | Someone who tests hardware-software boundary |
| **QA Manager / Head of QA** | QA org building, hiring, process maturity | Someone who scales quality culture |
| **AI-Assisted QA Engineer** | AI tools for testing, prompt-driven workflows | Someone who leverages AI for QA |
```

**Что менять:** замените архетипы на свои целевые роли. Каждая строка определяет:
- Какие тематические оси у роли (что спрашивают на интервью)
- Что покупает работодатель (какую проблему вы решаете)

#### Таблица Adaptive Framing

```markdown
| If the role is... | Emphasize about the candidate... |
|-------------------|----------------------------------|
| Lead QA Engineer  | Full ecosystem QA ownership, mentoring, process building |
| Senior QA Engineer | Breadth of testing types, documentation, communication |
| Hardware / Embedded QA | IoT serial production, firmware, SCADA, sensors |
```

**Что менять:** для каждого архетипа -- какие аспекты вашего опыта подчёркивать. Система использует это при генерации PDF и оценке совпадения.

#### Cross-cutting Advantage -- уникальное позиционирование

```markdown
Frame profile as "QA engineer who owns quality across the full stack — from firmware to cloud to AI"
```

**Что менять:** ваше уникальное позиционирование, объединяющее все архетипы. Должно быть одним предложением, которое отличает вас от других кандидатов.

#### Exit Narrative -- история перехода

Читается из `config/profile.yml` -> `narrative.exit_story`. Используется во всех режимах для фреймирования:
- В PDF-резюме (мостик от прошлого к будущему)
- В STAR-историях
- В ответах на вопросы заявок

---

## Настройка навыков и опыта

### `cv.md` (корень проекта) -- главное резюме

**Главный источник правды** о вашем опыте. Формат -- обычный Markdown:

```markdown
# Dzmitry Vashkevich

## Summary
Lead QA Engineer with 8+ years across IoT, firmware, AI, and web...

## Experience
### HYPERVSN — Lead QA Engineer (2019–2024)
- Built QA from scratch across entire ecosystem
- Firmware, cloud, AI avatar, mobile, production line
- Mentored QA team...

## Skills
- Testing: API, Web, Mobile, Firmware, IoT, AI
- Tools: Postman, Playwright, Selenium, JIRA, TestRail
...
```

**Важно:**
- Система НИКОГДА не редактирует cv.md автоматически -- только читает
- Каждая оценка вакансии сопоставляет строки из cv.md с требованиями JD
- Чем детальнее cv.md, тем точнее оценки и генерация PDF

### В `config/profile.yml` -- секция `narrative`

```yaml
narrative:
  headline: "Lead QA Engineer with 8+ years across IoT, firmware, AI, and web"
  exit_story: "Built QA from scratch at HYPERVSN across their entire ecosystem. Now looking for the next challenge at scale."
  superpowers:
    - "Full-stack QA: hardware, firmware, cloud, mobile, AI — all in one person"
    - "IoT serial production QA — testing + documentation for manufacturing"
    - "AI service integration testing (ChatGPT, Whisper, LLaMA)"
    - "Team mentoring and QA process building (5+ years)"
    - "Cross-functional communication with international customers"
```

**Что менять:**
- `headline` -- одна строка, профессиональный заголовок. Используется в PDF и шаблонах
- `exit_story` -- ваша история: откуда, куда и зачем. Фреймирует весь контент
- `superpowers` -- 3-5 ключевых преимуществ. Система подставляет их при оценке совпадения с вакансией

### Необязательный файл: `article-digest.md`

Если у вас есть проекты, статьи, или кейсы с метриками -- опишите здесь. Система берёт конкретные цифры из этого файла при генерации PDF. Имеет приоритет над cv.md для числовых метрик.

---

## Настройка зарплатных ожиданий

**Файл:** `config/profile.yml`, секция `compensation`

```yaml
compensation:
  target_range: "18,000–25,000 PLN net/month"   # Целевой диапазон
  currency: "PLN"                                 # Валюта
  minimum: "15,000 PLN net/month"                 # Минимум (ниже не рассматривать)
  location_flexibility: "Remote preferred, hybrid in Warsaw possible"
```

**Что менять:**
- `target_range` -- диапазон, который система использует:
  - При оценке вакансий (параметр Compensation)
  - В скриптах переговоров о зарплате
  - При генерации ответов на вопрос "salary expectations"
- `currency` -- валюта (USD, EUR, PLN, и т.д.)
- `minimum` -- порог. Ниже этого система рекомендует пропустить вакансию
- `location_flexibility` -- гибкость по локации. Влияет на оценку параметра Remote/Location

### Скрипты переговоров

Находятся в `modes/_shared.md`. Три шаблона:

1. **Salary expectations** -- стандартный ответ на вопрос о зарплатных ожиданиях
2. **Geographic discount pushback** -- ответ на попытку снизить зарплату из-за локации
3. **When offered below target** -- ответ, если предложили ниже целевого

Можно заменить на свои формулировки, отредактировав `modes/_shared.md`.

---

## Настройка сканера порталов

**Файл:** `portals.yml` (корень проекта)

Главный конфиг для автоматического поиска вакансий. Три секции.

### 1. Фильтр по названию должности (`title_filter`)

```yaml
title_filter:
  positive:                    # Хотя бы ОДНО из этих слов должно быть в названии
    # -- QA core --
    - "QA"
    - "Quality Assurance"
    - "Quality Engineer"
    - "Test Engineer"
    - "Tester"
    # -- QA Management --
    - "QA Lead"
    - "QA Manager"
    - "Head of QA"
    - "Test Manager"
    - "Test Lead"
    # -- Hardware / Embedded QA --
    - "Hardware Test"
    - "Firmware Test"
    - "Embedded Test"
    - "IoT Test"
    - "Embedded QA"
    # -- Adjacent --
    - "Release Engineer"
    - "Build Engineer"
    - "DevOps"

  negative:                    # Если ЛЮБОЕ из этих слов -- вакансия отфильтруется
    - "Junior"
    - "Intern"
    - "Trainee"
    - "Blockchain"
    - "Web3"
    - "Crypto"
    - "Salesforce Admin"
    - "SAP "
    - "COBOL"
    - "Mainframe"

  seniority_boost:             # Повышают приоритет, но не обязательны
    - "Senior"
    - "Staff"
    - "Principal"
    - "Lead"
    - "Head"
    - "Director"
```

**Что менять:**
- `positive` -- ключевые слова ваших целевых должностей. Сканер покажет только вакансии с хотя бы одним совпадением (регистронезависимо)
- `negative` -- слова-исключения. "Junior" и "Intern" уже стоят -- добавьте то, что вам не подходит
- `seniority_boost` -- слова уровня. Вакансии с этими словами получают повышенный приоритет

### 2. Поисковые запросы (`search_queries`)

Каждый запрос -- это Google-поиск с ограничением по порталу.

```yaml
search_queries:
  # -- Польские порталы --
  - name: JustJoin.it — QA                  # Имя (для логов)
    query: 'site:justjoin.it "QA" OR "Quality Assurance" OR "Test Engineer" senior'
    enabled: true                            # true = активен, false = отключён

  - name: JustJoin.it — QA Lead
    query: 'site:justjoin.it "QA Lead" OR "QA Manager" OR "Head of QA" OR "Test Lead"'
    enabled: true

  - name: NoFluffJobs — QA
    query: 'site:nofluffjobs.com "QA" OR "Quality Assurance" OR "Test Engineer" senior'
    enabled: true

  - name: Pracuj.pl — QA
    query: 'site:pracuj.pl "QA" OR "Tester" OR "Quality Assurance" senior'
    enabled: true

  - name: Bulldogjob — QA
    query: 'site:bulldogjob.pl "QA" OR "Test Engineer" OR "Quality" senior'
    enabled: true

  - name: OLX — QA IT
    query: 'site:olx.pl "QA" OR "Tester" OR "Quality Assurance" IT'
    enabled: true

  # -- LinkedIn --
  - name: LinkedIn — QA Engineer
    query: 'site:linkedin.com/jobs "QA Engineer" OR "Quality Assurance" senior remote'
    enabled: true

  - name: LinkedIn — QA Lead & Manager
    query: 'site:linkedin.com/jobs "QA Lead" OR "QA Manager" OR "Head of QA" remote'
    enabled: true

  # -- Международные ATS --
  - name: Ashby — QA
    query: 'site:jobs.ashbyhq.com "QA Engineer" OR "Test Engineer" remote'
    enabled: true

  - name: Greenhouse — QA
    query: 'site:boards.greenhouse.io "QA Engineer" OR "Test Engineer" senior remote'
    enabled: true

  - name: Lever — QA
    query: 'site:jobs.lever.co "QA Engineer" OR "Test Engineer" OR "QA Lead" senior remote'
    enabled: true

  - name: Wellfound — QA
    query: 'site:wellfound.com "QA" OR "Test Engineer" OR "Quality Assurance" remote'
    enabled: true

  # -- Нишевые --
  - name: IoT & Embedded QA
    query: '"Embedded QA" OR "Hardware QA" OR "Firmware Tester" OR "IoT QA" senior remote'
    enabled: true
```

**Что менять:**
- `name` -- понятное имя, видно в итогах сканирования и JSON-логах
- `query` -- Google-запрос. Синтаксис:
  - `site:portal.com` -- ограничение по сайту
  - `"точная фраза"` -- точное совпадение
  - `OR` -- или (любое из слов)
  - Добавляйте `senior` / `remote` / `Poland` для уточнения
- `enabled` -- `true` / `false` для включения/отключения

**Какие порталы можно добавить:**

| Портал | site:-фильтр | Описание |
|--------|-------------|----------|
| JustJoin.it | `site:justjoin.it` | Польский IT-портал |
| NoFluffJobs | `site:nofluffjobs.com` | Польша, зарплаты открыты |
| Pracuj.pl | `site:pracuj.pl` | Крупнейший польский портал |
| Bulldogjob | `site:bulldogjob.pl` | Польский IT-портал |
| OLX | `site:olx.pl` | Польша, IT-раздел |
| LinkedIn | `site:linkedin.com/jobs` | Глобальный |
| Ashby | `site:jobs.ashbyhq.com` | Стартапы |
| Greenhouse | `site:boards.greenhouse.io` | Крупные компании |
| Greenhouse EU | `site:job-boards.greenhouse.io` | Крупные компании (EU) |
| Lever | `site:jobs.lever.co` | Разные компании |
| Wellfound | `site:wellfound.com` | Стартапы |
| Workable | `site:apply.workable.com` | Средние компании |
| RemoteFront | `site:remotefront.com` | Агрегатор удалёнки |
| HH.ru | `site:hh.ru` | Крупнейший портал СНГ |
| Habr Career | `site:career.habr.com` | Habr IT-вакансии |

### 3. Отслеживаемые компании (`tracked_companies`)

Компании, чьи карьерные страницы проверяются напрямую.

```yaml
tracked_companies:
  # -- Польские порталы --
  - name: JustJoin.it
    careers_url: https://justjoin.it
    scan_method: websearch
    scan_query: 'site:justjoin.it "QA" OR "Test Engineer" senior'
    enabled: true

  # -- Tech-компании (через ATS) --
  - name: Anthropic
    careers_url: https://job-boards.greenhouse.io/anthropic
    api: https://boards-api.greenhouse.io/v1/boards/anthropic/jobs
    enabled: true

  - name: Vercel
    careers_url: https://job-boards.greenhouse.io/vercel
    api: https://boards-api.greenhouse.io/v1/boards/vercel/jobs
    notes: "Next.js, edge infra."
    enabled: true

  - name: Cohere
    careers_url: https://jobs.ashbyhq.com/cohere
    notes: "AI/LLM provider. Toronto + remote."
    enabled: true

  - name: n8n
    careers_url: https://jobs.ashbyhq.com/n8n
    notes: "Berlin + remote EU/US. Workflow automation."
    enabled: true

  - name: Intercom
    careers_url: https://job-boards.greenhouse.io/intercom
    api: https://boards-api.greenhouse.io/v1/boards/intercom/jobs
    notes: "Dublin EMEA."
    enabled: true
```

**Что менять:**
- `name` -- название компании (для отчётов)
- `careers_url` -- прямая ссылка на страницу вакансий. Сканер заходит туда напрямую
- `api` -- для Greenhouse-компаний: JSON API (быстрее парсинга). Формат: `https://boards-api.greenhouse.io/v1/boards/{slug}/jobs`
- `scan_method` -- `playwright` (по умолчанию, надёжнее) или `websearch` (быстрее)
- `scan_query` -- запасной запрос, если `careers_url` не работает
- `notes` -- заметки для себя
- `enabled` -- `true` / `false`

**URL карьерных страниц по платформам ATS:**
- Ashby: `https://jobs.ashbyhq.com/{slug}`
- Greenhouse: `https://job-boards.greenhouse.io/{slug}`
- Greenhouse EU: `https://job-boards.eu.greenhouse.io/{slug}`
- Lever: `https://jobs.lever.co/{slug}`
- Свой сайт: `https://company.com/careers`

### Верификация вакансий (ОБЯЗАТЕЛЬНО)

Сканер **обязательно проверяет** каждую найденную вакансию перед добавлением в pipeline. Это исключает мёртвые ссылки (вакансии, закрытые месяцы или годы назад, но всё ещё в индексе Google).

Процесс верификации:
1. Переход по URL вакансии через Playwright (или WebFetch как фоллбэк)
2. Чтение содержимого страницы
3. Классификация:
   - **active** -- есть описание вакансии + кнопка Apply = добавляется в pipeline
   - **closed** -- написано "position filled", "no longer accepting", 404, редирект = НЕ добавляется
   - **ambiguous** -- контент неясен (SPA, CAPTCHA, логин) = добавляется с пометкой `(unverified)`

Признаки закрытой вакансии:
- "This job is no longer available"
- "Position closed" / "Listing expired"
- "This role has been filled"
- Редирект на главную страницу
- 404 / 410 HTTP статус
- Страница показывает только навбар/футер без описания
- Дата публикации старше 90 дней без индикатора "still accepting"

---

## Настройка CV-шаблона

**Файл:** `templates/cv-template.html`

HTML/CSS-шаблон для генерации PDF-резюме. Шрифты: Space Grotesk + DM Sans (папка `fonts/`).

**Что можно менять:**
- CSS-стили (цвета, размеры шрифтов, отступы, поля)
- Структуру блоков (порядок секций, заголовки)
- Шрифты (заменить файлы в `fonts/` и обновить `@font-face` в шаблоне)

**Плейсхолдеры:**
- `{{NAME}}` -- имя из profile.yml
- `{{LANG}}` -- язык документа (определяется по языку вакансии)
- Остальной контент заполняется динамически из cv.md

**Правило:** URL портфолио / кейсов ДОЛЖНЫ быть в первом абзаце Professional Summary (рекрутер может читать только его).

**Генерация PDF:**
```bash
node generate-pdf.mjs    # Claude запускает автоматически
```

---

## Режимы работы

Все режимы вызываются через `/career-ops`:

| Команда | Описание | Что делает |
|---------|----------|------------|
| `/career-ops {URL или JD}` | Автоконвейер | Оценка + отчёт + PDF + запись в трекер |
| `/career-ops scan` | Сканирование | Обходит порталы из portals.yml, верифицирует, добавляет в pipeline |
| `/career-ops pipeline` | Обработка очереди | Оценивает URL из `data/pipeline.md` |
| `/career-ops oferta` | Оценка вакансии | Структурированный анализ A-F без авто-PDF |
| `/career-ops ofertas` | Сравнение | Ранжирование нескольких вакансий |
| `/career-ops pdf` | PDF-резюме | Генерация ATS-оптимизированного резюме |
| `/career-ops contacto` | LinkedIn | Находит контакты + составляет сообщение |
| `/career-ops deep` | Исследование | Глубокий анализ компании |
| `/career-ops training` | Курс/сертификат | Оценка полезности обучения для карьерной цели |
| `/career-ops project` | Проект | Оценка идеи проекта для портфолио |
| `/career-ops tracker` | Трекер | Обзор статусов всех заявок |
| `/career-ops apply` | Заполнение форм | Читает форму + генерирует ответы (STOP перед отправкой) |
| `/career-ops batch` | Пакетная обработка | Параллельная оценка 10+ вакансий |

### Типичный рабочий процесс

1. `/career-ops scan` -- найти новые вакансии (верифицированные)
2. `/career-ops pipeline` -- оценить найденное
3. Просмотреть отчёты в `reports/`
4. Для подходящих -- `/career-ops apply` (заполнить форму)
5. `/career-ops tracker` -- контролировать статусы

### Или одной командой

Вставьте URL или текст вакансии прямо в чат -- система автоматически запустит полный конвейер: оценка -> отчёт -> PDF -> запись в трекер.

---

## Статусы заявок

**Файл:** `templates/states.yml`

| Статус | Когда использовать |
|--------|-------------------|
| `Evaluated` | Отчёт готов, решение не принято |
| `Applied` | Заявка отправлена |
| `Responded` | Компания ответила |
| `Interview` | Идёт процесс интервью |
| `Offer` | Получен оффер |
| `Rejected` | Отказ от компании |
| `Discarded` | Отклонено кандидатом или вакансия закрыта |
| `SKIP` | Не подходит, не откликаться |

Используются в `data/applications.md`. Менять можно в `templates/states.yml`.

**Правила:**
- Никакого markdown-форматирования (`**`) в поле статуса
- Никаких дат в поле статуса (даты -- в колонке Date)
- Никакого дополнительного текста (примечания -- в колонке Notes)

---

## Скрипты и утилиты

| Скрипт | Что делает | Когда запускать |
|--------|------------|-----------------|
| `node generate-pdf.mjs` | HTML -> PDF через Puppeteer | Автоматически при генерации резюме |
| `node merge-tracker.mjs` | Сливает TSV-записи в applications.md | После каждой пакетной оценки |
| `node dedup-tracker.mjs` | Удаляет дубликаты из трекера | При подозрении на дубли |
| `node normalize-statuses.mjs` | Приводит статусы к каноническому виду | При проблемах со статусами |
| `node verify-pipeline.mjs` | Проверяет целостность данных | Периодически |
| `node cv-sync-check.mjs` | Проверяет актуальность CV | Автоматически в начале сессии |

**Важно:** после каждого batch-сканирования запускайте `node merge-tracker.mjs` -- он сливает TSV-файлы из `batch/tracker-additions/` в `data/applications.md`.

---

## Dashboard (терминальная панель)

Терминальный интерфейс для просмотра конвейера:

```bash
cd dashboard
go build -o career-dashboard .
./career-dashboard
```

Возможности: 6 вкладок-фильтров, 4 режима сортировки, группировка, предпросмотр отчётов, изменение статусов.

---

## Частые сценарии настройки

### "Хочу искать другие должности"

1. Отредактируйте `config/profile.yml` -> `target_roles` (новые роли)
2. Отредактируйте `modes/_shared.md` -> таблицу North Star (новые архетипы)
3. Отредактируйте `portals.yml` -> `title_filter.positive` (новые ключевые слова)

Или просто скажите Claude: *"Измени архетипы на DevOps / SRE роли"* -- он обновит все три файла.

### "Хочу добавить компании для отслеживания"

Добавьте запись в `portals.yml` -> `tracked_companies`:

```yaml
  - name: Google
    careers_url: https://careers.google.com
    scan_method: websearch
    scan_query: 'site:careers.google.com "QA" OR "Test Engineer" senior'
    enabled: true
```

Или скажите Claude: *"Добавь Samsung, LG и Sony в portals.yml"*.

### "Хочу добавить новый портал для поиска"

Добавьте запрос в `portals.yml` -> `search_queries`:

```yaml
  - name: HH.ru — QA Senior
    query: 'site:hh.ru "QA Engineer" OR "Тестировщик" senior'
    enabled: true

  - name: Habr Career — QA
    query: 'site:career.habr.com "QA" OR "Тестировщик" OR "Test Engineer"'
    enabled: true
```

### "Хочу изменить фильтры должностей"

Отредактируйте `portals.yml` -> `title_filter`:
- Добавьте слова в `positive` чтобы расширить поиск
- Добавьте слова в `negative` чтобы исключить нерелевантное

### "Хочу обновить резюме"

Отредактируйте `cv.md` в корне проекта. Все режимы автоматически подхватят изменения при следующей оценке.

### "Хочу другой дизайн PDF"

Отредактируйте `templates/cv-template.html` -- обычный HTML/CSS. Замените стили, цвета, шрифты.

### "Хочу автоматическое сканирование"

Скажите Claude: *"Сканируй каждые 3 дня"* -- он настроит автоматическое повторение.

### "Хочу перевести режимы на другой язык"

Скажите Claude: *"Переведи все файлы в modes/ на русский"*.

---

## Сводная таблица: что где менять

| Что настроить | Файл | Секция/Поле |
|---------------|------|-------------|
| Имя, email, телефон | `config/profile.yml` | `candidate.*` |
| Город, страна, часовой пояс | `config/profile.yml` | `location.*` |
| Виза / разрешение на работу | `config/profile.yml` | `location.visa_status` |
| Целевые должности (для сканера) | `config/profile.yml` | `target_roles.primary` |
| Детальные архетипы (для оценки) | `config/profile.yml` | `target_roles.archetypes` |
| Уровень (Junior/Mid/Senior/Lead) | `config/profile.yml` | `archetypes[].level` |
| Степень интереса к роли | `config/profile.yml` | `archetypes[].fit` |
| Профессиональный заголовок | `config/profile.yml` | `narrative.headline` |
| История перехода | `config/profile.yml` | `narrative.exit_story` |
| Ключевые навыки (суперсилы) | `config/profile.yml` | `narrative.superpowers` |
| Зарплатный диапазон | `config/profile.yml` | `compensation.target_range` |
| Минимальная зарплата | `config/profile.yml` | `compensation.minimum` |
| Валюта | `config/profile.yml` | `compensation.currency` |
| Гибкость по локации | `config/profile.yml` | `compensation.location_flexibility` |
| Полное резюме | `cv.md` | Весь файл |
| Proof points / метрики | `article-digest.md` | Весь файл |
| Архетипы (детальное описание) | `modes/_shared.md` | Таблица North Star |
| Фреймирование по архетипам | `modes/_shared.md` | Adaptive Framing |
| Уникальное позиционирование | `modes/_shared.md` | Cross-cutting Advantage |
| Скрипты переговоров | `modes/_shared.md` | Negotiation Scripts |
| Ключевые слова для поиска | `portals.yml` | `title_filter.positive` |
| Слова-исключения | `portals.yml` | `title_filter.negative` |
| Приоритетные уровни | `portals.yml` | `title_filter.seniority_boost` |
| Поисковые запросы по порталам | `portals.yml` | `search_queries[]` |
| Отслеживаемые компании | `portals.yml` | `tracked_companies[]` |
| Дизайн PDF-резюме | `templates/cv-template.html` | CSS/HTML |
| Шрифты PDF | `fonts/` | Файлы .woff2 |
| Канонические статусы заявок | `templates/states.yml` | `states[]` |
| STAR-истории для интервью | `interview-prep/story-bank.md` | Весь файл |

---

## Лицензия

MIT

## Автор системы

Career-Ops создан [santifer](https://santifer.io). Портфолио тоже в открытом доступе: [cv-santiago](https://github.com/santifer/cv-santiago).
