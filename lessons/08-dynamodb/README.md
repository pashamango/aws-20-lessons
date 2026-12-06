# Занятие 8. DynamoDB: NoSQL-база

Дата: 05.12.2026 (~23:13–23:20 PT). Аккаунт: Hack Temple, 719388800987,
регион us-east-2, CLI-профиль `hack-temple`.

## Что изучали

Таблицы, ключи, on-demand режим, индексы. Хранилище состояний
и каталогов, которое не надо администрировать: нет серверов,
нет capacity planning в on-demand, масштабирование — задача AWS.

## Что сделано

1. **Таблица `lesson8-leads`** (on-demand, `PAY_PER_REQUEST`),
   partition key `lead_id` (S). ARN:
   `arn:aws:dynamodb:us-east-2:719388800987:table/lesson8-leads`.
   Статус `ACTIVE`, 0 items на старте.
2. **GSI `email-index`** — partition key `email` (S),
   `ProjectionType: ALL`. Выбор — **email, а не status**:
   email почти уникален (высокая кардинальность — поиск возвращает
   0–1 лида, селективный Query), а status имеет всего несколько
   значений — GSI по нему был бы hot-partition антипаттерном;
   фильтрация по status при нашем масштабе делается Scan.
3. **IAM-роль `lesson8-lambda-role`** (trust — только
   `lambda.amazonaws.com`) + политика `lesson8-lambda-policy`:
   только `logs:CreateLogGroup/CreateLogStream/PutLogEvents`
   на лог-группу `/aws/lambda/lesson8-leads` и
   `dynamodb:PutItem/GetItem/Query/Scan` только на таблицу
   `lesson8-leads` и её GSI `email-index`
   (`.../table/lesson8-leads` и `.../table/lesson8-leads/index/email-index`).
4. **Функция `lesson8-leads`** (Python 3.12, 128 МБ, timeout 30 с),
   ARN: `arn:aws:lambda:us-east-2:719388800987:function:lesson8-leads`.
   Код — в `lambda_function.py` рядом (тот же файл, что в zip;
   sha256 `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34`).
   - `POST /leads` — создаёт лида (`lead_id`, `name`, `email`,
     `status`, `created_at`); `lead_id` можно задать или он
     генерируется; дубль `lead_id` → 409
     (`ConditionExpression attribute_not_exists(lead_id)`).
   - `GET /leads/{id}` — читает лида по `lead_id`; нет → 404.
   - `GET /leads/search?email=...` — Query по GSI `email-index`;
     без параметра → 400.
5. **Маршруты в существующем REST API `lesson7-api`**
   (id `pwjyhl76p0`, stage `prod`): ресурсы `/leads` (`d9m790`),
   `/leads/{id}` (`5jmz29`), `/leads/search` (`jhltcd`); методы
   `POST /leads`, `GET /leads/{id}`, `GET /leads/search`,
   authorization-type `NONE`, Lambda proxy integration на
   `lesson8-leads` (timeout 29000 мс). Разрешения на вызов функции
   — только от этого API и только эти три метода
   (`lesson8-apigw-post-leads`, `lesson8-apigw-get-lead`,
   `lesson8-apigw-search`). Передеплой stage `prod`
   (deployment `pcuuhy`).

## Проверка hello-world

Endpoint:

```
https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod
```

curl из Wolfram (тестовый лид — синтетика, не PII:
`lead-001`, `Test Lead`, `test-lead-001@example.com`, `status new`):

```
$ curl -X POST .../prod/leads -d '{"lead_id":"lead-001","name":"Test Lead","email":"test-lead-001@example.com","status":"new"}'
{"lead_id": "lead-001", "name": "Test Lead", "email": "test-lead-001@example.com", "status": "new", "created_at": "2026-12-06T07:16:02.433835+00:00"}
HTTP_CODE:200

$ curl .../prod/leads/lead-001
{"created_at": "2026-12-06T07:16:02.433835+00:00", "email": "test-lead-001@example.com", "lead_id": "lead-001", "name": "Test Lead", "status": "new"}
HTTP_CODE:200

$ curl ".../prod/leads/search?email=test-lead-001%40example.com"
{"items": [{"created_at": "2026-12-06T07:16:02.433835+00:00", "name": "Test Lead", "status": "new", "lead_id": "lead-001", "email": "test-lead-001@example.com"}], "count": 1}
HTTP_CODE:200

$ curl .../prod/leads/no-such-lead
{"error": "lead not found"}
HTTP_CODE:404

$ curl .../prod/hello
{"message": "hello from lesson 7", "lesson": 7}
HTTP_CODE:200
```

Дополнительно: повторный POST того же `lead_id` → 409
`lead_id already exists`; POST без email → 400; поиск без
параметра → 400; поиск неизвестного email → 200, `count: 0`.
Прямая проверка таблицы: `scan` — 1 item, `query` по GSI
напрямую из CLI — `Count 1`. В логах функции
(`/aws/lambda/lesson8-leads`) — `START`/`END`/`REPORT`
вызовов через API Gateway (длительности 30–292 мс, 128 МБ,
максимум 90 МБ памяти).

**Заминка (честно):** первая серия curl сразу после деплоя
дала на все три новых маршрута 403 `Missing Authentication
Token`, хотя stage уже указывал на новый deployment `pcuuhy`,
а методы и интеграции существовали. Повтор через ~2 минуты —
всё 200/404 как задумано. Вывод: деплой REST API
распространяется не мгновенно; после `create-deployment`
нужно выждать 1–2 минуты перед проверкой. Старый маршрут
`GET /hello` в первой серии уже отвечал 200.

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех тестов). On-demand
Free Tier — 25 ГБ хранения (always-free); наш объём: 1 item,
~0,2 КБ; запросов — единицы (9 curl-вызовов через API +
несколько прямых CLI-чтений таблицы). Lambda-вызовы — единицы,
128 МБ, миллисекунды — в пределах Free Tier. API Gateway —
единицы вызовов из 1 млн/мес Free Tier.

## Живой hello-world

Таблица, функция и маршруты API **ОСТАВЛЕНЫ задеплоенными**
(как API занятия 7 и функция занятия 6). Retention логов
функции — 7 дней (была `null` — бессрочно; исправлено
`put-retention-policy`, проверено: `7`).

## Сравнение со скиллом Agent Toolkit

Скилл-маршрутизатор `aws-database` (v3) + knowledge-карта
`assets/dynamodb.md` (19 строк; см. `report-full.md`).
Отдельного сервисного скилла `amazon-dynamodb` в каталоге
НЕТ — маршрутизатор на него ссылается, но файла нет ни в
`repo/skills/`, ни в `skills-src/` (см. §7 отчёта). Поэтому
сравнение — с knowledge-картой, а не с процедурным скиллом.

Совпало: модель данных (partition key + опциональный sort
key), операции API (GetItem/Query/Scan), on-demand как
бессерверный режим без capacity planning, Free Tier 25 ГБ,
лимит item 400 КБ, до 20 GSI на таблицу. Расхождение:
карта формулирует Free Tier в терминах provisioned-режима
(25 RCU + 25 WCU), а мы работаем в on-demand; пошаговой
процедуры создания таблицы в каталоге нет — команды брались
из прямого CLI, а не из скилла. Процедура прямым CLI
дословно воспроизводит модель скилла, но скилл как
исполнительный инструмент для DynamoDB в каталоге отсутствует.

## Долги

- Поиск по `status` не реализован (только `email` через GSI);
  при появлении — либо Scan с фильтром, либо второй GSI
  с составным ключом `status + created_at`.
- CORS: функция возвращает только `Content-Type` (тот же долг,
  что у занятия 7; закрыть при появлении лендинг-фронтенда).
- Access logging stage не включён (долг занятия 7, общий).
- Авторизация отсутствует намеренно (hello-world, публичный
  endpoint без авторизации).
- Отрицательный контроль прав роли не делался (права узкие:
  только логи своей группы + 4 DynamoDB-операции на одну
  таблицу и её GSI; позитивная проверка есть — функция пишет
  только в свою таблицу и свою лог-группу).

## Идея продукта (в бэклог)

**«Каталог проектов и лидов Mindrock Capital с API»** —
таблица лидов + таблица проектов, поиск по email и по
статусу, API для лендинга и для агентов офиса; дальше —
SES-дайджест (занятие 15) и капстоун 20. Ядро уже живое:
`POST /leads` пишет, `GET /leads/{id}` читает,
`GET /leads/search?email=` находит.

## Исполнитель

Прямой CLI. **Отклонение от плана:** по плану исполнитель —
Codex, но он закрыт решением Павла 05.12.2026 ~21:10 (никакого
`codex exec` от нас). Бинарь `codex` не запускался вообще.
