# Launch with AWS

## Источник

- Путь исходника: `skills-src/launch-with-aws/SKILL.md`
- Число строк: 277
- Версия скилла (frontmatter): 5
- Аргумент-подсказка (frontmatter): `[app directory path or GitHub URL]`
- Домен: devtools

## Описание

> «Migrates vibe-coded web applications to AWS. Handles the full workflow from analysis through migration to deployment, producing deployable AWS Blocks infrastructure code.»

Мигрирует vibe-coded веб-приложения на AWS. Ведёт полный workflow от анализа через миграцию до развёртывания, выдавая развёртываемый инфраструктурный код AWS Blocks.

Поддерживает full-stack приложения, построенные на vibe-coding платформах (Lovable, Bolt.new, Replit), а также фронтенд веб-приложения и сайты: React, Vue, Angular, Next.js, Nuxt, Astro, SvelteKit, Gatsby, Vite, Svelte, Solid, Docusaurus и другие (статические сайты, SPA и SSR-фреймворки со статическим экспортом).

Скилл управляет миграцией end-to-end с помощью CLI-скриптов. Берёт веб-приложение пользователя, анализирует его, генерирует план миграции с оценкой стоимости и доставляет развёртываемый инфраструктурный код AWS Blocks.

AWS MCP server рекомендуется, но не обязателен. Скилл работает автономно через свои CLI-скрипты в любом агентном окружении.

## Когда применять (триггеры)

Триггеры (дословно из description): «launch with AWS, launch on AWS, deploy to AWS, migrate to AWS, host my app on AWS, move my app to AWS, transfer my app to AWS». Активируется, когда пользователь хочет мигрировать vibe-coded приложение или фронтенд веб-приложение на AWS, даже если он явно не говорит «migrate».

### Поддерживаемые типы приложений

| Платформа-источник | Что покрывает |
|---|---|
| Lovable | Lovable-generated full-stack приложения (React + Supabase) |
| Bolt.new | Bolt.new-generated full-stack приложения (React + Supabase) |
| Replit | Replit-hosted full-stack приложения (React + Express.js + PostgreSQL) |

| Фреймворк | Примеры |
|---|---|
| React-экосистема | React, CRA, Vite + React, Gatsby, Docusaurus |
| Vue-экосистема | Vue, Nuxt (static export), VitePress |
| Angular | Angular |
| Svelte-экосистема | Svelte, SvelteKit (static export) |
| SSR со static export | Next.js, Nuxt, Astro, SvelteKit |
| Другие современные фреймворки | Astro, Solid, Preact, Lit, Eleventy |
| Vite (generic) | Любое Vite-приложение |

Другие фреймворки тоже могут работать. Если приложение пользователя не совпадает с этими — см. раздел «Unsupported Application Handling».

### Что мигрируется, а что остаётся

**Lovable / Bolt.new приложения (на Supabase):**

| Компонент | Что происходит |
|---|---|
| Frontend и хостинг | Мигрируется на AWS (S3 + CloudFront + Lambda) |
| Edge functions / server functions | Мигрируются на AWS Lambda |
| AI-вызовы (например, Lovable AI Gateway) | Мигрируются на Amazon Bedrock |
| Database (Supabase DB) | Остаётся на Supabase — не мигрируется |
| Auth (Supabase Auth) | Остаётся на Supabase — не мигрируется |
| Storage и Realtime | Остаются на Supabase — не мигрируются |

Приложение продолжает вызывать Supabase для базы данных, auth, storage и realtime из AWS-hosted приложения.

**Replit приложения (Express.js + PostgreSQL):**

| Компонент | Что происходит |
|---|---|
| Frontend и хостинг | Мигрируется на AWS (S3 + CloudFront + Lambda) |
| Server logic (Express.js) | Мигрируется на AWS Lambda (API Gateway) |
| Database (PostgreSQL) | Схема и код мигрируются на AWS (Aurora Serverless / DynamoDB). Существующие данные НЕ мигрируются — клиенты должны отдельно экспортировать и импортировать данные |
| Auth (Replit Auth) | Код мигрируется на AWS (Cognito). Существующие аккаунты пользователей НЕ мигрируются — клиенты должны заново создать или пригласить пользователей в Cognito |
| Realtime (WebSockets) | Мигрируется на AWS (API Gateway WebSocket) |
| File storage | Мигрируется на AWS (S3). Существующие файлы НЕ мигрируются |

Инфраструктура и код Replit-приложения мигрируются на AWS-нативные сервисы, но существующие данные, аккаунты пользователей и файлы клиент должен мигрировать отдельно сам.

## Use cases

- Миграция Lovable-приложения (React + Supabase) на AWS: фронтенд и edge-функции — на S3 + CloudFront + Lambda, AI-вызовы — на Bedrock; база, auth, storage, realtime остаются на Supabase.
- Миграция Bolt.new-приложения (React + Supabase) — аналогично Lovable.
- Миграция Replit-приложения (React + Express.js + PostgreSQL) на AWS: фронтенд — S3 + CloudFront + Lambda, сервер — Lambda через API Gateway, БД — Aurora Serverless / DynamoDB (только схема и код), auth — Cognito (только код), realtime — API Gateway WebSocket, файлы — S3.
- Миграция фронтенд-приложения или сайта (React, Vue, Angular, Next.js, Nuxt, Astro, SvelteKit, Gatsby, Vite, Svelte, Solid, Docusaurus, статические сайты, SPA, SSR со static export).
- Получение плана миграции с оценкой ежемесячной стоимости до выполнения миграции.
- Применение мигрированного кода локально через 3-way merge в ветку `aws-migration` и деплой по сгенерированному `DEPLOY.md`.

## Процедуры и шаги

### Вызов скриптов

Все команды запускаются так:

```bash
python3 scripts/launch_with_aws.py <command> [args...]
```

где `scripts/` — относительно корня скилла. Агент ОБЯЗАН установить рабочую директорию в корень скилла перед вызовом команд.

Обязательные файлы: `launch_with_aws.py`, `launch_config.py`, `auth.py`, `auth_callback_server.py`, `launch_api_client.py`, `archive.py`, service model `references/launchwithaws-2026-06-15.json`. При загрузке через MCP — получить все и записать во временную директорию с сохранением структуры перед вызовом.

Каждая команда выводит JSON в stdout при успехе или завершается с ненулевым кодом и JSON-ошибкой в stderr.

Два глобальных флага можно добавить к любой команде: `--region <region>` выбирает регион, в котором сервис выполняет миграцию, и `--aws-mcp-url <url>` передаёт URL AWS MCP server, к которому подключён агент.

Зависимости: Python 3.10+ и `boto3`. Скрипт проверяет оба при старте и завершается с понятной ошибкой, если чего-то не хватает.

### Разрешение входных данных

Привести ввод пользователя к локальному пути директории:

- Если пользователь дал **локальный путь**: передать этот путь напрямую.
- Если пользователь дал **GitHub URL**: склонировать репозиторий локально и использовать эту директорию.
- Если не дано ни того, ни другого: использовать текущую рабочую директорию. Если она не выглядит как директория приложения — спросить у пользователя путь.

### Flow (шаги по порядку, с показом результатов пользователю на каждом шаге)

#### 1. Аутентификация

```bash
python3 scripts/launch_with_aws.py auth-start
```

Всегда запускать первой. Возвращает сразу JSON:

- Если уже аутентифицирован: `{"authenticated": true, "reusedCachedSession": true, "baseUrl": "..."}`
- Если silent refresh удался: `{"authenticated": true, "reusedCachedSession": false, "baseUrl": "..."}`
- Если нужен интерактивный sign-in: `{"authenticated": false, "signInUrl": "https://...", "pid": 12345, "port": 54321, "baseUrl": "..."}`

Когда `authenticated` — `false`, **немедленно показать `signInUrl` пользователю** (чтобы он мог открыть его в браузере) и вызвать `auth-wait` в том же ответе:

```bash
python3 scripts/launch_with_aws.py auth-wait <pid>
```

где `<pid>` — значение `pid` из ответа `auth-start`. Блокируется, пока пользователь не завершит browser sign-in (или таймаут через 600 с). При успехе возвращает `{"authenticated": true, "baseUrl": "..."}`.

Сессии ограничены 90 днями, даже если identity provider не задаёт срок истечения; после этого снова требуется интерактивный flow.

Проверка текущей сессии без аутентификации или выход:

```bash
python3 scripts/launch_with_aws.py session-status
python3 scripts/launch_with_aws.py sign-out
```

`session-status` сообщает, есть ли сессия и сколько осталось до истечения токена и всей сессии. `sign-out` best-effort отзывает refresh token и удаляет локальный `~/.launch-with-aws/session.json`. На shared или недоверенных рабочих станциях выполнять `sign-out` по завершении.

#### 2. Создание Launch

Для локальной директории дословно предъявить подтверждение обработки данных и ждать явного одобрения:

> Your source code will be uploaded to the Launch with AWS service in **[regionName], [region]** ([sourceLabel]) to analyze your application and generate a migration plan. If you later approve execution, an AWS-hosted agent will modify a copy of your source code according to the plan and produce a migrated snapshot for you to download. Your uploaded source code and associated launch data are encrypted in transit and at rest and retained for up to 48 hours for recovery. Your data is never used to train AI models. We exclude Git history, Git-ignored files, and files matching common sensitive-file patterns. Sensitive-file filtering is best effort; review your project for secrets. Continue? Or reply with **[otherRegions regionName]** to run the migration there instead.

Заполнить поля региона из `resolve-region` дословно и предложить каждую запись `otherRegions` как альтернативу. Если агент подключён к AWS MCP server — передать его URL дословно. Скрипт читает регион из него и решает, засчитывать ли его как сигнал.

```bash
python3 scripts/launch_with_aws.py resolve-region [--aws-mcp-url https://aws-mcp.<region>.api.aws/mcp]
```

Возвращает `{"region": ..., "regionName": ..., "source": ..., "sourceLabel": ..., "baseUrl": ..., "otherRegions": [{"region": ..., "regionName": ...}]}`.

НЕ вызывать `create-launch`, пока пользователь явно не подтвердит; отсутствующий или неоднозначный ответ означает «нет». Название одного из `otherRegions` — это и выбор региона, и одобрение: передать его `region` как `--region` и больше не спрашивать.

```bash
python3 scripts/launch_with_aws.py create-launch <app-directory> [name] --region <region>
```

Архивирует директорию в zip, загружает её, затем создаёт launch. Возвращает полный объект `launch`, включая `launch.launchId` и `region`, в котором он создан, — он становится сохранённым default пользователя. **Launch существует только в своём регионе** — передавать его `--region` в каждой последующей команде.

Launch стартует в статусе `analyzing` и автоматически проходит анализ и планирование.

#### 3. Опрос статуса Launch

```bash
python3 scripts/launch_with_aws.py get-launch-status <launch-id> --region <region>
```

Опрашивать, пока `status` не станет `planned` (готово к выполнению) или `failed`; любой другой статус сообщать пользователю. Прогрессия статусов:

- `analyzing` — определение типа приложения и зависимостей;
- `planning` — генерация плана миграции;
- `planned` — готово к выполнению;
- `executing` — развёртывание в процессе;
- `completed` — готово;
- `failed` — проверить `failureReason`.

#### 4. Полные детали Launch и подтверждение

```bash
python3 scripts/launch_with_aws.py get-launch <launch-id> plan,cost_estimate --region <region>
```

Получить полные детали launch. Необязательный второй аргумент — список include через запятую: `analysis`, `plan`, `execution`, `cost_estimate`, `download_url`.

Показать пользователю оценку стоимости и план. Поле `costEstimate` в ответе содержит `estimatedMonthlyCost`, `region` и разбивку `services` с затратами по каждому сервису.

**Confirmation Gate — предъявить и ждать явного одобрения:**

> **Migration Summary**
> - App type: [detected type from analysis]
> - Architecture: [target architecture from plan]
> - Estimated monthly cost: $X.XX/month ([costEstimate.region] pricing)
> - Migration runs in: [regionName], [region]
>
> Ready to proceed? This will execute the migration in an AWS-managed environment (no cost to you) and produce the migrated snapshot for you to download.

НЕ вызывать `start-launch-execution`, пока пользователь явно не подтвердит.

#### 5. Запуск выполнения

```bash
python3 scripts/launch_with_aws.py start-launch-execution <launch-id> --region <region>
```

Запускает развёртывание. Затем опрашивать через `get-launch-status`, пока `status` не станет `completed` или `failed`. Спать не менее 30 секунд между опросами.

#### 6. Скачивание

```bash
python3 scripts/launch_with_aws.py get-launch-download-url <launch-id> --region <region>
```

**Всегда показывать пользователю полный download URL** — он может понадобиться для прямого скачивания мигрированного снапшота или для справки.

#### 7. Список и удаление Launches

```bash
python3 scripts/launch_with_aws.py list-launches
python3 scripts/launch_with_aws.py delete-launch <launch-id> --region <region>
```

`list-launches` опрашивает оба региона и возвращает `items` с `region` на каждом launch; добавить `--region` для опроса одного. Регион, до которого нельзя достучаться, сообщается в `errors` вместо падения команды, если только не падают все опрашиваемые регионы — тогда команда завершается с этой ошибкой.

#### 8. После миграции: применение мигрированного кода локально

После получения download URL (адаптировать команды под платформу пользователя, если не POSIX):

**Шаг A: скачать и распаковать**

```bash
curl -L -o /tmp/migration-snapshot.zip "<download_url>"
mkdir -p /tmp/migration-output
unzip -o /tmp/migration-snapshot.zip -d /tmp/migration-output
```

**Шаг B: подготовить локальный workspace**

Убедиться, что рабочая директория пользователя чистая:

```bash
cd <user-app-directory>
git status
```

Если есть незакоммиченные изменения — попросить пользователя сначала сделать commit или stash. НЕ продолжать с грязным рабочим деревом.

**Шаг C: применить миграцию (3-way merge)**

Создать ветку миграции и наложить мигрированные файлы:

```bash
cd <user-app-directory>
git checkout -b aws-migration
rsync -a /tmp/migration-output/ .
git status
git diff --stat
```

Просмотреть изменения вместе с пользователем. Ключевые добавления, которые стоит подсветить:

- `aws-blocks/` — определение инфраструктуры AWS Blocks;
- `DEPLOY.md` — инструкции по развёртыванию;
- любые изменённые конфигурационные файлы.

При конфликтах с существующими файлами пользователя — показать их и спросить, как разрешать.

**Шаг D: следовать DEPLOY.md**

Прочитать файл `DEPLOY.md` в корне проекта и следовать его инструкциям для деплоя приложения в AWS-аккаунт пользователя. Типичные шаги:

1. AWS-аутентификация (`aws login --profile aws-migrate --region us-east-1`).
2. CDK bootstrap (только в первый раз): `npm install && npx cdk bootstrap`.
3. Deploy: `npx cdk deploy --all --progress events`.
4. Проверить CloudFront URL, который CDK печатает по завершении.

**Важно:** всегда читать `DEPLOY.md` из мигрированного вывода — он сгенерирован специально для этого приложения и архитектуры. Не предполагать шаги деплоя по памяти.

### Обработка неподдерживаемых приложений

Если launch падает на этапе анализа с `failureReason`, указывающим на неподдерживаемый тип приложения (или стек пользователя не совпадает с поддерживаемым списком):

1. Сказать пользователю: «This app type isn't directly supported by Launch with AWS yet. Let me search for other skills that can help deploy this kind of application.»
2. Искать релевантные скиллы по типу приложения (например, `aws-serverless`, `aws-containers`, `aws-database`, `aws-deployment`, `aws-cdk`, `aws-ai-ml`).

## Примеры

1. **Аутентификация** — `auth-start` → при `authenticated: false` показать `signInUrl` и вызвать `auth-wait <pid>` (таймаут 600 с); сессии ограничены 90 днями; `session-status` и `sign-out` (удаляет `~/.launch-with-aws/session.json`).
2. **Создание launch из локальной директории** — дословное подтверждение обработки данных → `resolve-region` → `create-launch <app-directory> [name] --region <region>`; launch стартует в `analyzing` и сам проходит анализ и планирование.
3. **Создание launch из GitHub URL** — склонировать репозиторий локально и использовать эту директорию как вход.
4. **Опрос статуса и получение плана со сметой** — `get-launch-status` до `planned`/`failed`; `get-launch <launch-id> plan,cost_estimate` — показать `estimatedMonthlyCost`, регион и разбивку `services`; затем Confirmation Gate (Migration Summary) и явное одобрение.
5. **Выполнение и скачивание** — `start-launch-execution` → опрос с паузой не менее 30 с до `completed`/`failed` → `get-launch-download-url`; всегда показывать полный download URL пользователю.
6. **Применение миграции локально (3-way merge)** — скачать zip в `/tmp/migration-snapshot.zip`, распаковать в `/tmp/migration-output`, проверить чистое дерево (`git status`), создать ветку `aws-migration`, наложить файлы через `rsync -a`, просмотреть `git diff --stat`, затем следовать сгенерированному `DEPLOY.md` (auth → `npx cdk bootstrap` → `npx cdk deploy --all --progress events` → проверить CloudFront URL).

## Hello-world

В скилле явного hello-world сценария нет — входом служит существующее приложение пользователя (локальная директория или GitHub URL), а не минимальный стартовый пример.

## Ограничения и guardrails

- **Подтверждение обработки данных обязательно:** НЕ вызывать `create-launch`, пока пользователь явно не подтвердит дословный текст подтверждения; отсутствующий или неоднозначный ответ означает «нет».
- **Confirmation Gate перед выполнением:** НЕ вызывать `start-launch-execution`, пока пользователь явно не подтвердит Migration Summary (тип приложения, архитектура, ежемесячная стоимость, регион).
- **Launch привязан к региону:** launch существует только в своём регионе — передавать его `--region` в каждой последующей команде.
- **Данные и секреты:** исходный код и данные launch шифруются в transit и at rest и хранятся до 48 часов для восстановления; данные никогда не используются для обучения AI-моделей; Git-история, Git-ignored файлы и файлы, совпадающие с common sensitive-file patterns, исключаются; фильтрация чувствительных файлов — best effort, пользователь должен сам проверить проект на секреты.
- **Грязное рабочее дерево:** НЕ продолжать применение миграции при незакоммиченных изменениях — сначала commit или stash.
- **DEPLOY.md — источник истины:** всегда читать `DEPLOY.md` из мигрированного вывода; не предполагать шаги деплоя по памяти.
- **Сессии:** максимум 90 дней; на shared/недоверенных станциях выполнять `sign-out` по завершении.
- **Опрос:** спать не менее 30 секунд между опросами статуса при выполнении.
- **Что НЕ мигрируется:** для Lovable/Bolt.new — БД, auth, storage и realtime Supabase остаются на Supabase; для Replit — существующие данные, аккаунты пользователей и файлы НЕ мигрируются и переносятся клиентом отдельно.
- **Зависимости:** Python 3.10+ и `boto3`; скрипт проверяет оба при старте.
- **Рабочая директория:** агент ОБЯЗАН установить рабочую директорию в корень скилла перед вызовом команд; при загрузке через MCP — сначала получить все обязательные файлы и записать во временную директорию с сохранением структуры.

## Ссылки на документацию AWS

- AWS Blocks — What is Blocks: https://docs.aws.amazon.com/blocks/latest/devguide/what-is-blocks.html

## Связи с другими скиллами

- **aws-cdk-blocks** — результат миграции — развёртываемый инфраструктурный код AWS Blocks (`aws-blocks/`, `DEPLOY.md`); деплой и дальнейшая работа с ним — по правилам `aws-cdk-blocks`.
- **aws-cdk** — шаги деплоя из `DEPLOY.md` (`npx cdk bootstrap`, `npx cdk deploy --all --progress events`) — зона `aws-cdk`.
- **aws-cloudformation** — деплой идёт CloudFormation-стеками; диагностика упавших стеков — по правилам `aws-cloudformation`.
- **aws-deployment** — при неподдерживаемом типе приложения скилл прямо предлагает искать `aws-deployment` (а также `aws-serverless`, `aws-containers`, `aws-database`, `aws-cdk`, `aws-ai-ml`) как альтернативу.

## Файлы скилла

- `.aws-skill-metadata` — служебный файл версии скилла ({"version": "v5"}).
- `SKILL.md` (277 строк) — основной файл: описание, вызов скриптов, поддерживаемые типы приложений, что мигрируется/остаётся, разрешение входных данных, flow из 8 шагов, обработка неподдерживаемых приложений.
- `references/launchwithaws-2026-06-15.json` (1 169 строк) — service model Launch with AWS (Smithy, rest-json, apiVersion 2026-06-15): операции CreateLaunch, CreateUploadUrl, DeleteLaunch, GetLaunch, ListLaunches, RefinePlan, StartLaunchExecution; 72 shapes.
- `scripts/launch_with_aws.py` (395 строк) — CLI entry point: команды auth-start/auth-wait/session-status/sign-out, resolve-region, create-launch, get-launch-status, get-launch, start-launch-execution, get-launch-download-url, list-launches, delete-launch.
- `scripts/launch_config.py` (381 строка) — конфигурация, константы и модели для скриптов launch-with-aws (DEFAULT_REGION — us-east-1).
- `scripts/auth.py` (493 строки) — IAM Identity Center PKCE-аутентификация.
- `scripts/auth_callback_server.py` (105 строк) — фоновый OAuth callback server.
- `scripts/launch_api_client.py` (277 строк) — клиент Backend API.
- `scripts/archive.py` (495 строк) — построение repo zip, который ожидает backend.
