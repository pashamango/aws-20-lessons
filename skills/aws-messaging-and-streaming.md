# AWS Messaging & Streaming Services (aws-messaging-and-streaming)

## Источник

- Путь исходника: `skills-src/aws-messaging-and-streaming/SKILL.md`
- Число строк: 139
- Версия скилла: 4
- Имя скилла: `aws-messaging-and-streaming`

## Описание

> «Guides general use of AWS messaging and streaming services. Covers Amazon SQS, Amazon SNS, Amazon EventBridge, Amazon MQ, Amazon Kinesis Data Streams, Amazon Data Firehose, Amazon Managed Service for Apache Flink, and Amazon Managed Streaming for Apache Kafka (MSK). Use when reasoning about messaging and streaming patterns. Also identifies which AWS service owns each customer communication channel: email (Amazon SES), and WhatsApp, SMS, MMS, RCS, voice and mobile push (the AWS End User Messaging family of services). Routes the request to the specialized skill for that channel.»

Скилл ведёт общее использование сервисов messaging и streaming AWS. Покрывает Amazon SQS, Amazon SNS, Amazon EventBridge, Amazon MQ, Amazon Kinesis Data Streams, Amazon Data Firehose, Amazon Managed Service for Apache Flink и Amazon Managed Streaming for Apache Kafka (MSK). Использовать при рассуждении о паттернах messaging и streaming. Также определяет, какой сервис AWS владеет каждым каналом коммуникации с клиентами: email (Amazon SES) и WhatsApp, SMS, MMS, RCS, голос и mobile push (семейство сервисов AWS End User Messaging). Маршрутизирует запрос к специализированному скиллу для этого канала. Не конфигурирует каналы коммуникации с клиентами — делегирует специализированным скиллам.

> «When answering AWS messaging and streaming questions, verify specific numbers, versions, limits, and behavioral details from service-specific skills or official AWS documentation. When uncertain, search skills or docs rather than guessing. Fabricated configuration options or incorrect version numbers are worse than admitting uncertainty.»
>
> «When a question asks about recommended configurations (CloudWatch alarm settings, thresholds, missing data treatment), search for the service-specific skills or documentation rather than relying on general best practices.»

## Когда применять (триггеры)

- Рассуждение о паттернах messaging и streaming; решение, какой паттерн подходит нагрузке; выбор сервиса; понимание интеграций сервисов друг с другом.
- Вопросы общего использования SQS, SNS, EventBridge, MQ, Kinesis Data Streams, Data Firehose, Managed Service for Apache Flink, MSK.
- Вопросы о том, какой сервис AWS владеет каналом коммуникации с клиентами (email, WhatsApp, SMS, MMS, RCS, голос, mobile push).
- **НЕ использовать** для вопросов по MSK или Managed Service for Apache Flink — предпочитать специализированные скиллы.
- Для детальных сервис-специфичных вопросов — использовать специализированные скиллы или поиск по документации.
- Не конфигурирует каналы коммуникации с клиентами; делегирует специализированным скиллам.

## Use cases

### Messaging (сообщения)

Messaging обеспечивает **развязанную (decoupled) асинхронную коммуникацию** между компонентами. Продюсер отправляет сообщение; один или несколько потребителей получают и обрабатывают его. После обработки сообщение обычно удаляется. Сервисы messaging обрабатывают гарантии доставки, retries и dead-letter routing.

Ключевые характеристики:

- Сообщения потребляются один раз (point-to-point) или рассылаются веером (pub/sub), затем удаляются.
- Нет replay — после подтверждения сообщение исчезает.
- Для command/request нагрузок, распределения задач и event notification.

Use cases messaging:

- Развязка микросервисов паттернами request/response или command.
- Распределение работы по пулу конкурирующих потребителей (task queues).
- Fan-out уведомления, где каждый подписчик действует независимо.
- Нагрузки bursty, выигрывают от буферизации очередью.
- Миграция существующих JMS/AMQP-приложений (Amazon MQ).

### Streaming (потоки)

Streaming обеспечивает **упорядоченный, долговечный, высокопроизводительный непрерывный поток данных**. Продюсеры добавляют записи в лог; потребители читают с позиций в этом логе. Записи сохраняются в течение конфигурируемого retention-периода независимо от потребления.

Ключевые характеристики:

- Записи сохраняются и replayable в пределах retention-окна.
- Строгий порядок внутри партиции/шарда.
- Несколько независимых потребителей могут читать одни и те же данные с разных позиций.
- Для event sourcing, real-time аналитики, change data capture и непрерывной обработки.

Use cases streaming:

- Непрерывный высокопроизводительный инжест данных (логи, метрики, clickstreams, IoT-телеметрия).
- Event sourcing, где потребителям нужен replay с любой точки во времени.
- Несколько независимых потребителей, обрабатывающих одни данные по-разному.
- Real-time аналитика, windowed aggregations или complex event processing.
- Change data capture (CDC) пайплайны.

### Ключевые различия messaging и streaming

| Измерение | Messaging | Streaming |
|---|---|---|
| **Жизненный цикл данных** | Удаляется после потребления | Сохраняется для replay (от часов до бесконечно) |
| **Порядок** | Best-effort (Standard) или per-group (FIFO) | Строгий per-partition/shard |
| **Модель потребителей** | Конкурирующие потребители (распределение работы) | Независимые читатели (fan-out по позиции) |
| **Паттерн пропускной способности** | Bursty, переменный | Устойчивый, высокопроизводительный |
| **Replay** | Не поддерживается (кроме DLQ redrive) | Нативный — seek к любой позиции в retention |
| **Типичная задержка** | Миллисекунды (push или short-poll) | Миллисекунды до единиц секунд |
| **Единица масштабирования** | Конкурентность (потребители/поллеры) | Партиции или шарды |

### Сервисы messaging

| Сервис | Лучше всего для | Ключевое отличие |
|---|---|---|
| **Amazon SQS** | Task queues, развязка, буферизация | Полностью управляемый, безлимитный throughput (Standard), exactly-once (FIFO), fair queues для мультитенантных нагрузок |
| **Amazon SNS** | Fan-out, pub/sub уведомления | Push нескольким подписчикам (SQS, Lambda, HTTP; email/SMS endpoints подходят для операционных алертов — для клиентского email или SMS см. Customer Communications) |
| **Amazon EventBridge** | Event routing, cross-account/SaaS интеграция | Content-based filtering, schema registry, 200+ интеграций с источниками AWS |
| **Amazon MQ** | Lift-and-shift существующих JMS/AMQP/MQTT приложений | Совместимость протоколов (ActiveMQ, RabbitMQ) для миграции legacy |

### Сервисы streaming

| Сервис | Лучше всего для | Ключевое отличие |
|---|---|---|
| **Amazon Kinesis Data Streams** | Real-time инжест с AWS-native потребителями | On-demand Advantage mode (мгновенное масштабирование, без управления шардами), retention 1–365 дней |
| **Amazon Data Firehose** | Zero-admin доставка в хранилище/аналитику | Авто-масштабирование, буферизация, батчинг и доставка в назначения |
| **Amazon Managed Service for Apache Flink** | Сложная потоковая обработка (joins, windows, state) | Полный Apache Flink runtime — SQL, Java, Python API для stateful вычислений |
| **Amazon MSK** | Kafka-native нагрузки, совместимость с экосистемой | Apache Kafka API, Express brokers (3x throughput, 20x быстрее масштабирование против Standard brokers), широкая экосистема коннекторов |

Иногда стриминговые сервисы (Kinesis Data Streams, MSK) тоже используются для messaging-нагрузок — зависит от точного use case.

### Customer Communications (Application-to-Person)

Сервисы выше перемещают данные application-to-application, между компонентами одного приложения. Отдельная группа сервисов AWS — application-to-person (A2P): доставляет сообщения получателям вне приложения (клиентам и подписчикам) или получает их от них. Две группы не взаимозаменяемы.

| Канал | Сервис | Скилл |
|---|---|---|
| Email | **Amazon SES** | `amazon-ses` |
| WhatsApp | **AWS End User Messaging Social** | `aws-social-messaging` |
| SMS, MMS, RCS, voice | **AWS End User Messaging SMS** | `aws-sms-voice` |
| Mobile push | **AWS End User Messaging Push** | None |

Отвечать напрямую из этого раздела на два вида вопросов: к какой группе принадлежит нагрузка и какой сервис владеет каналом. Для любого другого вопроса о коммуникации с клиентами — настройка канала, отправка через него или troubleshooting доставки — не отвечать из этого скилла: загрузить скилл, названный в таблице, и отвечать из него. Для загрузки использовать `aws___retrieve_skill(skill_name="<skill>")` с точным именем из таблицы, когда доступен AWS MCP server, или читать документ скилла из Agent Toolkit по пути `skills/<skill>/SKILL.md`. Где в таблице сказано None или названный скилл не загружается — так и сказать, затем отвечать с помощью documentation tools (`aws___search_documentation`, `aws___read_documentation`), если доступны, или документации AWS по названному сервису.

## Процедуры и шаги

### Общие правила

- Проверять конкретные числа, версии, лимиты и поведенческие детали по сервис-специфичным скиллам или официальной документации AWS. При неопределённости — искать в скиллах или доках, а не гадать. Выдуманные опции конфигурации или неверные номера версий хуже, чем признание неопределённости.
- Вопросы о рекомендуемых конфигурациях (настройки CloudWatch alarm, пороги, обработка missing data) — искать в сервис-специфичных скиллах или документации, а не полагаться на общие best practices.

### Common Integration Gotchas (типичные ловушки интеграций)

- **SQS system против user message attributes:** атрибуты вроде `AWSTraceHeader` (ставится X-Ray / EventBridge / Pipes при отправке в SQS DLQ) и `SenderId`, `SentTimestamp` — это SQS *системные* атрибуты, НЕ пользовательские message attributes. По умолчанию они никогда не возвращаются из `ReceiveMessage` — запрашивать их явно через `AttributeNames=[...]` (или `MessageSystemAttributeNames`), отдельно от `MessageAttributeNames`, которые получают пользовательские атрибуты. Важно для DLQ, где trace header едет на системном атрибуте, а слот пользовательских атрибутов несёт failure-метаданные сервиса (например, EventBridge `RULE_ARN`, `ERROR_CODE`).
- **SNS → Firehose → S3 record separator:** для SNS-подписок с протоколом `firehose`, попадающих в S3, записи уже по умолчанию разделены переводом строки (NDJSON). НЕ включать Firehose `AppendDelimiterToRecord` — SNS сама испускает перевод строки, а включение процессора даёт двойные переводы строк.
- **EventBridge rule target DLQ + SNS subscription DLQ обеим нужна DLQ queue policy.** Одного присоединения DLQ недостаточно — DLQ молча отбрасывает сообщения, пока её queue policy не разрешит service principal. EventBridge: `PutTargets` с `DeadLetterConfig.Arn=<DLQ>` плюс SQS policy `Allow sqs:SendMessage` для `Service: events.amazonaws.com` с `aws:SourceArn` = ARN правила. SNS: `SetSubscriptionAttributes` `RedrivePolicy={"deadLetterTargetArn":"<DLQ>"}` плюс SQS policy, разрешающая `Service: sns.amazonaws.com`, скоупированная ARN топика.
- **SQS production defaults: long polling + customer-managed encryption.** Новые очереди по умолчанию — short-poll (`ReceiveMessageWaitTimeSeconds=0`) и SSE-SQS (AWS-owned key). Для production — `SetQueueAttributes` с `ReceiveMessageWaitTimeSeconds=20` (long polling) и `KmsMasterKeyId=<customer-managed key id/ARN>` вместо `alias/aws/sqs`.
- **Broker и Kafka credentials принадлежат Secrets Manager, а не connection strings.** Не хардкодить usernames, passwords или SASL/SCRAM credentials в конфиге приложения, env vars, JAAS-файлах или IaC. Для Amazon MQ (ActiveMQ/RabbitMQ) — хранить broker users как secrets и получать при старте; Lambda event source mappings для Amazon MQ требуют broker credentials как Secrets Manager secret ARN (`BASIC_AUTH`), а не inline. Для MSK SASL/SCRAM секрет не опционален: он должен называться с префиксом `AmazonMSK_` и быть зашифрован **customer-managed** KMS key (секреты, созданные с дефолтным ключом `aws/secretsmanager`, нельзя ассоциировать с кластером), затем присоединить через `BatchAssociateScramSecret`. Lambda event source mappings для MSK (SASL/SCRAM или mTLS) и self-managed Kafka тоже ссылаются на Secrets Manager secret ARN, а не inline credentials. Включить rotation и скоупить IAM-доступ на чтение (`secretsmanager:GetSecretValue`) только на потребляющую роль.
- **Service-principal resource policies нуждаются в условиях `aws:SourceArn` / `aws:SourceAccount`.** Когда политика очереди или топика даёт service principal вроде `events.amazonaws.com`, `sns.amazonaws.com` или `s3.amazonaws.com` право `sqs:SendMessage` или `sns:Publish`, пропуск source conditions открывает confused-deputy дыру — любое правило, топик или бакет в любом аккаунте AWS может управлять записями. Скоупить каждое такое заявление `aws:SourceArn` (конкретный ARN правила/топика/бакета/pipe; использовать `ArnLike` с `*`, когда ARN ещё не полностью известен) и `aws:SourceAccount` (ID аккаунта). Для S3 event notifications оба ключа обязательны, потому что S3 bucket ARN не несут ID аккаунта, так что один `aws:SourceArn` аккаунт не ограничивает. Тот же паттерн — для trust policies ролей, используемых EventBridge rules и EventBridge Pipes (principal `events.amazonaws.com` / `pipes.amazonaws.com`, `aws:SourceArn` = ARN правила или pipe) — не только для DLQ-кейса выше.

## Примеры

### Пример 1. SQS: очередь задач с конкурирующими потребителями

Распределение работы по пулу конкурирующих потребителей (task queue), буферизация bursty-нагрузки; Standard — безлимитный throughput, FIFO — exactly-once и порядок per-group, fair queues для мультитенантных нагрузок. Production-дефолты: long polling (`ReceiveMessageWaitTimeSeconds=20`) и customer-managed KMS-шифрование вместо SSE-SQS.

### Пример 2. SNS: fan-out уведомлений

Push нескольким подписчикам (SQS, Lambda, HTTP) — каждый действует независимо; email/SMS endpoints — только для операционных алертов, для клиентских email/SMS — каналы Customer Communications. Ловушка: SNS → Firehose → S3 уже NDJSON — не включать `AppendDelimiterToRecord`, иначе двойные переводы строк.

### Пример 3. EventBridge: маршрутизация событий

Event routing и cross-account/SaaS интеграция: content-based filtering, schema registry, 200+ интеграций с источниками AWS. Ловушка: target DLQ правила требует не только `DeadLetterConfig.Arn`, но и queue policy DLQ, разрешающей `events.amazonaws.com` с `aws:SourceArn` = ARN правила, иначе DLQ молча отбрасывает сообщения.

### Пример 4. Kinesis Data Streams: real-time инжест

Непрерывный высокопроизводительный инжест (логи, метрики, clickstreams, IoT-телеметрия) с AWS-native потребителями; On-demand Advantage mode — мгновенное масштабирование без управления шардами; retention 1–365 дней; строгий порядок внутри шарда; replay через seek к любой позиции в retention.

### Пример 5. Data Firehose: zero-admin доставка

Авто-масштабирование, буферизация, батчинг и доставка в назначения (хранилище/аналитика) без администрирования; часто — приёмник для SNS-подписок и стримов.

### Пример 6. MSK / Flink: Kafka-нативные и stateful-потоки

MSK — Kafka-native нагрузки с Apache Kafka API и Express brokers (3x throughput, 20x быстрее масштабирование против Standard); Managed Service for Apache Flink — сложная потоковая обработка (joins, windows, state) на полном Flink runtime (SQL, Java, Python). Для обоих — детальные вопросы только в специализированных скиллах, не в этом. Секреты MSK SASL/SCRAM — только в Secrets Manager, имя с префиксом `AmazonMSK_`, шифрование customer-managed KMS key.

## Hello-world

В скилле явного hello-world-сценария нет: скилл — руководство по выбору паттерна и сервиса и маршрутизатор к специализированным скиллам, а не пошаговый первый запуск очереди или стрима. Ближайшие стартовые процедуры — создание SQS-очереди с production-дефолтами (long polling + customer-managed KMS) и подписка SNS → SQS/Lambda.

## Ограничения и guardrails

- Проверять числа, версии, лимиты и поведенческие детали по сервис-специфичным скиллам или официальной документации AWS; при неопределённости — искать, а не гадать. Выдуманные опции конфигурации или неверные номера версий хуже признания неопределённости.
- Вопросы о рекомендуемых конфигурациях (CloudWatch alarm, пороги, missing data) — только из сервис-специфичных скиллов или документации, не из общих best practices.
- НЕ использовать этот скилл для вопросов по MSK или Managed Service for Apache Flink — предпочитать специализированные скиллы.
- Не конфигурирует каналы коммуникации с клиентами (SES, End User Messaging); делегировать специализированным скиллам; где скилла нет (mobile push — None) — так и сказать.
- SQS system attributes (`AWSTraceHeader`, `SenderId`, `SentTimestamp`) никогда не возвращаются по умолчанию — запрашивать явно через `AttributeNames`/`MessageSystemAttributeNames`.
- DLQ без queue policy молча отбрасывает сообщения — policy с service principal и `aws:SourceArn` обязательна.
- Broker/Kafka credentials — только в Secrets Manager (имя секрета MSK с префиксом `AmazonMSK_`, шифрование customer-managed KMS key); никакого хардкода в конфиге, env vars, JAAS или IaC.
- Service-principal политики — всегда с условиями `aws:SourceArn` и `aws:SourceAccount` против confused deputy; для S3 event notifications оба ключа обязательны.

## Ссылки на документацию AWS

- AWS Well-Architected, SEC02-BP03 Store and use secrets securely — https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/sec_identities_secrets.html
- IAM User Guide, The confused deputy problem — https://docs.aws.amazon.com/IAM/latest/UserGuide/confused-deputy.html

## Связи с другими скиллами

- `amazon-ses` — email (канал Customer Communications).
- `aws-social-messaging` — WhatsApp (AWS End User Messaging Social).
- `aws-sms-voice` — SMS, MMS, RCS, voice (AWS End User Messaging SMS).
- Mobile push (AWS End User Messaging Push) — специализированного скилла нет (None).
- Сервис-специфичные скиллы SQS, SNS, EventBridge, Kinesis, Firehose, MSK, Flink — для детальных вопросов (имена в Agent Toolkit; для MSK и Flink этот скилл прямо уступает им).
- `aws-storage` — S3 как назначение Firehose и SNS → Firehose → S3 (NDJSON-ловушка).
- `aws-database` — CDC-пайплайны из баз данных в стриминг (use case streaming).
- `aws-observability` — CloudWatch alarm settings и thresholds (только через сервис-специфичные скиллы/документацию).

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (139 строк) | Корневой документ: messaging против streaming, таблицы сервисов, Customer Communications (A2P), Common Integration Gotchas. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v4"}`. |
