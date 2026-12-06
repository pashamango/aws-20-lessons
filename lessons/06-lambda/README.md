# Занятие 06 — Lambda: функции без серверов

- **Дата:** 05.12.2026, ~22:34–22:50 PT
- **Аккаунт:** ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** прямой CLI (отклонение, см. ниже). Бинарь `codex` в
  этом занятии не запускался — ни `codex exec`, ни `codex mcp list`, ни `codex --version`.
- **Цена:** $0.00 (ActualSpend $0.0, бюджет `zero-spend-alarm` $0.01, HEALTHY)
- **Статус занятия: ЗАВЕРШЕНО (живой hello-world)** — функция
  `lesson6-hello` + роль `lesson6-lambda-role` + правило `lesson6-hourly`
  **ОСТАВЛЕНЫ включёнными** (как бакет занятия 2): функция реально
  срабатывает каждый час по расписанию и пишет отметки в S3.
  Полный отчёт: `lessons/06-lambda/report-full.md`. Код функции:
  `lessons/06-lambda/lambda_function.py`.

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205` — след
  функции пишется в префикс `lesson6/` этого бакета), 04 (бюджет)
  и 05 (CLI/профиль). Код функции — `lambda_function.py` рядом.

## Что изучали

Функции, триггеры, время жизни, лимиты, слои. Код, который живёт
только в момент вызова, — самый дешёвый бэкенд. Связка занятия:
событие (EventBridge по расписанию) → Lambda → S3 (бакет занятия 2)
→ CloudWatch Logs. Это первый сервис в программе, который работает
сам, без человека: раз в час, навсегда (пока включён).

## Путь выполнения (отклонение от плана)

План требовал исполнителя Codex (через MCP `aws-mcp`). Исполнители
недоступны: модель Codex недоступна для ChatGPT-аккаунта (см. занятие 1),
а про agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md).
**Отклонение: всё сделано напрямую AWS CLI, профиль `hack-temple`.**
Честно зафиксировано, как в занятиях 1–5.

## Шаги и квитанции

| Шаг | Статус | Квитанция |
|-----|--------|-----------|
| 1. Роль `lesson6-lambda-role` + политика `lesson6-lambda-policy` | ✅ least privilege | Trust — только `lambda.amazonaws.com`. Политика: `logs:CreateLogGroup/CreateLogStream/PutLogEvents` только на лог-группу `/aws/lambda/lesson6-hello`; `s3:PutObject` только на `arn:aws:s3:::hack-temple-lesson2-s3-20261205/lesson6/*`. ARN роли: `arn:aws:iam::719388800987:role/lesson6-lambda-role`. Политика перечитана после записи — совпала дословно. |
| 2. Функция `lesson6-hello` | ✅ создана | Python 3.12, 128 МБ, timeout 30 с, handler `lambda_function.handler`, zip 992 байта (один файл). ARN: `arn:aws:lambda:us-east-2:719388800987:function:lesson6-hello`. |
| 3. Ручной вызов | ✅ 200 | `aws lambda invoke` → `StatusCode: 200`, тело `{"statusCode": 200, "body": "hello from lesson 6"}`. В логах: `lesson6-hello invoked at 2026-12-06T06:35:32.965701+00:00 source=manual`. В S3: `lesson6/2026-12-06T06-35-32.965701_00-00.json` (129 байт). REPORT: Duration 314.72 ms, Billed 804 ms (cold start, Init 489.08 ms), Max Memory Used 92 MB. |
| 4. Правило `lesson6-hourly` на rate(5 minutes) | ✅ сработало по расписанию, дважды | Правило создано 06:35:54Z, ENABLED; разрешение `lesson6-events` (`events.amazonaws.com` → `lambda:InvokeFunction`, только от этого правила); цель — функция (FailedEntryCount 0). Срабатывания: **06:35:57Z** (event id `58646d5c-adcf-4059-7426-b51cedd43cfb`, event time 06:35:53Z) и **06:40:57Z** (event id `dfb435f7-3b10-6371-1b8a-7072687c139f`, event time 06:40:53Z) — оба с `source=aws.events`, `detail-type=Scheduled Event`, `resources=[...rule/lesson6-hourly]`. Это не ручные вызовы: у ручного `source=manual`. S3-объекты: `lesson6/2026-12-06T06-35-57.414187_00-00.json` и `lesson6/2026-12-06T06-40-57.360931_00-00.json` (по 148 байт), содержимое второго проверено чтением: `{"source": "aws.events", "detail-type": "Scheduled Event", ...}`. REPORT тёплых вызовов: 41.19 ms / billed 42 ms и 250.32 ms / billed 251 ms. |
| 5. Перевод на rate(1 hour) + retention 7 дней | ✅ живой hello-world | `describe-rule`: Schedule `rate(1 hour)`, State ENABLED. Лог-группа `/aws/lambda/lesson6-hello`, retention 7 дней (проверено `describe-log-groups`). |
| 6. Сравнение со скиллом `aws-serverless` | ✅ письменно | См. раздел ниже. Главное расхождение: скилл рекомендует EventBridge **Scheduler** вместо rules с schedule expression; мы пошли по плану (rule) — зафиксировано как долг. |
| 7. Бюджет | ✅ $0.00 | `zero-spend-alarm`: BudgetLimit 0.01 USD/мес, ActualSpend **0.0 USD**, HEALTHY. |
| 8. Аккаунт не изменился | ✅ только занятие 6 | Единственная функция — `lesson6-hello`; единственное правило — `lesson6-hourly`; единственная lesson-роль — `lesson6-lambda-role`. Бакет занятия 2 на месте, других изменений нет. |

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
⚠️ **Профиль и регион.** Команды ниже приведены дословно из отчёта —
без `--profile`/`--region`. Выполняйте все команды AWS CLI этого
занятия с `--profile hack-temple --region us-east-2`, подставляя свои
значения.
Trust policy и inline-политика роли — в report-full.md §1
(файлы `trust.json`, `policy.json`); zip собирается из
`lambda_function.py` рядом — команда сборки архива и пауза `sleep 15`
перед `create-function` дословно из report-full.md §2 (`sleep 15` —
пауза на распространение роли: без неё `create-function` падает
с «role cannot be assumed»).

Файлы-артефакты: [trust.json](trust.json) и [policy.json](policy.json) — trust policy и inline-политика роли `lesson6-lambda-role` дословно из report-full.md §1, кроме плейсхолдеров в `policy.json` (см. «ОБЯЗАТЕЛЬНЫЕ замены» ниже: исходные значения — в отчёте).

```bash
aws iam create-role --role-name lesson6-lambda-role --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name lesson6-lambda-role --policy-name lesson6-lambda-policy --policy-document file://policy.json
python3 -m zipfile -c lesson6-hello.zip lambda_function.py
sleep 15
aws lambda create-function --function-name lesson6-hello --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson6-lambda-role --handler lambda_function.handler --zip-file fileb://lesson6-hello.zip --memory-size 128 --timeout 30
aws lambda invoke --function-name lesson6-hello --payload "{}" /tmp/lesson6/invoke-out.json
aws events put-rule --name lesson6-hourly --schedule-expression "rate(5 minutes)" --state ENABLED --description "Lesson 6: hourly hello (test at 5 min first)"
aws events put-targets --rule lesson6-hourly --targets "Id=1,Arn=arn:aws:lambda:us-east-2:719388800987:function:lesson6-hello"
aws events put-rule --name lesson6-hourly --schedule-expression "rate(1 hour)" --state ENABLED
aws logs put-retention-policy --log-group-name /aws/lambda/lesson6-hello --retention-in-days 7
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файлы-артефакты рядом с этим README содержат значения исходного
прогона. Перед запуском команд замените плейсхолдеры на свои
значения — как есть файлы не работают: бакета и account ID
плейсхолдеров в AWS не существует.

- **`lambda_function.py` — свой бакет.** Строка
  `BUCKET = "<YOUR_BUCKET_NAME>"`: подставьте имя своего бакета
  из занятия 02 (в исходном прогоне — `hack-temple-lesson2-s3-20261205`).
  Замена делается ДО сборки zip (`python3 -m zipfile ...` в «Ключевых
  командах»): иначе функция будет писать маркеры в несуществующий
  бакет и `PutObject` упадёт.
- **`policy.json` — свой account ID и свой бакет.** В ресурсах
  лог-группы подставьте свой account ID вместо `<YOUR_ACCOUNT_ID>`
  (`arn:aws:logs:us-east-2:<YOUR_ACCOUNT_ID>:log-group:/aws/lambda/lesson6-hello`),
  а в ресурсе S3 — свой бакет вместо `<YOUR_BUCKET_NAME>`
  (`arn:aws:s3:::<YOUR_BUCKET_NAME>/lesson6/*`, тот же бакет, что
  в `lambda_function.py`). Без замены политика разрешает логи и
  запись только в чужие ресурсы — функция не сможет ни писать
  логи в свою лог-группу, ни писать маркеры в S3.

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `lambda invoke` → `StatusCode: 200`, тело `{"statusCode": 200,
  "body": "hello from lesson 6"}`.
- В S3 `lesson6/` появляется объект-маркер (129 байт); в логах
  `/aws/lambda/lesson6-hello` — `lesson6-hello invoked at
  2026-12-06T06:35:32.965701+00:00 source=manual`.
- После `rate(5 minutes)`: два срабатывания по расписанию —
  06:35:57Z и 06:40:57Z, оба с `source=aws.events`,
  `detail-type=Scheduled Event`, S3-объекты по 148 байт.
  Ручной вызов отличается полем `source=manual`.
- `describe-rule` после перевода → Schedule `rate(1 hour)`,
  State ENABLED.
- `describe-log-groups` → лог-группа `/aws/lambda/lesson6-hello`,
  Retention 7.
- Бюджет: ActualSpend **0.0 USD**, HEALTHY.

## Честная математика цены (всё сходится)

При rate(1 hour) — **~720 вызовов/мес**.

| Ресурс | Расход в месяц | Бесплатный лимит | Запас |
|--------|---------------|------------------|-------|
| Запросы Lambda | ~720 | 1 000 000 | ×1388 |
| GB-секунды | ~72 (худший случай: все вызовы как cold start 804 мс × 0.125 ГБ = 72.4 ГБ-с; реально тёплые ~42–251 мс, т.е. ~10–23 ГБ-с) | 400 000 | ×5500 |
| CloudWatch Logs | ~720 записей × ~1 КБ ≈ 0.7 МБ | 5 ГБ | ×7000 |
| S3-объекты lesson6/ | ~720 × ~150 байт ≈ 108 КБ | 5 ГБ | ×46000 |

Вывод: занятие укладывается в Free Tier с запасом в три порядка и
больше. Платных вызовов нет, апгрейда плана не требуется.

Почасовое правило и события EventBridge — честно. Правило
`lesson6-hourly` (`rate(1 hour)`, ENABLED, оставлено включённым)
даёт 720 событий/мес. По прайсу EventBridge $1.00 за 1 000 000
событий ($0.000001 за событие): 720 событий правила занятия 06
плюс 720 событий сборщика капстоуна (занятие 20,
`lesson20-collector-hourly`) — всего 1440 событий/мес, то есть
**$0.00144/мес**, если события тарифицируются сверх тира.
В итоговой цене курса в корневом README ($0.00144/мес) учтены
и 720 событий капстоуна, и 720 событий правила занятия 06. По биллингу на этом аккаунте — $0.00: правило тикает
раз в час и оставлено включённым, списаний нет.

Замечание: lifecycle-правило бакета занятия 2 (`to-glacier-after-30-days`)
действует и на `lesson6/` — отметки старше 30 дней уйдут в Glacier.
Для маркеров это приемлемо (они — след, а не оперативные данные);
если понадобится свежий след — читать объекты моложе 30 дней.

## Сравнение: скилл `aws-serverless` против прямого CLI (по факту)

Скилл — `skills/aws-serverless.md` в этом репо (281 строка, v8,
SKILL.md 215 строк + 10 reference-файлов). Как и `aws-storage`
в занятии 5, это **роутер**, а не пошаговый первый запуск:
собственного hello-world в нём нет (проверено поиском по всем файлам
группы — ни одного упоминания hello-world).

| Требование/рекомендация скилла | CLI-путь занятия 6 | Вердикт |
|---|---|---|
| Step 1: EventBridge-триггер + заявленный non-Node.js runtime → **Event Functions**, `lambda.md` + `event-sources.md` | Именно это и построено: Python 3.12, EventBridge-триггер | Совпадает — решение скилла и плана одно и то же |
| Tier 2: нет traffic/duration/instance-type/pricing-сигнала → **Event Functions · On-Demand** по умолчанию, без вопроса | On-Demand (capacity provider не задавался — это default) | Совпадает |
| Step 4: time-based триггеры (cron, rate) → **EventBridge Scheduler**, а не rules с schedule expression | По плану сделано **rule** `rate(1 hour)` | **Расхождение**: скилл считает Scheduler правильным инструментом для расписаний (retries, max event age, DLQ). Rule работает и проверен, но это не рекомендованный скиллом путь |
| Security baseline: least-privilege execution role per function | Роль только logs на свою группу + PutObject только в `lesson6/` | Совпадает |
| Security baseline: никаких `*` resource policies на Function URLs / API Gateway | Function URL не создавался, публичных эндпоинтов нет | Совпадает (неприменимо) |
| Security baseline: CloudTrail + CloudWatch alarms на errors и throttles | Аларм на ошибки функции **не ставился**; есть только логи + retention 7 дней | Расхождение (долг): аларм на Errors/Throttles — при следующем касании или в занятии 9 |
| `lambda.md`: начинать с 256–512 МБ памяти, тюнить по Max Memory Used (CPU растёт с памятью, over-provisioning часто дешевле) | Взято 128 МБ; Max Memory Used 92 МБ во всех трёх вызовах | Расхождение по букве, не по сути: 92/128 МБ — впритык, но работает; при росте кода память придётся поднять. Скилл начал бы с 256 МБ |
| Duration ceilings: On-Demand — 30 мин/invocation; timeout ставить выше ожидаемого | Timeout 30 с при фактических 41–315 мс | Совпадает, запас ×100 |
| SnapStart (Python 3.12+ поддерживается) как рычаг от cold start | Не включался: cold start 489 мс для часовой задачи неважен | Совпадает по сути (рычаг не нужен) |
| Не гадать факты; лимиты/runtimes — из references | Python 3.12 — актуальный runtime; лимиты взяты из факта (REPORT), а не из памяти | Совпадает |
| Исполнение — через AWS MCP server (рекомендовано) | MCP недоступен (модель Codex недоступна для ChatGPT-аккаунта); прямой CLI | Отклонение исполнителя, зафиксировано |
| Asset `powertools-handler.py` (Logger/Tracer/Metrics/Idempotency) | Хендлер простой, без Powertools; idempotency не нужна (маркеры по времени уникальны) | Не применялось, осознанно |

**Главное открытие сравнения:** скилл не даёт процедуру первого
запуска — он даёт решение (какой form factor, какой capacity
provider, какой EventBridge capability) и отсылает к reference-файлам.
Наш hello-world — процедура плана, а не скилла. При этом скилл
поймал реальное расхождение плана с best practice: Scheduler вместо
rules для расписаний.

## Открытия занятия

1. **Rate-правило срабатывает почти сразу после создания.**
   Правило создано 06:35:54Z, первое событие — уже 06:35:53Z
   (event time) / вызов 06:35:57Z. Rate не ждёт «начала часа» —
   отсчёт идёт от создания правила. Второе срабатывание — ровно
   через 5 минут (06:40:53Z). Это подтверждает, что расписание
   живое, а не «встанет когда-нибудь».
2. **Тёплый вызов в 20 раз дешевле холодного по billed duration:**
   42 мс против 804 мс. При почасовом расписании каждый вызов —
   почти наверняка холодный (час простоя), поэтому честная
   математика считалась по худшему случаю — и всё равно запас ×5500.
3. **Max Memory Used 92 МБ из 128 МБ** — функция живёт впритык
   к лимиту памяти. Пока это только boto3 + json, но любой рост
   (например, парсинг страниц в «ночном сборщике») потребует
   256 МБ — как и советует `lambda.md` скилла.
4. **Событие расписания неотличимо от ручного вызова без поля
   `source`.** Именно поэтому хендлер пишет `source` и
   `detail-type` и в логи, и в S3-объект — доказательство
   срабатывания по расписанию встроено в сам след.

## Идея продукта (в бэклог)

**«Ночной сборщик цен, новостей и лидов»** — Lambda по расписанию
(это занятие) + S3 как след + позже DynamoDB (занятие 8) и SES-дайджест
(занятие 15, капстоун 20). Занятие 6 — это ядро сборщика: расписание
уже тикает, след уже пишется. Следующий шаг продукта — заменить
hello-world на реальный сбор (один источник, один файл) и добавить
аларм на ошибки.

## Долги (не ошибки, а зафиксированные пробелы)

1. Правило расписания сделано как EventBridge **rule**, а скилл
   `aws-serverless` рекомендует **Scheduler** (retries, max event
   age, DLQ) — пересмотреть при занятии 9 (SQS + EventBridge)
   или при первом сбое расписания.
2. Аларм CloudWatch на Errors/Throttles функции не ставился
   (требование security baseline скилла) — добавить при следующем
   касании функции.
3. Память функции 128 МБ при фактических 92 МБ — при росте кода
   поднять до 256 МБ (совет `lambda.md`).
4. Отметки `lesson6/` старше 30 дней уйдут в Glacier по правилу
   бакета занятия 2 — осознанно принято, см. раздел цены.
