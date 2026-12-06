# Занятие 7. API Gateway + Lambda: свой API — полный отчёт

Дата: 05.12.2026 (~23:00–23:10 PT). Аккаунт: ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель: прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована;
бинарь `codex` в этом занятии не запускался).

## 1. Роль и политика

Trust policy (`/tmp/lesson7/trust.json` на локальной машине):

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

Permissions policy (`lesson7-lambda-policy`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
      "Resource": "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson7-hello:*"
    }
  ]
}
```

Квитанции:

```
arn:aws:iam::719388800987:role/lesson7-lambda-role
arn:aws:iam::719388800987:policy/lesson7-lambda-policy
POLICY-ATTACHED
```

Роль не имеет никаких прав, кроме записи логов в свою группу:
ни S3, ни DynamoDB, ни вызовов других сервисов.

## 2. Функция

`lesson7-hello`, Python 3.12, 128 МБ, timeout 30 с, handler
`lambda_function.handler`. Код — в `lambda_function.py` рядом
(тот же файл, что задеплоен в zip).

Квитанция:

```
arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello
```

## 3. REST API

Команды (прямой CLI, регион us-east-2):

```
aws apigateway create-rest-api --name lesson7-api
  -> id pwjyhl76p0
aws apigateway create-resource --parent-id <root> --path-part hello
aws apigateway put-method --http-method GET --authorization-type NONE
aws apigateway put-integration --type AWS_PROXY --integration-http-method POST
  --uri arn:aws:apigateway:us-east-2:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello/invocations
  -> timeoutInMillis 29000, passthroughBehavior WHEN_NO_MATCH
aws lambda add-permission --statement-id lesson7-apigw-invoke
  --principal apigateway.amazonaws.com
  --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/GET/hello
aws apigateway create-deployment --stage-name prod
  -> deployment id uks5h8
```

Выбран stage **`prod`** (один stage; альтернатива `v1` не взята,
чтобы имя совпадало с будущим production-деплоем капстоуна).

Resource policy функции после `add-permission` (проверено
`get-policy`):

```json
{"Version":"2012-10-17","Id":"default","Statement":[{"Sid":"lesson7-apigw-invoke","Effect":"Allow","Principal":{"Service":"apigateway.amazonaws.com"},"Action":"lambda:InvokeFunction","Resource":"arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello","Condition":{"ArnLike":{"AWS:SourceArn":"arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/GET/hello"}}}]}
```

Вызывать функцию через API Gateway может только этот API и
только метод `GET /hello`.

## 4. Проверка hello-world (curl, с локальной машины)

```
$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/hello
{"message": "hello from lesson 7", "lesson": 7}
HTTP_CODE:200

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/goodbye
{"message":"Missing Authentication Token"}
HTTP_CODE:403

$ curl -s -w "\nHTTP_CODE:%{http_code}\n" https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/
{"message":"Missing Authentication Token"}
HTTP_CODE:403
```

В логах функции (`/aws/lambda/lesson7-hello`) — `INIT_START`,
`START RequestId: 7e9f94e6-b0ff-4010-b5ba-2ae8c36d97e8`, `END`:
вызов дошёл до Lambda через API Gateway, ответ вернулся
через proxy-интеграцию. Retention лог-группы поставлена
7 дней (была `null` — бессрочно; исправлено
`put-retention-policy`, проверено: `7`).

Проверка «из браузера» не делалась в этом занятии — её выполняет читатель
(прямой переход по URL; см. долг про CORS в §8).

## 5. Троттлинг (по факту)

`get-stage --rest-api-id pwjyhl76p0 --stage-name prod`:

```json
{
  "deploymentId": "uks5h8",
  "stageName": "prod",
  "cacheClusterEnabled": false,
  "cacheClusterStatus": "NOT_AVAILABLE",
  "methodSettings": {},
  "tracingEnabled": false,
  "createdDate": "2026-12-05T23:01:20-08:00",
  "lastUpdatedDate": "2026-12-05T23:01:20-08:00"
}
```

`methodSettings` пусто — переопределений на метод нет.
Лимиты уровня аккаунта подтверждены `get-account`
(а не взяты из документации — так советует скилл):

```json
{ "burstLimit": 5000, "rateLimit": 10000.0 }
```

То есть steady-state 10 000 RPS, burst 5 000. Порядок применения:
per-client/method (usage plan + API key, только REST) →
per-method → account-level → региональный жёсткий лимит.
Пустой bucket → `429 Too Many Requests`; клиентская обработка —
exponential backoff с jitter, `Retry-After`.

## 6. Авторизация — изучено письменно

Endpoint публичный намеренно (hello-world). Что потребуется,
когда закроем API:

### IAM-авторизация

- Клиент подписывает запрос SigV4 своими AWS-ключами
  (`Authorization: AWS4-HMAC-SHA256 ...`).
- У вызывающего должна быть IAM-политика с
  `execute-api:Invoke` на ARN метода.
- Новых ресурсов в API не создаёт; метод переводится с `NONE`
  на `AWS_IAM` + передеплой stage.
- Для кого: service-to-service внутри AWS, скрипты с ключами.
  Для браузера/публики не подходит (ключи нельзя раздавать).

### Lambda authorizer

- Отдельная Lambda проверяет запрос и возвращает IAM-политику:
  `{ principalId, policyDocument: { Version, Statement: [{
  Action: "execute-api:Invoke", Effect: "Allow"|"Deny",
  Resource: methodArn }] }, context: {...} }`.
- **TOKEN** (legacy): identity source — один заголовок
  (bearer token), кэш по значению токена. Только REST API.
- **REQUEST** (предпочтителен для новых API): identity sources —
  заголовки, query strings, stage vars, `$context`; доступен
  REST + HTTP API. Если любой указанный identity source
  отсутствует/пуст — **401 без вызова Lambda**.
- Кэш политики по умолчанию **TTL 300 с** (0–3600). Кэшированная
  политика применяется ко **всем методам/ресурсам** — это надо
  помнить при разных правах на разные маршруты.
- Что потребуется: новая функция-авторизатор + `put-authorizer`
  + привязка к методу + передеплой. Цена — вызовы авторизатора
  (в пределах Free Tier при нашем масштабе).

### API key + usage plan (только REST API)

- Ключ в заголовке `x-api-key`; usage plan задаёт per-client
  троттлинг и квоты (например, 1000 вызовов/день).
- Что потребуется: `create-api-key` + `create-usage-plan` +
  `create-usage-plan-key` + `update-method` (`apiKeyRequired:
  true`) + передеплой.
- Честно: ключ — **идентификация, а не аутентификация**.
  Ключ можно украсть и использовать; для настоящей защиты
  сочетать с Lambda authorizer или IAM-авторизацией.
- Сам ключ денег не стоит.

### Cognito / JWT

- У REST API нет нативного generic JWT-авторизатора — нужен
  Cognito user pool authorizer или Lambda authorizer.
- У HTTP API есть нативный JWT-авторизатор для любого OIDC IdP
  (настроить `issuer` + `audience` на API, без Lambda).

## 7. Сравнение со скиллом Agent Toolkit

Скилл `aws-serverless` (v8; копия в репо — 215 строк по своему
заголовку) + референс `api-gateway.md` из `skills-src/`.
Отдельного скилла `aws-api-gateway` в каталоге нет — тема
живёт внутри `aws-serverless`.

Совпало:

- Форма proxy-ответа `{statusCode, headers, body}`, `body` —
  JSON-строка: наша функция возвращает именно так; главный
  gotcha 502 (malformed proxy response) обойдён.
- Троттлинг: скилл советует подтвердить лимиты уровня аккаунта,
  а не предполагать дефолт — мы подтвердили (10000/5000).
- CORS при proxy-интеграции — обязанность Lambda (см. долги).

Расхождение (осознанное, по плану):

- Скилл (Step 5 + `api-gateway.md`) по умолчанию рекомендует
  **HTTP API** — до ~70% дешевле за запрос и ниже latency;
  REST — только ради эксклюзивных фич (API keys/usage plans,
  валидация, трансформация VTL, кэширование, canary, WAF,
  private/edge-optimized endpoints, resource policies).
- Мы сделали REST, потому что план занятия — именно REST API,
  маршруты, авторизация, троттлинг. Для будущего лендинг-бэкенда
  без этих фич дешевле будет HTTP API — зафиксировано как
  решение, а не ошибка.
- Дополнительно из скилла: REST integration timeout 29 с
  (у нас `timeoutInMillis: 29000` — дефолт), payload 10 МБ,
  endpoint — Regional по умолчанию (мы не задавали
  edge-optimized).

## 8. Долги

- **CORS.** Функция возвращает только `Content-Type`. Прямой
  переход в браузере работает, но `fetch()` с другого сайта
  будет заблокирован, пока Lambda не вернёт
  `Access-Control-Allow-Origin` (и не обработает `OPTIONS`).
  При proxy-интеграции кнопка «Enable CORS» в консоли не
  применяется — заголовки возвращает сама Lambda. Закрыть,
  когда появится лендинг-фронтенд.
- **Access logging stage не включён** (`accessLogSettings`
  отсутствует в `get-stage`). Включить при первом боевом
  использовании.
- **Per-method троттлинг не задан** — действуют только лимиты
  аккаунта (10000 RPS / 5000 burst).
- **Авторизация отсутствует намеренно** (hello-world).
- **Отрицательный контроль прав роли не делался.** Права узкие
  (только логи своей группы), позитивная проверка есть:
  функция выполняется и пишет только в свою лог-группу.

## 9. Цена

- Траты занятия: **$0.00**. Бюджет `zero-spend-alarm`
  ($0.01/мес): ActualSpend 0.0 — проверено после всех тестов
  (включая 3 curl-вызова через API).
- REST API: платы за сам API нет; оплата за вызовы — Free Tier
  1 млн вызовов/мес в первые 12 мес; наши тесты — единицы.
- Lambda: единицы вызовов, 128 МБ, доли секунды — в пределах
  Free Tier (1 млн вызовов + 400 000 ГБ-с/мес).

## 10. Чистота аккаунта (после занятия)

- Функции: `lesson6-hello`, `lesson7-hello` (только они).
- REST API: `lesson7-api` (`pwjyhl76p0`) — единственный.
- Роли `lesson*`: `lesson6-lambda-role`, `lesson7-lambda-role`.
- Правила EventBridge: только `lesson6-hourly`.
- Бакеты: только `hack-temple-lesson2-s3-20261205`.
- Лишнего не появилось.

## 11. Живые ресурсы после занятия

- Бакет занятия 2 (лендинг + маркеры занятия 6).
- Функция `lesson6-hello` + правило `lesson6-hourly`
  (rate 1 hour, ENABLED).
- API `lesson7-api` stage `prod` + функция `lesson7-hello`
  (живой hello-world занятия 7).

## 12. Идея продукта (бэклог)

**«Бэкенд для лендинга без единого сервера»**: форма на лендинге
→ API Gateway → Lambda → DynamoDB (занятие 8) → SES-дайджест
(занятие 15, капстоун 20). Ядро уже живое: публичный endpoint
отвечает 200.
