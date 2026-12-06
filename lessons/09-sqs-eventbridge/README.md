# Занятие 09 — Почта, которая не теряет писем: очереди и события

**Уровень 9. Цена: $0.00. Время: 8 минут.
Награда: живая очередь с DLQ — обычное сообщение обрабатывается, отравленное лежит в DLQ как доказательство.**

## Зачем

До сих пор каждый вызов был прямым: постучал — ответили.
А что, если обработчик упал? Письмо должно не исчезнуть,
а вернуться — и попробовать ещё раз. А если оно отравлено
и падает всегда — лечь в отдельный ящик, где его разберёт
человек. Это занятие — про надёжность: очередь SQS,
dead-letter очередь, правило EventBridge и обработчик,
который честно падает на отравленном сообщении.
Надёжность — это когда потерянное письмо невозможно:
оно либо доставлено, либо лежит в ящике для разбора.

Метафора простая: очередь — как почтовый ящик с возвратом.
Обычное письмо почтальон вручает и уходит. Письмо, которое
не вручается, возвращается в отделение — три раза. После
третьего раза его кладут в отдельный ящик «недоставленное»,
а не выбрасывают. Этот ящик называется DLQ, и в нём —
главный артефакт занятия.

## Загадка

Что трижды пытается доставить одно письмо, а потом кладёт
его в отдельный ящик — и считает это победой, а не поражением?
Ответ — в разделе «Проверка»: ты увидишь его своими глазами,
когда отравленное сообщение появится в DLQ ровно после трёх
попыток.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 06 (Lambda), 04 (бюджет) и 05 (CLI/профиль).
  Код функции — `lambda_function.py` рядом.
- Дата прогона: 05.12.2026, ~23:19–23:27 PT. Исполнитель — прямой
  CLI: по плану исполнитель — agy, но Codex недоступен (модель
  недоступна для ChatGPT-аккаунта; про agy — см. дисклеймер
  [плана](../../aws-study-plan-20-lessons.md)). Бинарь `codex`
  в этом занятии не запускался.
- Наши значения ниже (профиль `hack-temple`, аккаунт `719388800987`,
  регион `us-east-2`) — пример пройденного пути; читатель
  подставляет свои.

## Шаги

**1. Очередь `lesson9-queue`** (standard). URL:
`https://sqs.us-east-2.amazonaws.com/719388800987/lesson9-queue`,
ARN: `arn:aws:sqs:us-east-2:719388800987:lesson9-queue`.
`VisibilityTimeout` — 60 с (осознанно выше таймаута Lambda
30 с: иначе сообщение могло бы вернуться в очередь раньше,
чем обработчик закончит, и обработаться дважды).

**2. DLQ `lesson9-queue-dlq`** — первой, потому что её ARN нужен
для RedrivePolicy основной очереди. URL:
`https://sqs.us-east-2.amazonaws.com/719388800987/lesson9-queue-dlq`,
ARN: `arn:aws:sqs:us-east-2:719388800987:lesson9-queue-dlq`.
Redrive policy основной очереди:
`{"deadLetterTargetArn": "<DLQ>", "maxReceiveCount": 3}` —
после 3 неудачных получений сообщение уходит в DLQ.

**3. IAM-роль `lesson9-lambda-role`** (trust — только
`lambda.amazonaws.com`) + политика `lesson9-lambda-policy`:
только `logs:CreateLogGroup/CreateLogStream/PutLogEvents`
на лог-группу `/aws/lambda/lesson9-processor` и
`sqs:ReceiveMessage/DeleteMessage/GetQueueAttributes`
только на эти две очереди.

**4. Функция `lesson9-processor`** (Python 3.12, 128 МБ, timeout 30 с),
ARN: `arn:aws:lambda:us-east-2:719388800987:function:lesson9-processor`.
Код — в `lambda_function.py` рядом (тот же файл, что в zip;
sha256 `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49`,
zip sha256 `1bc3743dd90d578740b35f95249c2c7bd19918310f08a1b52e3ba2120528ac87`).
Обычное сообщение обрабатывает и логирует; сообщение
с `{"poison": true}` намеренно падает с
`RuntimeError("poison message: intentional failure")`.
Event source mapping (UUID `e25dbcbf-6948-4f2b-aedf-5b03c4350d9c`,
batch size 1, state `Enabled`) связывает очередь и функцию.
Batch size 1 — осознанно: при падении одного сообщения
не блокируется обработка остальных в батче.

**5. Правило EventBridge `lesson9-test-rule`** на default bus,
ARN: `arn:aws:events:us-east-2:719388800987:rule/lesson9-test-rule`,
state `ENABLED`. Event pattern:
`{"source": ["lesson9.test"], "detail-type": ["lesson9-test"]}`.
Цель — `lesson9-queue` (target Id 1, без роли: доступ дан
политикой самой очереди, см. шаг 6).

**6. Политика очереди `lesson9-queue`** (Sid `AllowEventBridgeLesson9`):
`Allow sqs:SendMessage` для `Service: events.amazonaws.com`
с условиями `ArnEquals aws:SourceArn = <ARN правила>`
и `StringEquals aws:SourceAccount = 719388800987` —
защита от confused deputy по скиллу (см. «Сравнение со скиллом»).
Политика очереди (JSON) — в report-full.md §6; выставляется только
через `--cli-input-json` (прямой `--attributes Policy={...}` падает
с `ParamValidation`).

```bash
# Команды выполняются из каталога занятия (lessons/09-sqs-eventbridge/):
# zip собирается здесь же, из lambda_function.py рядом.
zip lesson9.zip lambda_function.py
aws sqs create-queue --queue-name lesson9-queue-dlq
# <DLQ_ARN> в следующей команде — литеральный плейсхолдер: значение
# подставляется из вывода предыдущей команды (report-full.md §1:
# DLQ_ARN=arn:aws:sqs:us-east-2:719388800987:lesson9-queue-dlq).
aws sqs create-queue --queue-name lesson9-queue --attributes '{"RedrivePolicy": "{\"deadLetterTargetArn\": \"<DLQ_ARN>\", \"maxReceiveCount\": 3}", "VisibilityTimeout": "60"}'
# Роль lesson9-lambda-role (report-full.md §2; файлы trust.json /
# policy.json — рядом с этим README; в прогоне файлы назывались
# lesson9-trust.json / lesson9-policy.json, в репо они переименованы):
aws iam create-role --role-name lesson9-lambda-role --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name lesson9-lambda-role --policy-name lesson9-lambda-policy --policy-document file://policy.json
aws lambda create-function --function-name lesson9-processor --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson9-lambda-role --handler lambda_function.lambda_handler --zip-file fileb://lesson9.zip --memory-size 128 --timeout 30 --description "Lesson 9 SQS consumer with poison-message DLQ tripwire"
aws lambda create-event-source-mapping --function-name lesson9-processor --event-source-arn arn:aws:sqs:us-east-2:719388800987:lesson9-queue --batch-size 1
aws events put-rule --name lesson9-test-rule --event-pattern '{"source": ["lesson9.test"], "detail-type": ["lesson9-test"]}' --description "Lesson 9: route lesson9.test events to lesson9-queue"
aws events put-targets --rule lesson9-test-rule --targets "Id=1,Arn=arn:aws:sqs:us-east-2:719388800987:lesson9-queue"
```

⚠️ **Профиль и регион.** Команды выше приведены дословно из отчёта —
без `--profile`/`--region`. Выполняй все команды AWS CLI этого
занятия, включая команды раздела «Проверка», с `--profile hack-temple
--region us-east-2`, подставляя свои значения.

Примечание редактора: в прогоне zip собирался как
`../lesson9.zip`, а в `create-function` подавался
`fileb:///tmp/lesson9.zip`; копия в `/tmp` и сам zip в репо не
сохранились. Пути выше приведены к файлам репо: zip собирается в
каталоге занятия из `lambda_function.py` рядом. sha256 zip прогона —
`1bc3743dd90d578740b35f95249c2c7bd19918310f08a1b52e3ba2120528ac87`
(см. «Шаги», п. 4); пересборка из того же исходника даст тот
же состав, но другой sha (в zip пишется время изменения файла).

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файл `policy.json` рядом с этим README содержит account ID
исходного прогона. Перед запуском команд замени плейсхолдеры
на свой account ID:

- **`policy.json` — свой account ID.** В ресурсе лог-группы
  подставь свой account ID вместо `<YOUR_ACCOUNT_ID>`
  (`arn:aws:logs:us-east-2:<YOUR_ACCOUNT_ID>:log-group:/aws/lambda/lesson9-processor:*`),
  и то же — в обоих ресурсах очередей
  (`arn:aws:sqs:us-east-2:<YOUR_ACCOUNT_ID>:lesson9-queue` и
  `arn:aws:sqs:us-east-2:<YOUR_ACCOUNT_ID>:lesson9-queue-dlq`;
  в исходном прогоне — `719388800987`). Имена очередей
  (`lesson9-queue`, `lesson9-queue-dlq`) менять не нужно — это
  ресурсы этого занятия, они создаются командами `create-queue`
  из «Шагов».
- **Что сломается без замены.** Без замены политика разрешает
  SQS-операции только на очереди чужого аккаунта — функция не
  сможет читать сообщения из своей очереди (`ReceiveMessage` /
  `DeleteMessage` будут отклонены), и обработка встанет.
  Политика логов без замены тоже не совпадёт с лог-группой
  функции (`/aws/lambda/lesson9-processor`) — функция не сможет
  писать логи в своём аккаунте.

## Проверка

Обычное сообщение:

```
$ aws sqs send-message --queue-url .../lesson9-queue \
    --message-body '{"hello": "lesson9", "n": 1}'
551226f2-9518-41fe-a10f-09b603180ecd
```

Логи функции (`/aws/lambda/lesson9-processor`):

```
START RequestId: fd877c79-e298-565c-b948-1ff6ec47e9d3
Received message: {"hello": "lesson9", "n": 1}
Processed OK: {'hello': 'lesson9', 'n': 1}
END RequestId: fd877c79-e298-565c-b948-1ff6ec47e9d3
REPORT ... Duration: 1.74 ms  Billed Duration: 86 ms  Memory Size: 128 MB  Max Memory Used: 32 MB
```

Атрибуты очереди после обработки:
`ApproximateNumberOfMessages: 0`,
`ApproximateNumberOfMessagesNotVisible: 0` — сообщение
обработано и удалено.

Отравленное сообщение:

```
$ aws sqs send-message --queue-url .../lesson9-queue \
    --message-body '{"poison": true, "n": 2}'
2abb4f45-287a-4bd6-82f6-2b577b2422e7
```

Опрос атрибутов каждые 20 с: `main=0 dlq=0` до t+160с
(сообщение в полёте — невидимо во время ретраев),
на t+180с — `main=0 dlq=1`. В логах ровно 3 строки
`POISON message detected, failing intentionally` и 3
`[ERROR] RuntimeError: poison message: intentional failure`
с трейсбеком — три попытки, как задумано
(maxReceiveCount 3, цикл ~60 с на visibility timeout).

Чтение из DLQ:

```
$ aws sqs receive-message --queue-url .../lesson9-queue-dlq ...
{"poison": true, "n": 2}    ApproximateReceiveCount: 4
```

ReceiveCount 4 = 3 попытки Lambda + 1 моё чтение из DLQ.
Основная очередь при этом пуста (`receive-message` → `None`).
Отравленное сообщение **оставлено в DLQ** как живое
доказательство — это и есть назначение dead-letter очереди.

EventBridge (первая попытка — честный провал, см. «Заминка» ниже):

```
$ aws events put-events --entries '[{"Source": "lesson9.test",
    "DetailType": "lesson9-test",
    "Detail": "{\"hello\": \"eventbridge\", \"n\": 4}"}]'
95be4325-f90b-020d-e56e-2d5595b81c1b
```

Логи функции:

```
Received message: {"version":"0","id":"95be4325-f90b-020d-e56e-2d5595b81c1b",
  "detail-type":"lesson9-test","source":"lesson9.test",
  "account":"719388800987","time":"2026-12-06T07:25:35Z","region":"us-east-2",
  "resources":[],"detail":{"hello":"eventbridge","n":4}}
Processed OK: {...}
```

Очередь после события: `ApproximateNumberOfMessages: 0`.
Метрика правила: `Invocations` — 2 вызова суммарно
(два put-events), `FailedInvocations` — 1.0 (первая
попытка без политики очереди, см. «Заминку»).

**Заминка (честно):** первый `put-events` (EventId
`3aa52899-08ac-ac2a-dcca-ac853122fbf6`) до очереди не дошёл:
в логах функции — ни строки, метрика `FailedInvocations`
правила — 1.0. Причина: политика очереди ещё не была
выставлена — первый `set-queue-attributes` упал с
`ParamValidation` (CLI не парсит многострочный JSON в
`--attributes Policy={...}`), а второй — с той же ошибкой
на однострочном JSON. Сработало только
`--cli-input-json file://...` (политика готовится через
python `json.dumps`). Вывод: `set-queue-attributes`
с JSON-политикой — только через `--cli-input-json`;
без политики очереди EventBridge молча роняет доставку
(нет DLQ у цели — сообщение просто теряется, виден
только счётчик `FailedInvocations`). Это ровно тот
кейс, о котором предупреждает скилл (см. ниже).

Ответ на загадку: почта, которая не теряет писем, — это
очередь с DLQ. Три попытки — это не упрямство, а договор:
сообщение получает три шанса, а потом переезжает в ящик
для разбора, где его видит человек. Победа здесь — не
«доставлено любой ценой», а «ничего не потеряно».

## Награда

Живой артефакт: очереди `lesson9-queue` и `lesson9-queue-dlq`,
функция `lesson9-processor`, event source mapping
`e25dbcbf-6948-4f2b-aedf-5b03c4350d9c` (Enabled) и правило
`lesson9-test-rule` (ENABLED) **ОСТАВЛЕНЫ задеплоенными**
(как таблица и функция занятия 8, API занятия 7 и функция
занятия 6). Судьба ресурсов: ничего не удаляется — в DLQ лежит
отравленное сообщение `{"poison": true, "n": 2}` как живое
доказательство работы redrive. Retention логов функции — 7 дней
(выставлен `put-retention-policy`, проверено: `7`).

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех тестов). Математика:
SQS — 1 млн запросов/мес бесплатно, наших — десятки
(отправки + опросы атрибутов + чтения); Lambda — 1 млн
вызовов/мес бесплатно, наших — 5 (1 обычное + 3 poison +
1 событие); EventBridge custom events — $1,00 за 1 млн,
наших 2 события ≈ $0,000002 → $0.00 в счёте. Итог по факту:
ActualSpend 0.0.

## Приз за уникальную ошибку: «Отравленное письмо в DLQ»

Отправь в очередь сообщение, которое обработчик роняет намеренно,
— и система ответит отказом дословно, трижды:

```
POISON message detected, failing intentionally   (×3)
[ERROR] RuntimeError: poison message: intentional failure
```

Ровно 3 попытки — maxReceiveCount соблюдён. На t+180с очередь
показывает `main=0 dlq=1`, а чтение из DLQ возвращает
`{"poison": true, "n": 2}` с `ApproximateReceiveCount: 4`
(3 попытки Lambda + 1 чтение из DLQ). Сохрани эти строки
дословно. Это приз занятия: доказательство, что отравленное
письмо не потерялось и не зациклилось, а легло в ящик для
разбора — ровно туда, где ему место.

## Side comment

Наставник на полях: `put-function-event-invoke-config
--maximum-retry-attempts 0` был выставлен и тут же снят — он
управляет только async-вызовами Lambda и не влияет на SQS
event source mapping. Ретраи здесь задаёт redrive policy
очереди, а не конфиг функции. Две ручки с похожим именем —
и только одна из них твоя. Проверяй, какая именно, до того
как крутить.

## Сравнение со скиллом Agent Toolkit

Скилл-маршрутизатор `aws-messaging-and-streaming` (v4) —
обзорно-маршрутизирующий, 139 строк в `skills-src/`
(см. `report-full.md`). Отдельных сервисных скиллов
`amazon-sqs` и `amazon-eventbridge` в каталоге НЕТ —
маршрутизатор на них не ссылается (в отличие от
`aws-database`, который ссылается на несуществующий
`amazon-dynamodb`). Поэтому сравнение — с маршрутизатором
и его разделом «Common Integration Gotchas».

Совпало: модель messaging vs streaming (сообщение
потребляется один раз и удаляется, реплея нет, кроме
DLQ redrive), SQS — task queues и decoupling,
EventBridge — маршрутизация событий с content-based
фильтрацией, роль DLQ в надёжности. Ключевое совпадение —
ловушка про DLQ/политику: «EventBridge rule target DLQ…
нужна политика очереди, иначе сообщения молча теряются»
и требование `aws:SourceArn` + `aws:SourceAccount`
против confused deputy — прожито на практике:
первый put-events упал именно из-за отсутствующей
политики очереди, а итоговая политика выставлена
ровно по рецепту скилла (SourceArn правила +
SourceAccount). Расхождение: скилл — обзорный, пошаговой
процедуры создания очередей/правил в каталоге нет;
команды брались из прямого CLI. Дополнительно скилл
советует production-дефолты (long polling 20 с,
customer-managed KMS) — они не применялись: hello-world,
short-poll и SSE-SQS по умолчанию, это зафиксировано
как долг. Процедура прямым CLI дословно воспроизводит
модель скилла, но скилл как исполнительный инструмент
для SQS/EventBridge в каталоге отсутствует — как и для
DynamoDB в занятии 8.

## Долги

- Long polling не включён (`ReceiveMessageWaitTimeSeconds=0`,
  дефолт short-poll); для production — 20 с по совету скилла.
- Шифрование — SSE-SQS по умолчанию; для production —
  customer-managed KMS key.
- У цели правила EventBridge нет собственного DLQ
  (`DeadLetterConfig`): при сбое доставки событие теряется,
  виден только счётчик `FailedInvocations` — добавить DLQ
  цели при боевом использовании.
- Отрицательный контроль прав роли не делался (права узкие:
  только логи своей группы + 3 SQS-операции на две очереди;
  позитивная проверка есть — функция пишет только в свою
  лог-группу и читает только свои очереди).
- `put-function-event-invoke-config --maximum-retry-attempts 0`
  был выставлен и тут же снят: он управляет только
  async-вызовами Lambda и не влияет на SQS event source
  mapping (ретраи там — от redrive policy очереди).
  В итоговой конфигурации его нет.

## Идея продукта (в бэклог)

**«Надёжная обработка вебхуков (формы, платежи, почта)»** —
форма на лендинге → API Gateway → SQS → Lambda-обработчик
с DLQ; платёжный вебхук → EventBridge-правило → очередь →
обработчик; недоставленное не теряется, а лежит в DLQ
с алертом. Ядро уже живое: очередь принимает, функция
обрабатывает, poison ловится в DLQ, события EventBridge
доходят до очереди.

## Что дальше

Переходи к занятию 10. Почта не теряет писем, а дальше
ты соберёшь из этих писем первый рабочий процесс.
