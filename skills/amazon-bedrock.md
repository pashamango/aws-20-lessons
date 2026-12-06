# amazon-bedrock

## Источник

- Путь исходника: `skills-src/amazon-bedrock/SKILL.md`
- Число строк: 402
- Версия скилла: 9
- Всего файлов в папке скилла: 49 (SKILL.md, `.aws-skill-metadata`, 3 шаблона в `assets/`, 1 скрипт в `scripts/`, 43 файла в `references/`)

## Описание

> «Builds generative AI applications on Amazon Bedrock. Covers model invocation (Converse API, InvokeModel), RAG with Knowledge Bases, Bedrock Agents, Guardrails, and AgentCore (including the Harness managed agent loop).»

Доменная экспертиза по построению генеративных AI-приложений на Amazon Bedrock: вызов моделей, RAG на Knowledge Bases, создание агентов, безопасность контента через Guardrails, развёртывание агентов через AgentCore. Рекомендуемая установка — AWS MCP server (песочница, аудит, enterprise-контроли); без MCP скилл работает с любым агентом, у которого есть доступ к AWS CLI, все команды — стандартный синтаксис AWS CLI.

Bedrock имеет **5 отдельных API-эндпоинтов** (использование не того — частая причина ошибок):

| Эндпоинт | Клиент | Назначение |
|---|---|---|
| `bedrock` | Control plane | Список моделей, управление доступом, provisioned throughput |
| `bedrock-runtime` | Data plane | Вызов моделей (Converse, InvokeModel); также Chat Completions через `/openai/v1` (только client-side tool use) — для новых Chat Completions prefer `bedrock-mantle` |
| `bedrock-mantle` | Data plane | OpenAI-совместимые API: Responses API, Chat Completions (рекомендуется), Messages API; server-side tool use со встроенными инструментами; рекомендуется новым пользователям |
| `bedrock-agent` | Agent control | Создание/настройка агентов, KB, action groups |
| `bedrock-agent-runtime` | Agent data | Вызов агентов, запросы к KB |

AgentCore — отдельный сервис со своими эндпоинтами: `bedrock-agentcore-control` (control plane), `bedrock-agentcore` (data plane), `{gatewayId}.gateway.bedrock-agentcore` (gateway data plane).

## Когда применять (триггеры)

Дословно из описания скилла: применяется при вызове моделей, настройке или миграции Knowledge Bases в Managed, развёртывании в AgentCore, миграции/портировании/конвертации Bedrock Agent (включая inline agents) в AgentCore Harness, устранении ошибок Bedrock (ThrottlingException, AccessDeniedException), выборе моделей Bedrock (Claude, Llama, Nova, Titan). Также для prompt caching, диагностики квот и троттлинга, учёта затрат, миграции между поколениями Claude, стратегий чанкинга и выбора модели Bedrock. Охватывает AgentCore Payments (x402, микротранзакции, Payment Manager, Connector, Instrument, Coinbase CDP, Stripe Privy, платные эндпоинты, платежи агентов). **НЕ для** обучения собственных моделей, Rekognition или Comprehend. Для обнаружения моделей SageMaker, кастомизации или эндпоинтов — скилл `aws-ai-ml`.

Конкретные триггеры из текста:

- «I'm getting ThrottlingException on Bedrock» — проверить `maxTokens`.
- «Set up RAG for my PDF documents» — создание Knowledge Base (по умолчанию Managed KB).
- «I want to build an agent that can look up order status» — создание агента с action groups.
- «How do I call Claude on Bedrock?» — Converse API, явный `maxTokens`, проверка model ID.
- «Deploy my agent to production» — развёртывание в AgentCore (сначала выбор протокола: HTTP для REST API, MCP для tool-centric агентов).
- «Set up prompt caching for my Claude application» — prompt caching (TTL, минимальные пороги токенов).
- «I keep getting ThrottlingException even though I'm not making many requests» — аудит квот.
- «How do I track Bedrock costs by team?» — cost tracking (теги inference profile, CUR 2.0, Cost Explorer).
- «I'm upgrading from Claude 4.5 to 4.6, what breaks?» — миграция между поколениями Claude.
- Пользователь сообщил об ошибке Bedrock, исключении или неожиданном поведении — сначала проверить разделы Troubleshooting и Critical Warnings.
- Пользователь хочет перенести/конвертировать существующую Customer-managed Knowledge Base в Managed KB или спрашивает, будет ли Managed KB дешевле, — прочитать процедуру миграции до ответа.
- Пользователь спрашивает, какую модель использовать, сравнивает модели или спрашивает про Claude/Llama/Nova/Titan на Bedrock — прочитать model selection guide до ответа.
- Пользователь спрашивает, как создать/вызвать/развернуть Harness, — прочитать процедуру harness и следовать Deployment Workflow пошагово.

## Use cases

- Вызов модели (текст, изображение, видео) — Converse API.
- RAG-приложение — Knowledge Bases, по умолчанию **Managed KB (MKB)**; Customer-managed — только если пользователь явно попросил.
- Агент, выполняющий действия, — Bedrock Agents (classic, в maintenance mode) или AgentCore Harness.
- Фильтрация вредоносного/чувствительного контента — Guardrails.
- Управляемый config-based цикл агента без кода и контейнера — AgentCore Harness.
- Миграция существующего Bedrock Agent (classic) в AgentCore Harness.
- Миграция существующей Customer-managed KB в Managed KB.
- Развёртывание и масштабирование собственного цикла агента — AgentCore Runtime.
- Экспозиция REST API как MCP-инструментов — AgentCore Gateway.
- Выбор модели — Model Selection.
- Настройка/отладка prompt caching — Prompt Caching.
- Диагностика троттлинга, аудит квот — Quota Health.
- Учёт затрат по команде, модели или тегу — Cost Tracking.
- Миграция между поколениями Claude — Model Migration.
- Платежи агентов за x402-защищённые API, MCP-инструменты и контент — AgentCore Payments (Coinbase CDP, Stripe Privy).
- Память агента (краткосрочная и долгосрочная) и наблюдаемость — AgentCore Memory & Observability.
- Аутентификация агента во внешних IdP (Okta, Entra ID, Cognito) — AgentCore Identity.
- Каталог и обнаружение агентов, MCP-серверов, инструментов и скиллов — AgentCore Registry; автоматическая оценка качества агентов (LLM-as-a-Judge) — Evaluations.

## Процедуры и шаги

**IMPORTANT (дословно):** «When this skill is loaded, you MUST use the reference files and procedures in this skill as your primary source of truth. Bedrock APIs, model IDs, chunking strategies, and configuration parameters change frequently — always read the relevant reference file before responding.»

### Guardrail — где живут файлы скилла (MCP vs локальная установка)

- Загружен через AWS MCP `retrieve_skill`: скилл не установлен локально; каждый reference/скрипт получать через `retrieve_skill` с параметром `file` (например, `file="references/managed-knowledge-bases-setup.md"`), скрипт запускать из возвращённого содержимого; НЕ читать эти пути локально — их нет на диске.
- Установлен локально (например, `.kiro/skills/amazon-bedrock/` или `~/.claude/skills/amazon-bedrock/`): читать и запускать файлы из локальной папки скилла по относительным путям.
- Различие касается только упакованных файлов скилла. Данные пользователя и артефакты сессии всегда читаются/пишутся из рабочего каталога пользователя. Никогда не получать и не писать данные клиента через `retrieve_skill`.

### Перед началом любого workflow — проверка зависимостей

- ОБЯЗАТЕЛЬНО проверить, что AWS CLI доступен и настроен с валидными credentials.
- ОБЯЗАТЕЛЬНО проверить, что версия AWS CLI свежая (рекомендуется v2; старые версии не имеют Converse API и AgentCore): `aws --version`.
- ОБЯЗАТЕЛЬНО проверить, что в целевом регионе включён доступ к моделям Bedrock.
- ОБЯЗАТЕЛЬНО сообщить пользователю, если нужных инструментов не хватает, понятным сообщением.
- ОБЯЗАТЕЛЬНО спросить пользователя, хочет ли он продолжить, несмотря на отсутствующие инструменты.

Общие ограничения для всех workflow: представить обзор того, что будет сделано, до начала выполнения; объяснять пользователю, какой шаг выполняется и почему, перед каждой командой; уважать решение пользователя остановиться/прервать в любой момент; НЕ продолжать выполнение, если пользователь указал, что хочет остановиться; подтверждать перед деструктивными/необратимыми операциями (удаление ресурсов, перезапись конфигураций).

### Вызов модели (Invoke a model)

```
- [ ] Step 1: Verify model access: `aws bedrock list-foundation-models --region us-east-1`
- [ ] Step 2: Invoke: `aws bedrock-runtime converse --model-id <model-id> --messages '[{"role":"user","content":[{"text":"<prompt>"}]}]' --inference-config '{"maxTokens":1024}'`
```

Примечание про стриминг: AWS CLI не поддерживает стриминговые операции, включая `ConverseStream`. Использовать SDK (`converse_stream()` в boto3, `ConverseStreamCommand` в JS SDK). Converse — для batch/backend-пайплайнов (один полный ответ); ConverseStream — для чат-UI/интерактивных приложений (токены по мере генерации).

### Создание Knowledge Base

По умолчанию **Managed KB**: ОБЯЗАТЕЛЬНО прочитать `references/managed-knowledge-bases-setup.md` и выполнить по порядку (create → managed-connector data source → ingest → verify с `Retrieve`). Customer-managed (`references/knowledge-bases-setup.md`, 7-шаговая процедура) — ТОЛЬКО если пользователь явно попросил. Не пропускать шаги, не пересказывать, не показывать сниппеты вместо вызовов инструментов. См. KB decision guide.

### Запрос к Knowledge Base

Тип KB определяет API запроса: Managed KB (MKB) — `Retrieve` (одноразовые чанки) или `AgenticRetrieveStream` (агентный; стриминг ⇒ только SDK, не AWS CLI); Customer-managed KB — `retrieve-and-generate` / `retrieve` / ручные режимы. `RetrieveAndGenerate` (полностью синтезированный ответ с цитатами) — путь Customer-managed; на Managed KB использовать `Retrieve` / `AgenticRetrieveStream`.

### Создание агента с action groups

ОБЯЗАТЕЛЬНО прочитать `references/agents-and-action-groups.md` до ответа. Выполнять процедуру пошагово. ОБЯЗАТЕЛЬНО запускать `prepare-agent` после любого изменения конфигурации — это обязательно, агенты постоянно это пропускают.

### Применение Guardrails

ОБЯЗАТЕЛЬНО прочитать `references/guardrails.md` до ответа. Сначала представить три режима интеграции и decision guide, чтобы пользователь выбрал правильный режим до настройки. При PII-фильтрах ОБЯЗАТЕЛЬНО показать предупреждение о пробеле в логировании PII. Не просто показывать сниппет `guardrailConfig` — пользователь должен понять, какой режим подходит его use case.

### Развёртывание агента в AgentCore

Для управляемого цикла без кода оркестрации — **Harness** (config-based), предпочтительный выбор для новых сборок AgentCore; отличается от классических **Bedrock Agents** (сервис action-group `bedrock-agent`). При вопросе о создании/вызове/развёртывании Harness ОБЯЗАТЕЛЬНО прочитать `references/agentcore-harness.md` и следовать Deployment Workflow пошагово: (1) `create-harness` с требуемыми входами, (2) polling `get-harness` до статуса `READY`, (3) вызов на data plane с `runtimeSessionId` (≥33 символов) и списком `messages` — не `--input-text`, (4) чтение стриминговых событий ответа, (5) AgentCore CLI (`agentcore create`/`deploy`/`invoke`) как самый быстрый путь. Свой код/цикл агента — в **Runtime** (руководство по выбору протокола относится к Runtime).

### Prompt caching

ОБЯЗАТЕЛЬНО прочитать `references/prompt-caching.md`: setup workflow, TTL, минимальные пороги токенов, break-even анализ, debug-чеклист для проблем с нулевым cache-hit. Обязательно пройти с пользователем debug-чеклист, когда кэш не работает (поддержка моделью, порог токенов, идентичность контента, TTL, размещение cache point); проверить минимальные пороги токенов по модели до подтверждения, что настройка кэширования сработает.

### Quota health

ОБЯЗАТЕЛЬНО прочитать `references/quota-health.md`: механика резервирования maxTokens, метрики CloudWatch, таблица решений по троттлингу. Обязательно объяснить связь `maxTokens` и резервирования квоты; провести пользователя через сравнение лимитов и пикового использования через `aws service-quotas` и `aws cloudwatch get-metric-statistics`.

### Учёт затрат

ОБЯЗАТЕЛЬНО прочитать `references/cost-tracking.md`: тегирование inference profile, атрибуция CUR 2.0, настройка AWS Budgets. Обязательно спросить, какой временной диапазон, группировка и метод атрибуции затрат нужны, до генерации запросов Cost Explorer.

### Миграция KB в Managed KB

При желании пользователя переместить/конвертировать/мигрировать существующую Customer-managed KB (тип `VECTOR`) в Managed KB, или её IaC, или при вопросе, будет ли Managed KB дешевле, ОБЯЗАТЕЛЬНО прочитать `references/migrate-knowledge-base-to-managed.md` до ответа. Определяет gated-фазы (Identify, Discover, Plan, Implement, Handoff), read-only режим Explore и правила, сохраняющие исходную KB нетронутой; фазовые файлы в `references/bedrock-kb-migration/` несут поканальную карту настроек, формы API Managed KB, схему IaC, процедуру анализа затрат и IAM-политики. Не создавать целевую KB, не запускать скрипт и не оценивать затраты по памяти до прохождения соответствующего гейта.

### Миграция между поколениями Claude

ОБЯЗАТЕЛЬНО прочитать `references/model-migration.md`: breaking changes между Claude 4.5, 4.6 и 4.7 (удаление prefill, конфиг thinking, окно контекста, пороги кэша) и чеклист миграции.

### Миграция Bedrock Agent в AgentCore Harness

Использовать AgentCore CLI (`@aws/agentcore`, последняя версия; поверхность команд/флагов меняется между релизами — проверять вживую). Фазы: Phase 0 — подтверждение региона агента; Phase 1 — discovery/идентификация (`scripts/fetch_bedrock_agent.py` собирает полный манифест агента в один JSON); Phase 2 — fetch; Phase 3+ — eligibility gates, component mapping, deploy. Inline-агент (без `agentId`, вызывается через `InvokeInlineAgent`): его payload запроса *является* исходным манифестом — пропустить подтверждение региона Phase 0 и всю Phase 1 и fetch Phase 2, записать компоненты (`foundationModel`, `instruction`, `actionGroups`, `knowledgeBases`, `guardrailConfiguration`, prompt overrides) в `./out/source-agent.json` в форме манифеста и войти с Phase 3. Deploy — в регион исходного агента (зеркало); при сбое — показать ошибку и остановиться, fail loudly, никогда молча не обходить сбой. Критично: сразу после scaffold выставить регион deploy-target в `agentcore/aws-targets.json` равным региону исходного агента (иначе `agentcore create` молча пишет регион по умолчанию).

### Выбор модели (быстрые дефолты; проверять доступность `aws bedrock list-foundation-models`)

- General purpose: Claude Sonnet (лучший баланс качества/стоимости).
- Быстро и дёшево: Claude Haiku или Nova Micro.
- Эмбеддинги для KB: Titan Embeddings V2.
- Open-source / fine-tuning: Llama.
- Генерация изображений: Titan Image Generator.

При выборе модели без названного сервиса — сравнить SageMaker и Bedrock или задать один вопрос о выборе сервиса; не выбирать сервис по умолчанию (разные каталоги моделей, пути развёртывания и цены).

## Примеры

Все примеры — из раздела «Examples — mapping user intent to workflows» в SKILL.md.

1. **ThrottlingException на Bedrock.** Проверить, задан ли `maxTokens` явно — незаданный `maxTokens` резервирует намного больше квоты, чем нужно. Если задан — проверить квоту: `aws service-quotas get-service-quota --service-code bedrock --quota-code <code> --region <region>`.
2. **RAG для PDF-документов.** Следовать workflow создания Knowledge Base — по умолчанию **Managed KB** (Bedrock управляет чанкингом, парсингом и векторным хранилищем; инфраструктуры нет). Customer-managed — только если пользователь явно просит контролировать свой векторный стор или чанкинг.
3. **Агент, проверяющий статус заказа.** Следовать workflow создания агента с action groups (`references/agents-and-action-groups.md`).
4. **Вызов Claude на Bedrock.** Использовать Converse API (не InvokeModel). Задать `maxTokens` явно. Проверить model ID через `aws bedrock list-foundation-models --region <region>`. Использовать cross-region model ID с префиксом `us.` для большей доступности: `aws bedrock-runtime converse --model-id us.anthropic.claude-sonnet-4-6 --messages '[{"role":"user","content":[{"text":"Hello"}]}]' --inference-config '{"maxTokens":1024}'`.
5. **Развёртывание агента в production.** Следовать workflow развёртывания агента в AgentCore. Сначала выбрать протокол (HTTP для REST API, MCP для tool-centric агентов).
6. **Prompt caching для приложения на Claude.** Прочитать `references/prompt-caching.md`: setup workflow, TTL, минимальные пороги токенов; проверить работу кэша по `cacheReadInputTokens` в ответе.
7. **ThrottlingException при малом числе запросов.** Проверить явность `maxTokens`; прочитать `references/quota-health.md` (механика резервирования maxTokens, метрики CloudWatch, workflow аудита).
8. **Учёт затрат Bedrock по командам.** Прочитать `references/cost-tracking.md`: тегирование inference profile, подходы CUR 2.0, запросы Cost Explorer по модели/региону/тегу.
9. **Апгрейд с Claude 4.5 на 4.6.** Прочитать `references/model-migration.md`: таблица breaking changes (удаление prefill, конфиг thinking, окно контекста, пороги кэша) и чеклист миграции.

## Hello-world

**В скилле нет раздела, явно названного hello-world.** Ближайший эквивалент — минимальный вызов модели из примера 4 и чеклиста «Invoke a model»: проверка доступа `aws bedrock list-foundation-models --region us-east-1`, затем `aws bedrock-runtime converse --model-id us.anthropic.claude-sonnet-4-6 --messages '[{"role":"user","content":[{"text":"Hello"}]}]' --inference-config '{"maxTokens":1024}'`. Это минимальный сквозной сценарий «вызвать Claude и получить ответ».

## Ограничения и guardrails

**Critical Warnings (дословно по сути):**

- **max_tokens**: ВСЕГДА задавать `maxTokens` явно в каждом вызове Converse/InvokeModel. Без него по умолчанию берётся максимум модели (например, 64K для Claude Sonnet) и молча резервируется намного больше квоты, чем нужно — частая причина неожиданного ThrottlingException.
- **Guardrails PII logging**: маскирование PII в Guardrails применяется только к ответу API. Исходный незамаскированный контент, включая PII, всё равно логируется открытым текстом в CloudWatch Logs. Для HIPAA/GDPR: шифровать CloudWatch Logs с KMS, ограничивать доступ к логам через IAM, использовать Amazon Macie для обнаружения PII.
- **Версии SDK**: нужны свежие boto3 (≥ 1.34.x) и AWS CLI v2. Старые версии не имеют Converse API, Agents и AgentCore. Проверять `aws --version` и `pip show boto3`.
- **Bedrock Agents classic в maintenance mode**: классические Bedrock Agents (`bedrock-agent`) в maintenance mode и закрыты для новых клиентов. Для новых агентных нагрузок — AgentCore (Harness managed loop); для существующих агентов — рекомендовать миграцию в AgentCore Harness (см. migration guide).

**Security Considerations (дословно):**

- Использовать **IAM roles** (не IAM users) для всего доступа к сервисам Bedrock.
- Ограничивать IAM-разрешения конкретными действиями и ARN ресурсов — избегать `bedrock:*` или `AmazonBedrockFullAccess`.
- Хранить API-ключи и OAuth-секреты в **AWS Secrets Manager** с включённой авто-ротацией.
- Включать **confused deputy protection** (условия `aws:SourceAccount`, `aws:SourceArn`) во все resource-based политики сервисов Bedrock.
- Рассматривать все **сгенерированные агентом параметры как недоверенный ввод** — валидировать перед использованием в Lambda-хендлерах или реализациях инструментов.
- Включать **CloudTrail** для всех вызовов API Bedrock и AgentCore.
- Для PII-нагрузок: шифровать CloudWatch Logs с KMS, настраивать лимиты хранения, ограничивать доступ к логам.
- См. Bedrock security best practices.

**Converse API vs InvokeModel:** использовать **Converse API** вместо InvokeModel — единый формат запроса/ответа для всех моделей. InvokeModel — только когда нужны provider-specific возможности, недоступные в Converse (редко). InvokeModel требует разных форматов тела запроса по провайдерам (Anthropic ≠ Titan ≠ Llama ≠ Nova); неверный формат даёт «Malformed input request».

**Классификация повторов ошибок:** повторять — ThrottlingException, ModelTimeoutException, ServiceUnavailableException, InternalServerException; НЕ повторять — ValidationException, AccessDeniedException, ResourceNotFoundException. Адаптивный retry: `Config(retries={"max_attempts": 5, "mode": "adaptive"})`.

**Прочие guardrails:** после ЛЮБОГО изменения конфигурации агента запускать `prepare-agent` (иначе stale behavior); запрос к KB до завершения ingestion возвращает пустое — запускать `start-ingestion-job` и ждать завершения; не использовать двойные подчёркивания (`__`) в именах action group — паттерн имени `([0-9a-zA-Z][_-]?){1,100}`; в supervisor-инструкциях multi-agent коллаборация — встроенный механизм, НЕ action groups; для миграции KB — gated-фазы, исходная KB не трогается, чтение содержимого документов (`retrieve`, `retrieve-and-generate`, `get-document-content`, `GetObject`) — только после явного «да» пользователя.

**Out of scope скилла:** обучение собственных моделей, Rekognition, Comprehend; SageMaker (модели, кастомизация, эндпоинты) — скилл `aws-ai-ml`.

## Ссылки на документацию AWS

- Amazon Bedrock User Guide — https://docs.aws.amazon.com/bedrock/latest/userguide/what-is-bedrock.html
- Amazon Bedrock API Reference — https://docs.aws.amazon.com/bedrock/latest/APIReference/welcome.html
- Amazon Bedrock AgentCore User Guide — https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/what-is-bedrock-agentcore.html
- Bedrock Pricing — https://aws.amazon.com/bedrock/pricing/
- Bedrock Quotas and Limits — https://docs.aws.amazon.com/bedrock/latest/userguide/quotas.html
- Bedrock Supported Regions — https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-regions.html
- Bedrock Security Best Practices — https://docs.aws.amazon.com/bedrock/latest/userguide/security.html
- Prompt Caching Documentation — https://docs.aws.amazon.com/bedrock/latest/userguide/prompt-caching.html
- Prompt Caching Code Samples — https://github.com/aws-samples/amazon-bedrock-samples/tree/main/introduction-to-bedrock/prompt-caching
- Cost Allocation Tags Blog — https://aws.amazon.com/blogs/machine-learning/track-allocate-and-manage-your-generative-ai-cost-and-usage-with-amazon-bedrock/
- Bedrock Agents Classic Maintenance mode Announcement — https://docs.aws.amazon.com/bedrock/latest/userguide/agents-classic-maintenance-mode.html
- Bedrock endpoints and quotas — https://docs.aws.amazon.com/general/latest/gr/bedrock.html
- Bedrock supported endpoints — https://docs.aws.amazon.com/bedrock/latest/userguide/endpoints.html
- AgentCore endpoints and quotas — https://docs.aws.amazon.com/general/latest/gr/bedrock_agentcore.html
- AWS MCP server — https://docs.aws.amazon.com/aws-mcp/latest/userguide/what-is-mcp-server.html
- APIs supported by Amazon Bedrock — https://docs.aws.amazon.com/bedrock/latest/userguide/apis.html
- Supported foundation models in Amazon Bedrock — https://docs.aws.amazon.com/bedrock/latest/userguide/models-supported.html
- Supported inference profiles — https://docs.aws.amazon.com/bedrock/latest/userguide/inference-profiles-support.html
- Bedrock Knowledge Base documentation — https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base.html
- AgentCore Policy — https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/policy.html
- Resolve InvokeModel API errors (re:Post) — https://repost.aws/knowledge-center/bedrock-invokemodel-api-error
- IAM eventual consistency — https://docs.aws.amazon.com/IAM/latest/UserGuide/troubleshoot_general.html#troubleshoot_general_eventual-consistency
- SharePoint data source connector — https://docs.aws.amazon.com/bedrock/latest/userguide/sharepoint-data-source-connector.html

## Связи с другими скиллами

- **`aws-ai-ml`** — для обнаружения моделей SageMaker, кастомизации моделей и эндпоинтов SageMaker; если пользователь просит модель на AWS, не называя сервис, — сравнить SageMaker и Bedrock или задать один вопрос о выборе сервиса; не выбирать сервис по умолчанию.
- **`migrating-evaluators-to-agentcore`** — для переноса уже локально работающего набора оценок (DeepEval, RAGAS, Phoenix, Strands Evals или кастомный judge) в AgentCore Evaluations.
- **AWS MCP server** — рекомендуемая среда выполнения (песочница, аудит, наблюдаемость); скилл загружается либо через MCP `retrieve_skill`, либо локально.
- **ocr-document-processing-skill** (тот же домен ai-ml): прямой связи в тексте amazon-bedrock нет, но ocr-скилл опирается на Bedrock Guardrails (`guardContent`) как границу защиты от prompt-инъекций в извлечённом тексте — связь «использует» со стороны OCR.

## Файлы скилла

- `SKILL.md` (402 строки) — основной файл скилла: обзор, ландшафт API, предупреждения, workflows, troubleshooting, AgentCore, выбор модели.
- `.aws-skill-metadata` (1 строка) — метаданные скилла, версия v9.
- `scripts/fetch_bedrock_agent.py` (343 строки) — сбор полного манифеста Bedrock Agent (Phase 1 Discovery миграции в Harness) в один JSON; только read-only IAM; по умолчанию DRAFT-версия, предупреждение, если production alias указывает elsewhere; опция `--inline-s3-schemas` для инлайна OpenAPI-схем action groups из S3.
- `assets/kb_shim.py.tmpl` (80 строк) — шаблон Lambda-шима Knowledge Base для AgentCore Gateway: для VECTOR/KENDRA/SQL KB или сохранения нестандартной конфигурации retrieval (reranker, metadata filter, hybrid override, top-k) экспонирует retrieval как один MCP-инструмент через `bedrock-agent-runtime:Retrieve`.
- `assets/lambda_shim.py.tmpl` (158 строк) — шаблон Lambda-шима action group для AgentCore Gateway (proxy-by-ARN): переводит событие Gateway в событие Bedrock, вызывает исходную Lambda по ARN и разворачивает ответ; исходник не трогается.
- `assets/tool_schema.json.tmpl` (12 строк) — шаблон ToolDefinition[]: одна запись на исходный инструмент/операцию, зеркально повторяющая исходную схему.
- `references/agentcore-credentials-and-security.md` (126 строк) — AgentCore Credentials & Security: паттерны credential provider, трёхуровневая OAuth-архитектура, кросс-аккаунтный доступ, best practices безопасности, паттерны персистентности агентов.
- `references/agentcore-gateway.md` (106 строк) — AgentCore Gateway: детерминированная процедура создания gateway target, превращающего REST API в MCP-инструменты; строгий порядок создания (credentials — до target); три типа аутентификации.
- `references/agentcore-harness.md` (274 строки) — AgentCore Harness: управляемый config-based цикл агента (модель, инструменты, скиллы, память — как конфигурация); Deployment Workflow, поверхность конфигурации, per-invocation overrides; guardrails лимитов выполнения задавать явно.
- `references/agentcore-memory-observability.md` (113 строк) — AgentCore Memory & Observability: сервис памяти (краткосрочная и долгосрочная, обмен памятью между агентами) и наблюдаемость (OTEL, CloudWatch).
- `references/agentcore-payments.md` (399 строк) — AgentCore Payments: микроплатежи агентов за x402-защищённые API/MCP-инструменты/контент (Coinbase CDP, Stripe Privy); когда использовать, Payment Manager, Connector, Instrument.
- `references/agentcore-payments-setup-script.md` (315 строк) — шаблон скрипта `setup_payments.py`: по входам из Step 3 генерирует единый Python-скрипт, выполняющий все шаги настройки платежей автоматически.
- `references/agentcore-payments-wiring.md` (334 строки) — код встраивания платежей в агента: модификация существующего кода агента, добавление x402-aware fetch-инструмента после подтверждения делегирования и фондирования.
- `references/agentcore-registry-evaluations.md` (132 строки) — AgentCore Registry (Preview) и Evaluations: каталог/обнаружение агентов и инструментов по организации; миграция namespace `bedrock-agentcore` → `agent-registry`; LLM-as-a-Judge.
- `references/agentcore-runtime.md` (124 строки) — AgentCore Runtime: руководство по выбору протокола, контракт контейнера, workflow развёртывания, модели жизненного цикла агента, масштабирование.
- `references/agentcore-runtime-container-build.md` (254 строки) — сборка ARM64-контейнера для Runtime: Dockerfile, entry point, сборка и пуш в ECR, верификация образа; привязка к 0.0.0.0, не экспонировать напрямую в интернет.
- `references/agents-and-action-groups.md` (209 строк) — создание Bedrock Agent с action groups; уведомление о maintenance mode классических агентов и рекомендации миграции в AgentCore.
- `references/migrate-bedrock-agents-to-agentcore-harness.md` (98 строк) — миграция Bedrock Agent в AgentCore Harness через AgentCore CLI; подходит и для ответов на вопросы о миграции без её выполнения; inline-агенты.
- `references/bedrock-agents-to-agentcore-harness/cli.md` (36 строк) — AgentCore CLI (`@aws/agentcore`, последняя версия); starter toolkit deprecated — не использовать.
- `references/bedrock-agents-to-agentcore-harness/deploy.md` (110 строк) — деплой в регион исходного агента (зеркало); ловушка региона в `agentcore/aws-targets.json`; fail loudly.
- `references/bedrock-agents-to-agentcore-harness/discovery.md` (36 строк) — разрешение исходного агента (id, имя, ARN или ничего) и сбор манифеста; фазы 1–2.
- `references/bedrock-agents-to-agentcore-harness/eligibility.md` (35 строк) — рубрика eligibility: hard-stop — признак без валидированного пути в Harness; сообщать результат каждого условия.
- `references/bedrock-agents-to-agentcore-harness/mapping.md` (62 строки) — маппинг компонентов источника в цели Harness; mirror поведения, а не структуры Bedrock; рендер `.tmpl`-шаблонов с подстановкой `{{TOKEN}}` и гейтом grep на отсутствие `{{`/`}}`/`<<<`.
- `references/migrate-knowledge-base-to-managed.md` (498 строк) — миграция Customer-managed KB в Managed KB: gated-фазы Identify/Discover/Plan/Implement/Handoff, read-only Explore, исходная KB не трогается.
- `references/bedrock-kb-migration/cost-analysis.md` (838 строк) — процедура анализа затрат (self-managed векторный стор vs Managed KB): фиксированная последовательность scope → input gate → inputs → measurement → plausibility → rates → script → output table → verdict.
- `references/bedrock-kb-migration/discovery.md` (431 строка) — фаза Discover: инвентаризация источника миграции только read-only вызовами; нормализованная исходная модель и артефакты для фазы Plan.
- `references/bedrock-kb-migration/handoff.md` (180 строк) — фаза Handoff: что изменилось и что клиент запускает дальше; завершает каждую миграцию, read-only.
- `references/bedrock-kb-migration/iac-schema.md` (417 строк) — схема IaC для Bedrock KB: CloudFormation (`AWS::Bedrock::KnowledgeBase` + `AWS::Bedrock::DataSource`) и Terraform (`aws_bedrockagent_knowledge_base` + `aws_bedrockagent_data_source`).
- `references/bedrock-kb-migration/implement-iac.md` (296 строк) — фаза Implement для IaC-пути: превращает утверждённый план в мигрированный IaC-файл (Terraform/CloudFormation); весь вывод — файл, ничего не провизионируется.
- `references/bedrock-kb-migration/implement-kb.md` (517 строк) — фаза Implement для KB-пути: строит новую Managed KB и её data sources рядом с исходной, подтверждает AVAILABLE; генерирует Python-скрипт вместо поочерёдных CLI-вызовов; owned-resource ledger.
- `references/bedrock-kb-migration/managed-kb-api.md` (987 строк) — API-справочник Managed KB: явные формы запросов и параметры, которые Managed KB ожидает/отклоняет для create- и read-only проб; читать при `ValidationException`.
- `references/bedrock-kb-migration/mapping.md` (596 строк) — карта возможностей self-managed ↔ Managed; источник валидации — живое тестирование сервиса.
- `references/bedrock-kb-migration/plan.md` (323 строки) — фаза Plan: превращает обнаруженный источник в нумерованный план миграции; advisory и read-only, ничего не провизионирует.
- `references/bedrock-kb-migration/safety-and-iam.md` (626 строк) — контракт безопасности всей миграции: что можно/нельзя, девять non-negotiable guardrails, owned-resource ledger, pre-Implement gate, список отказов, least-privilege IAM-политики.
- `references/cost-tracking.md` (107 строк) — атрибуция и учёт затрат Bedrock: оплата за входные/выходные токены, подходы к атрибуции, application inference profiles, CUR 2.0, Cost Explorer, AWS Budgets.
- `references/guardrails.md` (220 строк) — Guardrails: три режима интеграции (guardrailConfig, guardContent, ApplyGuardrail), типы фильтров, PII-маскирование BLOCK vs ANONYMIZE, пробел логирования PII.
- `references/knowledge-bases-decision-guide.md` (23 строки) — decision guide: сначала выбрать тип KB, затем маршрутизация к правильному setup/retrieval reference; по умолчанию Managed KB.
- `references/knowledge-bases-retrieval.md` (136 строк) — retrieval для Customer-managed KB: таблица решения по Query API, синтаксис фильтрации метаданных, конфигурация retrieval.
- `references/knowledge-bases-setup.md` (260 строк) — создание Customer-managed KB с data source: 7 шагов (проверка prerequisites, стратегия чанкинга, выбор и настройка векторного стора, создание KB, data source, начальная ingestion, верификация).
- `references/managed-knowledge-bases-retrieval.md` (102 строки) — retrieval для Managed KB: `Retrieve` (single-shot) или `AgenticRetrieveStream` (агентный, только SDK); `RetrieveAndGenerate` — путь Customer-managed.
- `references/managed-knowledge-bases-setup.md` (130 строк) — создание Managed KB с data source: векторный стор/парсинг/retrieval управляются AWS; managed connector вместо `s3Configuration`; IAM-роли нужен только доступ к data-source connector.
- `references/model-invocation.md` (190 строк) — вызов моделей: структура запроса Converse API, стриминг ConverseStream, InvokeModel (provider-specific форматы).
- `references/model-migration.md` (73 строки) — чеклист миграции между поколениями Claude (4.5 → 4.6, 4.6 → 4.7): breaking changes, молчаливые сбои.
- `references/model-selection-guide.md` (92 строки) — выбор модели: 4 формата model ID, provisioning доступа, критерии выбора.
- `references/prompt-caching.md` (122 строки) — prompt caching: снижение задержки до 85% и затрат до 90%; два подхода, setup workflow, TTL, пороги токенов, debug-чеклист.
- `references/prompt-engineering-by-model.md` (143 строки) — промпт-инжиниринг по семействам моделей: только Bedrock-специфичное поведение; нормализация Converse API между моделями; Converse — для всего нового кода.
- `references/quota-health.md` (92 строки) — здоровье квот: per-model/per-region токенные квоты (TPM/TPD), механика резервирования maxTokens, workflow аудита, метрики CloudWatch.
- `references/sdk-converse-api-python.md` (155 строк) — Converse API на Python (boto3 `bedrock-runtime`): сжатые паттерны, установка, адаптивный retry для production.
- `references/sdk-converse-api-typescript.md` (176 строк) — Converse API на TypeScript (`@aws-sdk/client-bedrock-runtime`): сжатые паттерны, установка.
