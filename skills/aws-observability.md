# AWS Observability

## Источник

- Путь исходника: `skills-src/aws-observability/SKILL.md`
- Число строк: 373 (SKILL.md); всего в папке скилла — 60 файлов (SKILL.md, `.aws-skill-metadata`, 2 asset, 30 файлов в `references/`, 26 скриптов в `scripts/`)
- Версия скилла: 17 (`.aws-skill-metadata`: `{"version": "v17"}`)
- Имя скилла: `aws-observability`

## Описание

> «Investigates root cause on the Omni context graph and Intelligence observations; builds/configures/debugs AWS observability - detecting Omni vs classic.»

Доменная экспертиза по AWS observability — метрики, логи и трейсы — для **двух продуктов**, которые делят имя CloudWatch, но являются отдельными сервисами с отдельными control planes, data models и APIs.

| | CloudWatch | CloudWatch Omni |
|---|---|---|
| **Что это** | Log groups, classic metric namespaces и OpenTelemetry-метрики, alarms, Log Insights, X-Ray, Application Signals | Application Observability / Agent Observability. **Space** на аккаунт на регион — граница доступа поверх CloudWatch **Dataset** аккаунта (OpenTelemetry logs, traces, metrics); Dataset — ресурс CloudWatch, который Space читает, а не содержит |
| **Control plane** | `aws cloudwatch`, `aws logs`, `aws xray`, `aws application-signals` | `aws cloudwatchomni` (endpoint prefix `cloudwatch-omni`, signing name `cloudwatch`) |
| **Query** | Log Insights query language; `GetMetricData` (classic metrics); **PromQL** по OTel-метрикам (Prometheus-compatible API, Query Studio) | SQL по `logs.default` / `traces.default`; PromQL по OTLP, span-derived и OTel-enriched vended metrics only (classic, custom и usage metrics, например `AWS/Logs` `IncomingBytes`, недоступны ни через какой PromQL); named views |
| **Notify** | Alarms (metric, PromQL, composite, anomaly) | **Alerts** (SQL/PromQL rule, contributors, OK/WARNING/CRITICAL/NODATA) |
| **Topology** | Application Signals service map | **Context graph** (GetContextGraph) |
| **Access** | Только IAM | Domain → Space → **access grants** и **access profiles** (настройка — в `setting-up-cloudwatch-observability`) |
| **Только здесь** | Dynamic Instrumentation, Synthetics canaries, CloudTrail auditing, EMF | Agent-quality evaluation, views, context graph |
| **First-time setup** | Application Signals onboarding — ADOT auto-instrumentation, add-on `amazon-cloudwatch-observability`, ServiceEvents, CI/CD metadata | Domain → Space → grants → telemetry in → plain-ADOT instrumentation |
| **References** | `references/cloudwatch/` | `references/cloudwatch-omni/` |

Дословно из Overview:

> «**This skill covers *using* both products, never setting either one up.** Both first-time setup paths above live in **`setting-up-cloudwatch-observability`** (same two-folder split); route there rather than describing an onboarding procedure from memory.»
>
> «Enabling Omni does not replace CloudWatch; log groups, metrics, and alarms keep working, and most customers use both.»
>
> «**Works best with** the [AWS MCP server](https://docs.aws.amazon.com/aws-mcp/) — enables running CLI commands, querying CloudWatch, and validating configurations directly. All guidance also works with standard AWS CLI access.»
>
> «**Note:** Reference files contain specific runtime versions, quota values, and feature matrices that may change. When precision matters (e.g. deploying to production, choosing a runtime, or checking a quota), confirm values against current AWS documentation rather than relying solely on the values in these files.»

Скилл **не** для app logging и не для threat detection. First-time setup любого продукта — не здесь: это скилл `setting-up-cloudwatch-observability`.

## Когда применять (триггеры)

### Scope guard — решение о scope (дословно)

> «This skill owns the scope decision for every request routed to it, and this section is its sole home.»
>
> «**If a request is NOT about AWS observability with CloudWatch or CloudWatch Omni (weather, trivia, general chit-chat, non-observability coding), decline it in one sentence: state plainly that it is out of scope, never fabricate an answer, and never claim a false capability limitation (no "no internet access", no "no weather data") — the reason is simply that it is out of scope. Then redirect by naming what this skill does cover: querying CloudWatch and CloudWatch Omni logs, traces, and metrics, building dashboards, configuring alerts, investigating a service, or agent evaluation.**»
>
> «Do **not** attempt the off-topic task, and do **not** call a tool or run a query in pursuit of it. Keep it brief: no lecture, no long refusal.»

### Step 0 — CloudWatch или CloudWatch Omni? (решать до роутинга)

Естественная формулировка («set up an alert for high latency», «build a dashboard», «query my logs») не говорит, какой продукт имеет в виду клиент.

1. **Клиент называет продукт.** «Omni», «Application Observability», «Agent Observability», Space, Domain, Dataset, access grant, `spaceId`, `cloudwatch-omni`, Omni SQL, views, context graph, evaluators, agent evaluation / scoring traces / online или continuous evaluation / `gen_ai.evaluation`, span-словарь в SQL (`traces.default`, `logs.default`, `durationNano`, `status.code`, resource attributes в SQL-запросе) → **Omni**. «Log Insights», «log group», «metric namespace», «CloudWatch alarm», «metric alarm», «PromQL alarm», «composite alarm», «anomaly alarm», «X-Ray», «Application Signals», «canary», «CloudTrail», «Dynamic Instrumentation», «Query Studio», OTLP metrics → **CloudWatch**. «CloudWatch Profiles», «continuous profiling», «flame graph», «profile», «hotspot», «where does `<service>` spend CPU», «memory leak in `<service>`», «lock contention», «which services are profiled / send profiles» → **CloudWatch** (Profiles). **PromQL — в обоих продуктах**, поэтому один PromQL продукт не выбирает; остальное в запросе — да. В любом случае PromQL писать и запускать по `cloudwatch/promql.md`. «Log group» внутри agent-evaluation запроса — это online-evaluation data source для проверки, не CloudWatch-сигнал. Голый «alarm» (или «alert») без другого product-сигнала — ambiguous: fall through к правилу 3 и probe: Space → Omni alert; нет Space → CloudWatch alarm. Сказать в ответе, что probe нашёл и какой продукт это выбирает, и дать пользователю переключиться до того, как что-то построено. «PromQL **alarm**» — это CloudWatch alarm на OTel-метриках.
2. **Knowledge/how-to вопрос** («what is an Omni alert», «does Omni have an API», «how do alerts differ from alarms») → отвечать из reference-файлов напрямую. **Не** probe аккаунт и не уводить в другой продукт. Есть ли capability — факт о продукте, не об аккаунте. `concepts.md` несёт полную feature-equivalence matrix.
   - 2a. **Authoring / how-to alert request** — «create / set up / write an Omni alert that fires when X», «how should I alert on Y» — без Space/Region и без go-ahead реально создавать — это **HOW-TO** запрос. Сначала дать authoring guidance (alert-строка «Must-state checklists», затем `alerts.md`) из reference-файлов. **НЕ** тормозить на clarifying-вопросе про Region/Space и **НЕ** fallback к CloudWatch alarm для запроса, который явно говорит «Omni alert». Probe аккаунт — только когда пользователь даст Space/Region или попросит создать.
   - 2b. **Telemetry-объект уже в промпте** — пользователь вставляет (или UI передаёт как контекст) span, trace, log record или результат запроса и спрашивает, что это значит, какие там ошибки или сколько заняло. Это **не** live-data запрос: не probe аккаунт, не запускать запрос, не просить пользователя fetch ещё раз. Читать на месте по разделу «Reading a span or trace you already have» в `query/sql-logs-traces.md` и назвать каждый пункт его must-state списка.
   - 2c. **Query-запрос, чей live-результат пуст или недостижим** («show me the slowest spans», «which traces failed») — всё равно отвечать **методологией**: точный запрос и field-правила, делающие его корректным (must-state callouts в `query/sql-logs-traces.md`). Ноль строк, неверный регион Space или недостижимый endpoint сообщаются как finding рядом с запросом, никогда — как весь ответ.
3. **Запрос, который должен действовать на live data, и формулировка ambiguous** (не Step 0.5 content-вопрос, который отвечает каталог) → сначала probe target Region. **Исключение — чтение PromQL-метрики не нуждается в probe:** запускать по `cloudwatch/promql.md`; данные те же с Space или без. Для метрик только создание Omni alert/dashboard нуждается в probe:
   ```bash
   aws cloudwatchomni list-domains
   aws cloudwatchomni list-spaces --region <target-region> --query "items[?region=='<target-region>']"  # account-global; filter to the Region
   ```
   - `list-spaces` — **account-global** (`--region` только выбирает endpoint), поэтому фильтровать результат по target Region, а не читать непустой список как доказательство; Space — один на аккаунт на регион. Полную Region-probe rationale — см. `references/cloudwatch-omni/concepts.md`.
   - Domain и Space в этом регионе (непустой отфильтрованный список) → **Omni**.
   - Какой бы продукт ни выбрал probe — в ответе сказать, что он нашёл, какой продукт это выбирает и что другой продукт доступен, до того, как что-то строить. Если target Region неизвестен — спросить его, сказать, что запрос подходит обоим продуктам, и дать оба исхода: Space там → Omni, нет Space → CloudWatch. Не называть ни один продукт default.
   - Нет Space в этом регионе (пустой отфильтрованный список) → **CloudWatch**: alarms → `cloudwatch/alarms.md`, dashboards → `cloudwatch/dashboards.md`, queries → `cloudwatch/log-insights.md`, metrics → `cloudwatch/metrics.md` (classic) или `cloudwatch/promql.md` (OTel / PromQL). Если клиент явно просил Omni и Space нет — это first-time setup, см. шаг 4.
   - Сам probe ошибся («not yet supported», неизвестный сервис, endpoint не резолвится) → CLI/SDK-модель в использовании не имеет `cloudwatchomni`. Это **не** evidence отсутствия Omni и не должно сообщаться как «Omni is unavailable». Установленный у клиента AWS CLI/SDK, скорее всего, старше сервиса. Если запрос нёс **любой** Omni-сигнал — дать клиенту команду апгрейда (AWS CLI v2 reinstall или `brew upgrade awscli`; `pip install -U boto3 botocore`) и попросить re-run `aws cloudwatchomni list-domains` — точные шаги в `programmatic-access.md`. **Никогда не запускать package-manager upgrade/installer на хосте самостоятельно** (`brew`, `pip install -U`, `.pkg`/MSI) — это мутирует машину клиента за пределами запроса и может сломать unrelated tooling: передать команду и продолжить с guidance. Никогда не подменять Omni-запрос CloudWatch- или X-Ray-командой. Если запрос **не** нёс Omni-сигнала — не блокироваться на апгрейде. Когда уже возвращаетесь к клиенту за недостающими inputs (например, threshold и period аларма) — спросить, какой продукт он хочет, в том же вопросе: сказать, что Space probe не запустился на этом CLI, описать оба варианта и не строить ни один, пока не ответит. Когда запрос полностью специфицирован или говорит не спрашивать — идти CloudWatch-путём (pre-Omni default) и упомянуть апгрейд только вскользь.
   - Всё ещё inconclusive → спросить клиента.
4. **First-time setup на ЛЮБОМ продукте** → **STOP и маршрут в скилл `setting-up-cloudwatch-observability`.** Этот скилл покрывает сервис или Space, которые уже report, и не содержит onboarding-процедуры ни для одного продукта: ни Omni setup (создание Domain/Space, granting access, ingestion, forwarding, Slack, инструментирование app/AI-агента для Space), ни CloudWatch setup (**onboarding сервиса в Application Signals** — ADOT auto-instrumentation, add-on `amazon-cloudwatch-observability`, monitored service, ServiceEvents, CI/CD metadata, per-platform enablement guides). Любой instrumentation/ADOT/collector-запрос — setup-запрос в любом случае; setup-скилл владеет и product-решением, поэтому передать весь запрос, а не probe `list-spaces` самостоятельно. Application Signals, **когда уже reporting**, — service map, alarms на его метрики, Dynamic Instrumentation debugging — принадлежит сюда.

**Under-specified alert requests:** когда alert/alarm-запрос называет, что watch (симптом или сервис), но не inputs — threshold value и evaluation period — спросить их, а не выдумывать. Notifications опциональны (per alerts.md), поэтому destination для нотификаций спрашивать только если пользователь хочет нотификаций. Действует на обоих путях (Omni alert или CloudWatch alarm).

**Under-specified dashboard requests:** когда dashboard-запрос называет, что показать, но не какие метрики, панели или layout — заземлить их на данных и подтвердить набор панелей, а не выдумывать панели; у dashboard нет threshold, period или notification. Для ЛЮБОГО dashboard authoring/save-запроса также открыть `dashboards.md` (Omni) и показать его чеклист «Facts you MUST surface when building or saving an Omni dashboard» (см. «Must-state checklists»). Какие сигналы/панели нужны named resource type — это Step 0.5 catalog-вопрос, не dashboards-file вопрос.

### Step 0.5 — Service-health investigation (routing)

Большая доля реальных вопросов сформулирована как симптом оператора, а не как инструмент: «is my `<service>` throttled / slow / erroring / unhealthy», «which of my `<service>`s are `<symptom>`», «what's the health of my `<service>`», «what does `<service>` depend on and which is broken», «what signals / what should be on a dashboard or view for `<service>`». Это **observability-data вопросы. Начинать с телеметрии** и отвечать *методологией* (корректные сигналы, агрегация, scoping, caveats), даже когда также тянутся live-числа и даже когда matching-ресурса в аккаунте нет. Телеметрия показывает симптом. Причина часто — configured value, поэтому когда вопрос «почему что-то fails» — читать и конфигурацию вовлечённых ресурсов (например, API Gateway integration timeout, SQS visibility timeout, Lambda timeout или event source mapping). Read-only или «logs only» роль обычно всё равно может вызывать эти Get/Describe API. Сделать вызов и сообщить AccessDenied, если случился.

Роутить по симптому, затем **открыть референс и показать каждый применимый пункт его чеклиста «facts you MUST surface»** — чеклист есть output contract, он живёт в reference-файле, не здесь:

- **Метрический симптом об одном AWS-сервисе** (throttling, latency, error rate, restarts, saturation, «what signals should it get», какие сигналы/панели нужны named resource type на dashboard/view) → `cloudwatch/promql.md`. Открыть его раздел **«Service-health question — facts you MUST surface»** и показать каждый применимый пункт. Формулировка про dashboard/view не отправляет это ни в один dashboards-файл (ни один не несёт signal-фактов), ни в probe правила 3 — это content-вопрос.
- **«What does `<service>` depend on / what's broken downstream» / blast radius / who is affected / в какую сторону идти по графу / что означают `CALLS`, `ACCESSES`, `RUNS_ON`** → `context-graph.md`. Открыть его раздел **«Dependency / blast-radius question — facts you MUST surface»** и показать каждый применимый пункт. Симптом slowness/error, сформулированный в терминах графа, зависимостей или типов рёбер, роутится сюда, а не в метрический bullet выше.
- **Health VERDICT для сервиса («is `<service>` healthy», «health summary of `<service>`») или dependency map WITH ROLES («what does `<service>` depend on and what role does each play», «which services call `<service>`»)** → `service-health.md`. Открыть его раздел **«Service health & dependency question — facts you MUST surface»** и показать каждый применимый пункт — он владеет combined verdict и role-labelled dependency map и defers per-resource signal catalog и blast radius elsewhere. Голый single-service metric-симптом, «what signals / panels does `<resource type>` need» или fleet-health-**view** — в PromQL-bullet выше; чистый blast-radius / direction / edge-semantics вопрос — в context-graph bullet.
- **System status, root-cause / triage симптом или прошлый инцидент** — «is anything wrong right now?», «what's wrong with `<service>`», «why is `<service>` slow or erroring», «what changed since `<time>`», «users reported errors between X and Y — which service is the single most likely root cause», «which of my agent's tools is failing or slow» или любое упоминание observations/anomalies (cause-вопрос, не single-signal health verdict и не dependency list) → `intelligence.md`: начать с Omni Intelligence observations и их anomalies, затем context graph и queries для подтверждения, предложить feedback о том, насколько observations помогли, отправляя каждую запись только с согласия пользователя. Его собственный раздел «Scope and neighbours» говорит, какие вопросы он возвращает bullet выше.
- **Отдельные медленные или падающие spans / traces** («slowest spans for `<service>`», «which traces failed») — это trace **SQL**, не metric aggregate → `query/sql-logs-traces.md`. Открыть его разделы **«Span Duration»** и **«Finding failed spans»** и назвать каждый пункт их must-state callouts — запрос о latency или error *rate* сервиса (aggregate-сигнал) — это PromQL-bullet выше.
- **Симптом AI-агента Amazon Bedrock AgentCore resource** («is my agent's memory slow», «which Gateway tool is failing or throttled», «why did the Gateway deny this tool call», «why is the browser call timing out») → `query/agentcore-resources.md`. Этот файл стартует от трейсов агента, в которых есть и вызов агента, и собственный span ресурса, и говорит, когда подключаются vended `AWS/Bedrock-AgentCore` метрики.
- **Failure, расследуемый из логов** («is this only failing for X?», «how many errors?», «what is the root cause?») → загрузить скилл `aws-investigation` и прочитать его `references/completeness-and-root-cause.md`. Читать каждую страницу и каждый scope до подсчёта и проверять root cause по каждому факту до сообщения.

### Must-state checklists — output contract

Семь Omni-задач несут чеклист, который должен нести **текст ответа**, а не только план. Открыть референс, прочитать названный раздел полностью (не keyword search по файлу) и показать каждый пункт, relevant запросу; референс держит per-item детали и является source of truth, не пересказывать его здесь.

| Задача | Открыть | Раздел |
|---|---|---|
| Authoring/advising по Omni **alert** | `alerts.md` | «Facts you MUST surface when authoring an alert» |
| Scoring traces, выбор evaluator, чтение stored scores, online/continuous evaluation, evaluation datasets, превращение scores в изменения агента | `agent-evaluation.md` | каждый callout **«tell the user ALL of this»** |
| Exploring **traces** — один trace по id, сравнение runs, поиск traces по их spans, slowest traces, trace fields, agent sessions, token cost, что изменилось между двумя окнами | `query/trace-exploration.md` | каждый callout **«state … in the answer»** |
| **AgentCore resources**, которые вызывает агент — какие использует, какие агенты используют один, медленный/падающий/throttled ресурс, Gateway policy decision, Memory retrieval | `query/agentcore-resources.md` | каждый callout **«state ALL of this in the answer»** |
| Authoring, saving, reading back или debugging Omni **dashboard** | `dashboards.md` | «Facts you MUST surface when building or saving an Omni dashboard» |
| Investigating an incident — status, triage, root cause, прошлый инцидент, как начать, отправка feedback по findings Omni | `intelligence.md` | «Investigation question — facts you MUST surface» |
| Объяснение verdict экспериментального run или сравнение runs | `experiments.md` | каждый callout **«tell the user ALL of this»** |

## Use cases

**CloudWatch:**

1. **Fleet health / health сервиса** — throttling, latency, error rate, restarts, saturation; какие сигналы нужны сервису; health verdict HEALTHY/DEGRADED/DOWN.
2. **Log Insights queries** — pipe-delimited синтаксис (fields, filter, stats, sort, parse, display), reusable query library.
3. **Alarms** — metric, PromQL, composite, anomaly detection; конфигурация, constraints, рекомендуемые defaults.
4. **Custom metrics** — classic `PutMetricData`, EMF, metric filters, metric math, high-resolution, retention.
5. **OTel-метрики** — classic vs OTel, OTLP ingestion, histograms, OTel enrichment of vended metrics.
6. **PromQL** — запросы метрик по OTel, per-AWS-service metric catalog, service-health checklist; метрики — PromQL, никогда SQL.
7. **X-Ray / ADOT tracing** — миграция X-Ray → ADOT, sampling rules, annotations vs metadata, collector config.
8. **Dashboards CloudWatch** — widget types, cross-account/region, dynamic labels, sharing.
9. **Synthetics canaries** — создание канареек, отладка их падений (Common failures table).
10. **CloudTrail auditing** — операционный аудит, включая аудит публикации метрик, OTLP ingestion и PromQL-запросов; S3+Athena запросы.
11. **CloudWatch Profiles** — где сервис тратит CPU/wall time/memory/lock time, какая функция регрессировала после деплоя, spike, рост памяти, CPU одного медленного трейса, стоимость code change; девять guided workflows.
12. **Dynamic Instrumentation** — отладка работающего сервиса breakpoints/snapshots на живом коде (модифицирует живые сервисы и захватывает живые данные).
13. **Lambda-мониторинг с CDK** — стартовый шаблон `alarm-template.ts` (alarms + dashboard).
14. **ADOT collector** — стартовый конфиг `otel-config.yaml` (X-Ray traces + CloudWatch EMF metrics).

**CloudWatch Omni:**

15. **SQL по логам и трейсам** — `SELECT … FROM logs.default / traces.default / default`, slowest/failed spans (`durationNano`, `status.code`), TABLESAMPLE, оценка scan/cost до запуска (`EXPLAIN (ESTIMATE)`), перевод CWL Insights `parse` в SQL, сравнение паттернов логов между двумя окнами (CWL Insights `diff`).
16. **Trace exploration** — один trace по id, сравнение двух runs, почему trace получил плохой score, поиск traces по spans, slowest traces, agent sessions, token cost, scope к одному deployment environment.
17. **AgentCore resources** — какие Bedrock AgentCore ресурсы (Memory, Gateway, Browser, Code Interpreter, Runtime) использует агент; медленный/падающий/throttled ресурс; Gateway allow/deny; что вернул Memory retrieval; Runtime invoke error.
18. **Omni dashboards** — композиция, заземление panel queries, `panels[]`, 60-column grid, save-семантика API, фикс пустых панелей.
19. **Omni alerts** — create/tune/tag/list/delete, notifications; alert API — real и first-class, НЕ перенаправлять на CloudWatch alarms.
20. **Omni Intelligence** — «is anything wrong right now», status сервиса, root cause, прошлые инциденты, observations/anomalies, feedback (`SubmitFeedback`).
21. **Context graph** — зависимости, upstream/downstream, blast radius, направление обхода, типы рёбер `CALLS` / `ACCESSES` / `RUNS_ON`, `GetContextGraph`.
22. **Service health & dependency analysis** — health verdict + dependency map с ролями (caller/callee/datastore/runs-on).
23. **Agent evaluation** — on-demand scoring traces, выбор evaluator, чтение stored `gen_ai.evaluation.*` scores, datasets из traces, online evaluation (включая фильтр по deployment environment), custom evaluators, мониторинг качества, root cause регрессии качества, рекомендации prompt/tool-description изменений по scores.
24. **Experiments (agent quality gates)** — experiment vs run, reported vs hosted runs, rules и service-computed verdict (`PASSED` / `FAILED` / `DID_NOT_FINISH`), сравнение runs, gating PR на качество агента, CI quality gates.
25. **AI inference diagnosis** — self-hosted LLM inference (vLLM, SGLang, KServe, Ray Serve) на GPU: высокий time to first token/inter-token latency, низкий tokens/s, queueing/rejected requests, KV-cache pressure/preemptions, GPU efficiency, restart/OOM-kill циклы.
26. **Programmatic access** — публичный SigV4 API, CLI/SDK, CloudFormation/CDK, AI coding agents; endpoint `cloudwatch-omni.<region>.api.aws`, никогда `.amazonaws.com`; клиент `cloudwatchomni`, без дефиса.
27. **Views** — named reusable SQL (`FROM view.<name>`): CreateView/UpdateView/DeleteView/ListViews.

## Процедуры и шаги

### Роутинг — CloudWatch (`references/cloudwatch/`)

| Потребность пользователя | Действие |
|---|---|
| Enabling/onboarding сервиса в Application Signals (auto-instrumentation, add-on `amazon-cloudwatch-observability`, monitored service), propagation ServiceEvents git/deployment metadata через CI/CD, per-platform × per-language enablement steps | **STOP** — first-time CloudWatch setup, ни один референс здесь не покрывает. Маршрут в скилл **`setting-up-cloudwatch-observability`** |
| Написание/запуск Log Insights queries (pipe-delimited синтаксис: fields, filter, stats, sort, parse, display) | Читать `log-insights.md`, начиная с «Before you run a query». Если StartQuery отклоняет окно как раньше времени создания log group — читать то же окно через FilterLogEvents. См. Known issues 11 там |
| Настройка alarms (metric, PromQL, composite, anomaly) | Читать `alarms.md`; для PromQL alarm писать запрос по `promql.md`. Для Omni **alert** — см. Omni-таблицу |
| Публикация **classic** custom metrics (`PutMetricData`, EMF), metric filters, metric math | Читать `metrics.md` |
| Code-level performance из **CloudWatch Profiles** — какие сервисы профилируются, где сервис тратит CPU, wall time, memory или lock time, какая функция регрессировала после деплоя, spike или рост памяти, CPU одного медленного трейса, насколько hot код изменения, ошибки доступа к профилированию (403/404) или настройка сервиса на отправку профилей | Читать `profiles.md` и назвать каждый пункт его раздела «Facts you MUST surface». Использовать Profiles-функции AWS MCP Server capability `aws_cloudwatch` (`list_profiled_services`, `analyze_profile`, `profile_timeline`, и `query_profiles_api` как last resort), не CloudWatch MCP server; никогда не подписывать вручную `querier.v1` запросы, когда функции доступны |
| **OpenTelemetry metrics** — classic vs OTel, отправка метрик по OTLP, почему метрика не PromQL-queryable, включение OTel enrichment of vended metrics, миграция с `PutMetricData`/EMF | Читать `otel-metrics.md`. Деплой collector или инструментирование приложения с нуля — работа setup-скилла |
| **Запрос метрик через PromQL** — Prometheus-compatible API и CloudWatch MCP PromQL tools, какая метрика отвечает какому симптому по AWS-сервису, почему метрика отсутствует, gauge vs counter vs delta vs histogram | Читать `promql.md`. OTel-метрики — PromQL, никогда SQL, а чтение не нуждается в probe (Step 0, правило 3). Нет SDK-операции или CLI subcommand для этого; запросы подписываются SigV4 с сервисом `monitoring` или идут через CloudWatch MCP server tools `execute_promql_query` (instant) и `execute_promql_range_query` (range) |
| X-Ray / ADOT tracing **behaviour** — выбор X-Ray-SDK-vs-ADOT, структура trace/segment, annotations vs metadata, sampling rules, collector pipeline config, ловушки миграции X-Ray→OTel | Читать `tracing.md`. Onboarding неинструментированного сервиса — работа setup-скилла (первая строка) |
| Построение CloudWatch dashboards (механика виджетов; какие сигналы нужны сервису — Step 0.5) | Читать `dashboards.md` |
| Отладка observability-проблем | Читать `troubleshooting.md` — начинается с 5 самых частых фиксов |
| Расследование failure из логов: затрагивает ли оно один entity или весь флот, counts/totals/«no evidence of X», принятие и сообщение root cause | Загрузить скилл `aws-investigation` — сначала completeness и scope (`references/completeness-and-root-cause.md`), затем root-cause анализ и closing checklist |
| Отладка падений канареек | Читать `synthetics.md` — см. таблицу Common failures |
| CloudTrail operational auditing, включая аудит публикации метрик, OTLP ingestion и PromQL-запросов | Читать `cloudtrail.md` |
| Настройка Lambda-мониторинга с CDK | Использовать `assets/cloudwatch/alarm-template.ts` как стартовую точку |
| Создание synthetic canaries | Читать `synthetics.md` |
| Настройка ADOT collector | Использовать `assets/cloudwatch/otel-config.yaml` как стартовую точку |
| Отладка работающего сервиса breakpoints/snapshots — Dynamic Instrumentation (**модифицирует живые сервисы и захватывает живые данные**) | Читать `dynamic-instrumentation.md` полностью до действий. Подтвердить с пользователем до любого create/delete и narrate до значимых действий: observation → hypothesis → proposed action → expected result. Одна инспекция исходников даёт гипотезы, не подтверждённые root causes; держать подозреваемые причины tentative, пока runtime evidence их не подтвердит |

### Роутинг — CloudWatch Omni (`references/cloudwatch-omni/`)

Строки, **действующие на live Space data**, предполагают, что Step 0 нашёл Space. Knowledge-вопросы отвечаются из файла напрямую.

| Потребность пользователя | Действие |
|---|---|
| **Concepts.** Что такое Omni, что такое Domain / Space / Dataset / grant / profile / view / alert / context graph, является ли фича Omni или CloudWatch, где начинается setup | Читать `concepts.md` |
| **Запрос логов или трейсов** — SQL (`SELECT … FROM logs.default / traces.default / default`), доступ к полям, schema discovery, slowest/failed spans (`durationNano`, `status.code`), TABLESAMPLE, сколько запрос просканирует или будет стоить до запуска (`EXPLAIN (ESTIMATE)`, dry run, дорог ли запрос, превращение estimate в цену), перевод CWL Insights `parse` в SQL или извлечение полей из неструктурированного `@message` (glob, regex, `multi`, logfmt, CSV, JSON-ключи внутри parsed-поля), сравнение паттернов логов между двумя окнами (CWL Insights `diff`, что изменилось с деплоя, новая ли эта ошибка, вчера/неделя) | Читать `query/sql-logs-traces.md`. Для slowest/failed spans назвать каждый пункт must-state callouts «Span Duration» / «Finding failed spans», даже когда live-результат пуст. Для scan-size/cost вопроса открыть его раздел «Estimating Scan Volume» до ответа. Для parse-translation вопроса открыть его раздел «Translating CWL Insights `parse` to SQL». Для `diff`/window-comparison вопроса открыть его раздел «Comparing two time windows (CWL Insights `diff`)». Для одного deployment environment также читать `query/trace-exploration.md` §4 |
| **Explore traces** — открыть один trace по id (куда ушло время, почему упал, span tree, inputs/outputs, tokens), сравнить два runs, почему trace получил плохой score, найти traces по их spans (tool calls per trace, повторяющийся tool, failed tool calls, подтверждение Omni Intelligence anomaly на agent tool по его spans), slowest traces сегодня, scoping любого из этого к одному deployment environment (prod, staging), какие поля несёт trace, перечислить или пройти sessions агента (looping session), token cost, guardrail/deploy вопросы, что изменилось (agent, model, downstream) | Читать `query/trace-exploration.md` для trace-рецептов и agent-span атрибутов, с `query/sql-logs-traces.md` для самого SQL |
| **AgentCore resources, которые вызывает агент** — какие Amazon Bedrock AgentCore ресурсы (Memory, Gateway, Browser, Code Interpreter, Runtime) использует агент или какие агенты используют один; медленный, падающий или throttled ресурс; Gateway policy allow/deny на tool call; что вернул Memory retrieval; Runtime invoke error; имя ресурса по id в span | Читать `query/agentcore-resources.md` и назвать каждый применимый пункт его callouts «state ALL of this in the answer», с `query/sql-logs-traces.md` для самого SQL. Создание/конфигурирование AgentCore-ресурса не покрывается скиллом; включение tracing ресурса — setup |
| **Span, trace или log record, переданный в промпте** — «I have this span open, what errors are in it», вставленный telemetry-объект | Читать раздел **«Reading a span or trace you already have»** в `query/sql-logs-traces.md`. Отвечать из собственных полей объекта; не probe, не query, не просить пользователя fetch ещё раз |
| **Запрос метрик** — PromQL, какая метрика отвечает какому симптому по AWS-сервису, почему метрика отсутствует, gauge vs counter, metric query, отклонённый `StartTelemetryQuery` | Читать `cloudwatch/promql.md` и `query/promql-metrics.md` для PromQL в Omni panels и alerts. Метрики — PromQL, никогда SQL; запускать напрямую через CloudWatch Prometheus-compatible API (`monitoring` endpoint) или CloudWatch MCP server PromQL tools, не через `StartTelemetryQuery` |
| **Views** — создать, управлять или запрашивать named reusable SQL (`FROM view.<name>`) | Читать `query/views.md` |
| **Dashboards в Omni** — компоновать, заземлять panel queries, author `panels[]`, раскладывать grid, API save-семантика (неизвестный root-/panel-level ключ, отсутствующий `type`/`layout` или плохой variant REJECTED при сохранении с 400 ValidationException; плохое enum VALUE, `x+w>60` или неизвестный ключ внутри `config` сохраняется 200 и падает/игнорируется при рендере; валидировать до сохранения), чинить пустую/blank панель, `*OmniDashboard` APIs | Читать `dashboards.md` |
| **Alerts в Omni** — любое упоминание Omni **alert**, `CreateAlert` / `GetAlert` / `ListAlerts` / `UpdateAlert` / `DeleteAlert`, `profileId`, alert ARN или чем alerts отличаются от alarms; create, tune, tag, list, delete; notifications | Читать `alerts.md`. Alert API — real и first-class, НЕ перенаправлять на CloudWatch alarms. Для CloudWatch alarms, когда Omni не включён, читать `cloudwatch/alarms.md` |
| **Self-hosted LLM inference** — vLLM, SGLang, KServe или Ray Serve model server на GPU: высокий time to first token или inter-token latency, низкий tokens/s, queueing/rejected requests, KV-cache pressure или preemptions, GPU efficiency, какие inference workloads имеют проблемы, restart или OOM-kill циклы, заблокированные rollouts | Читать `ai-inference-diagnosis.md`. Использовать его вместо Omni Intelligence, когда медленный/падающий сервис — LLM model server. Если у workload ещё нет engine/GPU-метрик (подтвердить их отсутствие, а не переименование или stale) — это first-time setup: для vLLM на ECS/EKS маршрут в **`setting-up-cloudwatch-observability`**; для других движков файл говорит, что делать |
| **Omni Intelligence** — is anything wrong right now, статус сервиса, почему сервис медленный или erroring, падающий/медленный tool AI-агента, что вызвало инцидент между двумя временами, root cause, прошлые инциденты, observations, anomalies, `ListObservations`, `ListAnomalies`, отправка feedback по findings Omni (`SubmitFeedback`) | Читать `intelligence.md`; он ссылается на context graph для cause-vs-impact вопросов. `ListObservations`, `ListAnomalies` и `GetContextGraph` — публичные CloudWatch Omni read-операции, которые он учит (`aws cloudwatchomni list-observations` / `list-anomalies` / `get-context-graph`), с Intelligence console view как human-readable cross-check. Он консультируется с intelligence layer, локализуется на context graph, подтверждает телеметрией, называет один root-cause сервис и предлагает feedback, отправляемый `SubmitFeedback` только при yes пользователя. Для health verdict или dependency roles без single-cause вопроса — `service-health.md`; для чистой dependency/blast-radius топологии и обхода графа — `context-graph.md` |
| **Context graph** — почему сервис X медленный или падающий, что от него зависит, upstream/downstream, в какую сторону идти, типы рёбер `CALLS` / `ACCESSES` / `RUNS_ON`, blast radius, обход от observation/anomaly к root cause, `GetContextGraph` | Читать `context-graph.md` и назвать каждый применимый пункт его раздела «facts you MUST surface» |
| **Service health & dependency analysis** — healthy ли `<service>`, health summary, от чего зависит `<service>` и какую ROLE играет каждый (caller / callee / datastore / runs-on), какие сервисы его вызывают | Читать `service-health.md` и назвать каждый применимый пункт его раздела «facts you MUST surface». Он заземляет verdict в context graph + RED/USE метрики + alarm state; для resource-specific signal catalog и механики запросов defers к `cloudwatch/promql.md` (§5 per-service catalog), `query/sql-logs-traces.md` и `alerts.md`, для traversal и blast radius — к `context-graph.md`. «What signals / panels does `<resource type>` need» или fleet-health-view — в cloudwatch/promql.md, не сюда |
| **Agent evaluation** — score traces on demand, выбор evaluator, чтение stored `gen_ai.evaluation.*` scores («which evaluators are doing worst», «which online evaluators are unhealthy / underperforming»), построение datasets из traces, настройка online evaluation (включая одно deployment environment, например только prod), сравнение scores между environments, author custom evaluator, аудит, текут ли трейсы агента, мониторинг качества, root cause регрессии качества, рекомендация prompt/tool-description изменений по scores, верификация изменения против baseline | Читать `agent-evaluation.md` и назвать каждый применимый пункт его callouts «tell the user ALL of this» |
| **Experiments (agent quality gates)** — experiment или run, `experimentId` / `runId`, **репорт уже имеющихся scores (файл, собственный eval-код) как run эксперимента**, «did run X pass» против правила, почему run или CI quality gate упал, verdict (`PASSED` / `FAILED` / `DID_NOT_FINISH`), сравнение experiment runs/endpoints («is staging as good as production», «did the latest release regress»), «is anything running», «run it again», run, застрявший в `RUNNING`, удаление эксперимента, «delete this run», «change the experiment's role, log groups or description», установка baseline run эксперимента, gating pull request на качество агента, предложение agent/prompt fix из failing cases run, `aws cloudwatchomni` Experiments-операции, experiment rules | Читать `experiments.md` и назвать каждый пункт его callouts «tell the user ALL of this». Сообщать вердикт сервиса; никогда не вычислять его: прошёл ли run правило — это ответ сервиса после репорта run, никогда не ваш из scores. **Никогда не запускать Experiments write (create, start a hosted run, report results, complete a run, stop, delete an experiment or run, update) в том же turn, который об этом просит, даже прямой «delete X» или «report these scores»: это запрос, не подтверждение.** Назвать его и его текущее состояние, сказать, что произойдёт, попросить пользователя подтвердить и закончить ответ. Только когда вовлечены experiment, run, verdict или CI quality gate: scoring отдельных traces, online evaluation, datasets и prompt/agent change, измеренный без эксперимента (change, re-run, compare), остаются в agent-evaluation.md |
| **Programmatic access** — «is there an API or SDK for Omni», вызов Omni из кода, CI, IaC или AI coding agent | Читать `programmatic-access.md`. У Omni есть real публичный SigV4 API; никогда не отвечать, что его нет, никогда не подменять CloudWatch или X-Ray CLI/SDK и отвечать без probe Space. Endpoint `cloudwatch-omni.<region>.api.aws`, никогда `.amazonaws.com`; клиент `cloudwatchomni`, без дефиса. Дать оба класса авторизации: grant-mediated caller нуждается в matching grant, иначе denied; direct IAM caller без grant не denied Space — решает его собственная IAM-политика |
| **AWS DevOps Agent** — Investigations сообщает, что он не подключён, подключение его к Space, или запуск, следование или чат с investigation | Подключение — first-time setup: маршрут в **`setting-up-cloudwatch-observability`**. В Omni web app investigation стартует из thread, `/investigation new <description>` или **Investigate**-действия сработавшего alert. Вождение самого DevOps Agent (старт, следование, чат с investigations из coding agent) принадлежит его dedicated плагину **`aws-agents-for-devsecops`**; указать туда и не реконструировать этот workflow и не выдумывать `aidevops` вызовы |
| **Кто имеет доступ к Space**, granting/revoking access, access profiles, создание Space/Domain, ingestion, forwarding, Slack, Azure, инструментирование app/AI-агента, **включение/конфигурирование Omni Intelligence** (вкл/выкл через `intelligenceEnabled` и его customer-managed KMS key, оба через `get-` / `put-intelligence-configuration`, добавление/изменение integrations, их IAM и ошибки) — и, на стороне CloudWatch, onboarding сервиса в Application Signals | Маршрут в скилл **`setting-up-cloudwatch-observability`**. Если он не установлен локально — загрузить через AWS MCP `retrieve_skill` (`skill_name: setting-up-cloudwatch-observability`; передать `file` для референса, который он цитирует) |
| Охватывает несколько областей | Читать сначала самый специфичный референс, затем остальные по необходимости |

## Примеры

1. **Самые медленные / упавшие spans (Omni SQL).** Запрос по `traces.default` с `durationNano` и `status.code` — slowest spans для сервиса и failed spans; даже при пустом live-результате отвечать методологией и назвать каждый пункт must-state callouts разделов «Span Duration» / «Finding failed spans».
2. **Omni alert: authoring.** Alert с SQL/PromQL rule, evaluation FIELD_VALUE / COUNT_OF_RESULTS, contributors, состояния OK/WARNING/CRITICAL/NODATA; threshold и evaluation period — спрашивать, а не выдумывать; notifications опциональны.
3. **Omni dashboard: authoring.** Композиция, заземление каждого panel query, авторство `panels[]`, 60-column grid; валидация до сохранения (неизвестный root/panel-ключ → 400 ValidationException; плохой enum VALUE, `x+w>60` или неизвестный ключ внутри `config` → save 200, падение/игнор при рендере).
4. **On-demand agent evaluation.** Скрипт `scripts/cloudwatch-omni/evaluate_traces.py`: по trace ids и evaluator ids — resolve session, fetch spans, score через AgentCore evaluators; `capture_dataset_from_traces.py` строит evaluation dataset из traces.
5. **Experiment verdict.** «Did run X pass» — сообщать вердикт сервиса (`PASSED` / `FAILED` / `DID_NOT_FINISH`), никогда не вычислять его из scores; сравнение runs/endpoints («is staging as good as production»); любой Experiments write — только после явного подтверждения пользователя в отдельном turn.
6. **CloudWatch alarm.** Metric, PromQL, composite, anomaly detection alarms — конфигурация, constraints, рекомендуемые defaults (`alarms.md`); PromQL alarm — запрос по `promql.md`.
7. **Dynamic Instrumentation: breakpoint на живом сервисе.** Цикл отладки: observation → hypothesis → proposed action → expected result; подтверждение пользователя до create/delete; snapshot capture + correlation analysis; обработка PII в снапшотах. Запуск — через `scripts/cloudwatch/di_instrumentation.py` + `di_snapshots.py`.
8. **Context graph: blast radius.** От observation/anomaly hop-by-hop по графу к root cause, затем pivot к queries; чтение upstream vs downstream, типы рёбер `CALLS` / `ACCESSES` / `RUNS_ON`.
9. **vLLM inference diagnosis.** Self-hosted LLM на GPU: высокий TTFT/inter-token latency, низкий tokens/s, KV-cache pressure/preemptions; scope/load model, валидация телеметрии, fleet triage, request-path и roofline reasoning, disaggregated prefill/decode, diagnostic patterns как гипотезы с их опровержением, формат verdict.
10. **Log Insights query.** Pipe-delimited синтаксис (fields, filter, stats, sort, parse, display) из reusable query library (`log-insights.md`); если StartQuery отклоняет окно как раньше создания log group — читать то же окно через FilterLogEvents.
11. **CloudWatch Profiles: hotspot.** Девять guided workflows (setup, hotspots, all services, regression, spike/outlier pod, memory, slow trace, health check, cost of a code change); чтение self/total/attributed значений; функции MCP `list_profiled_services`, `analyze_profile`, `profile_timeline`.
12. **Omni Intelligence: триаж инцидента.** `ListObservations` / `ListAnomalies` → локализация на context graph → подтверждение телеметрией → один root-cause сервис → предложение feedback (`SubmitFeedback` — только при yes пользователя).
13. **AgentCore: медленный Gateway tool.** Из трейсов агента: вызов агента vs собственный span ресурса, какая latency у каждого числа; диагностика slow/failing/throttled/policy-refused, Memory retrieval, Runtime invoke error; имя ресурса по id — read-only `get-*` вызовами.
14. **CDK Lambda-мониторинг.** `assets/cloudwatch/alarm-template.ts`: best-practice defaults — evaluationPeriods 3 (не 1), datapointsToAlarm 2 (не 1), treatMissingData NOT_BREACHING (не MISSING); alarms + dashboard.
15. **ADOT collector.** `assets/cloudwatch/otel-config.yaml`: traces в X-Ray, метрики в CloudWatch через EMF; варианты деплоя — EC2 daemon/agent, ECS sidecar, EKS DaemonSet, Lambda managed layer. Внимание: OTLP receivers в шаблоне bind `0.0.0.0` без TLS/auth — для локальных sender привязывать к `127.0.0.1`, иначе ограничивать 4317/4318 через security groups/NSG/host firewall.

## Hello-world

В скилле нет hello-world-сценария. Поиск по всем файлам скилла не дал ни одного hello-world-примера; единственное упоминание «hello» — incidental-строка `"hello, world"` в примере парсинга (раздел о парсинге `@message`) в `references/cloudwatch-omni/query/sql-logs-traces.md:768`, hello-world-сценарием не является.

## Ограничения и guardrails

- **Только использование, никогда setup.** First-time setup обоих продуктов (Omni Domain/Space/grants/ingestion/Slack/инструментирование; Application Signals onboarding, ADOT auto-instrumentation, ServiceEvents CI/CD) — в скилл `setting-up-cloudwatch-observability`; не описывать onboarding по памяти.
- **Scope guard.** Не-observability запрос отклонять одним предложением без фабрикации ответа и без ложных заявлений об ограничениях; не пытаться выполнять off-topic задачу и не вызывать инструменты ради неё.
- **Не подменять продукты.** Никогда не подменять Omni-запрос CloudWatch/X-Ray командой; голый «alarm» без сигнала — ambiguous, probe Space и дать пользователю переключиться; «PromQL alarm» — это CloudWatch alarm, а не Omni alert.
- **Не делать выводов из ошибки probe.** Ошибка `list-spaces` («not yet supported», неизвестный сервис) — признак устаревшего CLI/SDK клиента, не evidence отсутствия Omni. Никогда не запускать package-manager upgrade/installer на машине клиента самостоятельно (`brew`, `pip install -U`, `.pkg`/MSI) — передать команду.
- **Under-specified запросы — спрашивать, не выдумывать.** Threshold и evaluation period для alert/alarm; метрики/панели/layout для dashboard заземлять на данных и подтверждать.
- **Must-state checklists — output contract.** Семь Omni-задач несут чеклист, который обязан быть в тексте ответа; читать названный раздел полностью, не keyword search.
- **Experiments writes — только с подтверждением в отдельном turn.** Даже прямой «delete X» или «report these scores» — это запрос, не подтверждение: назвать, что произойдёт, попросить подтвердить и закончить ответ. Вердикт run — только вердикт сервиса, никогда не вычислять его из scores.
- **Dynamic Instrumentation — модифицирует живые сервисы и захватывает живые данные.** Читать файл полностью до действий; подтверждение пользователя до create/delete; narrate: observation → hypothesis → proposed action → expected result; инспекция исходников даёт гипотезы, не подтверждённые root causes; PII в снапшотах обрабатывать по правилам файла.
- **Feedback Omni Intelligence (`SubmitFeedback`) — только при yes пользователя.**
- **Точность значений.** Reference-файлы содержат runtime versions, quota values и feature matrices, которые могут меняться; при production-точности сверять с текущей документацией AWS.
- **Метрики — PromQL, никогда SQL.** В Omni нет таблицы `metrics.default`; `StartTelemetryQuery` не обслуживает metric reads; classic/custom/usage метрики (например, `AWS/Logs` `IncomingBytes`) недоступны ни через какой PromQL.
- **Profiles: только MCP-функции.** Использовать `aws_cloudwatch` Profiles-функции; никогда не подписывать вручную `querier.v1` запросы, когда функции доступны.
- **DevOps Agent — не здесь.** Подключение — setup-скилл; вождение investigations — dedicated плагин `aws-agents-for-devsecops`; не выдумывать `aidevops` вызовы.

## Ссылки на документацию AWS

Ссылки, явно приведённые в файлах скилла:

- AWS MCP server — https://docs.aws.amazon.com/aws-mcp/
- CloudWatch Logs: шифрование данных логов с KMS — https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/encrypt-log-data-kms.html
- CloudWatch Logs: поддерживаемые AWS-сервисы как источники данных — https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/supported-aws-services-data-sources.html
- CloudWatch Logs: поддерживаемые сторонние источники — https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/supported-third-party-sources-data-sources.html
- CloudWatch Profiles: публикация конфигурации агента — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Profiles-publish-agent-config.html
- CloudWatch Profiles: публикация через collector — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Profiles-publish-collector.html
- CloudWatch Profiles: публикация через eBPF — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Profiles-publish-ebpf.html
- CloudWatch Profiles: публикация через EKS add-on — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Profiles-publish-eks-addon.html
- CloudWatch Profiles: запрос профилей — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Profiles-query.html
- CloudWatch metric math — https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/using-metric-math.html
- IAM best practices — https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html
- CloudTrail security best practices — https://docs.aws.amazon.com/awscloudtrail/latest/userguide/best-practices-security.html
- Bedrock AgentCore: настройка observability — https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/observability-configure.html
- Bedrock AgentCore: поддерживаемые фреймворки — https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/supported-frameworks.html
- AWS CLI reference: cloudwatchomni — https://docs.aws.amazon.com/cli/latest/reference/cloudwatchomni/

Дополнительно: при production-точности сверять runtime versions, quota values и feature matrices с текущей документацией AWS, а не полагаться только на значения в reference-файлах.

## Связи с другими скиллами

- **`setting-up-cloudwatch-observability`** — first-time setup обоих продуктов (Omni Domain/Space/grants/ingestion/Slack/инструментирование; Application Signals onboarding, ADOT, ServiceEvents CI/CD). Сюда маршрутизируются все setup-запросы; этот скилл setup-процедур не содержит.
- **`aws-investigation`** (домен security) — двусторонняя связь: `aws-observability` в Step 0.5 и в CloudWatch-роутинге направляет расследование failure из логов в `aws-investigation` (сначала `references/completeness-and-root-cause.md`); `aws-investigation`, в свою очередь, читает логи CloudWatch как источник evidence. Граница: вопросы из графа контекста Omni или service map Application Signals — не зона `aws-investigation`.
- **`aws-agents-for-devsecops`** — вождение AWS DevOps Agent (старт, следование, чат с investigations из coding agent); подключение DevOps Agent к Space — setup-скилл.
- **`aws-serverless`** (домен compute) — двусторонняя связь: `aws-observability` даёт CDK-шаблон мониторинга Lambda (`alarm-template.ts`) и диагностирует Lambda-сервисы (Dynamic Instrumentation, Profiles, Application Signals); `aws-serverless` в production readiness и troubleshooting опирается на CloudWatch logs/metrics и алармы на errors/throttles.
- **AWS MCP server** — рекомендованный инструмент выполнения: CLI-команды, запросы CloudWatch, валидация конфигураций; Profiles-функции capability `aws_cloudwatch` (`list_profiled_services`, `analyze_profile`, `profile_timeline`, `query_profiles_api` как last resort).

## Файлы скилла

### Корень

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (373 строки) | Корневой файл: overview двух продуктов, scope guard, Step 0 (CloudWatch vs Omni), Step 0.5 (service-health routing), must-state checklists, роутинг CloudWatch и Omni, таблицы файлов. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v17"}`. |

### Assets (`assets/cloudwatch/`)

| Файл | Суть (1 строка) |
|---|---|
| `assets/cloudwatch/alarm-template.ts` (105 строк) | Best-practice CDK Lambda-мониторинг (alarms + dashboard): evaluationPeriods 3, datapointsToAlarm 2, treatMissingData NOT_BREACHING. |
| `assets/cloudwatch/otel-config.yaml` (64 строки) | ADOT collector: traces в X-Ray, метрики в CloudWatch через EMF; деплой EC2/ECS/EKS/Lambda; OTLP receivers bind 0.0.0.0 без TLS/auth — ограничивать 4317/4318. |

### References — CloudWatch (`references/cloudwatch/`)

| Файл | Суть (1 строка) |
|---|---|
| `references/cloudwatch/alarms.md` (276 строк) | Metric, PromQL, composite, anomaly detection alarms — конфигурация, constraints, рекомендуемые defaults. |
| `references/cloudwatch/log-insights.md` (297 строк) | Полный синтаксис Log Insights (commands, functions), known issues, reusable query library; «Before you run a query». |
| `references/cloudwatch/metrics.md` (201 строка) | Classic custom metrics: EMF spec, PutMetricData, metric filters, metric math, high-resolution, retention. |
| `references/cloudwatch/otel-metrics.md` (89 строк) | OTel-метрики: classic vs OTel, ловушки OTLP ingestion (endpoint/signing, только HTTP, `awsemf` даёт classic), histograms, OTel enrichment vended metrics. |
| `references/cloudwatch/promql.md` (892 строки) | PromQL по OTel-метрикам: где работает, что queryable, discovery endpoints, `@`-конвенции, `__name__` matcher, gauge/counter/delta/histogram, Prometheus-compatible API и MCP tools, per-service metric catalog и service-health checklist, пустые результаты. |
| `references/cloudwatch/tracing.md` (260 строк) | X-Ray → ADOT миграция, sampling rules, annotations vs metadata, collector config. |
| `references/cloudwatch/dashboards.md` (169 строк) | CloudWatch dashboards: widget types, cross-account/region, dynamic labels, sharing. |
| `references/cloudwatch/troubleshooting.md` (143 строки) | Error → cause → fix по всем observability-сервисам; начинается с 5 самых частых фиксов. |
| `references/cloudwatch/cloudtrail.md` (167 строк) | CloudTrail operational auditing: event types, event history, CloudWatch data events (`AWS::CloudWatch::Metric` vs `AWS::CloudWatch::Dataset`), S3+Athena запросы. |
| `references/cloudwatch/synthetics.md` (135 строк) | Synthetics canaries: runtime/blueprint constraints, VPC networking, common failures. |
| `references/cloudwatch/dynamic-instrumentation.md` (572 строки) | Dynamic Instrumentation: operating contract, security, required inputs, route state machine; breakpoints/probes на живом коде, snapshot capture + correlation analysis, create/delete gating, PII в снапшотах; запуск через `scripts/cloudwatch/di_instrumentation.py` + `di_snapshots.py`. |
| `references/cloudwatch/profiles.md` (300 строк) | CloudWatch Profiles: MCP-функции `aws_cloudwatch` (list_profiled_services, analyze_profile, profile_timeline, query_profiles_api как last resort), девять guided workflows, чтение self/total/attributed, типы/юниты профилей, лимиты, доступ и IAM. |

### References — Dynamic Instrumentation, детали (`references/cloudwatch/dynamic-instrumentation/`)

| Файл | Суть (1 строка) |
|---|---|
| `references/cloudwatch/dynamic-instrumentation/breakpoint-creation.md` (359 строк) | Создание breakpoints и troubleshooting: два уровня инструментирования, BREAKPOINT vs PROBE, scoping к инстансам (`attribute_filters`), capture-limit поля. |
| `references/cloudwatch/dynamic-instrumentation/call-tree-and-directions.md` (166 строк) | Call tree для отладки: визуальное дерево, связь дерева с выбором направлений расследования. |
| `references/cloudwatch/dynamic-instrumentation/snapshot-parsing.md` (82 строки) | Получение и парсинг снапшотов: retrieval-команды, парсинг сохранённого вывода (никогда не транскрибировать вручную, никогда не `cat` большой файл в контекст). |

### References — CloudWatch Omni (`references/cloudwatch-omni/`)

| Файл | Суть (1 строка) |
|---|---|
| `references/cloudwatch-omni/concepts.md` (309 строк) | Что такое Omni и чем не является; глоссарий (Domain, Space, Dataset, grant, profile, view, alert, dashboard, context graph, evaluator); Omni-vs-CloudWatch feature-equivalence matrix; как понять, какой продукт имеет в виду клиент; sequence setup и где он живёт. |
| `references/cloudwatch-omni/context-graph.md` (635 строк) | Context graph и GetContextGraph: топология сервисов/ресурсов из traces и метрик, request/response и CLI, upstream vs downstream и blast radius, обход от observation/anomaly к root cause, pivot к queries. |
| `references/cloudwatch-omni/intelligence.md` (594 строки) | Omni Intelligence: операции и data model observations/anomalies, `ListObservations`/`ListAnomalies` inputs и фильтры, `GetContextGraph` с observations, AI agent anomalies, статус/troubleshooting/root cause/прошлые инциденты, feedback (`SubmitFeedback`: когда, JSON schema и scores, CLI, лимит размера, failures), правило ошибок 404-vs-403-vs-local, cost/performance guardrails, пустые/stale observations. |
| `references/cloudwatch-omni/service-health.md` (292 строки) | Health verdict и dependency analysis: dependency map с ролями (caller/callee/datastore/runs-on), multi-signal вердикт HEALTHY/DEGRADED/DOWN (RED для сервисов, USE для ресурсов, alarm state), построение проверок из `includeMetadata` селекторов ноды; связывает context-graph, promql, sql-logs-traces и alerts, не дублируя их. |
| `references/cloudwatch-omni/ai-inference-diagnosis.md` (274 строки) | Диагностика self-hosted LLM inference (vLLM, SGLang, KServe, Ray Serve) на GPU: scope/load model, валидация телеметрии, fleet triage, request-path и roofline reasoning, disaggregated prefill/decode, diagnostic patterns как гипотезы, опровержение диагноза, формат verdict. |
| `references/cloudwatch-omni/programmatic-access.md` (115 строк) | Публичный SigV4 API (`cloudwatch-omni` endpoint prefix, `cloudwatch` signing name), как access grants авторизуют programmatic caller, CLI/SDK (и почему unsupported-service error — проблема версии клиента), CloudFormation/CDK, AI coding agents, неверные ответы, которых избегать. |
| `references/cloudwatch-omni/dashboards.md` (1336 строк) | Omni dashboards: рецепты композиции, заземление panel queries, тело `panels[]` и типы панелей, визуализации, 60-column grid, API save-семантика (неизвестные root/panel-ключи → 400; неизвестные ключи внутри `config` → save 200, игнор при рендере), troubleshooting пустых панелей, `*OmniDashboard` APIs, archetype templates. |
| `references/cloudwatch-omni/alerts.md` (1873 строки) | Omni alerts: alert vs alarm, evaluation (FIELD_VALUE / COUNT_OF_RESULTS, contributors), состояния и no-data treatment, notification rules, пошаговые create/update/delete/tag/fetch, alert APIs. |
| `references/cloudwatch-omni/agent-evaluation.md` (1024 строки) | Оценка качества агентов на OTel-трейсах: instrumentation health audit, выбор evaluator, on-demand scoring, online evaluation (включая фильтр по environment), custom evaluators, datasets из traces, чтение stored `gen_ai.evaluation.*` scores, превращение scores в изменения; использует `evaluate_traces.py` и `capture_dataset_from_traces.py`. |
| `references/cloudwatch-omni/experiments.md` (476 строк) | Experiments: experiment vs run, reported vs hosted runs, rules и service-computed verdict, объяснение failed gate, сравнение runs, остановка run, удаление experiment/run, обновление experiment и baseline run, gating CI hosted/reported run и exit codes, permissions и results log group, ошибки, от failed run к проверенному изменению. |

### References — CloudWatch Omni, query (`references/cloudwatch-omni/query/`)

| Файл | Суть (1 строка) |
|---|---|
| `references/cloudwatch-omni/query/sql-logs-traces.md` (1410 строк) | SQL по логам и трейсам: адресация таблиц, обязательный time range, системные поля, доступ к полям и кавычки, schema discovery, поддерживаемые операции, функции, common patterns (включая `durationNano`), constraints, TABLESAMPLE, оценка scan-volume (`EXPLAIN (ESTIMATE)`), перевод CWL Insights `parse` (glob, regex, logfmt, CSV, `json field=`) в SQL, сравнение окон (CWL Insights `diff`). |
| `references/cloudwatch-omni/query/promql-metrics.md` (145 строк) | PromQL в Omni: метрики — PromQL, не SQL (нет `metrics.default`, `StartTelemetryQuery` не обслуживает metric reads), синтаксис панелей и alerts (`queryLanguage`, `language: PROMQL`, threshold вне выражения), discovery метрик, Omni-specific ошибки; сам PromQL — в cloudwatch/promql.md. |
| `references/cloudwatch-omni/query/trace-exploration.md` (733 строки) | Работа с целыми трейсами на `traces.default`: поля span и AI-agent span attributes (роль span, имя tool, input/output, token usage), fetch одного trace в правильном окне, time breakdown и self-time, failure analysis с exception events, сравнение runs, привязка плохого evaluation score к spans, tool-call и repeated-tool patterns, latency и «today», scope к deployment environment, discovery полей, репортинг, agent sessions, token cost, сигналы, которые spans могут не записывать, before/after по слоям. |
| `references/cloudwatch-omni/query/agentcore-resources.md` (448 строк) | Bedrock AgentCore ресурсы (Memory, Gateway, Browser, Code Interpreter, Runtime) в трейсах агента: вызов агента vs собственный span ресурса и какая latency у каждого числа, один запрос на ресурсы агента per side/operation, какие агенты используют ресурс, диагностика slow/failing/throttled/policy-refused, Memory и Runtime симптомов, имена по id через read-only `get-*`, vended метрики, когда собственных spans ресурса нет. |
| `references/cloudwatch-omni/query/views.md` (245 строк) | Named SQL views: CreateView/UpdateView/DeleteView/ListViews, `FROM view.<name>`, правила именования и определения, композиционные паттерны. |

### Scripts — CloudWatch Omni (`scripts/cloudwatch-omni/`)

| Файл | Суть (1 строка) |
|---|---|
| `scripts/cloudwatch-omni/evaluate_traces.py` (993 строки) | On-demand scoring трейсов Omni-агентов AgentCore evaluators: по trace ids и evaluator ids — resolve session, fetch spans, score; bundled helper для agent-evaluation §5 Step C. |
| `scripts/cloudwatch-omni/capture_dataset_from_traces.py` (765 строк) | Превращение трейсов Omni в AgentCore evaluation dataset: запрос spans из `traces.default` через Omni SQL, reshape; helper для agent-evaluation §5 Step B. |
| `scripts/cloudwatch-omni/test_evaluate_traces.py` (402 строки) | Offline behavioral tests для `evaluate_traces.py` — без AWS и внешних зависимостей; stubs boto3/botocore; покрывает single-trace back-compat, trace × evaluator matrix с fetch-once, ground-truth gating, caps 50/10/100. |

### Scripts — CloudWatch Dynamic Instrumentation (`scripts/cloudwatch/`)

| Файл | Суть (1 строка) |
|---|---|
| `scripts/cloudwatch/di_instrumentation.py` (275 строк) | Host-команда для instrumentation-config операций: create/list/get/delete breakpoints, проверка статуса против application-signals instrumentation API; только python3 + boto3, self-contained. |
| `scripts/cloudwatch/di_snapshots.py` (303 строки) | Host-команда для snapshot retrieval: fetch/search данных, захваченных breakpoint; данные — из public CloudWatch Logs Insights (`/aws/service-events/{service}`) через boto3 `logs`. |
| `scripts/cloudwatch/di_gateway.py` (153 строки) | Gateway к AWS application-signals API: единственный seam, где DI-инструменты касаются botocore; каждая операция — один boto3-вызов, исключение оборачивается в `GatewayError`. |
| `scripts/cloudwatch/di_app_signals_client.py` (58 строк) | Application-signals boto3 client seam для DI-инструментов. |
| `scripts/cloudwatch/di_logs_client.py` (83 строки) | CloudWatch Logs boto3 client seam для DI snapshot-инструментов. |
| `scripts/cloudwatch/di_session.py` (46 строк) | Конструирование AWS-клиентов для DI host-скриптов. |
| `scripts/cloudwatch/di_region.py` (47 строк) | Region resolution для DI host-скриптов. |
| `scripts/cloudwatch/di_constants.py` (13 строк) | Shared константы для DI-поддержки. |
| `scripts/cloudwatch/di_result.py` (44 строки) | Структурированный результат instrumentation-config/status операций. |
| `scripts/cloudwatch/di_capture.py` (210 строк) | Capture configuration ADT для Dynamic Instrumentation. |
| `scripts/cloudwatch/di_location.py` (399 строк) | Location ADT для Dynamic Instrumentation. |
| `scripts/cloudwatch/di_validation.py` (294 строки) | Валидация и нормализация helpers для DI inputs. |
| `scripts/cloudwatch/di_error_translation.py` (155 строк) | Перевод botocore-исключений в human-readable failure-текст операций. |
| `scripts/cloudwatch/di_formatting.py` (25 строк) | Shared rendering primitives для всех `*_rendering.py` модулей. |
| `scripts/cloudwatch/di_crud_tools.py` (709 строк) | Operation entrypoints для create/list/get/delete instrumentation-операций. |
| `scripts/cloudwatch/di_crud_rendering.py` (372 строки) | Formatting helpers для CRUD tool responses. |
| `scripts/cloudwatch/di_status_tools.py` (359 строк) | Operation entrypoints для status queries и репортинга. |
| `scripts/cloudwatch/di_status_rendering.py` (354 строки) | Formatting helpers для status tool responses. |
| `scripts/cloudwatch/di_status_assessment.py` (144 строки) | Consolidated status assessment для Dynamic Instrumentation. |
| `scripts/cloudwatch/di_snapshot_tools.py` (265 строк) | Operation entrypoints для CloudWatch snapshot search и sampling. |
| `scripts/cloudwatch/di_snapshot_rendering.py` (311 строк) | Formatting helpers для snapshot tool responses. |
| `scripts/cloudwatch/di_snapshot_parsing.py` (304 строки) | Snapshot payload parsing helpers для snapshot-инструментов. |
| `scripts/cloudwatch/di_snapshot_queries.py` (82 строки) | CloudWatch Logs Insights query helpers для snapshot-инструментов. |
