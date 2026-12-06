# Занятие 06 — Lambda: функции без серверов. Полный отчёт

- **Дата:** 05.12.2026, ~22:34–22:50 PT (06:34–06:50 UTC 06.12.2026)
- **Аккаунт:** ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована)
- **Цена:** $0.00 (ActualSpend $0.0, бюджет `zero-spend-alarm` $0.01, HEALTHY)
- **Статус: ЗАВЕРШЕНО (живой hello-world)** — функция, роль и правило
  оставлены включёнными; расписание тикает раз в час.
- Краткая запись: `lessons/06-lambda/README.md`. Код: `lessons/06-lambda/lambda_function.py`.

## 0. Исходное состояние (проверено до начала работ)

```
aws sts get-caller-identity --profile hack-temple
→ UserId 719388800987, Account 719388800987, Arn arn:aws:iam::719388800987:root

aws s3api head-bucket --bucket hack-temple-lesson2-s3-20261205
→ BucketArn arn:aws:s3:::hack-temple-lesson2-s3-20261205, BucketRegion us-east-2 — OK

aws lambda get-function --function-name lesson6-hello
→ ResourceNotFoundException: Function not found
aws iam get-role --role-name lesson6-lambda-role
→ NoSuchEntity: The role with name lesson6-lambda-role cannot be found.
aws events describe-rule --name lesson6-hourly
→ ResourceNotFoundException: Rule lesson6-hourly does not exist on EventBus default.
```

Чистый старт: ресурсов занятия 6 в аккаунте не было.

## 1. IAM-роль и политика (least privilege)

Trust policy (`/tmp/lesson6/trust.json` на локальной машине):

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

Inline-политика `lesson6-lambda-policy` (`/tmp/lesson6/policy.json`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
      "Resource": [
        "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson6-hello",
        "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson6-hello:*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": ["s3:PutObject"],
      "Resource": "arn:aws:s3:::hack-temple-lesson2-s3-20261205/lesson6/*"
    }
  ]
}
```

Команды и квитанции:

```
aws iam create-role --role-name lesson6-lambda-role --assume-role-policy-document file://trust.json
→ arn:aws:iam::719388800987:role/lesson6-lambda-role

aws iam put-role-policy --role-name lesson6-lambda-role --policy-name lesson6-lambda-policy --policy-document file://policy.json
→ POLICY-OK

aws iam get-role-policy --role-name lesson6-lambda-role --policy-name lesson6-lambda-policy
→ PolicyDocument совпал с отправленным дословно (перечитан после записи)
```

Отрицательный контроль (как в занятии 1) здесь не делался: права роли
намеренно узкие, а попытка выйти за них — это отдельный тест; вместо
этого проверено позитивно: функция реально пишет только в свой
префикс и только в свою лог-группу (шаги 3–4), а других прав у роли нет.

## 2. Функция lesson6-hello

Код — `lessons/06-lambda/lambda_function.py` (992 байта, один файл,
Python 3.12, только `boto3` из рантайма, без внешних зависимостей).
Хендлер: берёт текущее время UTC, пишет `source`/`detail-type` события
в CloudWatch Logs, кладёт JSON-маркер в `s3://hack-temple-lesson2-s3-20261205/lesson6/<время>.json`,
возвращает `{"statusCode": 200, "body": "hello from lesson 6"}`.

```
python3 -m py_compile /tmp/lesson6/lambda_function.py → PY-OK
python3 -m zipfile -c lesson6-hello.zip lambda_function.py → 1 файл, 992 байта
sleep 15  (пауза на распространение роли — без неё create-function падает с "role cannot be assumed")

aws lambda create-function --function-name lesson6-hello --runtime python3.12 \
  --role arn:aws:iam::719388800987:role/lesson6-lambda-role \
  --handler lambda_function.handler --zip-file fileb://lesson6-hello.zip \
  --memory-size 128 --timeout 30
→ {"FunctionArn": "arn:aws:lambda:us-east-2:719388800987:function:lesson6-hello",
    "Runtime": "python3.12", "MemorySize": 128, "Timeout": 30,
    "Role": "arn:aws:iam::719388800987:role/lesson6-lambda-role"}
```

## 3. Ручной вызов

```
aws lambda invoke --function-name lesson6-hello --payload "{}" /tmp/lesson6/invoke-out.json
→ {"StatusCode": 200, "ExecutedVersion": "$LATEST"}
→ тело: {"statusCode": 200, "body": "hello from lesson 6"}

aws s3api list-objects-v2 --bucket hack-temple-lesson2-s3-20261205 --prefix lesson6/
→ [{"Key": "lesson6/2026-12-06T06-35-32.965701_00-00.json", "Size": 129}]

Логи /aws/lambda/lesson6-hello:
  INIT_START Runtime Version: python:3.12.mainlinev2.v86
  START RequestId: 61861c96-d00a-4287-8b75-6fad58cac45d Version: $LATEST
  lesson6-hello invoked at 2026-12-06T06:35:32.965701+00:00 source=manual detail-type=
  event: {}
  wrote s3://hack-temple-lesson2-s3-20261205/lesson6/2026-12-06T06-35-32.965701_00-00.json
  END RequestId: 61861c96-d00a-4287-8b75-6fad58cac45d
  REPORT RequestId: 61861c96-d00a-4287-8b75-6fad58cac45d  Duration: 314.72 ms
    Billed Duration: 804 ms  Memory Size: 128 MB  Max Memory Used: 92 MB  Init Duration: 489.08 ms
```

## 4. Расписание: rate(5 minutes) → проверка → rate(1 hour)

Создание правила (06:35:54Z):

```
aws events put-rule --name lesson6-hourly --schedule-expression "rate(5 minutes)" \
  --state ENABLED --description "Lesson 6: hourly hello (test at 5 min first)"
aws lambda add-permission --function-name lesson6-hello --statement-id lesson6-events \
  --action lambda:InvokeFunction --principal events.amazonaws.com \
  --source-arn arn:aws:events:us-east-2:719388800987:rule/lesson6-hourly
→ {"Sid":"lesson6-events","Effect":"Allow","Principal":{"Service":"events.amazonaws.com"},
    "Action":"lambda:InvokeFunction",
    "Resource":"arn:aws:lambda:us-east-2:719388800987:function:lesson6-hello",
    "Condition":{"ArnLike":{"AWS:SourceArn":"arn:aws:events:us-east-2:719388800987:rule/lesson6-hourly"}}}
aws events put-targets --rule lesson6-hourly \
  --targets "Id=1,Arn=arn:aws:lambda:us-east-2:719388800987:function:lesson6-hello"
→ {"FailedEntryCount": 0, "FailedEntries": []}
aws events describe-rule --name lesson6-hourly
→ {"Arn": "arn:aws:events:us-east-2:719388800987:rule/lesson6-hourly",
    "Schedule": "rate(5 minutes)", "State": "ENABLED"}
```

Замечание по ходу: первый вывод `put-rule` с `--query "{RuleArn:Arn,...}"`
вернул null-поля — моя ошибка в JMESPath (поле называется `RuleArn`,
а не `Arn`); само правило при этом создалось, что подтверждено
повторным `describe-rule`. Ошибка только в запросе вывода, не в ресурсе.

Проверка в 06:42:44Z (через ~7 минут после создания правила):

```
S3 lesson6/:
  lesson6/2026-12-06T06-35-32.965701_00-00.json  (ручной вызов)
  lesson6/2026-12-06T06-35-57.414187_00-00.json  (расписание)
  lesson6/2026-12-06T06-40-57.360931_00-00.json  (расписание)

Логи:
  lesson6-hello invoked at 2026-12-06T06:35:32.965701+00:00 source=manual detail-type=
  lesson6-hello invoked at 2026-12-06T06:35:57.414187+00:00 source=aws.events detail-type=Scheduled Event
    event: {"version": "0", "id": "58646d5c-adcf-4059-7426-b51cedd43cfb",
      "detail-type": "Scheduled Event", "source": "aws.events",
      "account": "719388800987", "time": "2026-12-06T06:35:53Z", "region": "us-east-2",
      "resources": ["arn:aws:events:us-east-2:719388800987:rule/lesson6-hourly"], "detail": {}}
  lesson6-hello invoked at 2026-12-06T06:40:57.360931+00:00 source=aws.events detail-type=Scheduled Event
    event: {"version": "0", "id": "dfb435f7-3b10-6371-1b8a-7072687c139f",
      "detail-type": "Scheduled Event", "source": "aws.events",
      "account": "719388800987", "time": "2026-12-06T06:40:53Z", "region": "us-east-2",
      "resources": ["arn:aws:events:us-east-2:719388800987:rule/lesson6-hourly"], "detail": {}}
```

Два срабатывания по расписанию с интервалом ровно 5 минут, оба —
с `source=aws.events` и ссылкой на правило. Ручной вызов отличается
полем `source=manual`. Доказательство срабатывания именно от расписания,
а не от человека, — в самом событии.

Содержимое S3-объекта расписания (прочитано через `get-object`):

```json
{"lesson": 6, "function": "lesson6-hello", "time_utc": "2026-12-06T06:40:57.360931+00:00", "source": "aws.events", "detail-type": "Scheduled Event"}
```

REPORT тёплых вызовов:

```
REPORT RequestId: 54d4bea5-7359-4758-beda-bba7476eb799  Duration: 41.19 ms
  Billed Duration: 42 ms  Memory Size: 128 MB  Max Memory Used: 92 MB
REPORT RequestId: 3a42f843-f160-44a0-b5ad-df99dfbcbe9b  Duration: 250.32 ms
  Billed Duration: 251 ms  Memory Size: 128 MB  Max Memory Used: 92 MB
```

Перевод на боевой режим и retention:

```
aws events put-rule --name lesson6-hourly --schedule-expression "rate(1 hour)" --state ENABLED
aws events describe-rule --name lesson6-hourly
→ {"Schedule": "rate(1 hour)", "State": "ENABLED"}

aws logs put-retention-policy --log-group-name /aws/lambda/lesson6-hello --retention-in-days 7
→ RETENTION-OK
aws logs describe-log-groups --log-group-name-prefix /aws/lambda/lesson6-hello
→ [{"Name": "/aws/lambda/lesson6-hello", "Retention": 7}]
```

## 5. Честная математика цены

При rate(1 hour): ~720 вызовов/мес (24 × 30).

- Запросы: 720 из 1 000 000 бесплатных (×1388 запас).
- GB-секунды: худший случай — все вызовы холодные, billed 804 мс:
  720 × 0.804 с × 0.125 ГБ = **72.4 ГБ-с** из 400 000 (×5500 запас).
  Реалистично (тёплые 42–251 мс): ~10–23 ГБ-с.
- CloudWatch Logs: ~720 вызовов × ~1 КБ ≈ 0.7 МБ/мес из 5 ГБ.
- S3: ~720 объектов × ~150 байт ≈ 108 КБ/мес из 5 ГБ.
- Итог: **$0.00**, запас минимум в три порядка по каждой метрике.
  Если что-то не сходится — см. REPORT выше: все числа из факта,
  а не из документации.

Нюанс: lifecycle-правило бакета занятия 2 (`to-glacier-after-30-days`)
распространяется и на `lesson6/` — маркеры старше 30 дней уйдут
в Glacier. Принято осознанно: маркеры — след, а не оперативные данные.

## 6. Бюджет и чистота аккаунта

```
aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm --region us-east-1
→ {"Limit": "0.01", "Actual": "0.0", "Health": {"Status": "HEALTHY",
    "LastUpdatedTime": "2026-12-05T19:56:17.640000-08:00"}}

aws lambda list-functions → lesson6-hello (единственная)
aws events list-rules → lesson6-hourly (единственное)
aws iam list-roles (фильтр lesson*) → lesson6-lambda-role (единственная)
```

Лишнего в аккаунте не появилось. Бакет занятия 2 на месте.

## 7. Сравнение со скиллом aws-serverless (подробно)

Источник: `skills/aws-serverless.md` (281 строка, v8; SKILL.md 215 строк,
10 reference-файлов, 1 asset) + `references/lambda.md` (191 строка)
в исходниках скилла. Скилл — роутер serverless-решений, собственного
hello-world нет (поиск по всем файлам группы: ни одного упоминания
hello-world; единственный «hello» — incidental `"hello, world"` в
примере парсинга в `sql-logs-traces.md` скилла `aws-observability`).

Что совпало:

- Step 1 (direct route): EventBridge-триггер + заявленный non-Node.js
  runtime (Python 3.12) → Event Functions; конфигурация — `lambda.md`,
  триггер — `event-sources.md`. Именно это построено.
- Tier 2: нет traffic/duration/instance-type/pricing-сигнала →
  Event Functions · On-Demand по умолчанию. Capacity provider не
  задавался — это и есть default.
- Security baseline: least-privilege execution role per function —
  роль только logs на свою группу + PutObject только в `lesson6/`.
- Security baseline: никаких `*` resource policies на Function URLs —
  Function URL не создавался.
- Duration ceilings: On-Demand — 30 мин/invocation; наш timeout 30 с
  при фактических 41–315 мс — запас ×100.
- «Не гадать факты»: runtime Python 3.12 — актуальный; лимиты и цены
  посчитаны из REPORT, а не из памяти.
- SnapStart не включался осознанно: Python 3.12 его поддерживает,
  но cold start 489 мс для часовой задачи неважен.

Что разошлось (зафиксировано как долги, см. README):

1. **Step 4 скилла: time-based триггеры → EventBridge Scheduler,
   а не rules с schedule expression.** Мы сделали rule по плану.
   Scheduler даёт retries, maximum event age и DLQ — у rule этого нет.
2. **Security baseline: CloudWatch alarms на errors и throttles.**
   Аларм не ставился; есть только логи + retention 7 дней.
3. **`lambda.md`: начинать с 256–512 МБ памяти** (CPU растёт с памятью,
   over-provisioning часто дешевле; тюнить по Max Memory Used).
   Мы взяли 128 МБ; Max Memory Used 92 МБ во всех трёх вызовах —
   работает, но впритык. При росте кода — поднять до 256 МБ.
4. **Исполнение через AWS MCP server** (рекомендовано скиллом) —
   недоступно (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована). Прямой CLI.
5. **Asset `powertools-handler.py`** (Logger/Tracer/Metrics/Idempotency)
   не использовался: хендлер простой, idempotency не нужна —
   маркеры по времени уникальны.

Вывод сравнения: скилл не заменяет процедуру hello-world — он даёт
решение и отсылает к reference-файлам. Но он поймал реальное
расхождение плана с best practice (Scheduler вместо rules).

## 8. Оговорки

1. Отклонение исполнителя: прямой CLI вместо Codex/MCP — зафиксировано,
   как в занятиях 1–5.
2. Ошибка в JMESPath при первом выводе `put-rule` (`RuleArn` вместо
   `Arn`) — только в запросе вывода, ресурс создался; подтверждено
   повторным `describe-rule`.
3. Отрицательный контроль прав роли (попытка выйти за least privilege)
   не делался — см. раздел 1: права узкие, позитивная проверка есть.
4. Первое срабатывание rate-правила пришло почти сразу после создания
   (event time 06:35:53Z при создании правила 06:35:54Z) — отсчёт rate
   идёт от создания, а не от начала часа; это нормальное поведение
   EventBridge, а не ошибка.
