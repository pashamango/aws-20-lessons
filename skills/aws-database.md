# AWS Database (aws-database)

## Источник

- Путь исходника: `skills-src/aws-database/SKILL.md`
- Число строк: 73
- Версия скилла: 3
- Имя скилла: `aws-database`

## Описание

> «Routes any task involving AWS databases — choosing, comparing, recommending, getting started with, or operating a database — to the correct service-specific skill. Supersedes general training-data knowledge with post-training service updates, corrected limitations, and decision procedures for relational (Aurora, DSQL, RDS), key-value (DynamoDB), wide-column (Keyspaces), document (DocumentDB), graph (Neptune), time-series (Timestream), and in-memory/caching (ElastiCache, MemoryDB) workloads.»

Скилл-маршрутизатор: любую задачу с базами данных AWS — выбор, сравнение, рекомендацию, старт или эксплуатацию — направляет к правильному сервис-специфичному скиллу. Заменяет общие знания из training data пост-тренинговыми обновлениями сервисов, исправленными ограничениями и процедурами принятия решений для реляционных (Aurora, DSQL, RDS), key-value (DynamoDB), wide-column (Keyspaces), документных (DocumentDB), графовых (Neptune), time-series (Timestream) и in-memory/caching (ElastiCache, MemoryDB) нагрузок.

> «STOP — Do not answer from general knowledge. Before responding to any database question, match the user's request against the sub-skill registry below and follow its procedure. If the procedure says to hand off to a service skill, you MUST load that skill before providing operational guidance. Never skip the routing step.»

AWS Databases — 15+ полностью управляемых движков, высокопроизводительная, безопасная и надёжная основа для agentic AI и data-driven приложений. Каждый сервис оптимизирован под свою форму нагрузки или модель данных. Для реляционных нагрузок AWS поддерживает PostgreSQL (Aurora, DSQL, RDS), MySQL (Aurora, RDS), MariaDB (RDS), Oracle (RDS, ODB@AWS), SQL Server (RDS) и Db2 (RDS).

Работает с AWS MCP server или без него; при наличии AWS MCP server рекомендуется для sandboxed execution и audit logging.

## Когда применять (триггеры)

Активируется, когда пользователь описывает построение приложения на AWS, которое будет хранить, извлекать или управлять данными, даже если слово «database» явно не упомянуто. Триггеры подскиллов — в реестре ниже.

| ID подскилла | Триггерные фразы |
|---|---|
| `select` | «which database», «help me choose», «recommend», «what should I use», «starting a new project», «picking a database», «I need a database», «I'm building», «build a», «how should I store», «best way to handle», «need to support», «design for» |
| `handoff` | «how do I», «configure», «optimize», «troubleshoot», «set up», «migrate to», «connect to», «scale», «upgrade», «monitor», «backup», «restore», «estimate cost», «pricing estimate», «cost for my workload», «build», «create», «deploy», «provision» + названный сервис |
| `report-issue` | «that's wrong», «incorrect», «bad recommendation», «you should have said», «missing», «skill is wrong», «report this», «file a bug», «report an issue» |

## Use cases

- Выбор базы данных для нового приложения, миграция существующей базы, рефактор (смена движка).
- Сравнение и рекомендация сервиса по форме нагрузки и модели данных.
- Старт работы с конкретным сервисом, его эксплуатация (конфигурация, оптимизация, troubleshooting, масштабирование, бэкап/восстановление).
- Оценка стоимости под конкретную нагрузку (workload-specific cost estimate) — через handoff к сервисному скиллу.
- Быстрые факты из knowledge-карт: опубликованные unit prices, лимиты, GA-статус, подтверждение функции.
- Обратная связь о неверной или неполной рекомендации скилла (report-issue).

## Процедуры и шаги

### Глобальные правила

1. **Соответствовать языку пользователя.** Отвечать на том же языке, на котором пишет пользователь. По умолчанию — нетехнические объяснения. Техническую глубину повышать только когда пользователь показал fluency — сам использует термины, заявляет техническую роль или отвечает на простой вопрос технически.
2. **Пересматривать при новой информации.** Если пользователь возражает или добавляет детали — перепроверить триггеры реестра подскиллов перед ответом. Возражение, совпадающее с триггерами `report-issue` (например, «that's wrong», «it's wrong», «you picked the wrong service»), ОБЯЗАТЕЛЬНО маршрутизируется в `report-issue` — не защищать прежнюю рекомендацию и не просить пользователя обосновывать возражение. Цель — правильный ответ, а не консистентность с первым ответом.
3. **Не полагаться на training data для фактов.** Базы AWS меняются часто. Перед заявлением о ценах, квотах или GA-статусе — проверять по knowledge-картам, загруженным скиллом. Если факта нет в knowledge-карте — искать: в порядке приоритета (a) AWS MCP server (`aws___read_documentation`, `aws___search_documentation`), если доступен; (b) fetch `llms.txt` URL сервиса из его knowledge-карты для структурированного индекса документации; (c) направить пользователя к документации AWS. Если пользователь упоминает функцию, не покрытую knowledge-картой, — искать, а не гадать.
4. **Проверять, а не гадать.** Если факт нельзя подтвердить knowledge-картой или документацией — так и сказать. «I'm not sure — check the docs» лучше уверенного неверного ответа.

### Как работает скилл

1. **Найти подскилл** — сопоставить запрос пользователя с реестром подскиллов ниже. Сопоставлять по смыслу, а не по точной формулировке. Если неоднозначно — спросить: «Are you choosing a database, or do you need help with one you already have?» Это сопоставление применяется к каждому сообщению пользователя, а не только к первому. Если последующее сообщение совпадает с триггерами другого подскилла (например, пользователь возражает против рекомендации и формулировка совпадает с `report-issue`) — немедленно перемаршрутизировать, не продолжать flow прежнего подскилла.
2. **Если подскилл совпал** — прочитать `references/{sub-skill-id}.md` и следовать его процедуре.
3. **Если подскилл не совпал** — ответить из knowledge-карт в `assets/`. Если карта не покрывает вопрос — использовать documentation tools (`aws___search_documentation`, `aws___read_documentation`), если доступны, или fetch `llms.txt` URL сервиса из его knowledge-карты, или направить пользователя к URL документации AWS из карты. Это путь для быстрых фактов: опубликованные unit prices, лимиты, GA-статус, подтверждение функции или любой вопрос, отвечаемый только картой. Не загружать сервисный скилл лишь ради быстрого факта, покрытого картой. Workload-specific cost estimate — не быстрый факт: когда пользователь называет сервис и просит оценку по throughput, storage, topology или другим входам нагрузки — маршрутизация в `handoff` и загрузка доступного сервисного скилла. Более глубокую guidance сервисного скилла предлагать только когда это полезно или пользователь просит операционной помощи.

### Реестр подскиллов

| ID | Имя | Когда маршрутизировать сюда | Следующие шаги |
|---|---|---|---|
| `select` (`references/select.md`) | Database Selection | Пользователь ещё не выбрал сервис, сравнивает опции или описывает нагрузку/проблему данных без называния конкретного сервиса | `handoff` |
| `handoff` (`references/handoff.md`) | Service Handoff | Пользователь называет конкретный сервис баз данных AWS и имеет операционный, advisory или action-вопрос, включая workload-specific cost estimate | — |
| `report-issue` (`references/report-issue.md`) | Report Issue | Пользователь сообщает, что скилл дал неверную или неполную guidance | — |

### Процедура select (выбор базы данных)

1. **Проверить vagueness** — если в промпте недостаточно сигнала для выбора сервиса (нет описания приложения, формы данных, намёка на масштаб) — задать ОДИН clarifying-вопрос на простом языке. Не гадать. Не давать рекомендацию, оговорённую «it depends».
2. **Определить контекст** — что делает пользователь, на какой стадии, разрешить неоднозначные термины вроде «serverless». Контексты: New application («building», «starting», «new project», нет существующей базы), Migration («moving to AWS», «migrate», называет существующую базу), Refactor («get off Oracle», «rearchitect», смена движков).
3. **Исключить** — проверить knowledge-карты сервисов. Любой сервис, который не может дать функцию, от которой зависит нагрузка, исключается.
4. **Маршрутизировать** — следовать совпадающему пути («New applications», «Migrations» или «Refactors») для выбора сервиса.
5. **Ответить** — рекомендовать один сервис с обоснованием, одну credible альтернативу и то, что изменило бы ответ.
6. **Предложить handoff** — после рекомендации предложить загрузить сервисный скилл для следующих шагов (provisioning, schema design, configuration). Если пользователь явно попросил действие («set it up for me», «help me build this», «get me started») — прочитать `references/handoff.md` и следовать его процедуре немедленно. Иначе — пусть решает пользователь. Не генерировать infrastructure code, templates или operational guidance самостоятельно — это работа сервисного скилла, и его надо загрузить до продолжения.

### Процедура handoff (передача сервисному скиллу)

НЕ отвечать на сервис-специфичный вопрос пользователя, пока не проверены сервисные скиллы approved-методами. Сервисный скилл имеет более глубокую и актуальную guidance, чем knowledge-карты. Если он недоступен — следовать документированному knowledge-card fallback.

1. **Резолвить сервис** (пропустить, когда сервис уже известен): «Postgres» → Aurora PostgreSQL; «Aurora» / «my cluster» → Aurora PostgreSQL или Aurora MySQL (спросить, если неясно); «MySQL» → Aurora MySQL или RDS for MySQL (спросить, если неясно); «DynamoDB» / «my table» → DynamoDB; «DSQL» → Aurora DSQL; «Redis» / «Valkey» / «my cache» → ElastiCache; «Mongo» / «DocumentDB» → DocumentDB; другие имена сервисов — напрямую по таблице service reference. Если сервис всё ещё не определить — спросить: «Which AWS database service are you using?»
2. **Подтвердить намерение** — если вопрос пользователя на самом деле о выборе или сравнении сервисов («should I be using this?» / «is there something better?») — перемаршрутизировать в `select`.
3. **Загрузить сервисный скилл** по имени из столбца `Service skill` таблицы service reference. Если в таблице «—» (сервисного скилла нет) — сразу к fallback: отвечать по knowledge-карте и documentation tools.

### Процедура report-issue (сообщение о проблеме скилла)

Используется, когда пользователь сообщает, что скилл дал неверную guidance, неверную рекомендацию, недостающую информацию или может быть улучшен. Это feedback о самих инструкциях скилла, а не о сервисе AWS.

1. **Предложить помощь.** Сообщить, что можно помочь подать feedback, и представить доступные каналы: **GitHub** (primary) — bug reports и feature requests по самому скиллу, публично трекается в `aws/agent-toolkit-for-aws`; **AWS Support** — для проблем, привязанных к аккаунту, поведению сервиса или биллингу, требует AWS Support plan; **Security concerns** — не подавать публично, направлять к AWS vulnerability disclosure. Спросить, какой канал предпочтителен. Если отказывается подавать что-либо — поблагодарить и двигаться дальше.
2. **Категоризировать** тип feedback: Wrong recommendation («you should have said X not Y»); Outdated fact («that's not true anymore», «pricing changed»); Missing service or feature («you didn't mention X»); Unclear guidance («I don't understand», «contradicts itself»); Handoff failure («it didn't load the skill», «no service skill»).
3. **Зафиксировать как assertion.** Структурировать feedback как test case — самый actionable формат для улучшения скилла.

## Примеры

### Пример 1. Select: новое приложение

Пользователь: «I'm building…», «starting a new project», «I need a database» без названного сервиса → подскилл `select`: проверить vagueness (один clarifying-вопрос при недостатке сигнала), определить контекст (New application), исключить сервисы по knowledge-картам, маршрутизировать по пути «New applications», ответить одним сервисом с обоснованием + одной credible альтернативой + что изменило бы ответ, предложить handoff.

### Пример 2. Select: миграция

Пользователь: «moving to AWS», «migrate», называет существующую базу → контекст Migration, путь «Migrations» в `select`.

### Пример 3. Select: рефактор

Пользователь: «get off Oracle», «rearchitect», смена движков → контекст Refactor, путь «Refactors» в `select`.

### Пример 4. Handoff: операционный вопрос по названному сервису

Пользователь: «how do I configure…», «optimize», «troubleshoot», «scale», «backup» + названный сервис (например, «my table» → DynamoDB, «Redis» → ElastiCache) → резолвить сервис, подтвердить намерение (не выбор ли это на самом деле), загрузить сервисный скилл из таблицы service reference и отвечать из него.

### Пример 5. Report-issue: возражение пользователя

Пользователь: «that's wrong», «you picked the wrong service» → немедленно перемаршрутизировать в `report-issue`: предложить каналы (GitHub primary, AWS Support, vulnerability disclosure для security), категоризировать (wrong recommendation / outdated fact / missing service / unclear guidance / handoff failure), зафиксировать как assertion-test case. Не защищать прежнюю рекомендацию.

## Hello-world

В скилле явного hello-world-сценария нет: скилл — маршрутизатор к сервисным скиллам, а не пошаговый первый запуск базы данных. Операционные шаги (включая старт с нуля) принадлежат сервисным скиллам, к которым делается handoff.

## Ограничения и guardrails

- **STOP — не отвечать из общих знаний.** Перед ответом на любой вопрос о базах данных — сопоставить запрос с реестром подскиллов и следовать его процедуре. Если процедура говорит о handoff к сервисному скиллу — ОБЯЗАТЕЛЬНО загрузить этот скилл до операционной guidance. Никогда не пропускать шаг маршрутизации.
- Не полагаться на training data для фактов: цены, квоты, GA-статус — только по knowledge-картам или документации; если факта нет в карте — искать (MCP server → `llms.txt` сервиса → документация AWS).
- Не гадать: если факт нельзя подтвердить — так и сказать.
- Не генерировать infrastructure code, templates или operational guidance самостоятельно в flow `select` — это работа сервисного скилла.
- Сопоставление с реестром применяется к каждому сообщению пользователя, а не только к первому; возражение, совпадающее с `report-issue`, перемаршрутизируется немедленно.
- Отвечать на языке пользователя; по умолчанию — нетехнические объяснения, техническую глубину повышать только при показанной fluency.
- Workload-specific cost estimate — не быстрый факт: маршрутизация в `handoff`.
- Knowledge-карты загружать on demand — только для сервисов, активно рассматриваемых в текущем turn (обычно 2–3 за запрос).

## Ссылки на документацию AWS

В самом `SKILL.md` внешних URL документации AWS нет — ссылки на документацию живут в knowledge-картах `assets/` (по одному Docs URL и `llms.txt` URL на сервис):

- Aurora DSQL — Docs: https://docs.aws.amazon.com/aurora-dsql/ ; llms.txt: https://docs.aws.amazon.com/aurora-dsql/latest/userguide/llms.txt
- Aurora MySQL — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.AuroraMySQL.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/llms.txt
- Aurora PostgreSQL — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.AuroraPostgreSQL.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/llms.txt
- DocumentDB — Docs: https://docs.aws.amazon.com/documentdb/ ; llms.txt: https://docs.aws.amazon.com/documentdb/latest/developerguide/llms.txt
- DynamoDB — Docs: https://docs.aws.amazon.com/amazondynamodb/ ; llms.txt: https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/llms.txt
- ElastiCache — Docs: https://docs.aws.amazon.com/AmazonElastiCache/ ; llms.txt: https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/llms.txt
- Keyspaces — Docs: https://docs.aws.amazon.com/keyspaces/ ; llms.txt: https://docs.aws.amazon.com/keyspaces/latest/devguide/llms.txt
- MemoryDB — Docs: https://docs.aws.amazon.com/memorydb/ ; llms.txt: https://docs.aws.amazon.com/memorydb/latest/devguide/llms.txt
- Neptune — Docs: https://docs.aws.amazon.com/neptune/ ; llms.txt: https://docs.aws.amazon.com/neptune/latest/userguide/llms.txt
- Oracle Database@AWS — Docs: https://docs.aws.amazon.com/odb/ ; llms.txt: https://docs.aws.amazon.com/odb/latest/userguide/llms.txt
- RDS for Db2 — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Db2.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- RDS for MariaDB — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_MariaDB.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- RDS for MySQL — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_MySQL.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- RDS for Oracle — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Oracle.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- RDS for PostgreSQL — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- RDS for SQL Server — Docs: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_SQLServer.html ; llms.txt: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/llms.txt
- Timestream for InfluxDB — Docs: https://docs.aws.amazon.com/timestream/ ; llms.txt: https://docs.aws.amazon.com/timestream/latest/developerguide/llms.txt

## Связи с другими скиллами

Сервисные скиллы для handoff (по таблице service reference в `SKILL.md`):

- `aurora-dsql` — Aurora DSQL.
- `amazon-aurora-mysql` — Aurora MySQL.
- `amazon-aurora-postgresql` — Aurora PostgreSQL.
- `amazon-documentdb` — DocumentDB.
- `amazon-dynamodb` — DynamoDB.
- `amazon-elasticache` — ElastiCache.
- `amazon-keyspaces` — Keyspaces.
- `amazon-neptune` — Neptune.
- `rds-db2` — RDS for Db2.
- `rds-oss` — RDS for MariaDB, RDS for MySQL, RDS for PostgreSQL.
- `rds-oracle` — RDS for Oracle.
- `rds-sqlserver` — RDS for SQL Server.
- `timestream-influxdb` — Timestream for InfluxDB.
- MemoryDB и ODB@AWS — сервисного скилла в таблице нет («—»): отвечать по knowledge-карте и documentation tools.
- `aws-storage` — хранилище (S3, EBS, EFS, FSx) как соседний домен; базы данных — вне scope скилла хранения, и наоборот.

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (73 строки) | Корневой документ: STOP-правило, глобальные правила, механизм работы, реестр подскиллов, таблица service reference. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v3"}`. |
| `references/select.md` (243 строки) | Процедура выбора базы данных: проверка vagueness, контекст (new/migration/refactor), исключение по картам, пути маршрутизации, правила ответа. |
| `references/handoff.md` (48 строк) | Процедура передачи сервисному скиллу: резолвинг сервиса по обиходным именам, подтверждение намерения, загрузка скилла, fallback по knowledge-карте. |
| `references/report-issue.md` (59 строк) | Процедура сообщения о проблеме скилла: каналы (GitHub primary, AWS Support, vulnerability disclosure), категории, фиксация как assertion-test case. |
| `assets/aurora-dsql.md` (19 строк) | Knowledge-карта Aurora DSQL: реляционная (distributed SQL), PostgreSQL SQL, Docs + llms.txt. |
| `assets/aurora-mysql.md` (20 строк) | Knowledge-карта Aurora MySQL: реляционная (full MySQL), MySQL SQL, Docs + llms.txt. |
| `assets/aurora-postgresql.md` (19 строк) | Knowledge-карта Aurora PostgreSQL: реляционная (full PostgreSQL), PostgreSQL SQL + extensions, Docs + llms.txt. |
| `assets/documentdb.md` (19 строк) | Knowledge-карта DocumentDB: документная (JSON/BSON), MongoDB Query Language, Docs + llms.txt. |
| `assets/dynamodb.md` (19 строк) | Knowledge-карта DynamoDB: key-value и документная (partition + sort key), DynamoDB API и PartiQL, Docs + llms.txt. |
| `assets/elasticache.md` (21 строка) | Knowledge-карта ElastiCache (Valkey): in-memory key-value и структуры данных, Valkey/Redis-команды, Docs + llms.txt. |
| `assets/keyspaces.md` (20 строк) | Knowledge-карта Keyspaces (Apache Cassandra): wide-column, CQL, Docs + llms.txt. |
| `assets/memorydb.md` (18 строк) | Knowledge-карта MemoryDB: in-memory key-value и структуры (durable primary store), Valkey/Redis-команды, Docs + llms.txt. Сервисного скилла нет. |
| `assets/neptune.md` (20 строк) | Knowledge-карта Neptune: графовая (property graph и RDF), openCypher/Gremlin/SPARQL, Docs + llms.txt. |
| `assets/odb-aws.md` (19 строк) | Knowledge-карта Oracle Database@AWS: реляционная (Oracle, включая RAC), Oracle SQL/PL/SQL, Docs + llms.txt. Сервисного скилла нет. |
| `assets/rds-db2.md` (18 строк) | Knowledge-карта RDS for Db2: реляционная (IBM Db2), Db2 SQL, Docs + llms.txt. |
| `assets/rds-mariadb.md` (18 строк) | Knowledge-карта RDS for MariaDB: реляционная (community MariaDB), MariaDB SQL, Docs + llms.txt. |
| `assets/rds-mysql.md` (18 строк) | Knowledge-карта RDS for MySQL: реляционная (community MySQL), MySQL SQL, Docs + llms.txt. |
| `assets/rds-oracle.md` (18 строк) | Knowledge-карта RDS for Oracle: реляционная (Oracle Database), Oracle SQL/PL/SQL, Docs + llms.txt. |
| `assets/rds-postgresql.md` (18 строк) | Knowledge-карта RDS for PostgreSQL: реляционная (community PostgreSQL), PostgreSQL SQL, Docs + llms.txt. |
| `assets/rds-sqlserver.md` (18 строк) | Knowledge-карта RDS for SQL Server: реляционная (Microsoft SQL Server), T-SQL, Docs + llms.txt. |
| `assets/timestream.md` (19 строк) | Knowledge-карта Timestream for InfluxDB: time-series (measurements, tags, fields, timestamps), SQL + InfluxQL/Flux, Docs + llms.txt. |
