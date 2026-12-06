# Занятие 9. SQS + EventBridge — полный отчёт

Дата: 05.12.2026 ~23:19–23:27 PT (06.12.2026 07:19–07:27 UTC).
Аккаунт: 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI
(Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).

## §0. Исходное состояние

```
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws sqs list-queues --queue-name-prefix lesson9     # пусто
$ aws lambda get-function --function-name lesson9-processor
ResourceNotFoundException: Function not found
$ aws iam get-role --role-name lesson9-lambda-role
NoSuchEntity: The role with name lesson9-lambda-role cannot be found.
$ aws events list-rules --name-prefix lesson9          # {"Rules": []}
```

Локальная копия репо сверена с репозиторием курса до начала работ: HEAD `4fe21a7` (занятие 8),
рабочее дерево чистое, уроки 01–08 на месте.

## §1. Очереди

DLQ первой (нужен её ARN для RedrivePolicy основной):

```
$ aws sqs create-queue --queue-name lesson9-queue-dlq
DLQ_URL=https://sqs.us-east-2.amazonaws.com/719388800987/lesson9-queue-dlq
DLQ_ARN=arn:aws:sqs:us-east-2:719388800987:lesson9-queue-dlq

$ aws sqs create-queue --queue-name lesson9-queue --attributes
  '{"RedrivePolicy": "{\"deadLetterTargetArn\": \"<DLQ_ARN>\",
    \"maxReceiveCount\": 3}", "VisibilityTimeout": "60"}'
MAIN_URL=https://sqs.us-east-2.amazonaws.com/719388800987/lesson9-queue

$ aws sqs get-queue-attributes --queue-url $MAIN_URL \
    --attribute-names QueueArn RedrivePolicy VisibilityTimeout
{"Attributes": {
  "QueueArn": "arn:aws:sqs:us-east-2:719388800987:lesson9-queue",
  "RedrivePolicy": "{\"deadLetterTargetArn\":\"arn:aws:sqs:us-east-2:719388800987:lesson9-queue-dlq\",\"maxReceiveCount\":3}",
  "VisibilityTimeout": "60"}}
```

Выбор VisibilityTimeout 60 с — осознанный: таймаут Lambda
30 с, видимость должна его превышать, иначе сообщение
вернётся в очередь до конца обработки и будет обработано
дважды. Дефолт очереди — 30 с, он здесь не подходит.

## §2. IAM-роль

Trust (`lesson9-trust.json`, только `lambda.amazonaws.com`):

```json
{"Version": "2012-10-17", "Statement": [{"Effect": "Allow",
  "Principal": {"Service": "lambda.amazonaws.com"},
  "Action": "sts:AssumeRole"}]}
```

Политика `lesson9-lambda-policy` (inline, `put-role-policy`):

```json
{"Version": "2012-10-17", "Statement": [
  {"Effect": "Allow",
   "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
   "Resource": "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson9-processor:*"},
  {"Effect": "Allow",
   "Action": ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"],
   "Resource": ["arn:aws:sqs:us-east-2:719388800987:lesson9-queue",
                "arn:aws:sqs:us-east-2:719388800987:lesson9-queue-dlq"]}]}
```

```
$ aws iam create-role --role-name lesson9-lambda-role \
    --assume-role-policy-document file://lesson9-trust.json
arn:aws:iam::719388800987:role/lesson9-lambda-role
$ aws iam put-role-policy --role-name lesson9-lambda-role \
    --policy-name lesson9-lambda-policy \
    --policy-document file://lesson9-policy.json
POLICY_OK (проверено get-role-policy — документ совпал дословно)
```

## §3. Функция и триггер

Код — `lambda_function.py` рядом с этим отчётом. Логика:
парсит тело как JSON; `{"poison": true}` → `raise RuntimeError`;
иначе логирует и возвращает `{"statusCode": 200, "processed": N}`.

```
$ sha256sum lambda_function.py
efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49
$ zip lesson9.zip lambda_function.py
shasum -a 256 lesson9.zip
1bc3743dd90d578740b35f95249c2c7bd19918310f08a1b52e3ba2120528ac87

$ aws lambda create-function --function-name lesson9-processor \
    --runtime python3.12 \
    --role arn:aws:iam::719388800987:role/lesson9-lambda-role \
    --handler lambda_function.lambda_handler \
    --zip-file fileb://lesson9.zip --memory-size 128 --timeout 30 \
    --description "Lesson 9 SQS consumer with poison-message DLQ tripwire"
lesson9-processor  arn:aws:lambda:us-east-2:719388800987:function:lesson9-processor
  python3.12  128  30  Pending

$ aws lambda create-event-source-mapping --function-name lesson9-processor \
    --event-source-arn arn:aws:sqs:us-east-2:719388800987:lesson9-queue \
    --batch-size 1
e25dbcbf-6948-4f2b-aedf-5b03c4350d9c  arn:aws:sqs:us-east-2:719388800987:lesson9-queue
  arn:aws:lambda:us-east-2:719388800987:function:lesson9-processor  Creating
```

Примечание редактора (раунд 5): в прогоне zip собирался как
`../lesson9.zip`, а в `create-function` подавался
`fileb:///tmp/lesson9.zip`; копия в `/tmp` и сам zip в репо не
сохранились. Пути выше приведены к файлам репо: команды выполняются
из каталога занятия, zip собирается здесь же из `lambda_function.py`
рядом. sha256 `1bc3743d…` — zip прогона; пересборка из того же
исходника даст тот же состав, но другой sha (в zip пишется время
изменения файла).

Batch size 1 — осознанно: при падении одного сообщения
не блокируется обработка остальных в батче (при batch 10
падение одного роняет весь батч в ретрай).

Заметка: между созданием функции и триггером был выставлен
и сразу снят `put-function-event-invoke-config
--maximum-retry-attempts 0` (`delete-function-event-invoke-config`,
подтверждено `INVOKE_CONFIG_REMOVED`). Он управляет только
async-вызовами Lambda и на SQS event source mapping не
влияет — ретраи здесь задаёт redrive policy очереди.
В итоговой конфигурации его нет.

Ожидание готовности: первая проверка — сразу
`function=Active mapping=Enabled`.

## §4. Hello-world: обычное сообщение

```
$ aws sqs send-message --queue-url .../lesson9-queue \
    --message-body '{"hello": "lesson9", "n": 1}'
551226f2-9518-41fe-a10f-09b603180ecd

# через 20 с:
$ aws sqs get-queue-attributes --queue-url .../lesson9-queue \
    --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible
{"ApproximateNumberOfMessages": "0", "ApproximateNumberOfMessagesNotVisible": "0"}
```

Логи `/aws/lambda/lesson9-processor`:

```
INIT_START Runtime Version: python:3.12.mainlinev2.v86
START RequestId: fd877c79-e298-565c-b948-1ff6ec47e9d3 Version: $LATEST
Received message: {"hello": "lesson9", "n": 1}
Processed OK: {'hello': 'lesson9', 'n': 1}
END RequestId: fd877c79-e298-565c-b948-1ff6ec47e9d3
REPORT RequestId: fd877c79-e298-565c-b948-1ff6ec47e9d3
  Duration: 1.74 ms  Billed Duration: 86 ms
  Memory Size: 128 MB  Max Memory Used: 32 MB  Init Duration: 84.05 ms
```

## §5. Hello-world: отравленное сообщение и DLQ

```
$ aws sqs send-message --queue-url .../lesson9-queue \
    --message-body '{"poison": true, "n": 2}'
2abb4f45-287a-4bd6-82f6-2b577b2422e7
```

Опрос атрибутов обеих очередей каждые 20 с:

```
t+20s  main=0 dlq=0
t+40s  main=0 dlq=0
t+60s  main=0 dlq=0
t+80s  main=0 dlq=0
t+100s main=0 dlq=0
t+120s main=0 dlq=0
t+140s main=0 dlq=0
t+160s main=0 dlq=0
t+180s main=0 dlq=1
```

`main=0` весь период — сообщение невидимо (in-flight)
во время ретраев; `ApproximateNumberOfMessages` считает
только видимые. Появление в DLQ — на t+180с, что сходится
с арифметикой: 3 попытки × ~60 с visibility timeout
(попытка 1 ~t=0, попытка 2 ~t=60, попытка 3 ~t=120,
перемещение в DLQ после истечения видимости третьей
попытки ~t=180). Заявлять о DLQ по таймеру нельзя —
дождались реального `dlq=1`.

Логи функции за тот же период:

```
POISON message detected, failing intentionally   (×3)
[ERROR] RuntimeError: poison message: intentional failure
Traceback (most recent call last):
  File "/var/task/lambda_function.py", line 24, in lambda_handler
    raise RuntimeError("poison message: intentional failure")   (×3)
```

Ровно 3 попытки — maxReceiveCount соблюдён.

```
$ aws sqs receive-message --queue-url .../lesson9-queue-dlq \
    --max-number-of-messages 1 --attribute-names All
Body: {"poison": true, "n": 2}
Attributes.ApproximateReceiveCount: 4

$ aws sqs receive-message --queue-url .../lesson9-queue \
    --max-number-of-messages 1 --wait-time-seconds 2
None
```

ReceiveCount 4 = 3 попытки Lambda + 1 моё чтение из DLQ.
Основная очередь пуста. Отравленное сообщение оставлено
в DLQ (финальное состояние: `ApproximateNumberOfMessages: 1`
в DLQ) как живое доказательство работы redrive.

## §6. EventBridge

Правило на default bus:

```
$ aws events put-rule --name lesson9-test-rule \
    --event-pattern '{"source": ["lesson9.test"], "detail-type": ["lesson9-test"]}' \
    --description "Lesson 9: route lesson9.test events to lesson9-queue"
arn:aws:events:us-east-2:719388800987:rule/lesson9-test-rule

$ aws events put-targets --rule lesson9-test-rule \
    --targets "Id=1,Arn=arn:aws:sqs:us-east-2:719388800987:lesson9-queue"
FailedEntryCount: 0
$ aws events list-targets-by-rule --rule lesson9-test-rule
1  arn:aws:sqs:us-east-2:719388800987:lesson9-queue
```

Политика очереди (Sid `AllowEventBridgeLesson9`) — доступ
EventBridge к очереди без отдельной роли, с защитой от
confused deputy:

```json
{"Version": "2012-10-17", "Statement": [{"Sid": "AllowEventBridgeLesson9",
  "Effect": "Allow", "Principal": {"Service": "events.amazonaws.com"},
  "Action": "sqs:SendMessage",
  "Resource": "arn:aws:sqs:us-east-2:719388800987:lesson9-queue",
  "Condition": {
    "ArnEquals": {"aws:SourceArn": "arn:aws:events:us-east-2:719388800987:rule/lesson9-test-rule"},
    "StringEquals": {"aws:SourceAccount": "719388800987"}}}]}
```

Выставлена через `--cli-input-json` (см. §7 — два прямых
способа упали). Проверено `get-queue-attributes ... Policy` —
документ на месте дословно.

### Тест 1 — провал (честно)

```
$ aws events put-events --entries '[{"Source": "lesson9.test",
    "DetailType": "lesson9-test",
    "Detail": "{\"hello\": \"eventbridge\", \"n\": 3}"}]'
3aa52899-08ac-ac2a-dcca-ac853122fbf6
```

Политики очереди на тот момент ещё не было (см. §7).
Результат: в логах функции — ни одной строки `eventbridge`,
метрика правила `FailedInvocations` — 1.0. Доставка
провалилась, событие потеряно (у цели нет DLQ —
теряется молча, виден только счётчик).

### Тест 2 — успех (после выставления политики)

```
$ aws events put-events --entries '[{"Source": "lesson9.test",
    "DetailType": "lesson9-test",
    "Detail": "{\"hello\": \"eventbridge\", \"n\": 4}"}]'
95be4325-f90b-020d-e56e-2d5595b81c1b
```

Логи функции (через ~25 с):

```
Received message: {"version":"0","id":"95be4325-f90b-020d-e56e-2d5595b81c1b",
  "detail-type":"lesson9-test","source":"lesson9.test",
  "account":"719388800987","time":"2026-12-06T07:25:35Z","region":"us-east-2",
  "resources":[],"detail":{"hello":"eventbridge","n":4}}
Processed OK: {'version': '0', 'id': '95be4325-f90b-020d-e56e-2d5595b81c1b',
  'detail-type': 'lesson9-test', 'source': 'lesson9.test', ...,
  'detail': {'hello': 'eventbridge', 'n': 4}}
```

Очередь после события: `ApproximateNumberOfMessages: 0`.
Метрика правила `Invocations` (последние 10 мин): две точки
`Sum 1.0` — итого 2 вызова на 2 события; `FailedInvocations`
— 1.0 (только первая попытка без политики).

## §7. Сравнение со скиллом Agent Toolkit

Каталог: `skills-src/aws-messaging-and-streaming/SKILL.md`
(v4, 139 строк; компилированная страница `repo/skills/
aws-messaging-and-streaming.md`, 191 строка).
Отдельных сервисных скиллов `amazon-sqs` и
`amazon-eventbridge` в каталоге НЕТ — проверено списком
`skills-src/` (28 скиллов) и `repo/skills/` (28 файлов).
Маршрутизатор на них не ссылается вообще (в отличие от
`aws-database`, ссылающегося на несуществующий
`amazon-dynamodb` — прецедент занятия 8).

Что в скилле есть по нашей теме:

- Обзор messaging vs streaming: сообщение потребляется
  один раз и удаляется, реплея нет, кроме DLQ redrive;
  SQS — task queues/decoupling, EventBridge — маршрутизация
  с content-based фильтрацией, 200+ интеграций.
- «Common Integration Gotchas» — три пункта, прямо
  относящихся к занятию:
  1. SQS system vs user attributes (`AWSTraceHeader` и др.
     — только через `AttributeNames`, не по умолчанию).
  2. EventBridge rule target DLQ + SNS subscription DLQ:
     «Attaching the DLQ alone is not enough — the DLQ
     silently drops messages until its queue policy allows
     the service principal» — рецепт: `PutTargets` +
     SQS policy `Allow sqs:SendMessage` для
     `Service: events.amazonaws.com` с `aws:SourceArn` =
     ARN правила. Мы прожили ровно этот кейс: тест 1
     (§6) упал с `FailedInvocations 1.0` именно из-за
     отсутствия политики очереди; итоговая политика
     выставлена по рецепту скилла дословно.
  3. Service-principal resource policies нуждаются в
     `aws:SourceArn` / `aws:SourceAccount` против
     confused deputy; то же — для trust policies ролей
     EventBridge. Наша политика очереди содержит оба
     условия.
  4. Production-дефолты SQS: long polling 20 с и
     customer-managed KMS вместо дефолтов
     (`ReceiveMessageWaitTimeSeconds=0`, SSE-SQS).
     Мы их не применяли — hello-world; зафиксировано
     как долг в README.

Чего в скилле нет: пошаговой процедуры создания очередей,
ролей, функций и правил — команды брались из прямого CLI
и документации AWS. Вывод, как в занятиях 5–8: процедура
прямым CLI дословно воспроизводит модель скилла, но скилл
как исполнительный инструмент для SQS/EventBridge
в каталоге отсутствует.

Заминка с CLI, зафиксированная для следующих занятий:
`aws sqs set-queue-attributes --attributes Policy={...}`
падает с `ParamValidation` и на многострочном, и на
однострочном JSON (парсер shorthand не принимает значение,
начинающееся с `{` и содержащее кавычки). Рабочий способ —
`--cli-input-json file://...`, где JSON готовит python
(`json.dumps` политики как строки). Это же ограничение
касается любого атрибута со значением-JSON.

## §8. Retention логов

```
$ aws logs put-retention-policy --log-group-name /aws/lambda/lesson9-processor \
    --retention-in-days 7
$ aws logs describe-log-groups --log-group-name-prefix /aws/lambda/lesson9-processor
/aws/lambda/lesson9-processor  7
```

## §9. Цена

```
$ aws budgets describe-budget --account-id 719388800987 \
    --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

ActualSpend 0.0 при лимите $0.01. Математика: SQS —
1 млн запросов/мес бесплатно (наших — десятки: отправки,
опросы атрибутов, чтения); Lambda — 1 млн вызовов/мес
бесплатно (наших — 5: 1 обычное + 3 poison + 1 событие);
EventBridge custom events — $1,00/1 млн, наших 2 события ≈
$0,000002 → $0.00 в счёте. CloudWatch Logs — в пределах
Free Tier (единицы КБ). Траты занятия: $0.00.

## §10. Чистота аккаунта (инвентаризация после занятия)

```
SQS queues:      lesson9-queue, lesson9-queue-dlq
Lambda:          lesson6-hello, lesson7-hello, lesson8-leads, lesson9-processor
EventBridge:     lesson6-hourly (ENABLED), lesson9-test-rule (ENABLED)
IAM roles:       lesson6/7/8/9-lambda-role
DynamoDB:        lesson8-leads
S3 buckets:      hack-temple-lesson2-s3-20261205
EC2 instances:   нет
API Gateways:    pwjyhl76p0 lesson7-api
```

Только ресурсы занятий 2, 6, 7, 8 (живые hello-world) +
занятия 9. Лишнего нет. Живые hello-world проверены
поименно: бакет занятия 2 отвечает (`head-bucket` OK),
`lesson6-hello` Active, `lesson6-hourly` ENABLED,
`lesson7-api` на месте, таблица `lesson8-leads` ACTIVE,
`lesson8-leads` Active.

## §11. Что оставлено живым

- Очереди `lesson9-queue` и `lesson9-queue-dlq`
  (в DLQ — отравленное сообщение `{"poison": true, "n": 2}`,
  `ApproximateNumberOfMessages: 1`).
- Функция `lesson9-processor` + event source mapping
  `e25dbcbf-6948-4f2b-aedf-5b03c4350d9c` (Enabled).
- Правило `lesson9-test-rule` (ENABLED) + политика очереди.
- Retention логов функции — 7 дней.

## §12. Долги

- Long polling 20 с и customer-managed KMS — не включены
  (дефолты short-poll + SSE-SQS); для production — по
  совету скилла.
- У цели правила EventBridge нет собственного DLQ
  (`DeadLetterConfig`) — при сбое доставки событие
  теряется, виден только `FailedInvocations`.
- Отрицательный контроль прав роли не делался.
