# Занятие 8. DynamoDB: NoSQL-база — полный отчёт

Дата: 05.12.2026 (~23:13–23:20 PT). Аккаунт: ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель: прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована;
бинарь `codex` в этом занятии не запускался).

## 1. Таблица и GSI

Команда (прямой CLI, регион us-east-2):

```
aws dynamodb create-table --table-name lesson8-leads \
  --attribute-definitions AttributeName=lead_id,AttributeType=S AttributeName=email,AttributeType=S \
  --key-schema AttributeName=lead_id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --global-secondary-indexes '[{"IndexName":"email-index","KeySchema":[{"AttributeName":"email","KeyType":"HASH"}],"Projection":{"ProjectionType":"ALL"}}]'
```

Квитанция (`describe-table` после `wait table-exists`):

```json
{
  "TableName": "lesson8-leads",
  "TableStatus": "ACTIVE",
  "TableArn": "arn:aws:dynamodb:us-east-2:719388800987:table/lesson8-leads",
  "BillingMode": "PAY_PER_REQUEST",
  "ItemCount": 0,
  "GSIs": [
    {
      "IndexName": "email-index",
      "Status": "ACTIVE",
      "KeySchema": [{"AttributeName": "email", "KeyType": "HASH"}],
      "Projection": {"ProjectionType": "ALL"}
    }
  ]
}
```

On-demand: ни RCU, ни WCU не задаются — ёмкость выделяет AWS.
GSI наследует billing mode таблицы (отдельный billing mode
у GSI в on-demand не задаётся).

### Выбор GSI: email, а не status

| Кандидат | Кардинальность | Query по нему | Вердикт |
|---|---|---|---|
| `email` | почти уникален (1 лид на email) | возвращает 0–1 item, селективно | **взят** |
| `status` | несколько значений (`new`, `contacted`, …) | возвращает почти всю таблицу, hot partition | не взят |

Поиск лида по email — реальный access pattern каталога
(«есть ли уже такой лид?», «найти лида по почте»).
Поиск по статусу («все новые лиды») — тоже реальный, но GSI
по низкокардинальному ключу — антипаттерн: все записи с одним
статусом ложатся в одну партицию индекса. При нашем масштабе
статус фильтруется Scan; при росте — второй GSI с составным
ключом `status + created_at` (см. долги).

## 2. Роль и политика

Trust policy (`/tmp/lesson8/trust.json` на локальной машине):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "lambda.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
```

Permissions policy (`lesson8-lambda-policy`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
      "Resource": "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson8-leads:*"
    },
    {
      "Effect": "Allow",
      "Action": ["dynamodb:PutItem", "dynamodb:GetItem", "dynamodb:Query", "dynamodb:Scan"],
      "Resource": [
        "arn:aws:dynamodb:us-east-2:719388800987:table/lesson8-leads",
        "arn:aws:dynamodb:us-east-2:719388800987:table/lesson8-leads/index/email-index"
      ]
    }
  ]
}
```

Квитанции:

```
arn:aws:iam::719388800987:role/lesson8-lambda-role
arn:aws:iam::719388800987:policy/lesson8-lambda-policy
POLICY-ATTACHED
```

Что права НЕ дают: `DeleteItem`, `UpdateItem`, `BatchWriteItem`,
`DescribeTable`, `CreateTable` — функция не может ни удалять,
ни обновлять записи, ни трогать другие таблицы. `Scan` включён
сознательно (для будущих чтений каталога и отладки) и ограничен
той же одной таблицей. `Query` на GSI требует ресурса
`.../index/email-index` — он перечислен отдельно: без него
Query по индексу получил бы AccessDenied при разрешённом Query
по таблице.

## 3. Функция

`lesson8-leads`, Python 3.12, 128 МБ, timeout 30 с, handler
`lambda_function.handler`. Код — в `lambda_function.py` рядом
(тот же файл, что задеплоен в zip; sha256 совпал на локальной машине:
`7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34`).

Логика (Lambda proxy integration):

- `POST /leads`: парсит JSON body; обязательны `name` и `email`
  (иначе 400); `lead_id` — из body или `uuid4().hex[:12]`;
  `status` по умолчанию `"new"`; `created_at` — UTC ISO 8601.
  `PutItem` с `ConditionExpression="attribute_not_exists(lead_id)"`:
  дубль → 409 `{"error": "lead_id already exists"}`.
  Успех → 200 с созданным item.
- `GET /leads/{id}`: `GetItem` по `lead_id` из pathParameters;
  нет записи → 404 `{"error": "lead not found"}`.
- `GET /leads/search?email=...`: `Query` по GSI `email-index`
  (`KeyConditionExpression "email = :e"`); без параметра → 400;
  ответ — `{"items": [...], "count": N}`.
- Неизвестный маршрут → 404.

Квитанция:

```
arn:aws:lambda:us-east-2:719388800987:function:lesson8-leads
State: Active
```

## 4. Маршруты в API занятия 7

REST API `lesson7-api`, id `pwjyhl76p0`, stage `prod`.
Команды (прямой CLI):

```
aws apigateway create-resource --rest-api-id pwjyhl76p0 --parent-id iaic8njz70 --path-part leads
  -> d9m790
aws apigateway create-resource --rest-api-id pwjyhl76p0 --parent-id d9m790 --path-part "{id}"
  -> 5jmz29
aws apigateway create-resource --rest-api-id pwjyhl76p0 --parent-id d9m790 --path-part search
  -> jhltcd
aws apigateway put-method --rest-api-id pwjyhl76p0 --resource-id d9m790 --http-method POST --authorization-type NONE
aws apigateway put-method --rest-api-id pwjyhl76p0 --resource-id 5jmz29 --http-method GET --authorization-type NONE
aws apigateway put-method --rest-api-id pwjyhl76p0 --resource-id jhltcd --http-method GET --authorization-type NONE
aws apigateway put-integration --rest-api-id pwjyhl76p0 --resource-id <id> --http-method <M> --type AWS_PROXY --integration-http-method POST
  --uri arn:aws:apigateway:us-east-2:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-2:719388800987:function:lesson8-leads/invocations
  -> timeoutInMillis 29000, passthroughBehavior WHEN_NO_MATCH (все три)
aws lambda add-permission --function-name lesson8-leads --statement-id lesson8-apigw-post-leads
  --principal apigateway.amazonaws.com
  --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/POST/leads
aws lambda add-permission --function-name lesson8-leads --statement-id lesson8-apigw-get-lead
  --principal apigateway.amazonaws.com
  --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/GET/leads/*
aws lambda add-permission --function-name lesson8-leads --statement-id lesson8-apigw-search
  --principal apigateway.amazonaws.com
  --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/GET/leads/search
aws apigateway create-deployment --rest-api-id pwjyhl76p0 --stage-name prod
  -> deployment id pcuuhy
```

Resource policy функции после `add-permission` — три
statement'а, каждый с `ArnLike AWS:SourceArn` только на свой
метод. Вызывать функцию через API Gateway могут только этот
API и только эти три метода.

Итоговое дерево ресурсов API:

```
/            iaic8njz70
/hello       zsuksa       (занятие 7)
/leads       d9m790       POST
/leads/{id}  5jmz29       GET
/leads/search jhltcd      GET
```

## 5. Проверка hello-world (curl, с локальной машины)

Тестовый лид — синтетика, не PII: `lead-001`, `Test Lead`,
`test-lead-001@example.com`, `status new`.

```
$ curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/leads -H "Content-Type: application/json" -d '{"lead_id":"lead-001","name":"Test Lead","email":"test-lead-001@example.com","status":"new"}'
{"lead_id": "lead-001", "name": "Test Lead", "email": "test-lead-001@example.com", "status": "new", "created_at": "2026-12-06T07:16:02.433835+00:00"}
HTTP_CODE:200

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/leads/lead-001
{"created_at": "2026-12-06T07:16:02.433835+00:00", "email": "test-lead-001@example.com", "lead_id": "lead-001", "name": "Test Lead", "status": "new"}
HTTP_CODE:200

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" "https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/leads/search?email=test-lead-001%40example.com"
{"items": [{"created_at": "2026-12-06T07:16:02.433835+00:00", "name": "Test Lead", "status": "new", "lead_id": "lead-001", "email": "test-lead-001@example.com"}], "count": 1}
HTTP_CODE:200

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/leads/no-such-lead
{"error": "lead not found"}
HTTP_CODE:404

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/hello
{"message": "hello from lesson 7", "lesson": 7}
HTTP_CODE:200
```

Отрицательные контроли (дополнительно):

```
$ POST /leads с тем же lead_id lead-001
{"error": "lead_id already exists"}
HTTP_CODE:409

$ POST /leads без email
{"error": "name and email are required"}
HTTP_CODE:400

$ GET /leads/search без параметра
{"error": "query param email is required"}
HTTP_CODE:400

$ GET /leads/search?email=nobody@example.com
{"items": [], "count": 0}
HTTP_CODE:200
```

Прямая проверка таблицы (минуя API):

```
$ aws dynamodb scan --table-name lesson8-leads
[{"created_at": {"S": "2026-12-06T07:16:02.433835+00:00"},
  "email": {"S": "test-lead-001@example.com"},
  "lead_id": {"S": "lead-001"},
  "name": {"S": "Test Lead"},
  "status": {"S": "new"}}]

$ aws dynamodb query --table-name lesson8-leads --index-name email-index \
    --key-condition-expression "email = :e" \
    --expression-attribute-values '{":e":{"S":"test-lead-001@example.com"}}'
Count: 1
```

В логах функции (`/aws/lambda/lesson8-leads`) — `START`/`END`/
`REPORT` вызовов через API Gateway: длительности 30–292 мс
(первый вызов 292 мс с Init 493 мс — cold start), 128 МБ,
Max Memory Used 90 МБ. Retention лог-группы поставлена
7 дней (была `null` — бессрочно; исправлено
`put-retention-policy`, проверено: `7`).

### Заминка: 403 сразу после деплоя

Первая серия curl, запущенная сразу после `create-deployment`,
дала на все три новых маршрута 403 `Missing Authentication
Token`, а `GET /hello` — 200. При этом `get-stage` уже
показывал `deploymentId: pcuuhy`, методы (`get-method`)
и интеграции (`get-integration`) существовали. Повторная
серия через ~2 минуты — все ответы 200/404 как задумано.
Вывод: деплой REST API распространяется по edge не мгновенно;
после `create-deployment` перед проверкой нужно выждать
1–2 минуты. В урок на будущее: не чинить то, что ещё не
распространилось, — сначала подождать и повторить.

## 6. Что изучено письменно (концепции DynamoDB)

- **Ключи.** Partition key (`lead_id`) определяет партицию;
  optional sort key даёт сортировку внутри партиции и составной
  ключ. У нас только partition key — один лид = одна запись,
  других access patterns внутри item нет.
- **On-demand vs provisioned.** On-demand: платы за простаивание
  нет, ёмкость выделяет AWS, счёт — за запросы и хранение.
  Provisioned: RCU/WCU задаются вручную + auto scaling; при
  предсказуемой нагрузке дешевле. Наш выбор — on-demand:
  нагрузка непредсказуема и микроскопична.
- **GSI vs LSI.** GSI — отдельный индекс с любым ключом,
  eventual consistency, своя (в on-demand — общая с таблицей)
  пропускная способность; до 20 GSI на таблицу. LSI — только
  тот же partition key + другой sort key, до 5 на таблицу,
  создаётся только вместе с таблицей. Нам нужен другой partition
  key (`email`) — только GSI подходит.
- **Consistency.** `GetItem`/`Query` по умолчанию eventually
  consistent; `ConsistentRead=true` — только для таблицы,
  не для GSI (GSI всегда eventually consistent). Наши чтения
  после записи в тестах вернули свежие данные сразу — на пустой
  таблице репликация индекса догоняет за миллисекунды, но
  гарантировать это нельзя: код, которому нужна строгая
  свежесть, должен читать таблицу, а не GSI.
- **Ограничения, которые надо помнить.** Item — до 400 КБ;
  access patterns проектируются заранее (смена паттерна —
  часто редизайн таблицы и миграция); JOIN нет; агрегации
  по всей таблице — только Scan или внешний пайплайн.
- **Streams / TTL / DAX** — изучены по карте скилла, не
  трогались руками: Streams — CDC для триггеров Lambda,
  TTL — автоудаление по полю-времени, DAX — in-memory кэш.
  Кандидаты на капстоун 20 (Streams → SES-дайджест) и на
  занятие 9 (события).

## 7. Сравнение со скиллом Agent Toolkit

Скилл-маршрутизатор `aws-database` (v3; копия в репо —
`skills/aws-database.md`, 73 строки по своему заголовку)
+ knowledge-карта DynamoDB `skills-src/aws-database/assets/dynamodb.md`
(19 строк). Сервисного скилла `amazon-dynamodb`, на который
ссылается таблица service reference маршрутизатора
(`| DynamoDB | assets/dynamodb.md | amazon-dynamodb |`),
в каталоге НЕТ: ни в `repo/skills/` (28 файлов, `aws-database.md`
— единственный про базы), ни в `skills-src/` (каталог
`aws-database/` содержит только `SKILL.md`, `assets/` и
`references/`; отдельного каталога `amazon-dynamodb` нет).
Шаг handoff маршрутизатора («загрузить сервисный скилл»)
локально невыполним — это честная дыра в каталоге, а не
ошибка процедуры.

Что говорит knowledge-карта (дословно по сути):

- Модель: key-value и документная (partition + optional sort key).
- API: GetItem, Query, Scan + PartiQL (SQL-like, ограниченный).
- Serverless: да (on-demand); scale to zero: да (нет трафика —
  $0 compute, хранение платится).
- Free Tier: always free (25 ГБ + 25 RCU + 25 WCU, provisioned mode).
- До 20 GSI / 5 LSI; item до 400 КБ; single-digit ms на любом
  масштабе; Streams (CDC), TTL, DAX, транзакции.
- Ограничения: access patterns проектируются заранее; нет JOIN;
  ad-hoc запросы медленны на масштабе; агрегации — Scan или
  внешний пайплайн.
- Best for: serverless-приложения с чёткими key-based паттернами
  (to-do, сессии, корзины, IoT). Not for: ad-hoc запросы,
  нормализованные схемы с гибкими запросами, аналитика.

Совпало с нашей процедурой:

- Модель данных: partition key `lead_id`, GSI `email-index`
  как второй access pattern — ровно то, что описывает карта.
- Операции: `PutItem`/`GetItem`/`Query` по GSI — те же,
  что в карте.
- On-demand без capacity planning; Free Tier 25 ГБ хранения.
- Лимит item 400 КБ — наш item ~0,2 КБ.

Расхождения (осознанные, зафиксированы):

- Карта формулирует Free Tier в терминах provisioned-режима
  (25 RCU + 25 WCU); мы работаем в on-demand, где единица
  учёта — запросы, а не RCU/WCU. Противоречия нет, но число
  «25 RCU/WCU» к on-demand неприменимо напрямую.
- Пошаговой процедуры создания таблицы (команды CLI/CDK)
  в каталоге нет — только 19-строчная карта. Команды брались
  из прямого CLI по документации AWS, а не из скилла.
  В занятиях 5–7 процедурные скиллы (`aws-storage`,
  `aws-serverless`) давали шаги; здесь скилл даёт только
  модель и ограничения.
- Карта упоминает PartiQL как язык запросов — мы его не
  использовали (API-операций достаточно; PartiQL — кандидат
  на занятие 11, где SQL по данным — тема).
- Дополнительно из `aws-serverless` (`references/event-sources.md`):
  DynamoDB Streams как триггер Lambda и шифрование таблицы
  at rest (AWS managed key по умолчанию) — мы Streams не
  включали, шифрование — дефолтное AWS managed (отдельно
  не проверялось, принято по умолчанию сервиса).

Итог сравнения: процедура прямым CLI дословно воспроизводит
модель скилла, но скилл как исполнительный инструмент для
DynamoDB в каталоге отсутствует — маршрутизатор указывает
в пустоту. Рекомендация: при следующем обновлении
каталога Agent Toolkit проверить, появился ли сервисный скилл
`amazon-dynamodb`, и добавить его в `skills/`.

## 8. Цена

- Траты занятия: **$0.00**. Бюджет `zero-spend-alarm`
  ($0.01/мес): ActualSpend 0.0, Forecast null — проверено
  после всех тестов (`describe-budget`).
- Математика: on-demand Free Tier — 25 ГБ хранения
  (always-free). Наш объём: 1 item, ~0,2 КБ — 0,0000008%
  лимита. Запросов: 9 curl-вызовов через API + 2 прямых
  CLI-чтения таблицы (scan, query) + вызовы `describe-table`/
  `list-tables` (control plane, не тарифицируются как запросы
  данных). Lambda: единицы вызовов, 128 МБ, 30–292 мс —
  в пределах Free Tier (1 млн вызовов + 400 000 ГБ-с/мес).
  API Gateway: 9 вызовов из 1 млн/мес Free Tier.
- Даже без Free Tier порядок величин — доли цента: on-demand
  тарифицируется за миллион запросов, у нас — единицы.

## 9. Чистота аккаунта (после занятия)

- Функции: `lesson6-hello`, `lesson7-hello`, `lesson8-leads`
  (только они).
- Таблицы DynamoDB: только `lesson8-leads`.
- REST API: `lesson7-api` (`pwjyhl76p0`) — единственный.
- Роли `lesson*`: `lesson6-lambda-role`, `lesson7-lambda-role`,
  `lesson8-lambda-role`.
- Правила EventBridge: только `lesson6-hourly`.
- Бакеты: только `hack-temple-lesson2-s3-20261205`.
- Лишнего не появилось.

## 10. Живые ресурсы после занятия

- Бакет занятия 2 (лендинг + маркеры занятия 6).
- Функция `lesson6-hello` + правило `lesson6-hourly`
  (rate 1 hour, ENABLED).
- API `lesson7-api` stage `prod` + функция `lesson7-hello`
  (живой hello-world занятия 7).
- Таблица `lesson8-leads` + функция `lesson8-leads` +
  маршруты `/leads`, `/leads/{id}`, `/leads/search`
  (живой hello-world занятия 8; тестовый лид `lead-001`
  оставлен в таблице как след проверки).

## 11. Долги

- **Поиск по `status` не реализован.** Только `email` через GSI.
  При появлении — Scan с фильтром (до сотен лидов) или второй
  GSI с составным ключом `status + created_at`.
- **CORS.** Функция возвращает только `Content-Type`. Прямой
  переход в браузере работает, но `fetch()` с другого сайта
  будет заблокирован, пока Lambda не вернёт
  `Access-Control-Allow-Origin`. При proxy-интеграции кнопка
  «Enable CORS» в консоли не применяется — заголовки возвращает
  сама Lambda. Закрыть при появлении лендинг-фронтенда.
- **Access logging stage не включён** (`accessLogSettings`
  отсутствует в `get-stage` — долг занятия 7, общий).
- **Авторизация отсутствует намеренно** (hello-world).
- **Отрицательный контроль прав роли не делался.** Права узкие
  (только логи своей группы + 4 DynamoDB-операции на одну
  таблицу и её GSI), позитивная проверка есть: функция пишет
  только в свою таблицу и свою лог-группу, ошибок
  AccessDenied в логах нет.
- **Шифрование таблицы at rest** — дефолтное AWS managed,
  отдельно не проверялось.
- **ConsistentRead** — чтения идут с дефолтной eventual
  consistency; для строгой свежести после записи читать
  таблицу, а не GSI (см. §6).
- **Тестовый лид `lead-001`** оставлен в таблице намеренно
  как след проверки; при первом боевом использовании —
  удалить или заменить реальными данными.

## 12. Идея продукта (бэклог)

**«Каталог проектов и лидов с API»**: таблица
лидов + таблица проектов, поиск по email и по статусу, API для
лендинга и для агентов курса; дальше — SES-дайджест (занятие 15)
и капстоун 20 («Монитор лидов»: сборщик → DynamoDB → API →
дайджест). Ядро уже живое: `POST /leads` пишет,
`GET /leads/{id}` читает, `GET /leads/search?email=` находит.
Следующий шаг — таблица проектов и связь «проект ↔ лиды»
(второй GSI или составной ключ).
