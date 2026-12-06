# Занятие 11 — Библиотекарь: спроси файл, не поднимая базу

**Уровень 11. Цена: $0.00. Время: 10 минут.
Награда: живой каталог и три ответа SQL по файлу в S3.**

## Зачем

Двадцать занятий — это уже журнал: кто, когда, сколько
миллисекунд. Поднимать базу данных ради одного журнала —
всё равно что строить библиотеку ради одной полки. Athena —
библиотекарь, который читает файлы прямо с полки S3:
схема описывается один раз в Glue Data Catalog, дальше —
обычный SQL (Athena engine v3, Presto/Trino-диалект).
Ни серверов, ни базы — только файл, каталог и запрос.

## Загадка

Что отвечает на SQL, не имея ни одной таблицы внутри себя?
Ответ — в разделе «Проверка»: ты увидишь его своими глазами,
когда топ-10 сойдётся с файлом построчно.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- ID своего аккаунта. В командах ниже стоит ID исходного прогона
  `719388800987` — замени его на свой везде, где встретишь.
- Регион `us-east-2` (в примерах — он; свой регион допустим,
  но ID и команды даны для `us-east-2`).
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205` —
  данные кладутся в префикс `athena/`, результаты — в
  `athena-results/`), 04 (бюджет) и 05 (CLI/профиль).
  Данные — `lesson-calls.csv` рядом.

⚠️ **Имя бакета:** везде ниже `hack-temple-lesson2-s3-20261205` —
бакет исходного прогона; подставляйте имя своего бакета
из занятия 02 (правило — в [../INDEX.md](../INDEX.md)).

## Шаги

**1.** Загрузи данные в бакет занятия 2. Файл `lesson-calls.csv`
(рядом, sha256
`82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa`,
517 байт, заголовок + 20 строк): синтетический лог вызовов
занятий 1–10, колонки `date, lesson, service, duration_ms`.
Никаких PII — только номера занятий, имена сервисов
и длительности в мс.

```bash
aws s3 cp lessons/11-athena-glue/lesson-calls.csv s3://hack-temple-lesson2-s3-20261205/athena/lesson-calls.csv --profile hack-temple --region us-east-2
```

**2.** Создай базу Glue `lesson11`:

```bash
aws glue create-database --database-input '{"Name":"lesson11","Description":"Lesson 11 Athena + Glue: lesson call log"}' --profile hack-temple --region us-east-2
```

Квитанция: создана 2026-12-05T23:44:19-08:00, CatalogId
719388800987.

**3.** Создай таблицу `lesson11.lesson_calls` — DDL через
Athena (workgroup `primary`, результаты —
`s3://hack-temple-lesson2-s3-20261205/athena-results/`).
Колонки `date string, lesson int, service string,
duration_ms int`; `OpenCSVSerde` (separator `,`,
quote `"`, escape `\`); `STORED AS TEXTFILE`;
location `s3://hack-temple-lesson2-s3-20261205/athena/`;
`skip.header.line.count = 1`.

Дословной команды `aws athena start-query-execution` для DDL
в report-full.md нет (там только QID
`9ccec2df-49ed-4371-95a3-00d6d4bf419d` и опрос статуса) —
команда запуска ниже собрана из зафиксированных параметров,
а SQL — дословно из report-full.md §3. Команда проверена
живым повторным прогоном 06.12.2026 (см. «Живой повторный
прогон (06.12.2026)» ниже): выполнена дословно —
QID `8368e3e5-4c00-4702-9bb8-c55ab157e2d1`, `SUCCEEDED`,
ScannedBytes 0, EngineMs 2154. Экранирование: двойные кавычки
внутри SQL — `\"`, обратные слэши в `'escapeChar'` — `\\\\`
в команде, что даёт `\\` в SQL.

```bash
aws athena start-query-execution --query-string "CREATE EXTERNAL TABLE IF NOT EXISTS lesson11.lesson_calls ( date string, lesson int, service string, duration_ms int ) ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde' WITH SERDEPROPERTIES ( 'separatorChar' = ',', 'quoteChar' = '\"', 'escapeChar' = '\\\\' ) STORED AS TEXTFILE LOCATION 's3://hack-temple-lesson2-s3-20261205/athena/' TBLPROPERTIES ('skip.header.line.count'='1')" --result-configuration OutputLocation=s3://hack-temple-lesson2-s3-20261205/athena-results/ --profile hack-temple --region us-east-2
```

Проверка каталога (`glue get-table --database-name lesson11
--name lesson_calls`): `EXTERNAL_TABLE`, SerDe-параметры
в каталоге ровно задуманные, `CreatedBy:
arn:aws:iam::719388800987:root`. Workgroup — штатный `primary`,
отдельного не создавали; location результатов передавался
в каждом запросе.

**4.** Выполни три SQL-запроса. Дословной команды
`aws athena start-query-execution` в report-full.md нет
(там только QID и опрос статуса), поэтому команды ниже
собраны из зафиксированных параметров: workgroup `primary`
(по умолчанию), результаты —
`s3://hack-temple-lesson2-s3-20261205/athena-results/`
(зафиксировано в report-full.md §3). А вот тексты самих
запросов — **дословно, сверены чтением из Athena**
06.12.2026 (`get-query-execution` по QID из отчёта):
Q2 — `b5799d15-2981-4410-95a9-fc82b2431b78`, Q3 —
`70a350c0-e316-45b1-a44e-f8f666f1892f`, Q4 —
`670daa51-5235-4aa3-9232-287b05093fa4`. Всего выполнений
в занятии — 4: DDL выше + 3 SQL-запроса. Команды проверены
живым повторным прогоном 06.12.2026 — Q2
`699cf89a-86a2-4440-9d9f-4073d52d7d12`, Q3
`aeaeaf4c-bf7b-4647-97db-f70b2b91146b`, Q4
`c002c9cc-8098-4014-907b-0bfd8a899da2`, все `SUCCEEDED`.
Сами QID исходного прогона — из отчёта; у читателя будут свои.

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

**5.** Прочитай результат запроса из S3. `<QID>` — плейсхолдер:
свой QID читатель берёт из вывода своего `start-query-execution`
(поле `QueryExecutionId`); файл результата лежит
в `athena-results/<QID>.csv`. В исходном прогоне здесь стоял
QID запроса Q4 `670daa51-5235-4aa3-9232-287b05093fa4` — у
постороннего читателя такого файла нет, поэтому дословный
QID из команды убран (как историческая квитанция он
остался в report-full.md §4).

```bash
aws s3 cp s3://hack-temple-lesson2-s3-20261205/athena-results/<QID>.csv - --profile hack-temple --region us-east-2
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Живой повторный прогон (06.12.2026)

Повторный прогон выполнен 06.12.2026 ~15:20 PT координатором
в том же аккаунте (719388800987, регион us-east-2, профиль
`hack-temple`). Команды — дословно собранные строки
`start-query-execution` из раздела «Шаги» выше. Все четыре
запроса — `SUCCEEDED`, результаты совпали с исходным
прогоном 05.12 дословно.

| Запрос | QID | Состояние | ScannedBytes | EngineMs |
|---|---|---|---|---|
| DDL CREATE TABLE | 8368e3e5-4c00-4702-9bb8-c55ab157e2d1 | SUCCEEDED | 0 | 2154 |
| Q2 COUNT | 699cf89a-86a2-4440-9d9f-4073d52d7d12 | SUCCEEDED | 517 | 459 |
| Q3 GROUP BY | aeaeaf4c-bf7b-4647-97db-f70b2b91146b | SUCCEEDED | 517 | 800 |
| Q4 TOP-10 | c002c9cc-8098-4014-907b-0bfd8a899da2 | SUCCEEDED | 517 | 368 |

Результаты:

- **DDL** — строк результата нет; CSV-файла результата нет (для DDL
  Athena файл не создаёт — это ожидаемо).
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

## Проверка

Все три SQL-запроса исходного прогона — `SUCCEEDED`
(квитанции дословно в `report-full.md` §4):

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
Топ-10 строк одним запросом — сделано (Q4, 10 строк +
заголовок, порядок строго по убыванию `duration_ms`,
сверен с исходным CSV построчно). Результаты запросов
лежат в S3 как файлы (`athena-results/<qid>.csv` +
`.metadata`), перечитаны из бакета и совпали с выводом
`get-query-results`.

Ответ на загадку: у библиотекаря нет своих таблиц — есть
каталог, который указывает на чужие полки. Athena не хранит
данных вообще: схема живёт в Glue, строки — в S3, а SQL
только читает файл и возвращает ответ.

Цена занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех запросов).

**Честная поправка к плану:** в плане занятие помечено
«$0 (первые запросы в пределах Free Tier)», но у Athena
нет бесплатного тира для SQL-запросов — проверено
по странице Athena Pricing: $5 за ТБ сканирования, минимум
10 МБ на запрос, DDL бесплатно. Счёт занятия: DDL — $0;
3 SQL-запроса × 517 байт сканирования, но с округлением до
минимума 10 МБ — 3 × 10 МБ × $5/ТБ ≈ $0.00015, то есть
$0.00 до цента. Всего выполнений — 4 (1 DDL + 3 SQL).
Glue Data Catalog — первый миллион объектов/запросов
в месяц бесплатно, запросов в занятии — единицы. S3 — 517 байт данных
+ ~1.5 КБ результатов внутри 5 ГБ Free Tier. Итог по факту:
ActualSpend 0.0. Повторный прогон 06.12.2026 — ещё ≈ $0.00015.
Вывод для продукта: Athena дёшева, пока файлы маленькие;
на гигабайтах CSV цена растёт линейно — отсюда Parquet
и партиции (см. «Долги»).

## Награда

Живой артефакт: база Glue `lesson11`, таблица `lesson_calls`,
данные `athena/lesson-calls.csv` и результаты `athena-results/` —
**ОСТАВЛЕНЫ** как живой hello-world (как state machine
занятия 10, очереди занятия 9, таблица занятия 8,
API занятия 7 и функция занятия 6). Отдельного workgroup
не создавали — запросы шли через `primary` с явным
location результатов. Каталог, таблица и ответы на месте —
их можно переспросить в любой момент, не создавая заново.

## Приз за уникальную ошибку: «Free Tier, которого нет»

Попробуй поверить плану на слово: занятие помечено «$0
(первые запросы в пределах Free Tier)». Открой страницу
Athena Pricing — и найди там бесплатный тир для SQL-запросов.
Его нет: $5 за ТБ сканирования, минимум 10 МБ на запрос,
DDL бесплатно. Сохрани эту находку дословно: $0.00 в занятии —
следствие минимума 10 МБ и килобайтных данных, а не Free Tier.
Это артефакт о том, что план — не прайс: метка «бесплатно»
проверяется только чтением прайса, а не верой в план.
На гигабайтах CSV счёт был бы линейным: 1 ГБ CSV ≈ $0.005
за запрос, 1 ТБ ≈ $5.

## Side comment

Наставник на полях: первый вызов `glue get-table` в прогоне
был сделан с неверным именем таблицы (`--name lesson11`
вместо `lesson_calls`) и вернул `EntityNotFoundException`.
Это была ошибка в команде, а не отсутствие таблицы: запросы
к `lesson11.lesson_calls` уже проходили, а повторный
`get-table` с правильным именем вернул таблицу. Если ошибка
говорит «не найдено», сначала проверь имя — потом суди
о системе.

## Скилл

Отдельного сервисного скилла `aws-athena` / `aws-glue` /
`amazon-athena` в каталоге **НЕТ** (проверено списком
`skills-src/`: 28 скиллов, совпадений по `athena|glue`
в именах — ноль). Тот же паттерн, что в занятиях 8
(ссылка на несуществующий `amazon-dynamodb`), 9 и 10.
Маршрутизатор `aws-database` Athena и Glue не видит вообще:
Athena — не база, а движок запросов по файлам. `aws-storage`
SKILL.md прямо **исключает** Athena и Glue из своей зоны.
Единственный практический совет каталога по Athena —
из `aws-billing-and-cost-management/references/cur-athena.md`:
**«Always use PARQUET — 10-100x cheaper Athena queries
than CSV»**. Ему не последовали: hello-world по плану —
именно CSV. На 517 байтах разница нулевая, но для продукта
это первое правило экономии. Совпало с практикой: DDL
бесплатно; каждый запрос сканирует весь CSV-файл целиком;
результаты — CSV в S3 по `<qid>.csv`.

## Долги

- Формат данных — CSV, а не Parquet: каждый запрос
  сканирует файл целиком; на реальных объёмах это
  в 10–100 раз дороже (правило `cur-athena.md`).
- Нет партиций (например, по `date`): Athena читает
  все файлы префикса при каждом запросе.
- Нет отдельного workgroup с лимитом байт на запрос —
  защита от случайного дорогого запроса отсутствует.
- Нет Glue Crawler — схема задана руками через DDL;
  автоопределение схемы по новым файлам не упражнялось.
- Негативный контроль прав не делался (запросы шли
  от root; least-privilege роль для Athena — отдельно).

## Идея продукта

**«Аналитика для малого бизнеса "принеси файлы —
получи отчёт"»** — клиент присылает CSV/Excel-выгрузки
(продажи, склад, звонки), их кладут в S3, описывают
схему в Glue один раз и отдают отчёт SQL-запросами:
топ-10, группировки, средние. Без базы данных, без
серверов; цена клиенту — центы за сканирование
(Parquet + партиции по датам). Дальше — Parquet,
партиции, workgroup-лимиты и шаблон отчёта.

## Что дальше

Переходи к занятию 12. Журнал посчитан — теперь спросим
модель, что всё это значит.
