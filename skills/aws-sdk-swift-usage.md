# AWS SDK for Swift

## Источник

- Путь исходника: `skills-src/aws-sdk-swift-usage/SKILL.md`
- Число строк: 187
- Версия скилла (frontmatter и `.aws-skill-metadata`): 1
- Имя скилла: `aws-sdk-swift-usage`
- Домен: sdk

## Описание

Дословное описание из frontmatter:

> AWS SDK for Swift development patterns. Use when writing Swift code that uses AWS services via aws-sdk-swift package.

Скилл описывает паттерны разработки на AWS SDK for Swift: async-структуру кода, обязательное использование struct-конфигов (`S3Client.S3ClientConfig` вместо deprecated классов `S3ClientConfiguration`), создание клиентов, credential resolvers (static credentials, AssumeRole через STS), waiters, пагинацию, presigned URL и базовые операции (Put/Get/List).

## Когда применять (триггеры)

- Когда пишется Swift-код, использующий сервисы AWS через пакет aws-sdk-swift.
- Когда создаются клиенты сервисов (`<Service>Client`), конфиги, credential resolvers.
- Когда нужны waiters, пагинация, presigned URL, базовые операции S3/DynamoDB/CloudWatch на Swift.

## Use cases

- Async-структура кода: все операции SDK — async; entry point — `@main` с `static func main() async throws`.
- Создание клиентов сервисов по единому паттерну `<Service>Client` + `<Service>Client.<Service>ClientConfig`; модельные типы (структуры/enum запросов и ответов) — в неймспейсе `<Service>ClientTypes` (`S3ClientTypes.Bucket`, `DynamoDBClientTypes.AttributeValue`, `CloudWatchClientTypes.MetricDatum`).
- Конфигурация клиента: параметры строго в порядке объявления; region всегда обязателен при создании конфига.
- Кастомные credentials: static credentials и AssumeRole через STS.
- Кастомный endpoint и кастомный HTTP-клиент (`URLSessionHTTPClient` из ClientRuntime).
- FIPS и dual-stack endpoints, retry mode (`awsRetryMode`: `.adaptive`, `.standard`, `.legacy`), `maxAttempts`.
- Waiters: ожидание состояния ресурса (например, `waitUntilBucketExists`).
- Пагинация: `listObjectsV2Paginated` и аналоги.
- Presigned URL: `presignedURLForGetObject` с expiration.
- Базовые операции: PutObject, GetObject, ListBuckets.

## Процедуры и шаги

1. **Async entry point.** Использовать `@main struct Main { static func main() async throws { let client = try await S3Client(); // ... async operations } }` — все операции SDK async.
2. **Использовать struct-конфиги (CRITICAL).** НИКОГДА не использовать `S3ClientConfiguration` или `DynamoDBClientConfiguration` — это DEPRECATED классы. ВСЕГДА использовать struct-типы: `S3Client.S3ClientConfig` (не `S3ClientConfiguration`), `DynamoDBClient.DynamoDBClientConfig`, `STSClient.STSClientConfig`.
3. **Порядок параметров конфига.** Параметры конфига ДОЛЖНЫ идти в порядке объявления (declaration order). Region ВСЕГДА обязателен при создании конфига. Точный порядок смотреть в исходнике клиента сервиса: `Sources/Services/AWS<Service>/Sources/AWS<Service>/<Service>Client.swift` в SDK.
4. **Создание клиента.** Простое — `let s3 = try await S3Client()` (region auto-detect); с регионом — `let s3 = try S3Client(region: "us-west-2")`; с конфигом — `let config = try await S3Client.S3ClientConfig(...); let client = S3Client(config: config)`; с кастомным endpoint и credentials — через `awsCredentialIdentityResolver` и `endpoint` в конфиге.
5. **Credential resolvers.** Static credentials — объект `AWSCredentialIdentity` + `StaticAWSCredentialIdentityResolver`. AssumeRole — `STSAssumeRoleAWSCredentialIdentityResolver`, ТРЕБУЕТ underlying resolver (`DefaultAWSCredentialIdentityResolverChain`). Затем resolver передаётся в конфиг как `awsCredentialIdentityResolver`.
6. **Waiters.** Импортировать `SmithyWaitersAPI`. `WaiterOptions` требует параметр `maxWaitTime`: `try await client.waitUntilBucketExists(options: WaiterOptions(maxWaitTime: 120.0), input: HeadBucketInput(bucket: "my-bucket"))`.
7. **Пагинация.** `for try await page in client.listObjectsV2Paginated(input: input) { for object in page.contents ?? [] { print(object.key ?? "") } }`.
8. **Presigned URL.** `let url = try await client.presignedURLForGetObject(input: GetObjectInput(bucket: "my-bucket", key: "file.pdf"), expiration: 3600)`.
9. **Базовые операции.** PutObject (`body: .data(data)`), GetObject (`output.body?.readData()`), ListBuckets.

## Примеры

1. **Async entry point.** `@main struct Main { static func main() async throws { let client = try await S3Client(); // ... async operations } }`.
2. **Struct-конфиг — правильно.** `let config = try await S3Client.S3ClientConfig(region: "us-west-2"); let client = S3Client(config: config)` — ПРАВИЛЬНО. Неправильно (deprecated класс): `// let config = try await S3Client.S3ClientConfiguration(region: "us-west-2")`.
3. **Создание клиента: простое и с регионом.** `let s3 = try await S3Client()` — auto-detects region; `let dynamo = try await DynamoDBClient()`; `let s3 = try S3Client(region: "us-west-2")`.
4. **Создание клиента: с конфигом.** `let config = try await S3Client.S3ClientConfig(useFIPS: true, awsRetryMode: .adaptive, maxAttempts: 5, region: "us-west-2"); let client = S3Client(config: config)` — параметры в порядке объявления.
5. **Создание клиента: кастомный endpoint и credentials.** `let config = try await S3Client.S3ClientConfig(awsCredentialIdentityResolver: resolver, region: "us-west-2", endpoint: "https://s3.custom-endpoint.com")`.
6. **Кастомный HTTP-клиент.** `import ClientRuntime; let httpConfig = HttpClientConfiguration(); let httpClient = URLSessionHTTPClient(httpClientConfiguration: httpConfig); let config = try await S3Client.S3ClientConfig(region: "us-east-1", httpClientEngine: httpClient)` — параметр `httpClientEngine` требует параметр `HttpClientConfiguration`.
7. **Credential resolver: static credentials.** `let creds = AWSCredentialIdentity(accessKey: "AKIA...", secret: "..."); let resolver = StaticAWSCredentialIdentityResolver(creds)` — credential object передаётся напрямую.
8. **Credential resolver: AssumeRole.** `let underlying = try DefaultAWSCredentialIdentityResolverChain(); let resolver = try STSAssumeRoleAWSCredentialIdentityResolver(awsCredentialIdentityResolver: underlying, roleArn: "arn:aws:iam::123456789012:role/MyRole", sessionName: "session-name")` — ТРЕБУЕТ underlying resolver. Использование в конфиге: `S3Client.S3ClientConfig(awsCredentialIdentityResolver: resolver, region: "us-west-2")`.
9. **Waiters.** `import AWSS3; import SmithyWaitersAPI; let client = try await S3Client(); _ = try await client.waitUntilBucketExists(options: WaiterOptions(maxWaitTime: 120.0), input: HeadBucketInput(bucket: "my-bucket"))` — `WaiterOptions` требует `maxWaitTime`.
10. **Пагинация.** `let input = ListObjectsV2Input(bucket: "my-bucket"); for try await page in client.listObjectsV2Paginated(input: input) { for object in page.contents ?? [] { print(object.key ?? "") } }`.
11. **Presigned URL.** `let url = try await client.presignedURLForGetObject(input: GetObjectInput(bucket: "my-bucket", key: "file.pdf"), expiration: 3600)`.
12. **Базовые операции.** Put: `_ = try await client.putObject(input: PutObjectInput(body: .data(data), bucket: "bucket", key: "key"))`; Get: `let output = try await client.getObject(input: GetObjectInput(bucket: "bucket", key: "key")); let data = try await output.body?.readData()`; List: `let response = try await client.listBuckets(input: ListBucketsInput()); for bucket in response.buckets ?? [] { print(bucket.name ?? "") }`.

Общие параметры конфига (ДОЛЖНЫ следовать порядку объявления): `awsCredentialIdentityResolver` (custom credentials), `useFIPS` (FIPS endpoints), `useDualStack` (dual-stack endpoints), `awsRetryMode` (retry strategy: `.adaptive`, `.standard`, `.legacy`), `maxAttempts` (max retry attempts), `region` (AWS region), `httpClientEngine` (custom HTTP client), `endpoint` (custom endpoint URL).

## Hello-world

В скилле **нет** отдельного hello-world-сценария: ни раздела Hello World, ни минимального сквозного примера «первый вызов». Ближайший аналог стартового примера — async entry point `@main` + `try await S3Client()` из раздела «Async Code Structure» (пример 1 выше). Отдельного hello-world в исходнике не найдено.

## Ограничения и guardrails

- **CRITICAL: использовать struct-конфиги.** НИКОГДА не использовать `S3ClientConfiguration` или `DynamoDBClientConfiguration` — это DEPRECATED классы. ВСЕГДА использовать struct-типы (`S3Client.S3ClientConfig`, `DynamoDBClient.DynamoDBClientConfig`, `STSClient.STSClientConfig`).
- Параметры конфига ДОЛЖНЫ быть в порядке объявления (declaration order). Region ВСЕГДА обязателен при создании конфига. Для service-specific опций или точного порядка параметров — проверять исходник клиента сервиса в SDK.
- Все операции SDK async — использовать `@main` entry point с `async throws`.
- AssumeRole через STS ТРЕБУЕТ underlying resolver (`DefaultAWSCredentialIdentityResolverChain`).
- `WaiterOptions` требует параметр `maxWaitTime`.
- `httpClientEngine` требует параметр `HttpClientConfiguration`.

## Ссылки на документацию AWS

В исходнике **нет ссылок на docs.aws.amazon.com** и вообще нет внешних URL: все ссылки — внутренние (путь к исходнику клиента сервиса в SDK: `Sources/Services/AWS<Service>/Sources/AWS<Service>/<Service>Client.swift`).

## Связи с другими скиллами

- **aws-sdk-js-v3-usage** (related): тот же домен sdk — те же сервисы (S3, DynamoDB, STS) и те же темы (конфиг клиента, credentials, waiters, пагинация, presigned URL), но на JavaScript/TypeScript через `@aws-sdk/client-*`. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- **aws-sdk-python-usage** (related): тот же домен sdk — те же сервисы и темы (S3, DynamoDB, STS AssumeRole, credentials, пагинаторы, waiters, presigned URL), но на Python через boto3/botocore. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- Отличие Swift-скилла: самый компактный из трёх (187 строк, без папки `references/`); единственный с жёстким правилом struct-конфигов против deprecated классов и с требованием порядка объявления параметров; единственный, где все операции async по определению языка.

## Файлы скилла

- `SKILL.md` (187 строк) — основной файл скилла: async-структура кода, struct-конфиги (CRITICAL), создание клиентов, credential resolvers, waiters, пагинация, presigned URL, базовые операции. Других файлов в папке скилла нет: папок `references/` и `assets/` нет.
- `.aws-skill-metadata` (1 строка) — метаданные скилла: `{"version": "v1"}`.
