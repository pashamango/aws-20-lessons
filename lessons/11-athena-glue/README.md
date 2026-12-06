# Занятие 11. Athena + Glue: SQL по файлам

Дата: 05.12.2026 (~23:44–23:45 PT). Аккаунт: 719388800987,
регион us-east-2, CLI-профиль `hack-temple`.

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205` —
  данные кладутся в префикс `athena/`, результаты — в `athena-results/`),
  04 (бюджет) и 05 (CLI/профиль). Данные — `lesson-calls.csv` рядом.

⚠️ **Имя бакета:** везде ниже `hack-temple-lesson2-s3-20261205` — бакет исходного прогона; подставляйте имя своего бакета из занятия 02 (правило — в [INDEX.md](INDEX.md)).

## Что изучали

Запросы SQL прямо по данным в S3, каталог Glue. Аналитика без
поднятия базы данных: файл лежит в бакете, схема описана один раз
в Glue Data Catalog, дальше — обычный SQL (Athena engine v3,
Presto/Trino-диалект).

## Что сделано

1. **Данные** — `lesson-calls.csv` (рядом, sha256
   `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa`,
   517 байт, заголовок + 20 строк): синтетический лог вызовов
   занятий 1–10, колонки `date, lesson, service, duration_ms`.
   Никаких PII — только номера занятий, имена сервисов и
   длительности в мс. Загружен в существующий бакет занятия 2:
   `s3://hack-temple-lesson2-s3-20261205/athena/lesson-calls.csv`.
2. **База Glue `lesson11`** — создана прямым вызовом
   `glue create-database` (описание: «Lesson 11 Athena + Glue:
   lesson call log», создана 2026-12-05T23:44:19-08:00,
   CatalogId 719388800987).
3. **Таблица `lesson11.lesson_calls`** — создана DDL через
   Athena (`CREATE EXTERNAL TABLE`, engine v3):
   колонки `date string, lesson int, service string,
   duration_ms int`; `OpenCSVSerde` (separator `,`,
   quote `"`, escape `\`); `STORED AS TEXTFILE`;
   location `s3://hack-temple-lesson2-s3-20261205/athena/`;
   `skip.header.line.count = 1`. Проверено `glue get-table`:
   `EXTERNAL_TABLE`, SerDe-параметры в каталоге ровно
   задуманные, `CreatedBy: arn:aws:iam::719388800987:root`.
   Workgroup — штатный `primary`, отдельного не создавали;
   location результатов передавался в каждом запросе:
   `s3://hack-temple-lesson2-s3-20261205/athena-results/`.
4. **Три SQL-запроса** — все `SUCCEEDED` (квитанции дословно
   в `report-full.md` §4; тексты запросов — ниже, в «Ключевых
   командах»):
   - COUNT: всего строк 20, занятий 10, сервисов 10.
   - GROUP BY service: по 2 вызова на каждый из 10 сервисов;
     среднее время: ec2 3150 мс, stepfunctions 500,
     cloudwatch 415, apigateway 400, lambda 297.5,
     dynamodb 250, s3 195, sqs 182.5, cli 140, iam 107.5.
   - Топ-10 по длительности: 3400, 2900 (ec2), 520, 480
     (stepfunctions), 450 (cloudwatch), 410, 390 (apigateway),
     380 (cloudwatch), 320, 275 (lambda).
   Каждый запрос отсканировал ровно 517 байт — весь файл;
   CSV не режется по колонкам, это цена формата (см. «Долги»).
   **Всего выполнений в занятии — 4: DDL (§3 выше) + 3 SQL-запроса.**

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
DDL таблицы — SQL, выполняется через Athena (workgroup `primary`,
результаты — `s3://hack-temple-lesson2-s3-20261205/athena-results/`).
Дословной команды `aws athena start-query-execution` для DDL в
report-full.md нет (там только QID `9ccec2df-49ed-4371-95a3-00d6d4bf419d`
и опрос статуса) — команда запуска ниже собрана из зафиксированных
параметров, а SQL — дословно из report-full.md §3. Команды запуска
проверены живым повторным прогоном 06.12.2026 (см. «Живой повторный
прогон (06.12.2026)» ниже).

```bash
aws s3 cp lessons/11-athena-glue/lesson-calls.csv s3://hack-temple-lesson2-s3-20261205/athena/lesson-calls.csv --profile hack-temple --region us-east-2
aws glue create-database --database-input '{"Name":"lesson11","Description":"Lesson 11 Athena + Glue: lesson call log"}' --profile hack-temple --region us-east-2
aws glue get-table --database-name lesson11 --name lesson_calls --profile hack-temple --region us-east-2
aws s3 cp s3://hack-temple-lesson2-s3-20261205/athena-results/<QID>.csv - --profile hack-temple --region us-east-2
```

Помета редактора: `<QID>` — плейсхолдер. Свой QID
читатель берёт из вывода своего `start-query-execution`
(поле `QueryExecutionId`); файл результата лежит в
`athena-results/<QID>.csv`. В исходном прогоне здесь стоял
QID запроса Q4 `670daa51-5235-4aa3-9232-287b05093fa4` — у
постороннего читателя такого файла нет, поэтому дословный
QID из команды убран (как историческая квитанция он
остался в report-full.md §4 и в подписях запросов ниже).

```sql
CREATE EXTERNAL TABLE IF NOT EXISTS lesson11.lesson_calls (
  date string, lesson int, service string, duration_ms int
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
  'separatorChar' = ',', 'quoteChar' = '"', 'escapeChar' = '\\'
)
STORED AS TEXTFILE
LOCATION 's3://hack-temple-lesson2-s3-20261205/athena/'
TBLPROPERTIES ('skip.header.line.count'='1')
```

### Команда запуска DDL (`start-query-execution`)

Дословной строки запуска в report-full.md нет — команда собрана
из зафиксированных параметров: workgroup `primary` (по умолчанию),
результаты — `s3://hack-temple-lesson2-s3-20261205/athena-results/`,
SQL — дословно из report-full.md §3 (проверено: строка `--query-string`
передаёт SQL побайтово). Ожидаемый QID —
`9ccec2df-49ed-4371-95a3-00d6d4bf419d`. Экранирование: двойные кавычки
внутри SQL — `\"`, обратные слэши в `'escapeChar'` — `\\\\`
в команде, что даёт `\\` в SQL.
**Живой повторный прогон 06.12.2026:** эта команда выполнена дословно —
QID `8368e3e5-4c00-4702-9bb8-c55ab157e2d1`, `SUCCEEDED`, ScannedBytes 0,
EngineMs 2154. CSV-файла результата нет — для DDL Athena файл не создаёт.

```bash
aws athena start-query-execution --query-string "CREATE EXTERNAL TABLE IF NOT EXISTS lesson11.lesson_calls ( date string, lesson int, service string, duration_ms int ) ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde' WITH SERDEPROPERTIES ( 'separatorChar' = ',', 'quoteChar' = '\"', 'escapeChar' = '\\\\' ) STORED AS TEXTFILE LOCATION 's3://hack-temple-lesson2-s3-20261205/athena/' TBLPROPERTIES ('skip.header.line.count'='1')" --result-configuration OutputLocation=s3://hack-temple-lesson2-s3-20261205/athena-results/ --profile hack-temple --region us-east-2
```

### Три SQL-запроса (Q2–Q4): тексты и команды запуска

Дословной команды `aws athena start-query-execution` в
report-full.md нет (там только QID и опрос статуса), поэтому
команды ниже собраны из зафиксированных параметров: workgroup
`primary` (по умолчанию), результаты —
`s3://hack-temple-lesson2-s3-20261205/athena-results/`
(зафиксировано в report-full.md §3). А вот тексты самих запросов —
**дословно, сверены чтением из Athena** 06.12.2026
(`get-query-execution` по QID из отчёта): Q2 —
`b5799d15-2981-4410-95a9-fc82b2431b78`, Q3 —
`70a350c0-e316-45b1-a44e-f8f666f1892f`, Q4 —
`670daa51-5235-4aa3-9232-287b05093fa4`. Всего выполнений в занятии —
4: DDL выше + 3 SQL-запроса.
**Живой повторный прогон 06.12.2026:** команды выполнены дословно —
Q2 `699cf89a-86a2-4440-9d9f-4073d52d7d12`, Q3 `aeaeaf4c-bf7b-4647-97db-f70b2b91146b`,
Q4 `c002c9cc-8098-4014-907b-0bfd8a899da2`, все `SUCCEEDED`. Результаты —
в разделе «Живой повторный прогон (06.12.2026)» ниже.
Сами QID выше — из исходного прогона; у читателя будут свои.

```bash
aws athena start-query-execution --query-string "SELECT COUNT(*) AS total, COUNT(DISTINCT lesson) AS lessons, COUNT(DISTINCT service) AS services FROM lesson11.lesson_calls" --result-configuration OutputLocation=s3://hack-temple-lesson2-s3-20261205/athena-results/ --profile hack-temple --region us-east-2
aws athena start-query-execution --query-string "SELECT service, COUNT(*) AS calls, AVG(duration_ms) AS avg_ms, MAX(duration_ms) AS max_ms FROM lesson11.lesson_calls GROUP BY service ORDER BY calls DESC" --result-configuration OutputLocation=s3://hack-temple-lesson2-s3-20261205/athena-results/ --profile hack-temple --region us-east-2
aws athena start-query-execution --query-string "SELECT date, lesson, service, duration_ms FROM lesson11.lesson_calls ORDER BY duration_ms DESC LIMIT 10" --result-configuration OutputLocation=s3://hack-temple-lesson2-s3-20261205/athena-results/ --profile hack-temple --region us-east-2
```

Тот же текст запросов — построчно (как хранится в Athena):

```sql
-- Q2 — COUNT (QID b5799d15-2981-4410-95a9-fc82b2431b78)
SELECT COUNT(*) AS total, COUNT(DISTINCT lesson) AS lessons, COUNT(DISTINCT service) AS services FROM lesson11.lesson_calls

-- Q3 — GROUP BY service (QID 70a350c0-e316-45b1-a44e-f8f666f1892f)
SELECT service, COUNT(*) AS calls, AVG(duration_ms) AS avg_ms, MAX(duration_ms) AS max_ms FROM lesson11.lesson_calls GROUP BY service ORDER BY calls DESC

-- Q4 — топ-10 по длительности (QID 670daa51-5235-4aa3-9232-287b05093fa4)
SELECT date, lesson, service, duration_ms FROM lesson11.lesson_calls ORDER BY duration_ms DESC LIMIT 10
```

Полный протокол команд и выводов (включая QID и результаты
трёх SQL-запросов) — в [report-full.md](report-full.md).

## Живой повторный прогон (06.12.2026)

Повторный прогон выполнен 06.12.2026 ~15:20 PT координатором в том же
аккаунте (719388800987, регион us-east-2, профиль `hack-temple`).
Команды — дословно собранные строки `start-query-execution` из
раздела «Ключевые команды» выше. Все четыре запроса — `SUCCEEDED`,
результаты совпали с исходным прогоном 05.12 дословно.

| Запрос | QID | Состояние | ScannedBytes | EngineMs |
|---|---|---|---|---|
| DDL CREATE TABLE | 8368e3e5-4c00-4702-9bb8-c55ab157e2d1 | SUCCEEDED | 0 | 2154 |
| Q2 COUNT | 699cf89a-86a2-4440-9d9f-4073d52d7d12 | SUCCEEDED | 517 | 459 |
| Q3 GROUP BY | aeaeaf4c-bf7b-4647-97db-f70b2b91146b | SUCCEEDED | 517 | 800 |
| Q4 TOP-10 | c002c9cc-8098-4014-907b-0bfd8a899da2 | SUCCEEDED | 517 | 368 |

Результаты:

- **DDL** — строк результата нет; CSV-файла результата нет (для DDL
  Athena файл не создаёт).
- **Q2 COUNT** — total 20, lessons 10, services 10. CSV:
  `"total","lessons","services"` / `"20","10","10"`.
- **Q3 GROUP BY** (service, calls, avg_ms, max_ms) — по 2 вызова на
  каждый сервис: lambda 297.5/320, s3 195.0/210, ec2 3150.0/3400,
  cli 140.0/150, cloudwatch 415.0/450, sqs 182.5/190, dynamodb 250.0/260,
  stepfunctions 500.0/520, iam 107.5/120, apigateway 400.0/410.
- **Q4 TOP-10** (duration_ms по убыванию): 3400, 2900 (ec2), 520,
  480 (stepfunctions), 450 (cloudwatch), 410, 390 (apigateway),
  380 (cloudwatch), 320, 275 (lambda).

Цена повторного прогона: 3 SQL-запроса × 10 МБ минимум × $5/ТБ
≈ $0.00015; DDL — $0. Итого ≈ $0.00015.

## Проверка hello-world

Топ-10 строк одним запросом — сделано (Q4, 10 строк +
заголовок, порядок строго по убыванию `duration_ms`,
сверен с исходным CSV построчно). Результаты запросов
лежат в S3 как файлы (`athena-results/<qid>.csv` +
`.metadata`), перечитаны из бакета и совпали с выводом
`get-query-results`.

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех запросов).

**Честная поправка к плану:** в плане занятие помечено
«$0 (первые запросы в пределах Free Tier)», но у Athena
нет бесплатного тира для SQL-запросов — это проверено по
странице Athena Pricing: $5 за ТБ сканирования, минимум
10 МБ на запрос, DDL бесплатно. Наш счёт: DDL — $0;
3 SQL-запроса × 517 байт сканирования, но с округлением до
минимума 10 МБ — 3 × 10 МБ × $5/ТБ ≈ $0.00015, то есть
$0.00 до цента. Всего выполнений — 4 (1 DDL + 3 SQL). Glue Data Catalog — первый миллион
объектов/запросов в месяц бесплатно, наших — единица.
S3 — 517 байт данных + ~1.5 КБ результатов внутри
5 ГБ Free Tier. Итог по факту: ActualSpend 0.0.
Повторный прогон 06.12.2026 — ещё ≈ $0.00015 (3 SQL-запроса
× 10 МБ минимум × $5/ТБ; DDL — $0).
Вывод для продукта: Athena дёшева, пока файлы маленькие;
на гигабайтах CSV цена растёт линейно — отсюда Parquet
и партиции (см. «Долги»).

## Живой hello-world

База `lesson11`, таблица `lesson_calls`, данные
`athena/lesson-calls.csv` и результаты
`athena-results/` **ОСТАВЛЕНЫ** (как state machine
занятия 10, очереди занятия 9, таблица занятия 8,
API занятия 7 и функция занятия 6). Отдельного
workgroup не создавали — запросы шли через `primary`
с явным location результатов.

## Сравнение со скиллом Agent Toolkit

Отдельного сервисного скилла `aws-athena` / `aws-glue` /
`amazon-athena` в каталоге **НЕТ** (проверено списком
`skills-src/`: 28 скиллов, совпадений по `athena|glue`
в именах — ноль). Тот же паттерн, что в занятиях 8
(ссылка на несуществующий `amazon-dynamodb`), 9 и 10.

Что есть вместо него (проверено grep по каталогу):

- Маршрутизатор `aws-database` (SKILL.md + `references/
  select.md`, `handoff.md`) — про выбор баз данных
  (Aurora, DynamoDB, RDS…). Athena и Glue в его реестре
  сервисов и в таблицах выбора **отсутствуют**: это
  маршрутизатор по базам, а Athena — не база, а движок
  запросов по файлам. Роутинг «SQL по файлам» в нём
  не предусмотрен — честный пробел каталога.
- `aws-storage` SKILL.md прямо **исключает** Athena и
  Glue из своей зоны: «Not applicable for SQL query
  engines (Athena, Spark, Redshift, EMR), ETL (Glue)…».
  Единственная ссылка — внешний скилл
  `migrating-hive-tables-to-s3-tables` (GitHub, в
  каталоге его нет).
- `aws-billing-and-cost-management/references/cur-athena.md`
  — использует Athena как движок запросов к CUR и даёт
  единственный практический совет каталога по Athena:
  **«Always use PARQUET — 10-100x cheaper Athena queries
  than CSV»**. Мы ему не последовали: hello-world по
  плану — именно CSV. На 517 байтах разница нулевая,
  но для продукта это первое правило экономии.
- `aws-investigation/references/data-investigation.md`
  упоминает Glue/Athena лишь как источники данных для
  расследований, без процедур.

Итог: сравнение — с прайсом Athena и с правилом
Parquet из `cur-athena.md`, а не с сервисным скиллом:
его нет. Совпало с практикой: DDL бесплатно; каждый
запрос сканирует весь CSV-файл целиком (517 байт —
файл, а не колонки); результаты — CSV в S3 по
`<qid>.csv`. Расхождение с планом — метка «Free Tier»
(см. «Цена»): бесплатного тира у запросов Athena нет,
$0.00 — следствие минимума 10 МБ и килобайтных данных.

## Долги

- Формат данных — CSV, а не Parquet: каждый запрос
  сканирует файл целиком; на реальных объёмах это
  в 10–100 раз дороже (правило `cur-athena.md`).
- Нет партиций (например, по `date`): Athena читает
  все файлы префикса при каждом запросе.
- Нет отдельного workgroup с лимитом байт на запрос —
  защита от случайного дорогого запроса отсутствует
  (прайс советует workgroup-лимиты).
- Нет Glue Crawler — схема задана руками через DDL;
  автоопределение схемы по новым файлам не упражнялось.
- Негативный контроль прав не делался (запросы шли
  от root; least-privilege роль для Athena — отдельно).

## Идея продукта (в бэклог)

**«Аналитика для малого бизнеса "принеси файлы —
получи отчёт"»** — клиент присылает CSV/Excel-выгрузки
(продажи, склад, звонки), мы кладём их в S3, описываем
схему в Glue один раз и отдаём отчёт SQL-запросами:
топ-10, группировки, средние. Без базы данных, без
серверов; цена клиенту — центы за сканирование
(Parquet + партиции по датам). Ядро уже живое: файл →
каталог → три запроса с квитанциями. Дальше — Parquet,
партиции, workgroup-лимиты и шаблон отчёта.

## Исполнитель

Прямой CLI. **Отклонение от плана:** по плану исполнитель —
Codex, но Codex недоступен: модель недоступна для ChatGPT-аккаунта; про agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md). Бинарь `codex` в этом занятии не запускался.
