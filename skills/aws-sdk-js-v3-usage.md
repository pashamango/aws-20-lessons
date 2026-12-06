# AWS SDK for JavaScript v3

## Источник

- Путь исходника: `skills-src/aws-sdk-js-v3-usage/SKILL.md`
- Число строк: 258
- Версия скилла (frontmatter и `.aws-skill-metadata`): 2
- Имя скилла: `aws-sdk-js-v3-usage`
- Домен: sdk

> Do not use emojis in any code, comments, or output when this skill is active. (Дословная строка из скилла.)

## Описание

Дословное описание из frontmatter:

> AWS SDK for JavaScript v3 development patterns. Use when writing JavaScript or TypeScript code that uses AWS services via @aws-sdk/* packages (aws-sdk-js-v3), or when asked about schemas, runtime validation, serialization, or code generation in the context of the JS/TS AWS SDK.

Скилл описывает паттерны разработки на AWS SDK for JavaScript v3: структуру пакетов (`@aws-sdk/client-*`, `@aws-sdk/lib-*`, `@aws-sdk/*`), два стиля клиентов (bare-bones и aggregated), конфигурацию клиентов, провайдеры учётных данных, стримы, пагинаторы, DynamoDB DocumentClient, S3 (presigned URL, multipart upload, waiters), обработку ошибок, производительность, middleware, AbortController, best practices для Lambda, требования к версии Node.js, TypeScript и SigV4a (S3 Multi-Region Access Points).

## Когда применять (триггеры)

- Когда пишется JavaScript- или TypeScript-код, использующий сервисы AWS через пакеты `@aws-sdk/*` (aws-sdk-js-v3).
- Когда спрашивают про schemas, runtime validation, serialization или code generation в контексте JS/TS AWS SDK.
- Когда нужны: конфигурация клиента, credentials, стримы S3, пагинаторы, DynamoDB DocumentClient, presigned URL, multipart upload, waiters, обработка ошибок, middleware, отмена запросов, Lambda-практики, SigV4a/MRAP.

## Use cases

- Написание кода на JS/TS для сервисов AWS через `@aws-sdk/client-*`.
- Импорт только из корня пакета (без deep paths вида `dist-cjs`).
- Выбор между bare-bones клиентом (меньший bundle, предпочтителен) и aggregated клиентом (стиль v2, больший bundle).
- Настройка клиента: region (обязательно), `maxAttempts`, HTTP handler, retry strategy, endpoint, FIPS, dual-stack, выбор протокола.
- Учётные данные: default chain (env → ini → IMDS/ECS), AssumeRole через STS, именованный профиль, совместное использование credentials и socket pool между мультирегиональными клиентами.
- Работа со стримами S3 GetObject (читать или discard, иначе socket exhaustion).
- Постраничная выдача через `paginate*` вместо ручной обработки токенов.
- Работа с DynamoDB через нативные JS-типы (`@aws-sdk/lib-dynamodb`) вместо AttributeValues.
- S3: presigned GET/PUT URL, presigned POST, multipart upload (`@aws-sdk/lib-storage`), waiters.
- Обработка ошибок SDK по `e.name` / `instanceof` и полю `$metadata`.
- Параллельные нагрузки: `maxSockets`, `cacheMiddleware`, предупреждение о streaming deadlock.
- Middleware на клиенте (шаги `initialize` → `serialize` → `build` → `finalizeRequest` → `deserialize`).
- Отмена запросов через AbortController.
- Lambda: инициализация клиентов вне handler (container reuse), lazy one-time setup внутри handler.
- TypeScript: снятие `| undefined` через `AssertiveClient`, сужение типов стримов через `NodeJsClient` / `BrowserClient`.
- SigV4a для S3 Multi-Region Access Points (MRAP) и отдельных функций.

## Процедуры и шаги

1. **Импорт.** Всегда импортировать из корня пакета: `import { S3Client } from "@aws-sdk/client-s3"`. Не импортировать deep paths.
2. **Создание клиента.** Выбрать стиль: bare-bones (`new S3Client(...)` + `client.send(new GetObjectCommand(...))`) — предпочтителен; aggregated (`new S3({...})` + `client.getObject(...)`) — стиль v2, больший bundle.
3. **Конфигурация.** Глобального конфига в v3 нет — конфиг передаётся каждому клиенту. `region` всегда обязателен: явно или через env `AWS_REGION`. Пример: `const config = { region: "us-east-1", maxAttempts: 5 }`.
4. **Не читать и не менять `client.config` после создания.** Это resolved-форма (например, `region` становится async-функцией). Детали — в `references/effective-practices.md`.
5. **Учётные данные.** Все провайдеры — из `@aws-sdk/credential-providers`. Credentials ленивые и кэшируются на клиенте до ~5 минут до истечения. Default chain — `fromNodeProviderChain()`; AssumeRole — `fromTemporaryCredentials()` (именно он корректен для STS AssumeRole); именованный профиль — `client: new S3Client({ profile: "my-profile" })`.
6. **Мультирегиональность.** Совместно использовать credentials и socket pool: взять `credentials` и `requestHandler` из `east.config` и передать во второй клиент.
7. **Стримы.** Всегда читать или discard streaming-ответы (`Body.transformToString()`, `Body.transformToByteArray()` или `Body.destroy?.() ?? Body.cancel?.()`). Стрим читается только один раз.
8. **Пагинация.** Использовать функции `paginate*` (`paginateListTables` и т. п.) вместо ручной обработки токенов.
9. **DynamoDB.** Использовать `@aws-sdk/lib-dynamodb` (DocumentClient) для нативных JS-типов.
10. **S3.** Presigned URL — через `getSignedUrl` из `@aws-sdk/s3-request-presigner` (`expiresIn: 3600`); multipart upload больших файлов/стримов — через `Upload` из `@aws-sdk/lib-storage`; ожидание — через `waitUntilObjectExists` и подобные.
11. **Ошибки.** Ловить, проверять `e?.$metadata` (сервисная ошибка SDK: `$metadata.httpStatusCode`, `e.name`, `e.$response`); конкретный тип — по `e.name` или `instanceof`.
12. **Производительность.** `maxSockets` настраивать под размер параллельного батча; `cacheMiddleware: true`, если нет кастомного middleware. Предупреждение о streaming deadlock: при ограниченных сокетах не делать `await` запроса и чтение тела стрима раздельно — чейнить их.
13. **Middleware.** Добавлять через `client.middlewareStack.add(fn, { name, step, override })`.
14. **Отмена.** Передавать `abortSignal` из `@aws-sdk/abort-controller` вторым аргументом в `client.send(...)`.
15. **Lambda.** Инициализировать клиентов вне handler; вызовы API — внутри; one-time async setup — через lazy-флаг внутри handler.
16. **SigV4a.** Установить и side-effect-импортировать ровно один пакет: `@aws-sdk/signature-v4-crt` (только Node.js, быстрее) или `@aws-sdk/signature-v4a` (Node.js + браузеры, чистый JS). `import "@aws-sdk/signature-v4a";` — только side-effect, экспортируемые значения не нужны.

## Примеры

1. **Импорт из корня пакета.** `import { S3Client } from "@aws-sdk/client-s3"; // correct` — НЕ `import { S3Client } from "@aws-sdk/client-s3/dist-cjs/S3Client"`.
2. **Bare-bones клиент (предпочтителен, меньший bundle).** `const client = new S3Client({ region: "us-east-1" }); const output = await client.send(new GetObjectCommand({ Bucket: "b", Key: "k" }));`
3. **Aggregated клиент (стиль v2, но НЕ v2, больший bundle).** `const client = new S3({ region: "us-east-1" }); const output = await client.getObject({ Bucket: "b", Key: "k" });`
4. **Конфигурация клиента.** `const config = { region: "us-east-1", maxAttempts: 5 }; const s3 = new S3Client(config); const dynamo = new DynamoDBClient(config);`
5. **Credentials: default chain.** `const client = new S3Client({ credentials: fromNodeProviderChain() });` — env → ini → IMDS/ECS, использовать в большинстве Node.js-приложений.
6. **Credentials: AssumeRole.** `credentials: fromTemporaryCredentials({ params: { RoleArn: "arn:aws:iam::123456789012:role/MyRole" } })` — NOTE: `fromTemporaryCredentials` корректен для STS AssumeRole.
7. **Credentials: именованный профиль.** `const client = new S3Client({ profile: "my-profile" });`
8. **Мультирегиональные клиенты, общие credentials и socket pool.** `const east = new S3Client({ region: "us-east-1" }); const { credentials, requestHandler } = east.config; const west = new S3Client({ region: "us-west-2", credentials, requestHandler });`
9. **Стримы (S3 GetObject Body).** `const { Body } = await client.send(new GetObjectCommand({ Bucket: "b", Key: "k" })); const str = await Body.transformToString(); const bytes = await Body.transformToByteArray();` или discard: `await (Body.destroy?.() ?? Body.cancel?.());`. Всегда читать или discard — непрочитанные стримы оставляют сокеты открытыми (socket exhaustion). Стримы читаются только один раз.
10. **Пагинаторы.** `for await (const page of paginateListTables({ client }, {})) { tableNames.push(...page.TableNames); }` — вместо ручной обработки токенов.
11. **DynamoDB DocumentClient.** `const client = DynamoDBDocumentClient.from(new DynamoDBClient({})); await client.send(new PutCommand({ TableName: "T", Item: { id: "1", name: "Alice" } })); const { Item } = await client.send(new GetCommand({ TableName: "T", Key: { id: "1" } }));`
12. **S3: presigned URL, multipart upload, waiters.** `const url = await getSignedUrl(client, new GetObjectCommand({ Bucket: "b", Key: "k" }), { expiresIn: 3600 });` — presigned GET. `const upload = new Upload({ client, params: { Bucket: "b", Key: "k", Body: stream } }); await upload.done();` — multipart. `await waitUntilObjectExists({ client, maxWaitTime: 120 }, { Bucket: "b", Key: "k" });` — waiter.
13. **Обработка ошибок.** `catch (e) { if (e?.$metadata) { console.error(e.name, e.$metadata.httpStatusCode); } }` — SDK service error имеет `$metadata.httpStatusCode`, `e.name`, `e.$response`. Конкретный тип — по `e.name` или `instanceof`.
14. **Производительность: параллельные нагрузки.** `const client = new S3Client({ requestHandler: { httpsAgent: { maxSockets: 50 } }, cacheMiddleware: true });` — настроить `maxSockets` под размер параллельного батча; `cacheMiddleware` пропустить при кастомном middleware.
15. **Middleware.** `client.middlewareStack.add((next, context) => async (args) => { console.log(context.commandName, args.input); const result = await next(args); return result; }, { name: "MyMiddleware", step: "build", override: true });` Шаги по порядку: `initialize` → `serialize` → `build` → `finalizeRequest` → `deserialize`.
16. **AbortController.** `const abortController = new AbortController(); const requestPromise = client.send(new CreateBucketCommand(commandParams), { abortSignal: abortController.signal }); abortController.abort();` — запрос не создаётся, если сигнал уже aborted; уничтожается, если aborted до возврата ответа; завершается с `AbortError`.
17. **Lambda best practices.** `const client = new S3Client({}); // outside — reused across invocations` + `let ready = false; export const handler = async (event) => { if (!ready) { await prepare(); ready = true; } /* API calls here */ };`
18. **SigV4a (S3 Multi-Region Access Points).** `import "@aws-sdk/signature-v4a"; // side-effect only — no exported values needed`. Детали и формат MRAP ARN — в `references/sigv4a.md`.

## Hello-world

В скилле **нет** отдельного hello-world-сценария: ни раздела Hello World, ни минимального сквозного примера «создай клиент и сделай первый вызов». Ближайший аналог минимального стартового примера — bare-bones клиент из раздела «Two Client Styles» (пример 2 выше: `S3Client` + `GetObjectCommand`). Отдельного hello-world в исходнике не найдено.

## Ограничения и guardrails

- Не использовать эмодзи в коде, комментариях и выводе, пока скилл активен.
- Всегда импортировать из корня пакета; не импортировать deep paths (`dist-cjs` и т. п.).
- В v3 нет глобального конфига — конфиг передаётся каждому клиенту; `region` всегда обязателен.
- **Do not read or mutate `client.config` after instantiation** — это resolved-форма (например, `region` становится async-функцией).
- Пакеты `@aws-sdk/*` без префикса — утилиты, в основном внутренние; не импортировать deep paths.
- Учётные данные ленивые и кэшируются на клиенте до ~5 минут до истечения срока.
- Стримы: всегда читать или discard; непрочитанные стримы — socket exhaustion; стрим читается только один раз.
- `cacheMiddleware: true` — пропустить (не использовать), если применяется кастомный middleware.
- Предупреждение о streaming deadlock: при ограниченных сокетах не делать `await` запроса и чтение тела стрима раздельно — чейнить их.
- Интерфейс получения endpoint без запроса (`getEndpointFromInstructions` из `@smithy/middleware-endpoint`) — **not public/stable**: не использовать в production либо проверять при каждом апгрейде версии SDK.
- SigV4a: установить и side-effect-импортировать ровно один из двух пакетов; не устанавливать оба (при обоих CRT имеет приоритет); CRT-версия не работает в браузерах; JS-версия в браузерах не рекомендуется из-за большого размера bundle.
- Требования к Node.js: v3.968.0+ требует Node.js >= 20; v3.723.0+ требует Node.js >= 18.
- Lambda: не вызывать async setup вне handler — подписанные запросы могут истечь при pre-warming provisioned concurrency; использовать lazy-флаг внутри handler. Сами SDK-клиенты (без async setup) безопасно инициализировать вне handler.
- TypeScript: поля ответов по умолчанию типизированы как `T | undefined`; `AssertiveClient` из `@smithy/types` убирает `| undefined`; `NodeJsClient` / `BrowserClient` сужают типы стримовых blob.
- При установке `retryStrategy` параметры `retryMode` и `maxAttempts` игнорируются.
- `followRegionRedirects: true` — использовать только если регион бакета неизвестен (ретрай с исправленным регионом при 301).
- `ddbDocClient.destroy()` — no-op; вызывать `destroy()` на базовом `DynamoDBClient`.

## Ссылки на документацию AWS

В исходнике **нет ссылок на docs.aws.amazon.com**. Единственная внешняя ссылка — репозиторий генератора:

- smithy-typescript (генератор пакетов `@aws-sdk/client-*`): https://github.com/awslabs/smithy-typescript

Остальные ссылки в скилле — внутренние, на файлы `references/*.md` (см. раздел «Файлы скилла»). Ссылки вида `@smithy/types` docs упоминаются текстом без URL.

## Связи с другими скиллами

- **aws-sdk-python-usage** (related): тот же домен sdk — тот же набор сервисов и операций (S3, DynamoDB, STS AssumeRole, credentials, пагинаторы, waiters, presigned URL, multipart upload), но на boto3/botocore. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- **aws-sdk-swift-usage** (related): тот же домен sdk — те же сервисы (S3, DynamoDB, STS) и те же темы (конфиг клиента, credentials, waiters, пагинация, presigned URL), но на Swift с async/await. Прямой ссылки в тексте нет; связь — по общему покрытию сервисов.
- Все три скилла домена sdk покрывают одни и те же операции (S3 Get/Put/List, DynamoDB, STS, waiters, пагинация, presigned URL) на разных языках; JS-скилл дополнительно уникален темами: middleware stack, AbortController, SigV4a/MRAP, schemas/runtime validation, Lambda layers.

## Файлы скилла

- `SKILL.md` (258 строк) — основной файл скилла: структура пакетов, два стиля клиентов, конфигурация, credentials, стримы, пагинаторы, DynamoDB DocumentClient, S3, ошибки, производительность, middleware, AbortController, Lambda, Node.js, TypeScript, SigV4a.
- `.aws-skill-metadata` (1 строка) — метаданные скилла: `{"version": "v2"}`.
- `references/clients.md` (143 строки) — конфигурация клиента: request handler (Node.js shorthand/explicit, браузер Fetch/XHR), retry strategy, логирование, endpoint, FIPS/dual-stack, получение endpoint без запроса (нестабильный интерфейс), выбор протокола (v3.953.0+), кэширование middleware, S3-опции.
- `references/credentials.md` (117 строк) — справочник провайдеров credentials: таблица 12 провайдеров (`fromNodeProviderChain`, `fromEnv`, `fromIni`, `fromTemporaryCredentials`, `fromWebToken`, `fromTokenFile`, `fromSSO`, `fromCognitoIdentityPool`, `fromInstanceMetadata`, `fromContainerMetadata`, `fromHttp`, `createCredentialChain`), AssumeRole и chained assumption, именованный профиль, Web Identity/OIDC, Cognito Identity Pool, кастомная цепочка, приоритет региона STS.
- `references/dynamodb.md` (104 строки) — DynamoDB: DocumentClient (Put/Get/Query/Delete), таблица маппинга JS-типов в типы DynamoDB, marshall options, большие числа (`NumberValue`, BigInt), пагинация Scan/Query, aggregated клиент `DynamoDBDocument`, destroy.
- `references/effective-practices.md` (82 строки) — эффективные практики: переиспользование клиента (не создавать в циклах), запрет чтения/изменения `client.config`, всегда читать или discard стримы, cross-region connection timeouts в Node.js 20+.
- `references/error-handling.md` (59 строк) — обработка ошибок: сервисные ошибки (`$metadata`, `$response`, `$responseBodyText`), проверка конкретного типа по имени или `instanceof`, непарсящиеся тела ошибок, ошибка компиляции TS из-за несовпадения версий `@smithy/types` / `@aws-sdk/types` (лечится пином версий `<=3.800.0`).
- `references/lambda.md` (72 строки) — Lambda: версия SDK в рантаймах, создание Lambda layer (zip `nodejs/node_modules/@aws-sdk/...`, `publishLayerVersion`), one-time async init через lazy-флаг внутри handler.
- `references/performance.md` (68 строк) — производительность: сокеты (`maxSockets`), sharing credentials и socket pool, streaming deadlock, пример batch upload (BATCH_SIZE 100).
- `references/s3.md` (87 строк) — S3: presigned URL GET/PUT (включая подпись headers), presigned POST для загрузки из браузера, multipart upload через `lib-storage`, waiters (`waitUntilBucketExists`, `waitUntilObjectExists` и др.).
- `references/schemas.md` (38 строк) — схемы (v3.953.0+): runtime-объекты, описывающие структуры modeled shapes; use case 1 — runtime validation через `NormalizedSchema`; use case 2 — сериализация в не-дефолтные форматы через `JsonCodec`/`CborCodec`; схемы не включают required-field и numeric-range constraints.
- `references/sigv4a.md` (51 строка) — SigV4a и S3 MRAP: два варианта реализации (CRT и чистый JS), правила (side-effect import, не ставить оба, CRT не работает в браузерах), формат MRAP ARN `arn:aws:s3::<account-id>:accesspoint/<alias>.mrap`.
- `references/typescript.md` (31 строка) — TypeScript: снятие `| undefined` через `AssertiveClient`, сужение типов стримовых blob через `NodeJsClient`, минимальная версия TypeScript (официального минимума нет).
