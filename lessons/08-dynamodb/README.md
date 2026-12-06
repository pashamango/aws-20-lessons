# Занятие 08 — Картотека, которая помнит каждого: NoSQL-база

**Уровень 8. Цена: $0.00. Время: 7 минут.
Награда: живая таблица лидов с API — POST пишет, GET читает, поиск по email находит.**

## Зачем

У двери из занятия 07 появилась первая комната с памятью.
До сих пор ответы были одинаковыми для всех — теперь у каждого
лида своя карточка, которую можно найти по имени и по почте.
DynamoDB — это картотека без администратора: нет серверов,
нет capacity planning в on-demand, масштабирование — задача AWS.
Ты кладёшь карточку — она лежит. Ты спрашиваешь по почте —
картотека отвечает за миллисекунды.

Метафора простая: таблица — как картотека в приёмной. У каждой
карточки один главный ярлык — `lead_id`, по нему карточку
достают мгновенно. Второй ярлык — `email`, по нему ищут
через отдельный указатель, GSI `email-index`. А вот ярлык
`status` в картотеке не заведён — и это решение, а не забывчивость:
по статусу искать картотеку нельзя, там почти все карточки
с одинаковым ярлыком.

## Загадка

Что находит лида по почте за миллисекунды, но не знает,
что такое «статус»?
Ответ — в разделе «Проверка»: ты увидишь его своими глазами,
когда поиск по email вернёт ровно одну карточку.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 06 (Lambda) и 07 (REST API `lesson7-api`,
  id `pwjyhl76p0`, stage `prod` — новые маршруты `/leads`,
  `/leads/{id}`, `/leads/search` добавляются именно в него),
  04 (бюджет) и 05 (CLI/профиль). Код функции — `lambda_function.py`
  рядом.
- Дата прогона: 05.12.2026, ~23:13–23:20 PT. Исполнитель — прямой
  CLI: по плану исполнитель — Codex, но Codex недоступен (модель
  недоступна для ChatGPT-аккаунта; про agy — см. дисклеймер
  [плана](../../aws-study-plan-20-lessons.md)). Бинарь `codex`
  в этом занятии не запускался.
- Наши значения ниже (профиль `hack-temple`, аккаунт `719388800987`,
  регион `us-east-2`, API `pwjyhl76p0`) — пример пройденного пути;
  читатель подставляет свои.

## Шаги

**1. Таблица `lesson8-leads`** (on-demand, `PAY_PER_REQUEST`),
partition key `lead_id` (S). ARN:
`arn:aws:dynamodb:us-east-2:719388800987:table/lesson8-leads`.
Статус `ACTIVE`, 0 items на старте.

**2. GSI `email-index`** — partition key `email` (S),
`ProjectionType: ALL`. Выбор — **email, а не status**:
email почти уникален (высокая кардинальность — поиск возвращает
0–1 лида, селективный Query), а status имеет всего несколько
значений — GSI по нему был бы hot-partition антипаттерном;
фильтрация по status при нашем масштабе делается Scan.

```bash
aws dynamodb create-table --table-name lesson8-leads --attribute-definitions AttributeName=lead_id,AttributeType=S AttributeName=email,AttributeType=S --key-schema AttributeName=lead_id,KeyType=HASH --billing-mode PAY_PER_REQUEST --global-secondary-indexes '[{"IndexName":"email-index","KeySchema":[{"AttributeName":"email","KeyType":"HASH"}],"Projection":{"ProjectionType":"ALL"}}]'
```

**3. IAM-роль `lesson8-lambda-role`** (trust — только
`lambda.amazonaws.com`) + политика `lesson8-lambda-policy`:
только `logs:CreateLogGroup/CreateLogStream/PutLogEvents`
на лог-группу `/aws/lambda/lesson8-leads` и
`dynamodb:PutItem/GetItem/Query/Scan` только на таблицу
`lesson8-leads` и её GSI `email-index`
(`.../table/lesson8-leads` и `.../table/lesson8-leads/index/email-index`).

**4. Функция `lesson8-leads`** (Python 3.12, 128 МБ, timeout 30 с),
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

Дословных строк `create-role` / `create-function` в
[report-full.md](report-full.md) нет: в отчёте §2–§3 — только
trust/policy JSON и квитанции (ARN роли
`arn:aws:iam::719388800987:role/lesson8-lambda-role`, ARN функции
`arn:aws:lambda:us-east-2:719388800987:function:lesson8-leads`) —
[додумка модели: строки команд восстановлены по образцу занятия 06; дословный оригинал не сохранился].
Команды ниже — по образцу
занятия 06 (там они дословны из отчёта занятия 06), с подставленными
именами этого занятия; файлы `trust.json` / `policy.json` — рядом
с этим README (JSON — дословно из report-full.md §2). Имя zip-архива
в отчёте занятия 8 не зафиксировано — здесь оно дано по образцу
занятия 06 (`<имя-функции>.zip`).

```bash
aws iam create-role --role-name lesson8-lambda-role --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name lesson8-lambda-role --policy-name lesson8-lambda-policy --policy-document file://policy.json
# zip-архив для Lambda-деплоя: в отчёте зафиксирован только факт («тот же
# файл, что задеплоен в zip», report-full.md §3); дословная строка команды
# zip в отчёте не зафиксирована [додумка модели: стандартная команда zip восстановлена
# по образцу занятия 06; дословный оригинал не сохранился]. Стандартная
# форма по образцу занятия 06 (имя архива — <имя-функции>.zip),
# выполняется из каталога с lambda_function.py:
zip lesson8-leads.zip lambda_function.py
aws lambda create-function --function-name lesson8-leads --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson8-lambda-role --handler lambda_function.handler --zip-file fileb://lesson8-leads.zip --memory-size 128 --timeout 30
```

**5. Маршруты в существующем REST API `lesson7-api`**
(id `pwjyhl76p0`, stage `prod`): ресурсы `/leads` (`d9m790`),
`/leads/{id}` (`5jmz29`), `/leads/search` (`jhltcd`); методы
`POST /leads`, `GET /leads/{id}`, `GET /leads/search`,
authorization-type `NONE`, Lambda proxy integration на
`lesson8-leads` (timeout 29000 мс). Разрешения на вызов функции
— только от этого API и только эти три метода
(`lesson8-apigw-post-leads`, `lesson8-apigw-get-lead`,
`lesson8-apigw-search`). Передеплой stage `prod`
(deployment `pcuuhy`).

Уточнение: ID дочерних ресурсов (`d9m790`, `5jmz29`,
`jhltcd`) возвращаются их же `create-resource`, а корневой ID
`iaic8njz70` так не получается — это корень API, его читают
`get-resources` (ресурс с `path: "/"`, см. занятие 7). В отчёте
занятия 8 (§4) `iaic8njz70` появляется только как значение
`--parent-id`; команда, которой его прочитали в прогоне,
в отчёте не записана [додумка модели: команда get-resources восстановлена по смыслу; дословный оригинал не сохранился].

```bash
aws apigateway create-resource --rest-api-id pwjyhl76p0 --parent-id iaic8njz70 --path-part leads
aws apigateway put-method --rest-api-id pwjyhl76p0 --resource-id d9m790 --http-method POST --authorization-type NONE
aws apigateway put-integration --rest-api-id pwjyhl76p0 --resource-id d9m790 --http-method POST --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:us-east-2:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-2:719388800987:function:lesson8-leads/invocations
aws lambda add-permission --function-name lesson8-leads --statement-id lesson8-apigw-post-leads --principal apigateway.amazonaws.com --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/POST/leads
aws apigateway create-deployment --rest-api-id pwjyhl76p0 --stage-name prod
aws dynamodb scan --table-name lesson8-leads
aws dynamodb query --table-name lesson8-leads --index-name email-index --key-condition-expression "email = :e" --expression-attribute-values '{":e":{"S":"test-lead-001@example.com"}}'
```

⚠️ **Профиль и регион.** Команды выше приведены дословно из отчёта —
без `--profile`/`--region`. Выполняй все команды AWS CLI этого
занятия с `--profile hack-temple --region us-east-2`, подставляя свои
значения. ID ресурсов API из нашего прогона; у читателя будут свои.

Полный протокол команд и выводов (включая маршруты `GET /leads/{id}`
и `GET /leads/search`) — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файл `policy.json` рядом с этим README содержит account ID
исходного прогона. Перед запуском команд замени плейсхолдеры
на свой account ID:

- **`policy.json` — свой account ID.** В ресурсе лог-группы
  подставь свой account ID вместо `<YOUR_ACCOUNT_ID>`
  (`arn:aws:logs:us-east-2:<YOUR_ACCOUNT_ID>:log-group:/aws/lambda/lesson8-leads:*`),
  и то же — в обоих ресурсах таблицы
  (`arn:aws:dynamodb:us-east-2:<YOUR_ACCOUNT_ID>:table/lesson8-leads`
  и `arn:aws:dynamodb:us-east-2:<YOUR_ACCOUNT_ID>:table/lesson8-leads/index/email-index`;
  в исходном прогоне — `719388800987`). Имя таблицы
  (`lesson8-leads`) и имя индекса (`email-index`) менять не нужно —
  это ресурсы этого занятия, они создаются командой
  `create-table` из «Шагов».
- **Что сломается без замены.** Без замены политика разрешает
  DynamoDB-операции только на таблицу чужого аккаунта — функция
  получит **AccessDenied на PutItem/GetItem** (а также на
  Query/Scan) при обращении к своей таблице, и POST/GET /leads
  не заработают. Политика логов без замены тоже не совпадёт
  с лог-группой функции (`/aws/lambda/lesson8-leads`) —
  функция не сможет писать логи в своём аккаунте.

## Проверка

Endpoint:

```
https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod
```

curl с локальной машины (тестовый лид — синтетика, не PII:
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

Ответ на загадку: картотека находит лида по почте, потому что
у неё есть указатель `email-index`, а по статусу не ищет,
потому что такого указателя нет — и заводить его было бы
ошибкой: все карточки с одним статусом легли бы в одну
партицию. Картотека знает то, что ей задали, — и честно
не знает остального.

## Награда

Живой артефакт: таблица `lesson8-leads`, функция `lesson8-leads`
и маршруты `/leads`, `/leads/{id}`, `/leads/search` в API
`lesson7-api` **ОСТАВЛЕНЫ задеплоенными** (как API занятия 7
и функция занятия 6). Судьба ресурсов: ничего не удаляется —
тестовый лид `lead-001` оставлен в таблице намеренно как след
проверки; при первом боевом использовании — удалить или заменить
реальными данными. Retention логов функции — 7 дней (была `null` —
бессрочно; исправлено `put-retention-policy`, проверено: `7`).

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех тестов). On-demand
Free Tier — 25 ГБ хранения (always-free); наш объём: 1 item,
~0,2 КБ; запросов — единицы (9 curl-вызовов через API +
несколько прямых CLI-чтений таблицы). Lambda-вызовы — единицы,
128 МБ, миллисекунды — в пределах Free Tier. API Gateway —
единицы вызовов из 1 млн/мес Free Tier.

## Приз за уникальную ошибку: «Дубль лида — 409»

Попробуй создать того же лида второй раз — и картотека откажет
дословно:

```
$ POST /leads с тем же lead_id lead-001
{"error": "lead_id already exists"}
HTTP_CODE:409
```

Сохрани отказ дословно. Это приз занятия: доказательство, что
`ConditionExpression attribute_not_exists(lead_id)` работает —
карточка с таким ярлыком уже есть, и вторая не пишется поверх.
А если первая серия curl сразу после деплоя даст на все три
новых маршрута 403 `Missing Authentication Token` — не чини
ничего: подожди 1–2 минуты и повтори. В прогоне так и было:
stage уже указывал на новый deployment `pcuuhy`, методы и
интеграции существовали, а повтор через ~2 минуты дал
200/404 как задумано. Деплой REST API распространяется
не мгновенно — сначала подождать, потом чинить.

## Side comment

Наставник на полях: GSI по `status` не взят не потому, что
статус не нужен, а потому, что у него всего несколько значений.
Индекс по низкокардинальному ключу — это горячая партиция:
все записи с одним статусом ложатся в одно место, и индекс
перестаёт быть индексом. Высокая кардинальность — вот что
делает указатель указателем. Email почти уникален — поэтому
он и стал вторым ключом картотеки.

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
(25 RCU + 25 WCU), а работа идёт в on-demand; пошаговой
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

**«Каталог проектов и лидов с API»** —
таблица лидов + таблица проектов, поиск по email и по
статусу, API для лендинга и для агентов курса; дальше —
SES-дайджест (занятие 15) и капстоун 20. Ядро уже живое:
`POST /leads` пишет, `GET /leads/{id}` читает,
`GET /leads/search?email=` находит.

## Что дальше

Переходи к занятию 09. Картотека помнит лидов, а дальше
ты научишь систему не терять письма — очереди и события.
