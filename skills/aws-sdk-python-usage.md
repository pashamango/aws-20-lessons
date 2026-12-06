# AWS SDK for Python (boto3)

## Источник

- Путь исходника: `skills-src/aws-sdk-python-usage/SKILL.md`
- Число строк: 267
- Версия скилла (frontmatter и `.aws-skill-metadata`): 1
- Имя скилла: `aws-sdk-python-usage`
- Домен: sdk

> Do not use emojis in any code, comments, or output when this skill is active. (Дословная строка из скилла.)

## Описание

Дословное описание из frontmatter:

> AWS SDK for Python (boto3/botocore) development patterns. You MUST use this skill when writing Python code that uses AWS services via boto3 or botocore. This includes creating service clients or resources, configuring sessions and credentials, handling errors with ClientError, using paginators and waiters, S3 file transfers and presigned URLs, DynamoDB table operations, and any boto3/botocore client configuration. Use this skill whenever Python code imports boto3 or botocore, or when the user asks about AWS operations in Python.

boto3 — high-level Python SDK для AWS. Он оборачивает botocore (low-level SDK) и предоставляет два разных интерфейса: **clients** (low-level, отображение API 1:1) и **resources** (high-level, объектно-ориентированный). Понимание, какой использовать и когда, — essential. Скилл покрывает: client vs resource, сессии и создание клиентов, вызовы API, обработку ошибок, структуру скриптов, пагинацию, waiters, конфигурацию клиента, логирование, типичные проблемы, сервисные кастомизации (обязательная загрузка `references/s3.md` для S3 и `references/dynamodb.md` для DynamoDB).

## Когда применять (триггеры)

Дословно из скилла: «You MUST use this skill when writing Python code that uses AWS services via boto3 or botocore».

- Когда Python-код импортирует boto3 или botocore.
- Когда пользователь спрашивает об AWS-операциях на Python.
- Когда создаются service clients или resources, настраиваются сессии и credentials.
- Когда обрабатываются ошибки через ClientError.
- Когда используются пагинаторы и waiters, S3-передачи файлов и presigned URL, операции с таблицами DynamoDB.
- При любой конфигурации клиента boto3/botocore.

## Use cases

- Создание клиентов (`boto3.client("s3")`) — low-level, все сервисы, ответы — plain dicts.
- Создание ресурсов (`boto3.resource("s3")`) — high-level, объектно-ориентированный интерфейс с атрибутами и действиями; есть только у части сервисов: S3, DynamoDB, EC2, IAM, SQS, SNS, CloudFormation, CloudWatch, Glacier. Ресурсы автоматически маршалят типы (особенно полезно для DynamoDB).
- Сессии: дефолтная сессия создаётся неявно; явная `boto3.Session(profile_name=..., region_name=...)` — когда нужно кастомизировать создание клиентов или использовать профиль.
- Вызовы API: у клиента параметры — keyword arguments, имена параметров в точном кейсинге AWS API (обычно PascalCase, не snake_case); у ресурса — методы объектов и атрибуты.
- Обработка ошибок: ловить только когда есть actionable-реакция (fallback, retry, другой путь); иначе пусть исключение propagates.
- Структура скрипта: `if __name__ == "__main__"` — один вызов функции; парсинг аргументов, показ ошибок и exit-коды — в `main()`.
- Пагинация: никогда не крутить вручную `NextToken` — использовать пагинаторы; `.search()` с JMESPath — для выборки нужных полей по всем страницам.
- Waiters: ожидание перехода ресурса в нужное состояние.
- Конфигурация клиента через `botocore.config.Config`: retries, timeouts, connection pool.
- Логирование через стандартный модуль `logging` или хелперы boto3/botocore (`set_stream_logger`, `set_file_logger`).
- S3: передачи файлов (`upload_file`, `download_file`, `upload_fileobj`, `download_fileobj`), presigned URL.
- DynamoDB: операции с таблицами через resource-интерфейс.

## Процедуры и шаги

1. **Выбрать интерфейс.** Клиенты — когда нужно полное покрытие API или у сервиса нет resource-интерфейса. Ресурсы — когда они есть и упрощают код (особенно DynamoDB и S3).
2. **Создать сессию/клиента.** Дефолтно — `boto3.client("s3")`; явная сессия — `session = boto3.Session(profile_name="my-profile", region_name="us-west-2")`, затем `session.client("s3")`. Не создавать клиентов внутри циклов — переиспользовать один экземпляр. Клиенты thread safe, ими можно делиться между потоками после создания.
3. **Вызывать API.** Клиент: параметры — keyword arguments, ответы — dicts (`response["Buckets"]`). Ресурс: методы объектов и атрибуты (`bucket.name`).
4. **Обрабатывать ошибки.** Ловить исключение только при actionable-реакции. Предпочитать типизированные исключения на клиенте (`client.exceptions.ResourceNotFoundException`) вместо generic `ClientError` со string code matching. Generic `ClientError` — только как catch-all в top-level обработчике; он живёт в botocore, не в boto3: `from botocore.exceptions import ClientError`.
5. **Структурировать скрипт.** `if __name__ == "__main__"` — только `sys.exit(main())`. Никогда не вызывать `sys.exit()` из бизнес-логики — это делает функцию нетестируемой и непригодной как библиотеку; вместо этого raise исключение или вернуть error value, а `main()` решит, как показать.
6. **Пагинировать.** Никогда не крутить вручную `NextToken` — использовать пагинаторы. Когда нужны только отдельные поля — `.search()` с JMESPath. Когда нужен полный объект ответа на элемент или контроль по страницам (подсчёт страниц, батчинг по страницам) — итерировать страницы напрямую.
7. **Ждать состояния.** `waiter = client.get_waiter("bucket_exists"); waiter.wait(Bucket="my-bucket", WaiterConfig={"Delay": 5, "MaxAttempts": 20})`.
8. **Конфигурировать клиента.** Использовать `botocore.config.Config` для retries, timeouts, connection pool.
9. **Логировать.** `boto3.set_stream_logger("")` — всё; `boto3.set_stream_logger("botocore")` — только botocore; либо `session.set_stream_logger('botocore', logging.DEBUG)` / `session.set_file_logger(logging.DEBUG, '/tmp/botocore.log')`.
10. **Сервисные кастомизации (обязательно).** При написании любого Python-кода для S3 — MUST загрузить `references/s3.md`; для DynamoDB — MUST загрузить `references/dynamodb.md`.

## Примеры

1. **Client vs resource.** `s3_client = boto3.client("s3"); response = s3_client.list_buckets(); buckets = response["Buckets"]  # plain dicts` против `s3_resource = boto3.resource("s3"); for bucket in s3_resource.buckets.all(): print(bucket.name)  # attribute access, not dict keys`.
2. **Сессия и создание клиента.** `client = boto3.client("s3"); resource = boto3.resource("dynamodb")` (дефолтная сессия создаётся неявно) и явная сессия: `session = boto3.Session(profile_name="my-profile", region_name="us-west-2"); client = session.client("s3")`.
3. **Вызовы API.** Клиент: `response = client.get_object(Bucket="my-bucket", Key="my-key"); data = response["Body"].read()`; ресурс: `obj = s3_resource.Object("my-bucket", "my-key"); response = obj.get(); data = response["Body"].read()`. Имена параметров — точный кейсинг AWS API (PascalCase, не snake_case).
4. **Обработка ошибок: типизированные исключения.** `try: return lambda_client.get_function_configuration(FunctionName=name) except lambda_client.exceptions.ResourceNotFoundException: return None  # actionable: convert missing function to None` — всё остальное propagates, caller или `main()` обрабатывает.
5. **Обработка ошибок: generic ClientError только в top-level.** `from botocore.exceptions import ClientError` + `def main() -> int: try: result = do_the_work(); return 0 except ClientError as e: print(f"Error: {e}", file=sys.stderr); return 1`.
6. **Структура скрипта.** `def main() -> int: parser = argparse.ArgumentParser(); parser.add_argument("bucket"); args = parser.parse_args(); try: do_the_work(args.bucket); return 0 except ClientError as e: print(f"Error: {e}", file=sys.stderr); return 1` и `if __name__ == "__main__": sys.exit(main())`.
7. **Пагинация: пагинатор + JMESPath `.search()`.** `paginator = iam.get_paginator("list_users"); for name in paginator.paginate().search("Users[].UserName"): print(name)`; фильтр и проекция: `for arn in paginator.paginate().search("Users[?Path == '/admin/'][].Arn"): print(arn)`.
8. **Пагинация: итерация страниц напрямую.** `for page in paginator.paginate(): for user in page.get("Users", []): process(user)` — когда нужен полный объект ответа или контроль по страницам.
9. **Waiters.** `waiter = client.get_waiter("bucket_exists"); waiter.wait(Bucket="my-bucket", WaiterConfig={"Delay": 5, "MaxAttempts": 20})`.
10. **Конфигурация клиента.** `from botocore.config import Config; config = Config(retries={"total_max_attempts": 2, "mode": "adaptive"}, connect_timeout=5, read_timeout=10, max_pool_connections=50); client = boto3.client("s3", config=config)`.
11. **Логирование.** `boto3.set_stream_logger("")  # root logger -- everything`; `boto3.set_stream_logger("botocore")  # just botocore`; через сессию: `session.set_stream_logger('botocore', logging.DEBUG)` или `session.set_file_logger(logging.DEBUG, '/tmp/botocore.log')`. `set_stream_logger(name, level=logging.DEBUG)` добавляет `StreamHandler` к именованному логеру — идиоматичный способ получить request/response debug output из SDK.

## Hello-world

В скилле **нет** отдельного hello-world-сценария: ни раздела Hello World, ни минимального сквозного примера «первый вызов». Ближайший аналог стартового примера — создание клиента и `list_buckets` из раздела «Client vs Resource» (пример 1 выше). Отдельного hello-world в исходнике не найдено.

## Ограничения и guardrails

- «You MUST use this skill when writing Python code that uses AWS services via boto3 or botocore» — обязательное применение скилла.
- Ловить исключения только когда есть actionable-реакция. Ловить исключение только чтобы напечатать его и проглотить — неправильно: это скрывает реальную ошибку и мешает caller реагировать. По умолчанию пусть исключения propagate.
- Предпочитать типизированные исключения клиента (`client.exceptions.*`) перед generic `ClientError` со string code matching.
- Generic `ClientError` — только как catch-all в top-level обработчике, не в бизнес-логике. `ClientError` живёт в botocore, не в boto3.
- **Common Issue: ClientError import location.** Неправильно: `from boto3.exceptions import ClientError`. Правильно: `from botocore.exceptions import ClientError`.
- Никогда не вызывать `sys.exit()` из бизнес-логики — функция становится нетестируемой и непригодной как библиотека.
- Не создавать клиентов внутри циклов — переиспользовать один экземпляр.
- Никогда не крутить пагинацию вручную через `NextToken` — использовать пагинаторы.
- Имена параметров — точный кейсинг AWS API (PascalCase, не snake_case).
- S3 — MUST загрузить `references/s3.md`; DynamoDB — MUST загрузить `references/dynamodb.md` при написании любого Python-кода для этих сервисов.
- В большинстве случаев позволить default credential chain разрешать credentials, а не хардкодить их (см. `references/credentials.md`).

## Ссылки на документацию AWS

В исходнике **нет ссылок на docs.aws.amazon.com** и вообще нет внешних URL: все ссылки — внутренние, на файлы `references/*.md` (см. раздел «Файлы скилла»).

## Связи с другими скиллами

- **aws-sdk-js-v3-usage** (related): тот же домен sdk — тот же набор сервисов и операций (S3, DynamoDB, STS AssumeRole, credentials, пагинаторы, waiters, presigned URL, multipart upload), но на JavaScript/TypeScript через `@aws-sdk/client-*`. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- **aws-sdk-swift-usage** (related): тот же домен sdk — те же сервисы (S3, DynamoDB, STS) и те же темы (конфиг клиента, credentials, waiters, пагинация, presigned URL), но на Swift с async/await. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- Отличие Python-скилла: единственный из трёх, где есть два интерфейса (client + resource) и жёсткое правило «MUST загрузить reference-файл сервиса» (S3, DynamoDB); единственный с явным правилом структуры скрипта (`main()` + `sys.exit(main())`) и правилом обработки ошибок «только actionable catch».

## Файлы скилла

- `SKILL.md` (267 строк) — основной файл скилла: client vs resource, сессии и создание клиентов, вызовы API, обработка ошибок, структура скрипта, пагинация, waiters, конфигурация клиента, логирование, типичные проблемы, сервисные кастомизации, список references.
- `.aws-skill-metadata` (1 строка) — метаданные скилла: `{"version": "v1"}`.
- `references/configuration.md` (151 строка) — конфигурация клиента: `botocore.config.Config` и слияние конфигов, retry (legacy/standard/adaptive, `total_max_attempts` вместо legacy `max_attempts`), timeouts, connection pool, custom endpoints, FIPS/dual-stack, proxy, S3-специфичная конфигурация, user-agent, sharing config между клиентами и `set_default_client_config` в сессии.
- `references/credentials.md` (127 строк) — credentials: default credential chain из 12 шагов (явные ключи → env → assume role → web identity → SSO → `~/.aws/credentials` → login session → credential process → `~/.aws/config` → legacy boto → container credentials → IMDS), сессии, именованные профили, AssumeRole через STS (с авто-обновлением через профиль `role_arn`), chained role assumption, таблица env-переменных, `sts.get_caller_identity()` для проверки, какие credentials используются.
- `references/dynamodb.md` (295 строк) — DynamoDB: resource-интерфейс с нативными Python-типами, ловушка AttributeValue dicts (и обход через `resource.meta.client`), обработка ошибок через `table.meta.client.exceptions`, CRUD, query (включая GSI, фильтры, проекции, обратный порядок), scan, batch write/get, condition expressions через билдеры `Key`/`Attr` (никогда не собирать expression-строки вручную), маппинг типов, `Decimal` для точности чисел, `TypeSerializer`/`TypeDeserializer` для client-интерфейса, пагинация query/scan.
- `references/error-handling.md` (139 строк) — обработка ошибок: core principle (ловить только при actionable-реакции), анатомия `ClientError` (`e.response["Error"]`, `ResponseMetadata`), service-specific исключения (`client.exceptions.*`), common botocore-исключения (`NoCredentialsError`, `PartialCredentialsError`, `NoRegionError`, `ParamValidationError`, `EndpointConnectionError`, `ConnectTimeoutError`, `ReadTimeoutError`, `WaiterError`), паттерны (convert to return value, conditional put race, create-if-not-exists, top-level catch-all в `main()`), антипаттерны (catch чтобы print и swallow; `sys.exit()` из бизнес-логики).
- `references/pagination.md` (104 строки) — пагинация: пагинаторы и `.search()` с JMESPath, `PaginationConfig` (PageSize/MaxItems/StartingToken), `client.can_paginate()`, таблица распространённых пагинируемых операций по сервисам (`list_buckets` не пагинируется), resource-level пагинация (`.all()`, `.filter()`, `.limit()`).
- `references/s3.md` (223 строки) — S3: transfer-методы (`upload_file`, `download_file`, `upload_fileobj`, `download_fileobj`), `ExtraArgs`, progress callbacks, `TransferConfig` (multipart thresholds, concurrency), `StreamingBody` (читать или закрывать, читать только один раз), presigned URL GET/PUT/POST, copy operations, resource-интерфейс.
- `references/waiters.md` (121 строка) — waiters: использование (`get_waiter` + `wait` + `WaiterConfig` Delay/MaxAttempts), таблица common waiters (S3, EC2, RDS, CloudFormation), `client.waiter_names`, `WaiterError` (`e.last_response`), custom waiters через `WaiterModel`/`create_waiter_with_client` и acceptor matchers (path, pathAll, pathAny, status, error).
