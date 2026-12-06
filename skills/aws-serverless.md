# AWS Serverless

## Источник

- Путь исходника: `skills-src/aws-serverless/SKILL.md`
- Число строк: 215 (SKILL.md); всего в папке скилла — 13 файлов (SKILL.md, `.aws-skill-metadata`, 1 asset, 10 файлов в `references/`)
- Версия скилла: 8 (`.aws-skill-metadata`: `{"version": "v8"}`)
- Имя скилла: `aws-serverless`

## Описание

> «Routes serverless requests to a compute form factor and the skill that owns it.»

Скилл — **роутер** для serverless-работы на AWS. Он даёт одно opinionated-рекомендацию на каждый компонент приложения и на каждое поднятое измерение решения (form factor + capacity provider + orchestration + feature choices), затем передаёт работу каждому нужному специализированному скиллу. Не навязывать мультикомпонентное приложение одному form factor. Скилл хранит только shared Lambda reference material, у которого нет dedicated скилла.

Дословно из Overview:

> «This skill is the **router** for serverless work on AWS. It makes one opinionated recommendation for each application component and each raised decision dimension (form factor + capacity provider + orchestration + feature choices), then hands off to every specialized skill needed for that composition. Do not force a multi-component application onto one form factor.»

Область: Lambda, API Gateway, EventBridge, Step Functions и event-driven работа, пока выбор compute, orchestration или интеграции открыт — API backends, webhooks, jobs, cron, queue/stream consumers, durable workflows, event routing, Step Functions vs Durable Functions, Pipes vs native event source mappings для очередей и стримов. Решает Event Functions on-demand vs Managed Instances, Web Functions, MicroVMs, EventBridge rules/Scheduler/Pipes/bus, HTTP vs REST API. Владеет shared Lambda-референсами (cold starts, SnapStart, concurrency, event sources, function URLs, throttling, troubleshooting). Передаёт специализированному скиллу, как только запрос commits к одному form factor/сервису или описывает его определяющую фичу, не называя её (durable checkpointing и automatic step retries, Firecracker sandbox, managed instances, Node.js server). **Не для EC2, ECS/EKS/Fargate или Amplify hosting.**

> «Works best with the [AWS MCP server](https://docs.aws.amazon.com/aws-mcp/) — recommended for sandboxed command execution and audit logging. All guidance also works with standard AWS CLI access.»

Как пользоваться скиллом: Step 0 фиксирует точку входа (new, optimizing, migrating); Step 1 роутит компоненты, уже называющие технологию; Step 2 проходит compute decision flow (Tier 1 → 2) для каждого компонента, пока form factor и capacity provider не locked, Tier 3 edge cases — в `compute-decision-edge-cases.md`; Steps 3–5 решают orchestration, eventing и HTTP front door только когда запрос их поднимает; полные сравнения — в `orchestration.md` и `api-gateway.md`. Затем handoff каждому применимому специализированному скиллу и fallback к shared references для того, у чего нет dedicated скилла.

> «If a routed skill is not available in your environment, **the decision made here still stands**.»

## Когда применять (триггеры)

Применять, когда:

- строится новое serverless-приложение, тюнится существующий workload или мигрирует существующий workload на serverless (Step 0 — три точки входа);
- открыт выбор compute form factor: Event Functions, Web Functions или MicroVMs;
- открыт выбор capacity provider Event Functions: On-Demand vs Managed Instances;
- нужно координировать несколько шагов/сервисов/функций: orchestration, workflow, state machine, durable execution, saga, human approval, fan-out;
- нужно выбрать EventBridge capability: Scheduler, rules, Pipes, custom event bus (`eventsv2`);
- нужен HTTP front door: HTTP endpoint, API, webhook receiver без указания runtime/server model;
- нужен shared Lambda-референс без dedicated скилла: cold starts, SnapStart, concurrency, event sources, function URLs, throttling, troubleshooting.

**Не применять / маршрутизировать дальше:**

- запрос уже называет технологию → Step 1, прямой маршрут (см. таблицу ниже);
- EC2, ECS/EKS/Fargate, Amplify hosting — вне scope;
- после выбора специализированного скилла — следовать ему, а не re-derive его содержание здесь.

## Use cases

1. **Новый API backend / webhook receiver** — выбор между Web Functions (Node.js HTTP server), API Gateway + Event Function, Function URL.
2. **Queue/stream consumers** — SQS, Kinesis, Kafka, DynamoDB Streams, SNS: event source mappings, batch failures, фильтрация, concurrency.
3. **Jobs, cron, scheduled work** — EventBridge Scheduler вместо rules с schedule expression или always-on worker.
4. **Durable workflows** — saga как код (Durable Functions) vs визуальный state machine (Step Functions), waits до года, human approval, compensation.
5. **Event routing / fan-out** — новый custom event bus (`eventsv2`) для application events, replay, retention, ordering, deduplication, schema registry; Pipes для одного источника → один target с фильтрацией/enrichment.
6. **Оптимизация существующего Lambda** — bill слишком высок, cold starts, lag, throttling: capacity, concurrency, память, упаковка.
7. **Ре-платформинг с EC2/ECS** — runtime, duration и packaging как первые ограничения.
8. **AI-agent code sandboxes / ephemeral dev environments** — MicroVMs (Firecracker, сессии до 8 ч, OS-доступ, untrusted code).
9. **Node.js HTTP server на Lambda** — Web Functions: streaming AI-ответов, SSE, active-CPU billing, multi-Region endpoints за CloudFront.

## Процедуры и шаги

### Правила (применяются к каждой рекомендации, дословно)

1. **Be opinionated per component and resolved dimension.** Говорить «Use X because …». Не навязывать один сервис компонентам с разными требованиями; не выдавать нейтральные comparison-таблицы как ответ. Для *Decided*-измерения добавить одну клаузу, почему ближайшая альтернатива не подходит (например, Event и Web Functions не имеют OS-level доступа для eBPF; Durable Functions не имеет native `.sync`-интеграции для старта и ожидания Glue/ECS jobs); рекомендацию и её причины держать в финальном ответе даже после консультаций с другими скиллами/документацией.
2. **Resolve every raised component and decision dimension independently.** Form factor, capacity provider, orchestration и feature constraints — отдельные решения; решение одного не закрывает другое. Разные компоненты могут использовать разные form factors; один компонент может сочетать compute form factor с orchestration layer.
3. **Infer facts, not boundaries: classify each raised dimension before answering.**
   - *Decided* — запрос называет факт, разделяющий кандидатов (runtime, trigger, заявленная длительность/размер, «all steps are Lambda functions», «runs continuously») → commit, ничего не спрашивать по этому измерению.
   - *Leaning* — только качественный намёк («bursty», «uneven», «quiet overnight», «large dependencies», «untrusted», «thousands of short tasks», «takes a while»), а кандидат зависит от неназванного наблюдаемого факта → вести с provisional-выбором и почему, затем задать недостающий факт прямым вопросом (заканчивается на «?») и сказать, какой ответ переворачивает маршрут. Сказать, что изменило бы ответ, — не замена вопросу. Намёк поддерживает lean, никогда не заменяет deciding fact.
   - *Open* — нет usable hint → использовать narrowing question этого tier.
   - *Unraised* — запрос ни не спрашивает об измерении, ни не даёт сигнала → применять его default без вопроса (например, event-triggered функция без traffic/duration/instance-type/pricing-сигнала — **Event Functions · On-Demand**).
   
   Не reopen unraised/decided измерения, не более 3–4 вопросов всего, никогда не отвечать одними вопросами. Когда маршрут решает числовой порог — назвать его в вопросе, чтобы клиент ответил по своим метрикам (например, peak-to-mean ratio ниже 2 в пределах 5–10 минут для Managed Instances, Tier 2).
4. **Revise.** Новая информация → re-run затронутый tier и обновить рекомендацию.
5. **Do not guess facts.** Лимиты, runtimes, pricing и timeouts — из shared references; при нужной точности сверять с текущей документацией AWS.
6. **Route, do not duplicate.** После выбора специализированного скилла — следовать ему, а не re-derive его содержание здесь.

### Step 0 — Entry point: что делает пользователь

Если неясно — спросить один раз: *«Are you starting something new, tuning a workload you already have, or moving an existing workload onto serverless?»*

| Контекст | Сигналы | Путь |
|---|---|---|
| **New application** | «building», «starting», «new project», «greenfield», нет названного compute | Step 1, затем Step 2 decision flow |
| **Optimizing existing** | «bill is too high», «cold starts», «too slow», «lag», назван текущий Lambda setup | Step 2 Tier 2–3 (capacity, cold start, throughput), затем `lambda.md`, `concurrency.md`, `troubleshooting.md` |
| **Re-platform / migrate** | «moving off EC2/ECS», «containerize», «get off servers», «modernizing» | Step 2 с runtime, duration и packaging как первыми ограничениями, затем оптимизация |

### Step 1 — Direct routes (запрос уже называет технологию)

| Маршрут в | Когда запрос называет или ясно подразумевает | Не маршрутизировать, когда |
|---|---|---|
| **Event Functions** — этот скилл: `lambda.md`, `event-sources.md` | Lambda-функция, вызываемая event source/trigger (SQS, Kinesis, Kafka, S3, DynamoDB Streams, EventBridge, SNS, API Gateway, ALB, IoT, Function URL), HTTP handler, API или webhook receiver в заявленном non-Node.js runtime, container image, Lambda layers | Node.js HTTP server на порту (Web Functions), HTTP endpoint/API/webhook receiver без заявленного runtime (Step 5), customer-managed environment (MicroVMs), или выбор compute ещё открыт — Step 2. Tier 2 всё равно решает capacity provider |
| **aws-lambda-web-functions** | Lambda Web Functions, `aws lambda-web`, деплой Node.js HTTP server (Express, Hono, Fastify) на Lambda, CloudFront-fronted Node.js apps, multi-region HTTP endpoints, active-CPU billing, native HTTP response streaming для Node.js HTTP server | Заявленные non-Node.js runtimes, container images, event-driven triggers (SQS, Kinesis, S3, DynamoDB Streams) — это Event Functions |
| **aws-lambda-microvms** | Lambda MicroVMs, Firecracker microVM images, `launch/suspend/resume/terminate`, snapshot-resumable environments, VM-level isolation, untrusted/AI-generated code execution, retained files/processes между interactions, OS-доступ (FUSE, eBPF), gRPC/WebSocket servers на custom ports, сессии до 8 часов | Одна «isolation» для обычных request/response или event handlers. Event Functions имеют per-function isolation по умолчанию; использовать tenant isolation mode, когда среды должны быть dedicated одному invoker |
| **aws-lambda-managed-instances** | Lambda Managed Instances (LMI), capacity providers, `CapacityProviderConfig`, `PerExecutionEnvironmentMaxConcurrency`, EC2-backed Lambda, Savings Plans / Reserved Instances для Lambda, GPU или specific instance types для функций, async или ESM executions до 90 минут | Bursty-трафик, который scales to zero без instance-type/commitment-требования |
| **aws-lambda-durable-functions** | Durable execution, checkpoint-and-replay, `context.step` / `context.wait` / `context.invoke`, `withDurableExecution`, `durable-execution-sdk`, saga как код на Lambda, `LocalDurableTestRunner` | Визуальный/ASL workflow, Distributed Map, широкая оркестрация AWS-сервисов и non-Lambda compute — см. Step 3 |
| **aws-step-functions** | State machines, Amazon States Language (ASL), JSONata, Distributed Map, `.sync` / `waitForTaskToken`, оркестрация ECS/Fargate, Glue, SageMaker, Batch | Code-first оркестрация, владеемая в коде Lambda-приложения — см. Step 3 |
| **amazon-eventbridge-event-bus** | Новый EventBridge custom event bus (`eventsv2`), любой новый workload, публикующий собственные application events (включая single-account), pub/sub, независимые подписчики, choreography, центральная шина между командами/аккаунтами, ordered delivery per event group, replay, retention, deduplication, schema registry с open formats (CloudEvents, Avro, Protobuf), миграция с classic custom bus на эти возможности | Работающий существующий classic custom bus с rules и targets, EventBridge Scheduler, Pipes, Global Endpoints, Schema Registry сам по себе, API Destinations или Connections — остаются с этим скиллом (Step 4 и `orchestration.md`) |

### Step 2 — Compute decision flow

Tiers запускаются независимо для каждого компонента приложения. Переход на следующий tier — только когда предыдущий не дал confident match для этого компонента. Сначала lock form factor (Tier 1); Tier 2 решает capacity provider Event Functions; Step 3 — orchestration. Если промпт слишком vague, чтобы идентифицировать компонент: *«What are you trying to build?»*

**Tier 1 — Match the workload to a form factor.** Три form factor Lambda: **Event Functions**, **Web Functions**, **MicroVMs**. Capacity provider (On-Demand vs Managed Instances) — отдельное решение в Tier 2.

| Form factor | Locks, когда в запросе есть | Типичные use cases |
|---|---|---|
| **Event Functions** | Event source/trigger (SQS, Kinesis, Kafka, S3, DynamoDB Streams, EventBridge, SNS, API Gateway, ALB, IoT, Function URL), заявленный non-Node.js runtime для HTTP handler, container image, Lambda layers, event fan-out, retries/DLQ/idempotency semantics | Event-driven processing, queue/stream consumers, glue между сервисами, API Gateway backends |
| **Web Functions** | Node.js HTTP server, слушающий порт (Express, Hono, Fastify). Сюда же указывают: I/O-heavy request/response, где большая часть времени — ожидание сети; native response streaming или SSE; long-held/long-polling connections; multi-concurrent requests в одном sandbox; CloudFront впереди; multi-Region endpoints; «pay only for active CPU» | Web apps и REST backends на Node.js, streaming AI-ответов, Node.js backends, fan-out параллельных вызовов downstream и сборка ответа |
| **MicroVMs** | Customer-managed sandbox lifecycle (launch/suspend/resume/terminate), состояние, сохраняющееся между сессиями (memory, disk, processes), untrusted или LLM-generated code, OS-доступ (FUSE, eBPF), custom ports, per-session/per-tenant VM isolation, сессии до 8 часов | AI-agent code sandboxes, browser IDEs и notebooks, CI/build runners, security scanners, ephemeral dev environments |

Проверять runtime и trigger раньше billing-слов. Заявленный non-Node.js runtime — **Event Functions**, а event-driven функция или queue/stream trigger lock **Event Functions**, что бы запрос ни говорил про оплату idle wait, I/O-bound работу или multi-concurrency. Когда runtime/trigger решают form factor — назвать это в ответе как причину, почему Web Functions не применяется. Для Event Function эти wants — Managed Instances-сигналы в Tier 2, потому что Managed Instances запускает несколько invocations одновременно в одной execution environment. HTTP endpoint/API/webhook receiver без заявленного runtime — ни то, ни другое: не предполагать runtime; использовать Step 5 lean-and-ask.

Несколько строк могут совпасть, когда запрос описывает несколько компонентов. Роутить каждый компонент отдельно — например, Web Function control-plane API плюс MicroVM session workers — а не считать строки взаимоисключающими для всего приложения.

Ограничения, решающие ties: Web Functions и MicroVMs работают только на On-Demand; Managed Instances — capacity provider Event Functions (Tier 2), не form factor; Durable Functions работает только на Event Functions (On-Demand или Managed Instances). Web Functions — только Node.js (zip, без container images, без event source mappings, без Provisioned Concurrency и SnapStart). Duration ceilings: 30 мин на invocation на On-Demand и для синхронных invocations на Managed Instances; 15 мин на request на Web Functions; 90 мин на Managed Instances для async/ESM invocations; 8 ч на MicroVM-сессию; дольше — вне Lambda.

**Narrowing questions** (только когда Tier 1 не может классифицировать компонент; пропускать уже данные факты):

1. **Functions vs MicroVMs** — спросить: *«Does your application need the same execution environment it used before, for example to retain in-memory datasets or a working set of files, across interactions?»* → retained environment/customer-controlled lifecycle = **MicroVMs**. Individual executions = Functions → Q2.
2. **Event vs Web** — спросить: *«Is this component invoked through a queue, stream, event source or Lambda HTTP integration, or is it a Node.js HTTP server that listens on a port?»* → event/handler integration = **Event Functions** → Tier 2. Node.js HTTP server = **Web Functions**, если только не нужен container image или сохраняется существующая API Gateway-интеграция (существующие интеграции — реальная миграционная стоимость; переносить осознанно) — они остаются на **Event Functions** → Tier 2.

**Web Functions** → маршрут в **aws-lambda-web-functions** (только On-Demand; Provisioned Concurrency, SnapStart и Managed Instances не применяются). Essentials, если этот скилл не загружен: Node.js server продолжает слушать свой порт без переписывания handler; zip-деплой через `aws lambda-web create-web-function` (нераспознанная команда `lambda-web` означает устаревший AWS CLI); много конкурентных запросов делят одну execution environment, биллинг — active CPU + memory, время блокировки на I/O как CPU не биллится; native response streaming (SSE, LLM tokens); глобальный HTTPS endpoint с опциональным multi-Region serving, CloudFront впереди. Lambda Web Adapter — **не** замена Web Functions для Node.js HTTP app: это Event Functions-путь для non-Node.js runtimes, container images или существующей API Gateway-интеграции.

Durability — не вопрос form factor: работает ли работа как несколько координированных шагов, которые должны пережить crash, или ждёт таймеров/callbacks/approvals и затем resumes — решается в Step 3, когда form factor и capacity provider известны (Durable Functions работает на Event Functions с любым поддерживаемым capacity provider: **On-Demand или Managed Instances**).

**Tier 2 — Capacity provider (только Event Functions).** **On-Demand** scales to zero, подходит для spiky/unpredictable трафика со значимыми idle-периодами. **Lambda Managed Instances** запускает функцию на EC2-инстансах в вашем аккаунте и подходит для непрерывно утилизированного трафика (peak-to-mean ratio ниже 2 в пределах 5–10 минут); требуемый EC2 instance type или GPU (единственная Lambda-опция с GPU; container image functions); Savings Plans / Reserved Instance pricing; executions до 90 минут (только async/ESM invocations). Типичные Managed Instances workloads: непрерывно занятые stream consumers, always-busy APIs за API Gateway, длинные async batch jobs.

Форму трафика выводить из запроса или метрик. Если её нет и она меняет решение — спросить один раз в наблюдаемых терминах: *«Does peak traffic stay below twice the average within any 5–10 minute window (peak-to-mean ratio below 2), or does it spike higher or drain and sit idle for meaningful periods? Do you require committed-use pricing or a specific instance type?»*

- Нет traffic/duration/instance-type/pricing-сигнала → **Event Functions · On-Demand** как рекомендация, без capacity-вопроса (Rule 3, Unraised).
- Bursty или idle-периоды без instance/commitment-требования → **Event Functions · On-Demand**.
- Непрерывно утилизированный, или instance/GPU/commitment-требование → **Event Functions · Managed Instances** → маршрут в **aws-lambda-managed-instances**. GPU-требование решает это независимо от формы трафика.

Managed Instances выбирается при создании функции: создать новую функцию, привязанную к capacity provider, и перевести на неё трафик; не описывать это как переключение настройки на существующей On-Demand-функции.

Также выбирать Managed Instances, когда одному execution нужно больше 30 минут, до 90 минут (только async/ESM invocation; синхронные invocations сохраняют 30-минутный ceiling на обоих провайдерах). Не reopen явный continuous/always-busy сигнал только чтобы спросить про instance type или pricing. Если запрос говорит только «steady» без наблюдаемой формы трафика — спросить, правда ли работает непрерывно или есть длинные idle-периоды. Желание, чтобы обработка оставалась «steady»/«predictable», — это цель throughput-control (Tier 3, stream/queue consumers), не traffic-shape сигнал. Слова «bursty», «light», «uneven», «quiet for long stretches» lean **On-Demand**, но это Leaning hints (Rule 3), когда взвешивается Managed Instances: рекомендовать On-Demand provisionally и спросить, сколько invocations выполняется одновременно на пике (Managed Instances упаковывает несколько одновременных invocations в одну execution environment, окупается только при их конкурентности) и падает ли трафик правда до нуля. «High-volume» stream/queue — тоже Leaning, в сторону **Managed Instances**: объём сам по себе не даёт форму трафика, поэтому рекомендовать Managed Instances provisionally и задать peak-to-mean вопрос; Decided — только когда запрос говорит, что consumer always busy или runs continuously. Per-key ordering ограничивает параллелизм на любом провайдере: Kinesis и DynamoDB Streams держат порядок per partition key, поэтому конкурентность — максимум shards × `ParallelizationFactor` (1–10), а SQS FIFO queue выполняет максимум один batch per message group ID за раз (`event-sources.md`). Много коротких параллельных задач сами по себе — не Managed Instances-сигнал; спросить, one-off/periodic batch, который drains to zero (On-Demand), или непрерывный stream (Managed Instances).

**Tier 3 — Edge cases (после lock form factor и capacity).** Headline-решения; вопросы, пороги и caveats — в `compute-decision-edge-cases.md` (читать, когда запрос поднимает один из этих):

- **Duration** — рассматривать total durable-workflow duration и длительность одного активного invocation как отдельные лимиты. Неуказанный upper bound — не значение: «long-running», «well past 30 minutes» не подразумевает > 90 минут. Invocation до 30 минут подходит On-Demand; `Timeout` ставить выше ожидаемого времени. Одна длительность, даже близкая к 30 минутам, — не Managed Instances-сигнал. Для async/ESM invocation, заведомо превышающего 30 минут, без заявленного максимума — provisionally **Managed Instances** и спросить: *«What is the maximum duration of the longest single invocation?»* ≤ 90 мин → **Managed Instances**; > 90 мин → **aws-containers** / **aws-compute**. Для customer-managed sandbox/stateful session — **MicroVMs** до 8 ч; сессия MicroVM > 8 ч → **aws-compute**. Синхронная Event Function > 30 мин → **aws-containers** / **aws-compute**. Несколько координированных Lambda-задач → **Durable Functions** (Step 3).
- **Stream or queue lag** (backlog, растущий `ApproximateAgeOfOldestRecord`) → **provisioned mode для event source mapping** (min/max pollers); Provisioned Concurrency ничего не делает для backlog — `concurrency.md`.
- **SQS consumer, который не должен перегружать downstream** (база данных при всплесках) — Leaning (Rule 3) → provisionally **maximum concurrency на SQS event source mapping** (`ScalingConfig.MaximumConcurrency`, 2–1,000), который ограничивает, сколько invocations движет эта очередь, пока сообщения ждут в очереди, затем спросить: *«Is the goal to cap throughput so the database is never overloaded, or to guarantee a minimum processing rate during spikes?»* Cap → maximum concurrency; guaranteed floor → **provisioned mode** для event source mapping (minimum pollers). Их нельзя комбинировать на одном mapping. Reserved concurrency ограничивает всю функцию вместо этого — `concurrency.md`.
- **First-request latency на On-Demand** → сначала бесплатные рычаги (меньший deployment package, меньше/легче layers, lazy initialization, right-sized memory — `lambda.md`), затем выбор из трёх рычагов: **Provisioned Concurrency**, когда задержка — environment start-up и нужен double-digit-millisecond overhead; **SnapStart**, когда тяжёлый initialization code на Java, Python или .NET делает sub-second приемлемым (zip или любой container image); **Managed Instances**, когда трафик никогда не достигает нуля и держит steady floor. Явный «always busy»/continuous-traffic сигнал уже Decided → **Managed Instances**, без lever-вопроса. Трафик волнами или «quiet» не говорит, достигает ли он нуля: дать provisional lever и спросить, падает ли трафик до нуля, какой runtime и задержка — environment start-up или initialization code.
- **Packaging — отдельное решение от capacity** — zip vs container image решается размером артефакта (за zip-лимитами → container image, `lambda.md`), а форму трафика решает capacity provider. Когда упомянуты native binaries или large dependencies без размера — рекомендовать On-Demand с container image, если превышает zip-лимиты, и спросить упакованный размер.
- **Steady/«always busy» трафик для удаления cold starts** → **Managed Instances** (warm, multi-concurrent instances убирают cold starts).
- **Untrusted или user-submitted code** → provisionally **MicroVMs** (VM-level session isolation, OS-доступ, состояние, сохраняющееся под customer-managed lifecycle). Если запрос не говорит, может ли код быть adversarial, нужен ли elevated OS-доступ/custom ports или сохраняется ли состояние между runs — спросить и назвать оба пути: короткие stateless runs нетестированного, но non-adversarial кода от аутентифицированных пользователей могут остаться на **Event Functions · On-Demand**, где каждая execution environment выполняет одну invocation за раз и никогда не shared между функциями.
- **Tenant isolation** → event handlers, которым нужны execution environments, dedicated одному invoker, используют **tenant isolation mode** на Event Functions · On-Demand; это не создаёт fresh VM на invocation. Persistent per-tenant environment, untrusted code, retained files/processes или OS-доступ → **MicroVMs**. Голое требование «strict tenant isolation» — Leaning (Rule 3): рекомендовать tenant isolation mode provisionally и спросить, запускают ли тенанты собственный код или нужен persistent environment/OS-доступ.
- **Conflicting signals** — например, Node.js web app со steady high-volume трафиком (Web Functions по programming model, Managed Instances по трафику) → представить оба варианта с one-line tradeoff и дать решать пользователю; иначе commit к одной рекомендации.

**Hand-off после решения.** Применить каждую relevant строку. Специализированный скилл владеет каждым implementation-измерением; компонент может требовать и compute-скилл, и orchestration-скилл. Для Event Functions · On-Demand открывать только тот reference, чей trigger применяется.

| Решение или фича | Продолжить с |
|---|---|
| Event Functions · Managed Instances | **aws-lambda-managed-instances** |
| Web Functions | **aws-lambda-web-functions** |
| MicroVMs | **aws-lambda-microvms** |
| Durable Functions | **aws-lambda-durable-functions** |
| Event Functions · On-Demand — конфигурация функции: memory, timeout, VPC, layers, Function URLs, cold starts, SnapStart, packaging (zip vs container image) | `lambda.md` |
| Event Functions · On-Demand — триггер: SQS, DynamoDB Streams, SNS, Kinesis, фильтрация, batch failures | `event-sources.md` |
| Event Functions · On-Demand — reserved/Provisioned Concurrency, throttling, ESM provisioned mode для stream/queue lag | `concurrency.md` |
| Event Functions · On-Demand — SAM/CDK/CloudFormation ресурсы и деплой | `deployment.md` |
| Event Functions · On-Demand — подключение API Gateway, DynamoDB, VPC internet access | SOPs ниже |

### Step 3 — Orchestration: Durable Functions vs Step Functions

Роут сюда, когда пользователь хочет координировать несколько шагов, сервисов или функций. Триггеры: «orchestration», «workflow», «state machine», «multi-step coordination», «coordinate Lambda functions», «durable execution», «pipeline with retries», saga/compensation pattern, human approval, fan-out, long-running async coordination.

При старте новой оркестрации — показать AWS Lambda Durable Functions и AWS Step Functions до имплементации, если запрос уже не даёт полный deciding fact. Retries, branching, waits, approvals и generic «on AWS» — shared orchestration-сигналы, не state-machine-сигналы: когда запрос даёт только их, представить оба выбора и их tradeoff upfront, задать implementation-model вопрос и пока не выбирать ни один сервис. Решать orchestration независимо от compute и capacity. Можно использовать Durable Functions как оркестратор для MicroVMs.

- **Code-first сигналы → рекомендовать Durable Functions как единственный ответ** (упомянуть Step Functions максимум одной строкой; не представлять их как co-equal опции и не задавать implementation-model вопрос): workflow должен жить в application code или «normal code»; пользователь называет поддерживаемый Durable Functions runtime (Python 3.13+, Node.js 22+, Java 17+ или .NET 8+; Rust и Go в preview); workflow placed на Lambda («on Lambda», «all steps are Lambda functions») и нуждается в durable-поведении: human approval или callback, длинный wait (дни до года), checkpointed progress, переживающий failures, resume, retries или compensation; или workflow заменяет hand-built checkpoint/retry state. Вызовы из durable steps к внешним APIs/базам остаются code-first операциями; они не делают workflow heterogeneous. Deciding reasons назвать явно: orchestration остаётся в application code в поддерживаемом runtime, а асинхронно вызванный durable execution может ждать до 1 года без compute cost, пока suspended.
- **State-machine сигналы → рекомендовать Step Functions** (упомянуть Durable Functions максимум одной строкой): пользователь явно хочет ASL/state-machine authoring, визуальный/auditable workflow, shared cross-team contract, JSONata для payload и data transformation, Distributed Map (до 10,000 параллельных child executions, итерация по сотням миллионов items), TestState для unit-тестирования отдельных states, или неподдерживаемый runtime.
- **Implementation model не заявлена** — только когда запрос не называет ни поддерживаемый язык, ни Lambda как место выполнения шагов, и нет state-machine сигнала (generic saga, approval, fan-out, retry, branching или crash-recovery «on AWS») → provisionally рекомендовать **Lambda Durable Functions** для code-first оркестрации, назвать **AWS Step Functions** как визуальную/ASL и broad service-integration альтернативу с one-line tradeoff и спросить: *«Will every step run as your own code on Lambda, or should a visual state machine coordinate other AWS services?»* Когда неясен и сам durable design — спросить, как долго может длиться longest wait или должен ли какой-то шаг выполняться exactly once. Одни durable-сигналы (waits, approvals, crash recovery) устанавливают, что orchestration нужна, а не где она живёт. Не выводить Step Functions только потому, что код вызывает внешний API или базу.

**Tradeoff (когда подходит любой):** Durable Functions держит orchestration в коде Lambda-приложения — Python 3.13+, Node.js 22+, Java 17+ или .NET 8+, Rust и Go в preview — с checkpoint/replay (`context.step` / `context.wait` / `context.invoke`), retries, conditions, callbacks и execution history. Durable executions могут выполняться до 1 года на async invocations при нулевой стоимости ожидания; каждый шаг ограничен timeout capacity provider Event Functions. Step Functions выносит orchestration в managed визуальный state machine с 200+ native service integrations и Distributed Map (Standard executions до 1 года, Express до 5 минут). Полное сравнение: `orchestration.md`; имплементация принадлежит routed скиллу.

### Step 4 — Eventing: какой EventBridge capability

Выбирать capability по use case, который описывает запрос (trigger, event origin, topology, существующие инвестиции); не задавать EventBridge clarifying questions. Полные детали — в `orchestration.md`.

- **Time-based triggers** (cron, rate, one-time; retries, maximum event age, DLQ) → **EventBridge Scheduler**, не rules с schedule expression и не always-on worker.
- **Один poll-based источник → одна Lambda-функция** (SQS, Kinesis, DynamoDB Streams, Kafka/MSK, Amazon MQ), когда native batching/filtering/retry controls достаточно → **native event source mapping Event Function**, не Pipe.
- **Один poll-based источник → один target с фильтрацией, enrichment или transformation**, или non-Lambda target → **EventBridge Pipes**. У Pipe ровно один target.
- **Несколько consumers нуждаются в событиях из poll-based источника** → один Pipe может фильтровать/enrich и target **новый custom event bus**; каждый consumer владеет subscriber. Не создавать по одному Pipe на consumer, чтобы симулировать fan-out.
- **AWS service state-change events на default bus** или устоявшаяся classic single-account интеграция → **EventBridge rules** с content-based patterns.
- **Новый workload, публикующий собственные application events** — включая single-account workload — или нуждающийся в независимых subscribers, retention/replay, ordering, deduplication, schema registry, cross-team/account sharing → **новый EventBridge custom event bus** (`eventsv2`) → **amazon-eventbridge-event-bus**.
- **Существующий classic custom bus, переходящий на new-bus capabilities** → **amazon-eventbridge-event-bus** migration guidance. Соединить classic и new buses мостом, чтобы producers и consumers переходили независимо; оставить classic для неподдерживаемых требований вроде Global Endpoints.

Если шаги должны выполняться в определённом порядке с checkpointed progress, retries, waits или compensation — это orchestration, а не eventing: решать Durable Functions vs Step Functions в Step 3.

### Step 5 — HTTP front door

Node.js HTTP server → **Web Functions** (Tier 1). Когда запрос просит HTTP endpoint, API или webhook receiver, не называя runtime/server model и нужна ли API management, — это Leaning (Rule 3), и никакой runtime предполагать нельзя: назвать три опции (Web Functions для Node.js server, API Gateway перед Event Function, Function URL для одной функции без API management), дать provisional default и спросить runtime/server model и нужны ли per-client rate limits, API keys, WAF или request validation. Иначе по умолчанию ставить **API Gateway HTTP API** перед Event Functions — до ~70% ниже цена за запрос, чем у REST API, и ниже latency — и переходить на **REST API** только ради его эксклюзивных фич (WAF, usage plans и API keys, request validation и transformation, caching, canary deployments, private или edge-optimized endpoints); при рекомендации API front door явно назвать этот cost/feature tradeoff. Persistent bidirectional connections → **API Gateway WebSocket API**; одна Event Function, которой нужен HTTPS endpoint без API management → **Lambda Function URL**. Front-door таблица, квоты и authorizers: `api-gateway.md`; процедуры подключения: API Gateway SOPs ниже.

### Step-by-step task procedures (tested CLI SOPs)

| Использовать этот скилл | Для задачи |
|---|---|
| **connecting-lambda-to-api-gateway** | Подключить существующую Lambda к новому REST/HTTP API: proxy integration, permissions, CORS, throttling, access logging, deployment |
| **connecting-lambda-to-dynamodb** | Подключить Lambda к DynamoDB: IAM execution role, read/write permissions, stream event source mapping |
| **creating-api-gateway-stage** | Создать API Gateway stage с CloudWatch logging, X-Ray tracing, throttling, WAF association и authorization |
| **deploying-custom-domain-rest-api** | Развернуть Regional REST API с custom domain: ACM cert, Lambda backend, request authorizer, base path mapping, Route 53 DNS |
| **debugging-lambda-timeouts** | Систематически диагностировать таймаутящуюся Lambda: config, CloudWatch logs/metrics, VPC, cold starts, memory, downstream calls |
| **enabling-lambda-vpc-internet-access** | Дать VPC-attached Lambda интернет-доступ: NAT Gateway, subnet routing, security groups |
| **processing-s3-uploads-with-step-functions** | Развернуть event-driven workflow: S3 upload → EventBridge → Step Functions → Lambda (small files) или Fargate (large files), с VPC/ECR/ECS/IAM |

## Примеры

1. **Web Function control-plane API + MicroVM session workers.** Один application сочетает form factors: Node.js streaming control-plane API — на Web Functions, а каждая пользовательская сессия — в state-preserving MicroVM. Решение принимается per component, не один раз на всё приложение.
2. **S3 upload → EventBridge → Step Functions → Lambda/Fargate.** Event-driven workflow: загрузка в S3 → EventBridge → Step Functions → Lambda для маленьких файлов или Fargate для больших, с VPC/ECR/ECS/IAM (SOP `processing-s3-uploads-with-step-functions`).
3. **Lambda + API Gateway.** Подключение существующей Lambda к новому REST/HTTP API: proxy integration, permissions, CORS, throttling, access logging, deployment (SOP `connecting-lambda-to-api-gateway`). Главный gotcha: причина 502 №1 — malformed proxy response (`body` должен быть `JSON.stringify`'d string в форме `{statusCode, headers, body}`).
4. **Lambda + DynamoDB.** IAM execution role, read/write permissions, stream event source mapping (SOP `connecting-lambda-to-dynamodb`).
5. **VPC Lambda без интернета.** Private subnet + NAT Gateway в public subnet; public subnet сам по себе Lambda публичный IP не даёт; для AWS-сервисов — VPC endpoints (бесплатно для S3/DynamoDB gateway endpoints). SOP `enabling-lambda-vpc-internet-access`.
6. **Диагностика таймаутящей Lambda.** Систематически: config, CloudWatch logs/metrics, VPC, cold starts, memory, downstream calls (SOP `debugging-lambda-timeouts`).
7. **Regional REST API с custom domain.** ACM cert, Lambda backend, request authorizer, base path mapping, Route 53 DNS (SOP `deploying-custom-domain-rest-api`).
8. **Durable Functions: saga как код.** Workflow живёт в application code (Python 3.13+/Node.js 22+/Java 17+/.NET 8+), шаги — `context.step`/`context.wait`/`context.invoke`, checkpoint/replay, waits до года без compute cost; противовес — Step Functions с ASL, JSONata, Distributed Map до 10,000 параллельных child executions.
9. **React frontend + Python FastAPI backend — отдельные решения.** Статический frontend — на web-hosting сервисе; FastAPI — Event Function за API Gateway/ALB/Function URL, опционально с Lambda Web Adapter. Не роутить FastAPI в Web Functions (Node.js-only). SQLite — только для локальной разработки/прототипа: локальная файловая система Lambda ephemeral и не shared; persisted данным нужна durable база (`architecture.md`).
10. **SQS consumer, который не должен перегружать базу.** Provisionally `ScalingConfig.MaximumConcurrency` (2–1,000) на SQS event source mapping как cap throughput; вопрос: cap throughput или guaranteed minimum rate — во втором случае provisioned mode (minimum pollers); комбинировать нельзя.
11. **Function URL 403 при `AuthType=NONE`.** Вызов Function URL всегда требует и `lambda:InvokeFunctionUrl`, и `lambda:InvokeFunction`; через CLI/API нужны два отдельных `add-permission` (консоль и SAM добавляют оба автоматически) (`troubleshooting.md`).
12. **CORS под proxy-интеграцией.** Lambda сама возвращает CORS-заголовки на каждый ответ, включая ошибки; кнопка «Enable CORS» в консоли не применяется. HTTP API — `CorsConfiguration`. Никогда `AllowOrigin: '*'` в production (CWE-942) — указывать точный домен.

## Hello-world

В скилле нет hello-world-сценария. Поиск по всем файлам трёх скиллов группы не дал ни одного упоминания hello-world; единственный «hello» во всей группе — incidental-строка `"hello, world"` в примере парсинга в `sql-logs-traces.md` скилла `aws-observability`.

## Ограничения и guardrails

- **Security baseline для каждой рекомендации** (дословно): least-privilege execution roles per function; никаких `*` resource policies на Function URLs или API Gateway (`AuthType: NONE` и open access — никогда defaults); encryption at rest для очередей, стримов и state; CloudTrail плюс CloudWatch alarms на errors и throttles.
- **Orchestration хранит state и payloads** — Step Functions записывает полный input/output в execution history (консоль и, если включено, CloudWatch Logs). Включить execution logging, алармить на failures, least-privilege per-workflow roles, никогда не пропускать secrets, tokens или PII через workflow state (ссылаться по Secrets Manager/ARN pointer), применять customer-managed KMS key, когда state чувствителен.
- **Tenant isolation mode — не fresh VM.** Дедицирует execution environments Event Functions одному invoker; для untrusted code, retained per-session state, customer-controlled lifecycle или OS-доступа — MicroVMs. Не полагаться на application-level sandboxing внутри shared execution environment.
- **Публичные HTTP endpoints** (Web Functions, API Gateway, Function URLs) — за AWS WAF с throttling, input validation и TLS через ACM-сертификаты.
- **Не гадать факты.** Лимиты, runtimes, pricing и timeouts — из shared references; при нужной точности сверять с текущей документацией AWS: «Reference files contain specific runtime versions, quotas, pricing premiums and feature matrices that change.»
- **Duration ceilings — жёсткие границы:** On-Demand 30 мин/invocation; Web Functions 15 мин/request; Managed Instances 90 мин (только async/ESM); MicroVM-сессия 8 ч; дольше — вне Lambda (aws-containers / aws-compute).
- **Guardrail: где живут файлы скилла (MCP vs local install).** При загрузке через AWS MCP `retrieve_skill` скилл не установлен локально — каждый reference/asset забирать через тот же `retrieve_skill` с параметром `file` (например, `file="references/lambda.md"`); НЕ читать эти пути с локального диска и НЕ искать их в файловой системе. При локальной установке — читать из локальной директории скилла по относительным путям. Это различие касается только packaged-файлов скилла; код приложения пользователя — всегда из его working directory. Никогда не fetch/write данные клиента через `retrieve_skill`.
- **Не reopen решённые/неподнятые измерения; не более 3–4 вопросов всего; никогда не отвечать одними вопросами.**

## Ссылки на документацию AWS

Ссылки, явно приведённые в файлах скилла:

- AWS MCP server — https://docs.aws.amazon.com/aws-mcp/
- Lambda best practices — https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html
- Lambda response streaming — https://docs.aws.amazon.com/lambda/latest/dg/configuration-response-streaming.html
- Lambda event source mappings — https://docs.aws.amazon.com/lambda/latest/dg/invocation-eventsourcemapping.html
- Lambda concurrency — https://docs.aws.amazon.com/lambda/latest/dg/lambda-concurrency.html
- Lambda Managed Instances scaling — https://docs.aws.amazon.com/lambda/latest/dg/lambda-managed-instances-scaling.html
- SnapStart runtime hooks (custom) — https://docs.aws.amazon.com/lambda/latest/dg/snapstart-runtime-hooks-custom.html
- SnapStart uniqueness — https://docs.aws.amazon.com/lambda/latest/dg/snapstart-uniqueness.html
- Lambda testing guide — https://docs.aws.amazon.com/lambda/latest/dg/testing-guide.html
- Lambda Function URLs auth — https://docs.aws.amazon.com/lambda/latest/dg/urls-auth.html
- Well-Architected Serverless Applications Lens — https://docs.aws.amazon.com/wellarchitected/latest/serverless-applications-lens/welcome.html

Дополнительно скилл требует сверять runtime versions, quotas, pricing premiums и feature matrices с текущей документацией AWS при production-точности.

## Связи с другими скиллами

- **`aws-lambda-web-functions`** — маршрут Step 1 / Tier 1: Node.js HTTP server на Lambda (Web Functions, On-Demand only).
- **`aws-lambda-microvms`** — маршрут Step 1 / Tier 1: Firecracker MicroVMs, untrusted code, сессии до 8 ч.
- **`aws-lambda-managed-instances`** — маршрут Step 1 / Tier 2: Managed Instances capacity provider (EC2-backed, GPU, до 90 мин).
- **`aws-lambda-durable-functions`** — маршрут Step 1 / Step 3: durable execution, checkpoint/replay, saga как код.
- **`aws-step-functions`** — маршрут Step 1 / Step 3: ASL state machines, Distributed Map, `.sync`/`waitForTaskToken`.
- **`amazon-eventbridge-event-bus`** — маршрут Step 1 / Step 4: новый custom event bus (`eventsv2`), миграция с classic bus.
- **SOP-скиллы** (тестированные CLI-процедуры): `connecting-lambda-to-api-gateway`, `connecting-lambda-to-dynamodb`, `creating-api-gateway-stage`, `deploying-custom-domain-rest-api`, `debugging-lambda-timeouts`, `enabling-lambda-vpc-internet-access`, `processing-s3-uploads-with-step-functions`.
- **`aws-containers` / `aws-compute`** — выход за пределы Lambda при duration > 90 мин (async/ESM), > 8 ч (MicroVM), синхронных вызовах > 30 мин.
- **`aws-observability`** (домен observability) — двусторонняя связь: production readiness и troubleshooting в `aws-serverless` опираются на CloudWatch logs/metrics и алармы на errors/throttles; `aws-observability` даёт CDK-шаблон мониторинга Lambda (`alarm-template.ts`) и диагностирует Lambda-сервисы (Dynamic Instrumentation, Profiles).
- **AWS MCP server** — рекомендованный инструмент выполнения (sandboxed command execution, audit logging).

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (215 строк) | Корневой файл: роутер serverless — правила, Step 0–5, Tier 1–3 decision flow, SOP-таблица, security considerations, MCP-vs-local guardrail. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v8"}`. |
| `assets/powertools-handler.py` (50 строк) | Шаблон Lambda-хендлера: Powertools Logger, Tracer, Metrics, Idempotency (DynamoDBPersistenceLayer); `log_event=True` — только вне production (события могут содержать токены/PII). |
| `references/api-gateway.md` (150 строк) | API Gateway: выбор front door, REST vs HTTP сравнение, таймауты и payloads, throttling/квоты, authorizers, WebSocket, CORS gotchas; 502 №1 — malformed proxy response. |
| `references/architecture.md` (121 строка) | Паттерны serverless-приложений: opinionated defaults и constraints по паттернам (REST/HTTP API, event processing, orchestration, fan-out); решение — per component. |
| `references/compute-decision-edge-cases.md` (78 строк) | Tier 3 edge cases: duration ceilings (таблица), long-lived sessions, cold start vs stream lag, first-request latency, steady-state Managed Instances, tenant isolation. |
| `references/concurrency.md` (86 строк) | 4 типа concurrency (Reserved, Provisioned, Maximum Concurrency per SQS ESM 2–1,000, ESM provisioned mode) с точными числами и правилами несовместимости. |
| `references/deployment.md` (94 строки) | Деплой: SAM resource types (`AWS::Serverless::*`), SAM Globals, CDK serverless constructs, fast iteration. |
| `references/event-sources.md` (165 строк) | Event sources: SQS ESM параметры, DynamoDB Streams, фильтрация событий, partial batch failures (`ReportBatchItemFailures`), error handling и concurrency. |
| `references/lambda.md` (191 строка) | Lambda-референс: cold start optimization (SnapStart: Java 11+, Python 3.12+, .NET 8+), memory/timeout, VPC, runtime lifecycle, Function URLs, Powertools и packaging. |
| `references/orchestration.md` (157 строк) | Оркестрация: Standard vs Express Step Functions, лимиты state machine, error handling, какой EventBridge capability, rules/pipes/patterns, Step Functions vs Durable Functions. |
| `references/production.md` (156 строк) | Production readiness: pre-deployment checklist, architecture trade-offs, observability, idempotency, response streaming, anti-patterns. |
| `references/troubleshooting.md` (184 строки) | Troubleshooting: quick fixes (502, CORS, 504, VPC без интернета, ImportModuleError), Lambda/API Gateway gotchas, точные CLI-команды. |
