# AWS CDK Blocks

## Источник

- Путь исходника: `skills-src/aws-cdk-blocks/SKILL.md`
- Число строк: 131
- Версия скилла (frontmatter): 1
- Домен: devtools

## Описание

> «Guides building or extending apps with AWS CDK Blocks (formerly AWS Blocks), an Infrastructure-from-Code framework on CDK. Each Block packages an application capability with its infrastructure, the app code that connects to it, and a local implementation, deployed into the developer's own AWS account.»

AWS CDK Blocks (ранее AWS Blocks) — open-source TypeScript-фреймворк, расширяющий AWS CDK. Блок — это npm-пакет одной возможности приложения: хранилище данных, sign-in, файловое хранилище, realtime-каналы, фоновые и запланированные задачи, email или AI-агент. Блок содержит CDK-конструкт инфраструктуры, код, который вызывает приложение, и локальную реализацию. Бэкенд приложения — одна папка `cdk-blocks/`. Приложение работает на машине разработчика без AWS-аккаунта, а тот же код разворачивается в собственном AWS-аккаунте разработчика в виде CloudFormation-стеков.

CDK Blocks подходит TypeScript веб-приложению, API или мобильному бэкенду, чья инфраструктура должна быть CDK-кодом в аккаунте разработчика. Скилл покрывает старт проекта. Внутри приложения, которое уже использует CDK Blocks, собственные `AGENTS.md` и docs приложения описывают установленную версию и имеют приоритет над этим скиллом.

Локальной разработке не нужны AWS-credentials. Развёртыванию — нужны: AWS MCP server рекомендуется для вызовов AWS API (sandboxed execution и audit logging), но не обязателен; каждый шаг здесь выполняется через npm и AWS CLI.

## Когда применять (триггеры)

Применять, когда пользователь упоминает CDK Blocks, AWS Blocks или пакеты `aws-cdk-blocks`, `@aws-cdk-blocks` или `@aws-blocks`, либо добавление возможностей — agents, sign-in, database, background jobs, file uploads — в приложение с помощью CDK.

Не применяется к запросам, в которых не названы ни Blocks, ни CDK.

### С чего начать (таблица маршрутизации)

| Запрос или проект | Куда идти |
|---|---|
| Deploy в AWS | `references/deploying.md` |
| Production-запуск или security review | `references/security.md` |
| iOS-, Android-, desktop- или Flutter-клиент для бэкенда | `references/native-clients.md` |
| AWS-сервис, который не покрывает ни один Block, или Block, которым команда хочет владеть сама | `references/custom-block.md` |
| В проекте есть папка `cdk-blocks/` | Раздел «Work in an existing app». Никогда не скаффолдить заново |
| Проект — AWS CDK-приложение со своими стеками (`cdk.json`, `cdk deploy`) | `references/existing-cdk-app.md` |
| В проекте есть `package.json` и нет CDK Blocks: Vite, Next.js, Express API, Amplify Gen 2 | `references/existing-project.md` |
| Пустая директория или запрос на новое приложение | Раздел «Create an app» |

Приложения, созданные до переименования, имеют папку `aws-blocks/` и пакеты `@aws-blocks/*`: относиться к ним как к существующим приложениям и сохранять их имена, либо переносить по `references/migrating-from-aws-blocks.md`, когда пользователь просит.

## Use cases

- Создание нового приложения из шаблона (bare, react, nextjs, backend, api-only, sql, auth, auth-oidc, agent, cron, observability, demo, default).
- Компоновка Blocks в код приложения: KVStore, Agents, Email, Database, Auth, Realtime, AsyncJob, FileBucket и др.
- Запуск локально без AWS-аккаунта и деплой в собственный AWS-аккаунт.
- Добавление CDK Blocks в существующий проект (Vite, Next.js, Express API, Amplify Gen 2) или в существующее CDK-приложение.
- Нативные клиенты Swift, Kotlin и Dart для бэкенда.
- Авторство собственного Block, когда ни один существующий Block не покрывает нужный AWS-сервис.
- Миграция приложения со старых имён AWS Blocks на новые имена CDK Blocks.
- Production-запуск и security review перед первым production deploy.

## Процедуры и шаги

### Создание приложения

1. Выбрать шаблон. Шаблон задаёт только стартовый фронтенд и sample-код: любой Block можно добавить в любой шаблон позже, например Block `Database` — в `nextjs`-приложение, которому нужен PostgreSQL.

   | Что хочет пользователь | `--template` |
   |---|---|
   | Свои фичи на веб-фронтенде. Самое маленькое приложение: Vite и один API-метод `greet()` | `bare` |
   | React-фронтенд: todo-приложение с sign-in, data store и realtime | `react` |
   | Next.js App Router, чьи Server и Client Components вызывают бэкенд | `nextjs` |
   | Бэкенд без фронтенда и с одним API-методом | `backend` |
   | Бэкенд для мобильных, CLI или сторонних клиентов: публичный health check и sign-in-gated CRUD | `api-only` |
   | PostgreSQL-бэкенд с миграциями, foreign keys и транзакциями | `sql` |
   | Тур по sign-in: email sign-up с кодом, группы, профиль | `auth` |
   | OpenID Connect sign-in, со stub identity provider для локальных запусков | `auth-oidc` |
   | AI-агент с инструментом и canned-моделью для локальных запусков | `agent` |
   | Запланированные задачи, без фронтенда | `cron` |
   | Логи, метрики, трейсы и дашборд, без фронтенда | `observability` |
   | Более крупный пример: sign-in и priority-sorted todo list | `demo` |
   | Без предпочтений: Vite с sign-in, data store и realtime | `default` |

   Скаффолдер печатает шаблоны установленной версии:

   ```bash
   npx --yes @aws-cdk-blocks/create-blocks-app --help
   ```

2. Скаффолдинг. Команда никогда не спрашивает подтверждения для нового приложения:

   ```bash
   npx --yes @aws-cdk-blocks/create-blocks-app <directory> --template <template>
   ```

   - Всегда передавать директорию. `.` работает, когда в текущей директории нет ничего, кроме `.git` и настроек редактора.
   - Команда устанавливает зависимости. После `Installing dependencies...` она может работать минуты с малым выводом. Дождаться выхода со статусом 0; завершается строкой `✓ AWS CDK Blocks app created!`. Не начинать задач приложения до этого.
   - При `Error: Target directory is not empty and no package.json found.` выбрать другую директорию. Не удалять перечисленные файлы.
   - `npm create @aws-cdk-blocks/blocks-app@latest <directory>` запускает тот же скаффолдер, но `npm create` передаёт флаги только после `--`: `-- --template <template>`.

3. Прочитать `AGENTS.md` в корне приложения от начала до конца перед написанием кода. Файл длинный: читать целиком, а не превью. Затем прочитать `package.json`, `cdk-blocks/index.ts` (бэкенд) и `test/e2e.test.ts`.

4. Проверить приложение из его корня командами `npm run test:e2e` и `npm run build`. Тест запускает локальный сервер, когда он не запущен, и останавливает запущенный им сервер.

### Работа в существующем приложении

- Следовать `AGENTS.md` приложения. У приложения, получившего CDK Blocks через existing-project путь, его нет: вместо этого читать `npm run -s docs guide -- --output text`.
- Искать Block перед написанием кода, который его использует. Позиционные аргументы — по задаче; флаги — после `--`:

  ```bash
  npm run -s docs -- --output text                           # каждый Block, по одной строке
  npm run -s docs KVStore Auth -- --output text              # доки одного или нескольких Blocks
  npm run -s docs KVStore -- --section local --output text   # одна тема дока Block
  npm run -s docs:api KVStore -- --output text               # точные сигнатуры
  npm run -s docs:search "partition key" -- --output text    # поиск
  ```

  Без `--output text` эти команды печатают JSON, когда вывод — не терминал. Доки и вывод задач также называют Block «Building Block».
- `npm run help` перечисляет все задачи, `npm run help <task>` — их флаги. Когда имя скрипта уже было занято, задача называется `blocks:<name>`: проверять `scripts` в `package.json`.
- Хранить данные и обращаться к AWS через Blocks, никогда — через локальные файлы или память.

### Deploy

Развёртывание создаёт платные ресурсы в AWS-аккаунте пользователя. Спросить пользователя перед deploy, destroy, `cdk bootstrap` или AWS sign-in, затем следовать `references/deploying.md`.

## Примеры

1. **Создание приложения из шаблона** — `npx --yes @aws-cdk-blocks/create-blocks-app <directory> --template <template>`; затем чтение `AGENTS.md`, `package.json`, `cdk-blocks/index.ts`, `test/e2e.test.ts`; проверка `npm run test:e2e` и `npm run build`.
2. **Доки Block перед кодом** — `npm run -s docs KVStore Auth -- --output text`, `npm run -s docs:api KVStore -- --output text`, `npm run -s docs:search "partition key" -- --output text`.
3. **Добавление в существующий проект** — скаффолдер определяет тип проекта; для Next.js — шаблон `nextjs`, для другого фронтенда (Vite, SvelteKit, Astro, Nuxt) — `bare`, без фронтенда (Express API, worker) — `backend`; Amplify Gen 2 — отдельный путь в `references/existing-project.md`.
4. **Встраивание в существующее CDK-приложение** — `BlocksBackend` встраивает бэкенд (Lambda, API Gateway REST API, IAM-роль, configuration bucket) в один из стеков команды; `BlocksStack` — отдельный стек, только когда пользователь просит отдельный стек.
5. **Нативные клиенты** — скаффолдинг бэкенда с `--template api-only` (публичный health check и sign-in-gated CRUD), генерация клиента из API spec бэкенда: Swift (iOS, macOS), Kotlin (Android, iOS, JVM desktop), Dart/Flutter.
6. **Собственный Block** — `npx --yes @aws-cdk-blocks/create-block SearchIndex --dry-run`, затем `--yes`; сначала проверить `npm run -s docs -- --output text`: существующий Block или `fromExisting` на нём — меньше сопровождения.

## Hello-world

Шаблон `bare` — минимальное приложение: Vite и один API-метод `greet()`. Это стартовый hello-world уровень скилла: самое маленькое приложение, от которого начинается работа с CDK Blocks. Команда:

```bash
npx --yes @aws-cdk-blocks/create-blocks-app <directory> --template bare
```

## Ограничения и guardrails

### Где живут собственные файлы скилла (MCP vs локальная установка)

Скилл поставляет только документы (`references/*.md`), без скриптов. Загружаться может двумя способами, и файлы резолвятся из разных мест:

- **Загружен через AWS MCP tool `retrieve_skill`:** скилл не установлен в локальной файловой системе. Каждый reference НУЖНО получить через `retrieve_skill` с параметром `file` (например, `file="references/existing-project.md"`). НЕ читать эти пути локально через `file_read`: их нет на диске.
- **Установлен локально** (например, `.kiro/skills/aws-cdk-blocks/` или `~/.claude/skills/aws-cdk-blocks/`): читать references из локальной директории скилла по относительным путям.

Это различие касается только собственных упакованных файлов скилла. Данные пользователя и артефакты сессии всегда читаются из рабочей директории пользователя и пишутся в неё. Никогда не получать и не записывать данные клиента через `retrieve_skill`.

### Безопасность

- API-метод публичен, пока не требует сессии. Локальный сервер не помечает метод, оставленный публичным.
- Хранить API-ключи и credentials в Block `Secret`, никогда — в исходниках, закоммиченных `.env`-файлах или plain environment variables.
- Не добавлять IAM-политики `*` и не открывать бакеты публично: каждый Block даёт least-privilege доступ к своим ресурсам.
- Никогда не печатать и не логировать credentials, токены или секреты. `Logger` не редактирует (не скрывает) их.
- Деплоить с short-lived credentials, scoped под приложение, а не от администратора или с long-lived access keys.
- Перед первым production deploy пройти `references/security.md`.

### Troubleshooting

| Сообщение или симптом | Что делать |
|---|---|
| `Error: Unknown template` | Использовать имя из `--help` |
| Скаффолдер печатает `Proceed? (y/N)` или выходит, ничего не изменив | В существующем проекте передать `--yes` после шаблона |
| `not inside an AWS CDK Blocks app` | Запустить задачу из папки, где лежат `package.json` и `cdk-blocks/` |
| `AWS credentials could not be verified` или `CDK is not bootstrapped` | `references/deploying.md` |

## Ссылки на документацию AWS

- AWS Blocks — What is Blocks: https://docs.aws.amazon.com/blocks/latest/devguide/what-is-blocks.html
- Репозиторий CDK Blocks на GitHub: https://github.com/aws/cdk-blocks (упомянут в `references/migrating-from-aws-blocks.md`: `docs/guides/upgrading-older-apps.md` в этом репозитории).

## Связи с другими скиллами

- **aws-cdk** — CDK Blocks — фреймворк поверх AWS CDK; бэкенд приложения — папка `cdk-blocks/`, деплой — CloudFormation-стеки в собственном аккаунте; существующее CDK-приложение встраивает Blocks через `BlocksBackend`/`BlocksStack`.
- **aws-cloudformation** — деплой Blocks идёт CloudFormation-стеками; при миграции со старых имён нельзя менять `stackId` и id/scope каждого Block — иначе следующий deploy создаст второй стек или заменит ресурс с потерей данных.
- **launch-with-aws** — миграция vibe-coded приложений выдаёт AWS Blocks инфраструктурный код (`aws-blocks/`), который затем разворачивается по правилам этого скилла.
- **aws-deployment** — деплой Amplify Gen 2 проектов идёт через Amplify, а не через команды этого скилла (см. `references/existing-project.md`).

## Файлы скилла

- `.aws-skill-metadata` — служебный файл версии скилла (`{"version": "v1"}`).
- `SKILL.md` (131 строка) — основной файл: overview, guardrail MCP/local, маршрутизация «с чего начать», создание приложения, работа в существующем приложении, deploy, безопасность, troubleshooting.
- `references/custom-block.md` (63 строки) — авторство собственного Block: скаффолдинг `create-block`, заполнение скелета, использование в приложении.
- `references/deploying.md` (71 строка) — деплой приложения CDK Blocks: проверки перед первым deploy, sandbox, остановка deploy, production, удаление развёрнутого.
- `references/existing-cdk-app.md` (130 строк) — добавление CDK Blocks в существующее CDK-приложение через `BlocksBackend`/`BlocksStack`; доступ к ресурсам команды из бэкенда; ошибки.
- `references/existing-project.md` (87 строк) — добавление CDK Blocks в существующий проект (веб/API, Amplify Gen 2).
- `references/migrating-from-aws-blocks.md` (100 строк) — перенос со старых имён AWS Blocks на новые имена CDK Blocks: что никогда не менять (`stackId`, id/scope Blocks, URL `/aws-blocks/`, локальные папки `.bb-data/`, `.blocks-sandbox/`), шаги, ошибки.
- `references/native-clients.md` (111 строк) — нативные клиенты Swift, Kotlin, Dart: API spec бэкенда, генерация клиентов, sign-in.
- `references/security.md` (26 строк) — чеклист перед production deploy: sign-in на каждом методе, секреты в Block `Secret`, валидация входных данных, origins.
