# Занятие 11. Athena + Glue — полный отчёт

Дата: 05.12.2026 ~23:44–23:45 PT (06.12.2026 07:44–07:45 UTC).
Аккаунт: 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI
(Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях отсутствует).

## §0. Исходное состояние

```
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws s3 ls s3://hack-temple-lesson2-s3-20261205
                           PRE lesson6/
2026-12-05 21:12:49        327 index.html

$ aws glue get-database --name lesson11
EntityNotFoundException: Database lesson11 not found.

$ aws athena list-query-executions
{"QueryExecutionIds": []}

$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Локальная копия репо сверена с репозиторием курса до начала работ: HEAD `3f80c1f` (занятие 10),
рабочее дерево чистое, уроки 01–10 на месте; локальное
дерево `repo/` побайтово совпадает со списком файлов
коммита (64 файла, `diff` пуст).

## §1. Данные

Файл — рядом с этим отчётом: `lesson-calls.csv`.
Синтетический лог вызовов занятий 1–10, 20 строк + заголовок.
Колонки: `date, lesson, service, duration_ms`. Значения
`duration_ms` — вымышленные, порядок величин отражает
реальность занятий (EC2 — секунды на поднятие инстанса,
остальное — сотни мс). PII нет: ни имён, ни адресов,
ни идентификаторов людей.

```
date,lesson,service,duration_ms
2026-12-05,1,iam,120
2026-12-05,1,iam,95
2026-12-05,2,s3,210
2026-12-05,2,s3,180
2026-12-05,3,ec2,3400
2026-12-05,3,ec2,2900
2026-12-05,4,cloudwatch,450
2026-12-05,4,cloudwatch,380
2026-12-05,5,cli,150
2026-12-05,5,cli,130
2026-12-05,6,lambda,320
2026-12-05,6,lambda,275
2026-12-05,7,apigateway,410
2026-12-05,7,apigateway,390
2026-12-05,8,dynamodb,260
2026-12-05,8,dynamodb,240
2026-12-05,9,sqs,190
2026-12-05,9,sqs,175
2026-12-05,10,stepfunctions,520
2026-12-05,10,stepfunctions,480
```

sha256 (локальный файл = загруженный в S3 побайтово):

```
82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa  lesson-calls.csv
517 байт
```

Загрузка:

```
$ aws s3 cp lessons/11-athena-glue/lesson-calls.csv s3://hack-temple-lesson2-s3-20261205/athena/lesson-calls.csv
upload: ../../tmp/lesson-calls.csv to s3://hack-temple-lesson2-s3-20261205/athena/lesson-calls.csv
2026-12-05 23:44:18        517 lesson-calls.csv
```

Примечание к пути: команда выше приведена к файлу в репо
(`lessons/11-athena-glue/lesson-calls.csv`); строка `upload: ...`
— дословный вывод исходного прогона, где источником был
временный файл (`/tmp/lesson-calls.csv`). При повторении команды
с путём из репо в выводе будет путь репо. SQL-файлов в занятии
нет: DDL и запросы — inline (см. §3 и далее), исправлять нечего.

## §2. База Glue lesson11

```
$ aws glue create-database --database-input '{"Name":"lesson11","Description":"Lesson 11 Athena + Glue: lesson call log"}'

{"Database": {"Name": "lesson11",
  "Description": "Lesson 11 Athena + Glue: lesson call log",
  "CreateTime": "2026-12-05T23:44:19-08:00",
  "CreateTableDefaultPermissions": [{"Principal": {"DataLakePrincipalIdentifier": "IAM_ALLOWED_PRINCIPALS"}, "Permissions": ["ALL"]}],
  "CatalogId": "719388800987"}}
```

## §3. DDL таблицы через Athena

Запрос (workgroup `primary`, результаты —
`s3://hack-temple-lesson2-s3-20261205/athena-results/`):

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

Квитанция:

```
DDL_QID=9ccec2df-49ed-4371-95a3-00d6d4bf419d
poll 1: RUNNING
poll 2: SUCCEEDED
StatementType: DDL, SubstatementType: CREATE_TABLE
SubmissionDateTime: 2026-12-05T23:44:29.671000-08:00
CompletionDateTime: 2026-12-05T23:44:32.302000-08:00
Statistics: EngineExecutionTimeInMillis 2028, DataScannedInBytes 0,
  TotalExecutionTimeInMillis 2631, QueryQueueTimeInMillis 538
WorkGroup: primary, EffectiveEngineVersion: Athena engine version 3
```

Проверка каталога (`glue get-table --database-name lesson11
--name lesson_calls`):

```
Table: lesson_calls, DatabaseName: lesson11, Owner: hadoop
CreateTime: 2026-12-05T23:44:32-08:00
Columns: date string, lesson int, service string, duration_ms int
Location: s3://hack-temple-lesson2-s3-20261205/athena
InputFormat: org.apache.hadoop.mapred.TextInputFormat
SerdeInfo: org.apache.hadoop.hive.serde2.OpenCSVSerde
  Parameters: quoteChar '"', escapeChar '\\', separatorChar ',',
    serialization.format '1'
TableType: EXTERNAL_TABLE
Parameters: skip.header.line.count '1', EXTERNAL 'TRUE',
  transient_lastDdlTime '1796543072'
CreatedBy: arn:aws:iam::719388800987:root
IsRegisteredWithLakeFormation: false
```

Нюанс (честно): первый вызов `glue get-table` я сделал
с неверным именем таблицы (`--name lesson11` вместо
`lesson_calls`) и получил `EntityNotFoundException` —
это была ошибка в моей команде, а не отсутствие таблицы:
запросы к `lesson11.lesson_calls` уже проходили, а
повторный `get-table` с правильным именем вернул таблицу.
Зафиксировано, чтобы не читать первую ошибку как сбой DDL.

## §4. Три SQL-запроса: квитанции дословно

Все три — `SUCCEEDED`, workgroup `primary`, engine v3.
`ResultReuseInformation.ReusedPreviousResult: false` везде.
Всего выполнений в занятии — **4: DDL (§3) + 3 SQL-запроса (§4)**.
Тексты запросов — дословно, сверены чтением из Athena
(`get-query-execution` по QID, 06.12.2026); они же — в README
занятия, раздел «Ключевые команды».

### Q2 — COUNT

```
QID=b5799d15-2981-4410-95a9-fc82b2431b78
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 436, DataScannedInBytes 517,
  TotalExecutionTimeInMillis 560, QueryQueueTimeInMillis 62

total | lessons | services
20    | 10      | 10
```

### Q3 — GROUP BY service

```
QID=70a350c0-e316-45b1-a44e-f8f666f1892f
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 395, DataScannedInBytes 517,
  TotalExecutionTimeInMillis 533, QueryQueueTimeInMillis 64

service       | calls | avg_ms | max_ms
s3            | 2     | 195.0  | 210
ec2           | 2     | 3150.0 | 3400
cli           | 2     | 140.0  | 150
cloudwatch    | 2     | 415.0  | 450
sqs           | 2     | 182.5  | 190
dynamodb      | 2     | 250.0  | 260
stepfunctions | 2     | 500.0  | 520
iam           | 2     | 107.5  | 120
lambda        | 2     | 297.5  | 320
apigateway    | 2     | 400.0  | 410
```

Порядок строк в выдаче GROUP BY — произвольный (Athena
не гарантирует порядок без ORDER BY); значения сверены
с исходным CSV: каждое среднее = (a+b)/2 по двум строкам
сервиса, каждый максимум — большее из двух. В самом запросе
был `ORDER BY calls DESC` — все calls равны 2, поэтому
порядок не детерминирован; это нормально, не ошибка.

### Q4 — топ-10 по длительности

```
QID=670daa51-5235-4aa3-9232-287b05093fa4
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 347, DataScannedInBytes 517,
  TotalExecutionTimeInMillis 499, QueryQueueTimeInMillis 76

date       | lesson | service       | duration_ms
2026-12-05 | 3      | ec2           | 3400
2026-12-05 | 3      | ec2           | 2900
2026-12-05 | 10     | stepfunctions | 520
2026-12-05 | 10     | stepfunctions | 480
2026-12-05 | 4      | cloudwatch    | 450
2026-12-05 | 7      | apigateway    | 410
2026-12-05 | 7      | apigateway    | 390
2026-12-05 | 4      | cloudwatch    | 380
2026-12-05 | 6      | lambda        | 320
2026-12-05 | 6      | lambda        | 275
```

Сверка с исходником: 10 наибольших `duration_ms` из 20 строк
CSV — ровно эти, порядок строго по убыванию. Файл результата
в S3 перечитан и совпал:

```
$ aws s3 cp s3://.../athena-results/670daa51-5235-4aa3-9232-287b05093fa4.csv -
"date","lesson","service","duration_ms"
"2026-12-05","3","ec2","3400"
"2026-12-05","3","ec2","2900"
"2026-12-05","10","stepfunctions","520"
"2026-12-05","10","stepfunctions","480"
"2026-12-05","4","cloudwatch","450"
"2026-12-05","7","apigateway","410"
"2026-12-05","7","apigateway","390"
"2026-12-05","4","cloudwatch","380"
"2026-12-05","6","lambda","320"
"2026-12-05","6","lambda","275"
```

Файлы результатов в `athena-results/` (8 файлов: 4 результата
+ 4 `.metadata`):

```
2026-12-05 23:44:33    0  9ccec2df-49ed-4371-95a3-00d6d4bf419d.txt          (DDL)
2026-12-05 23:44:33   38  9ccec2df-49ed-4371-95a3-00d6d4bf419d.txt.metadata
2026-12-05 23:44:47   44  b5799d15-2981-4410-95a9-fc82b2431b78.csv          (Q2)
2026-12-05 23:44:47  153  b5799d15-2981-4410-95a9-fc82b2431b78.csv.metadata
2026-12-05 23:44:50  309  70a350c0-e316-45b1-a44e-f8f666f1892f.csv          (Q3)
2026-12-05 23:44:50  195  70a350c0-e316-45b1-a44e-f8f666f1892f.csv.metadata
2026-12-05 23:44:54  388  670daa51-5235-4aa3-9232-287b05093fa4.csv          (Q4)
2026-12-05 23:44:54  209  670daa51-5235-4aa3-9232-287b05093fa4.csv.metadata
```

### Повторный прогон 06.12.2026

Живой повторный прогон выполнен 06.12.2026 ~15:20 PT координатором
в том же аккаунте (719388800987, регион us-east-2, профиль
`hack-temple`). Команды — дословно собранные строки
`start-query-execution` из README занятия («Ключевые команды»).
Все четыре запроса — `SUCCEEDED`, результаты совпали с исходным
прогоном 05.12 дословно.

DDL:

```
QID=8368e3e5-4c00-4702-9bb8-c55ab157e2d1
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 2154, DataScannedInBytes 0
```

Строк результата нет (DDL). CSV-файла результата нет (чтение
`athena-results/8368e3e5-4c00-4702-9bb8-c55ab157e2d1.csv` — 404):
для DDL Athena файл не создаёт, это ожидаемо.

Q2 — COUNT:

```
QID=699cf89a-86a2-4440-9d9f-4073d52d7d12
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 459, DataScannedInBytes 517

total | lessons | services
20    | 10      | 10
```

CSV: `"total","lessons","services"` / `"20","10","10"`.

Q3 — GROUP BY service:

```
QID=aeaeaf4c-bf7b-4647-97db-f70b2b91146b
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 800, DataScannedInBytes 517

service       | calls | avg_ms | max_ms
lambda        | 2     | 297.5  | 320
s3            | 2     | 195.0  | 210
ec2           | 2     | 3150.0 | 3400
cli           | 2     | 140.0  | 150
cloudwatch    | 2     | 415.0  | 450
sqs           | 2     | 182.5  | 190
dynamodb      | 2     | 250.0  | 260
stepfunctions | 2     | 500.0  | 520
iam           | 2     | 107.5  | 120
apigateway    | 2     | 400.0  | 410
```

Q4 — топ-10 по длительности:

```
QID=c002c9cc-8098-4014-907b-0bfd8a899da2
STATE=SUCCEEDED
Statistics: EngineExecutionTimeInMillis 368, DataScannedInBytes 517

duration_ms по убыванию: 3400, 2900 (ec2), 520, 480 (stepfunctions),
450 (cloudwatch), 410, 390 (apigateway), 380 (cloudwatch), 320,
275 (lambda)
```

Цена повторного прогона: 3 SQL-запроса × 10 МБ минимум × $5/ТБ
≈ $0.00015; DDL — $0. Итого ≈ $0.00015.

## §5. Цена — математика

Прайс Athena (страница Amazon Athena Pricing, проверено
поиском 06.12.2026): SQL on-demand — $5 за ТБ сканирования,
округление до мегабайта, минимум 10 МБ на запрос; DDL
(CREATE/ALTER/DROP) бесплатно; отдельного бесплатного
тира для SQL-запросов нет. Glue Data Catalog — первый
миллион объектов и первый миллион запросов в месяц
бесплатно. S3 — 5 ГБ Free Tier.

Наши цифры:

| Запрос | DataScannedInBytes | Биллинг | Цена |
|--------|-------------------|---------|------|
| DDL CREATE TABLE | 0 | бесплатно | $0 |
| Q2 COUNT | 517 | минимум 10 МБ | ~$0.00005 |
| Q3 GROUP BY | 517 | минимум 10 МБ | ~$0.00005 |
| Q4 топ-10 | 517 | минимум 10 МБ | ~$0.00005 |
| **Итого Athena** | **1551** | | **~$0.00015 → $0.00** |
| Glue Catalog (1 БД, 1 таблица, ~8 запросов) | — | 1M free | $0 |
| S3 (517 Б данных + ~1.5 КБ результатов) | — | 5 ГБ Free Tier | $0 |

Всего выполнений в занятии — **4: 1 DDL (бесплатно) + 3 SQL-запроса**.

Итог по факту: `zero-spend-alarm` ActualSpend **0.0**.

Поправка к плану: метка занятия «$0 (первые запросы
в пределах Free Tier)» неточна — бесплатного тира
у запросов Athena нет, $0.00 получился из-за минимума
10 МБ и килобайтных данных, а не из Free Tier. На
гигабайтах CSV счёт был бы линейным: 1 ГБ CSV ≈ $0.005
за запрос, 1 ТБ ≈ $5. Отсюда правило экономии из
каталога скиллов (`cur-athena.md`): Parquet в 10–100
раз дешевле CSV, плюс партиции по датам.

## §6. Сравнение со скиллом Agent Toolkit — письменно

Проверено по каталогу `skills-src/` (28 скиллов) и
`repo/skills/` (те же 28 файлов):

1. Сервисного скилла `aws-athena`, `aws-glue` или
   `amazon-athena` **нет**: `ls skills-src/ | grep -i
   'athena|glue'` — пусто. Тот же паттерн, что в занятиях
   8 (ссылка маршрутизатора на несуществующий
   `amazon-dynamodb`), 9 (нет `amazon-sqs` /
   `amazon-eventbridge`) и 10 (нет `aws-step-functions`).
2. Маршрутизатор `aws-database` (SKILL.md, версия 3):
   реестр — только движки баз (Aurora, DSQL, RDS,
   DynamoDB, Keyspaces, DocumentDB, Neptune, Timestream,
   ElastiCache, MemoryDB); Athena и Glue не упомянуты
   ни в SKILL.md, ни в `references/select.md`, ни в
   `references/handoff.md` (grep — ноль совпадений).
   Роутинг «SQL по файлам» в нём не предусмотрен:
   Athena — не база данных, а движок запросов, и
   маршрутизатор её не видит.
3. `aws-storage` SKILL.md, строки 14–15, прямо исключает
   Athena и Glue из своей зоны: «Not applicable for SQL
   query engines (Athena, Spark, Redshift, EMR), ETL
   (Glue)…». Единственная ссылка на Athena/Glue —
   внешний скилл `migrating-hive-tables-to-s3-tables`
   (GitHub-ссылка, в каталоге отсутствует).
4. `aws-billing-and-cost-management/references/cur-athena.md`
   — Athena как движок запросов к CUR; единственный
   практический совет каталога по Athena: «Always use
   PARQUET — 10-100x cheaper Athena queries than CSV»
   и «Set INCLUDE_RESOURCES=TRUE only if per-resource
   analysis needed». Мы ему не последовали (hello-world
   по плану — CSV); на 517 байтах разница нулевая,
   зафиксировано как долг.
5. `aws-investigation/references/data-investigation.md`
   упоминает «Glue and Athena databases and tables»
   лишь как источники данных для расследований, без
   процедур создания и запросов.

Итог: сравнение велось с прайсом Athena и с правилом
Parquet из `cur-athena.md`, а не с сервисным скиллом —
его нет. Совпало с практикой: DDL бесплатно; запрос
сканирует весь CSV целиком (517 байт — файл, а не
колонки); результаты — CSV в S3 по `<qid>.csv`;
engine v3; workgroup `primary` по умолчанию.

## §7. Чистота аккаунта после занятия

```
buckets:      hack-temple-lesson2-s3-20261205 (только он)
lambda:       lesson10-respond lesson10-triage lesson10-score
              lesson9-processor lesson6-hello lesson8-leads
              lesson7-hello (7 функций занятий 6–10)
states:       lesson10-pipeline
sqs:          lesson9-queue, lesson9-queue-dlq
dynamodb:     lesson8-leads
glue dbs:     default, lesson11
apigw:        lesson7-api (pwjyhl76p0)
ec2:          (нет инстансов)
athena qids:  9ccec2df… (DDL), b5799d15… (Q2), 70a350c0… (Q3),
              670daa51… (Q4)
budget:       zero-spend-alarm ActualSpend 0.0
```

Новое в занятии 11 — только: `athena/lesson-calls.csv`,
`athena-results/` (8 файлов), база Glue `lesson11`,
таблица `lesson_calls`, 4 Athena-запроса. Всё остальное —
живые hello-world занятий 2, 6, 7, 8, 9, 10 (в `lesson6/`
появился свежий файл 23:43 — почасовая Lambda занятия 6
по-прежнему тикает, как задумано).

Полный список объектов бакета на момент проверки:

```
index.html (327)
athena/lesson-calls.csv (517)
athena-results/ (8 файлов, см. §4)
lesson6/2026-12-06T06-35-32.965701_00-00.json
lesson6/2026-12-06T06-35-57.414187_00-00.json
lesson6/2026-12-06T06-40-57.360931_00-00.json
lesson6/2026-12-06T06-43-10.313038_00-00.json
lesson6/2026-12-06T07-43-10.917229_00-00.json
```

## §8. Долги

- Формат данных — CSV, а не Parquet: каждый запрос
  сканирует файл целиком; на реальных объёмах в 10–100
  раз дороже (правило `cur-athena.md`).
- Нет партиций (например, по `date`): Athena читает
  все файлы префикса при каждом запросе.
- Нет отдельного workgroup с лимитом байт на запрос —
  защиты от случайного дорогого запроса нет.
- Нет Glue Crawler — схема задана руками через DDL;
  автоопределение схемы по новым файлам не упражнялось.
- Негативный контроль прав не делался (запросы шли
  от root; least-privilege роль для Athena — отдельно).
- Метка «Free Tier» в плане для Athena неточна
  (см. §5) — поправить в плане при следующем проходе.
