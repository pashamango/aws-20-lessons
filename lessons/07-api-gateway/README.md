# Занятие 07 — Парадный вход: свой API без единого сервера

**Уровень 7. Цена: $0.00. Время: 10 минут.
Награда: живой публичный API — endpoint /hello отвечает 200.**

## Зачем

У тебя уже есть функция, которая работает по расписанию. Теперь
дай ей парадный вход: один публичный HTTPS-эндпоинт, за которым
стоит Lambda, без единого сервера. Любой сервис начинается с API —
с двери, в которую стучатся снаружи. Здесь ты ставишь такую дверь:
REST API, маршрут `/hello`, метод `GET`, деплой в stage `prod`.
Дверь без замка — это hello-world, замок будет позже, а пока
главное, что дверь открывается.

Метафора простая: API Gateway — как парадный вход в дом. Внутри —
Lambda, которая отвечает на звонок. Вход один, звонок один,
а дальше — комнаты, которые ты будешь пристраивать в занятиях
08–09: лиды, поиск, очереди.

## Загадка

Что отвечает 200 на `/hello` — и 403 на `/goodbye`, хотя дверь
та же самая?
Ответ — в разделе «Проверка»: ты увидишь оба ответа своими
глазами, когда постучишь в оба адреса.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 06 (Lambda: функция, роль, least privilege),
  04 (бюджет) и 05 (CLI/профиль). Код функции — `lambda_function.py`
  рядом.
- Дата прогона: 05.12.2026, ~23:00–23:10 PT. Исполнитель — прямой
  CLI: по плану исполнитель — Codex, но Codex недоступен (модель
  недоступна для ChatGPT-аккаунта; про agy — см. дисклеймер
  [плана](../../aws-study-plan-20-lessons.md)). Бинарь `codex`
  в этом занятии не запускался.
- Наши значения ниже (профиль `hack-temple`, аккаунт `719388800987`,
  регион `us-east-2`, API `pwjyhl76p0`) — пример пройденного пути;
  читатель подставляет свои.

## Шаги

**1. IAM-роль `lesson7-lambda-role`** (trust — только
`lambda.amazonaws.com`) + политика `lesson7-lambda-policy`: только
`logs:CreateLogGroup/CreateLogStream/PutLogEvents` на лог-группу
`/aws/lambda/lesson7-hello`. ARN роли:
`arn:aws:iam::719388800987:role/lesson7-lambda-role`.
Роль не имеет никаких прав, кроме записи логов в свою группу:
ни S3, ни DynamoDB, ни вызовов других сервисов.

**2. Функция `lesson7-hello`** (Python 3.12, 128 МБ, timeout 30 с):
возвращает JSON `{"message": "hello from lesson 7", "lesson": 7}`
через Lambda proxy integration — `statusCode: 200`, `body` как
JSON-строка. ARN:
`arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello`.
Код — в `lambda_function.py` рядом.

Дословных строк `create-role` / `create-function` в
[report-full.md](report-full.md) нет: в отчёте §1–§2 — только
trust/policy JSON и квитанции (ARN роли
`arn:aws:iam::719388800987:role/lesson7-lambda-role`, ARN функции
`arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello`) —
[додумка модели: строки команд восстановлены по образцу занятия 06; дословный оригинал не сохранился].
Команды ниже — по образцу
занятия 06 (там они дословны из отчёта занятия 06), с подставленными
именами этого занятия; файлы `trust.json` / `policy.json` — рядом
с этим README (JSON — дословно из report-full.md §1). Имя zip-архива
в отчёте занятия 7 не зафиксировано — здесь оно дано по образцу
занятия 06 (`<имя-функции>.zip`).

```bash
aws iam create-role --role-name lesson7-lambda-role --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name lesson7-lambda-role --policy-name lesson7-lambda-policy --policy-document file://policy.json
# zip-архив для Lambda-деплоя: в отчёте зафиксирован только факт («тот же
# файл, что задеплоен в zip», report-full.md §2); дословная строка команды
# zip в отчёте не зафиксирована [додумка модели: стандартная команда zip восстановлена
# по образцу занятия 06; дословный оригинал не сохранился]. Стандартная
# форма по образцу занятия 06 (имя архива — <имя-функции>.zip),
# выполняется из каталога с lambda_function.py:
zip lesson7-hello.zip lambda_function.py
aws lambda create-function --function-name lesson7-hello --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson7-lambda-role --handler lambda_function.handler --zip-file fileb://lesson7-hello.zip --memory-size 128 --timeout 30
```

**3. REST API `lesson7-api`**, id `pwjyhl76p0`: ресурс `/hello`,
метод `GET`, authorization-type `NONE`, Lambda proxy integration
(POST на `.../functions/arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello/invocations`).
Разрешение на вызов функции — только от этого API и только метод
`GET /hello` (`lesson7-apigw-invoke`, `source-arn .../pwjyhl76p0/*/GET/hello`).

**4. Деплой в stage `prod`** (deployment `uks5h8`).

Корневой ресурс своего API ты получаешь сам — командой
`get-resources` (корень — ресурс с `path: "/"`); его `id` и
подставляется в `--parent-id` при создании первого ресурса.
В нашем прогоне корневой ID `iaic8njz70` прочитан из живого API,
а ID ресурса `/hello` `zsuksa` — из живого API 06.12.2026
(`get-resources`); в отчёте занятия 7 ни один из этих ID не зафиксирован — значение `iaic8njz70` впервые появляется
в отчёте занятия 8 (§4) как `--parent-id`, а команда, которой
его прочитали в прогоне, ни в одном из отчётов не записана
[додумка модели: команда get-resources восстановлена по смыслу; дословный оригинал не сохранился].

```bash
aws apigateway get-resources --rest-api-id pwjyhl76p0
aws apigateway create-rest-api --name lesson7-api
aws apigateway create-resource --rest-api-id pwjyhl76p0 --parent-id iaic8njz70 --path-part hello
aws apigateway put-method --rest-api-id pwjyhl76p0 --resource-id zsuksa --http-method GET --authorization-type NONE
aws apigateway put-integration --rest-api-id pwjyhl76p0 --resource-id zsuksa --http-method GET --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:us-east-2:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-2:719388800987:function:lesson7-hello/invocations
aws lambda add-permission --function-name lesson7-hello --statement-id lesson7-apigw-invoke --action lambda:InvokeFunction --principal apigateway.amazonaws.com --source-arn arn:aws:execute-api:us-east-2:719388800987:pwjyhl76p0/*/GET/hello
aws apigateway create-deployment --rest-api-id pwjyhl76p0 --stage-name prod
```

⚠️ **Профиль и регион.** Команды выше приведены дословно из отчёта —
без `--profile`/`--region`. Выполняй все команды AWS CLI этого
занятия с `--profile hack-temple --region us-east-2`, подставляя свои
значения. В отчёте команды даны в сокращённой форме (без `--rest-api-id` /
`--resource-id`); здесь они дополнены до рабочей формы. Флаги
`--function-name` и `--action` в `add-permission` — из записи:
функция `lesson7-hello`, действие `lambda:InvokeFunction`
(подтверждено resource policy функции в report-full.md §3).
У читателя будут свои ID.

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файл `policy.json` рядом с этим README содержит account ID
исходного прогона. Перед запуском команд замени плейсхолдер
на свой account ID:

- **`policy.json` — свой account ID.** В ресурсе лог-группы
  подставь свой account ID вместо `<YOUR_ACCOUNT_ID>`
  (`arn:aws:logs:us-east-2:<YOUR_ACCOUNT_ID>:log-group:/aws/lambda/lesson7-hello:*`;
  в исходном прогоне — `719388800987`). Без замены политика
  разрешает запись логов только в лог-группу чужого аккаунта
  и не совпадёт с лог-группой функции читателя
  (`/aws/lambda/lesson7-hello`) — функция не сможет писать логи
  в своём аккаунте. Имя лог-группы менять не нужно — это имя
  функции этого занятия.

## Проверка

Endpoint:

```
https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/hello
```

curl с локальной машины:

```
$ curl https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/hello
{"message": "hello from lesson 7", "lesson": 7}
HTTP_CODE:200
```

Отрицательный контроль — неверный путь:

```
$ curl https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/goodbye
{"message":"Missing Authentication Token"}
HTTP_CODE:403
```

То же на корне `/` — 403 `Missing Authentication Token`. В логах
функции (`/aws/lambda/lesson7-hello`) — `START`/`END` вызова через
API Gateway: интеграция работает end-to-end, а не только curl.
Проверка «из браузера» — за читателем (прямой переход по
URL работает; см. долг про CORS ниже).

Троттлинг (по факту, не по умолчанию из головы):

- `methodSettings` stage `prod` — пусто (`{}`): переопределений
  на метод нет, действуют лимиты уровня аккаунта.
- Лимиты аккаунта подтверждены вызовом `get-account` (а не взяты
  из документации): **rateLimit 10000 RPS, burstLimit 5000**.
  Порядок применения: per-client/method (usage plan + API key,
  только REST) → per-method → account-level → региональный
  (жёсткий). Пустой bucket → `429 Too Many Requests`.

Ответ на загадку: дверь одна, а комнат за ней — одна. `/hello` —
это комната, которая есть, `/goodbye` — комната, которой нет.
API Gateway не говорит «нет такой комнаты» — он говорит
`Missing Authentication Token`, 403. Неверный путь выглядит
как отказ в доступе, а не как «не найдено». Запомни этот
голос системы: 403 здесь означает «маршрута нет», а не
«тебе нельзя».

## Награда

Живой артефакт: API `lesson7-api`, функция `lesson7-hello` и роль
`lesson7-lambda-role` **ОСТАВЛЕНЫ задеплоенными** (как функция
занятия 6). Судьба ресурсов: ничего не удаляется — API живёт
в stage `prod`, endpoint отвечает 200, retention логов функции —
7 дней. В занятии 08 ты добавишь в этот же API новые маршруты
`/leads`, `/leads/{id}`, `/leads/search` — дверь останется той же,
комнат станет больше.

## Авторизация (изучено письменно)

Публичный endpoint намеренно без авторизации — это hello-world.
Варианты, изученные письменно (подробно — в `report-full.md`):

- **IAM-авторизация** — подпись SigV4 ключами AWS, для
  service-to-service; новых ресурсов не требует, нужна политика
  `execute-api:Invoke` у вызывающего.
- **Lambda authorizer** — TOKEN (legacy, один заголовок) или
  REQUEST (предпочтителен: заголовки, query, stage vars; отсутствующий
  identity source → 401 без вызова Lambda); возвращает IAM-политику;
  кэш по умолчанию 300 с, действует на все методы/ресурсы.
- **API key + usage plan** (только REST) — per-client троттлинг
  и квоты; ключ — идентификация, а не аутентификация, для настоящей
  защиты сочетать с authorizer.
- **Cognito / JWT** — у REST API нет нативного generic JWT
  (нужен Cognito authorizer или Lambda authorizer); нативный JWT —
  у HTTP API.

Ни один вариант денег при нашем масштабе не стоит; каждый требует
передеплоя stage.

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех тестов). REST API без
месячной платы за сам API; оплата — за вызовы: Free Tier 1 млн
вызовов/мес (первые 12 мес), наши тесты — единицы вызовов.
Lambda-вызовы через API — единицы, в пределах Free Tier
(1 млн вызовов + 400 000 ГБ-с в месяц).

## Приз за уникальную ошибку: «Missing Authentication Token»

Постучи в дверь, которой нет, — и система ответит отказом дословно:

```
$ curl https://pwjyhl76p0.execute-api.us-east-2.amazonaws.com/prod/goodbye
{"message":"Missing Authentication Token"}
HTTP_CODE:403
```

То же — на корне `/`. Сохрани отказ дословно. Это приз занятия:
доказательство, что API Gateway отвечает 403 на несуществующий
маршрут, а не 404. Дверь, которой нет, звучит как «тебе нельзя»,
а не как «здесь пусто» — и это голос самой системы, а не твоя
ошибка.

## Side comment

Наставник на полях: скилл по умолчанию рекомендует HTTP API —
до ~70% дешевле за запрос и ниже latency, а REST — только ради
его эксклюзивных фич. Здесь взят REST именно ради этих фич:
API keys/usage plans, валидация, кэширование, canary, WAF.
Для будущего лендинг-бэкенда без этих фич дешевле будет
HTTP API — это решение, а не ошибка, и оно записано.

## Сравнение со скиллом Agent Toolkit

Скилл `aws-serverless` (v8) + референс `api-gateway.md` (см.
`report-full.md`): совпало — форма proxy-ответа
`{statusCode, headers, body}` с JSON-строкой (главный gotcha 502
обойдён); троттлинг проверять по факту, а не предполагать.
Расхождение: скилл по умолчанию рекомендует **HTTP API**
(до ~70% дешевле за запрос, ниже latency), а REST — только ради
его эксклюзивных фич (API keys/usage plans, валидация, кэширование,
canary, WAF). Здесь сделан REST по плану — занятие именно про
авторизацию и троттлинг, то есть про фичи REST. Для будущего
лендинг-бэкенда без этих фич дешевле будет HTTP API.

## Долги

- CORS: функция возвращает только `Content-Type`. Прямой переход
  в браузере работает, но `fetch()` с другого сайта будет
  заблокирован, пока Lambda не вернёт `Access-Control-Allow-Origin`
  (при proxy-интеграции CORS-заголовки — обязанность Lambda,
  кнопка «Enable CORS» в консоли не применяется).
- Access logging stage не включён (`accessLogSettings` нет).
- Per-method троттлинг не задан — действуют только лимиты аккаунта.
- Авторизация отсутствует намеренно (hello-world).
- Отрицательный контроль прав роли не делался (права узкие,
  позитивная проверка есть: функция пишет только в свою лог-группу).

## Идея продукта (в бэклог)

**«Бэкенд для лендинга без единого сервера»** — форма на лендинге →
API Gateway → Lambda → DynamoDB (занятие 8) → SES-дайджест
(занятие 15, капстоун 20). Ядро уже живое: публичный endpoint
отвечает 200.

## Что дальше

Переходи к занятию 08. Дверь стоит, а дальше ты поставишь за ней
первую комнату с памятью — таблицу лидов.
