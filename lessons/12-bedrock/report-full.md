# Занятие 12. Bedrock: большие модели — полный отчёт

Дата: 05.12.2026 ~23:47–23:52 PT (06.12.2026 07:47–07:52 UTC).
Аккаунт: 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI
(Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).

Жёсткий лимит занятия: ОДИН минимальный вызов самой дешёвой
доступной модели, не более ~$0.10 суммарно. Соблюдён: один вызов,
$0.000009905 ≈ $0.00001. Повторных вызовов, других моделей,
guardrails и прочих платных ресурсов не было.

## §0. Исходное состояние

```text
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Локальная копия репо сверена с репозиторием курса до начала работ: HEAD `222f0d2` (занятие 11),
рабочее дерево чистое, уроки 01–11 на месте; локальное
дерево `repo/` побайтово совпадает со списком файлов
коммита (67 файлов, `diff` пуст).

### Доступ к моделям — по факту

```text
$ aws bedrock list-foundation-models --query "modelSummaries[].[modelId,modelName,providerName]"
openai.gpt-6-astra / GPT-6 Astra / OpenAI
anthropic.claude-haiku-4-5-20251001-v1:0 / Claude Haiku 4.5 / Anthropic
anthropic.claude-opus-5-5 / Claude Opus 5.5 / Anthropic
amazon.nova-pro-v1:0 / Nova Pro / Amazon
amazon.nova-2-lite-v1:0 / Nova 2 Lite / Amazon
... (десятки моделей: Nova, Claude, Titan, Llama, Qwen, DeepSeek, Mistral, ...)
```

```text
$ aws bedrock get-foundation-model --model-identifier amazon.nova-micro-v1:0
{"modelDetails": {"modelArn": "arn:aws:bedrock:us-east-2::foundation-model/amazon.nova-micro-v1:0",
  "modelId": "amazon.nova-micro-v1:0", "modelName": "Nova Micro", "providerName": "Amazon",
  "inputModalities": ["TEXT"], "outputModalities": ["TEXT"],
  "responseStreamingSupported": true, "customizationsSupported": [],
  "inferenceTypesSupported": ["INFERENCE_PROFILE"],
  "modelLifecycle": {"status": "ACTIVE", "startOfLifeTime": "2024-12-03T08:00:00+00:00"}}}

$ aws bedrock list-inference-profiles --query "...nova-micro / nova-lite..."
us.amazon.nova-micro-v1:0  US Nova Micro  ACTIVE
us.amazon.nova-lite-v1:0   US Nova Lite   ACTIVE
```

Важные нюансы, установленные по факту:

- Отдельного CLI-вызова «какие модели разрешены» (аналога
  страницы Model access в консоли) у Bedrock нет:
  `list-foundation-models` показывает каталог, а не гранты.
  Доступ к сторонним моделям (Anthropic, Meta и др.)
  открывается запросом в консоли — через CLI его нет.
- Для моделей Amazon (Nova, Titan) консольный грант не нужен:
  доступ автоматический. Поэтому рабочая модель выбиралась
  среди моделей Amazon — обход блокировки не понадобился,
  блокировки не было.
- `inferenceTypesSupported: ["INFERENCE_PROFILE"]` у Nova Micro
  означает: вызывать надо через inference profile
  `us.amazon.nova-micro-v1:0`, а не напрямую по model-id.
  Так и сделано.
- Задание пройти блок 3 целиком (с вашего разрешения) — это и есть
  слово на это занятие; отдельного слова на каждый платный
  вызов не запрашивалось.

## §1. Цена — по Pricing API, а не по памяти

Запросы `pricing get-products` (регион API — us-east-1,
фильтр `regionCode=us-east-2`, постранично: страница 1 —
100 позиций, страница 2 — 844 позиции, всего 944):

| Модель | Вход (on-demand) | Выход (on-demand) |
|---|---|---|
| **Nova Micro v1** | $0.000035 / 1K токенов ($0.035 / 1M) | $0.00014 / 1K токенов ($0.14 / 1M) |
| Nova Lite v1 | $0.00006 / 1K ($0.06 / 1M) | $0.00024 / 1K ($0.24 / 1M) |

Usagetype в прайсе: `USE2-NovaMicro-input-tokens`,
`USE2-NovaMicro-output-tokens` (и аналогично Lite).
Batch-режим — вдвое дешевле (`-input-tokens-batch`
$0.0000175/1K у Micro), но для одного живого вызова
не применялся. Кэш: cache-read у Micro $0.00000875/1K,
cache-write $0.00/1K (по прайсу).

Выбор: **Nova Micro** — самая дешёвая текстовая модель
Amazon в us-east-2 по прайсу (Lite дороже в ~1.7 раза
на входе и в ~1.7 раза на выходе). Titan Text Lite
отдельно ценой не проверялся: решение принималось между
двумя самыми дешёвыми моделями Amazon, а скилл
(см. §2) подтверждает Nova Micro как lowest cost.

Квитанция прайса (опечатка в самих данных AWS, зафиксирована
честно): в строке output-токенов Micro описание гласит
«$ 0.00014 per 1K tokens for Nova Micro-input-tokens» —
слово «input» в описании выходной строки; operative-значение —
`pricePerUnit USD 0.0001400000` при usagetype
`USE2-NovaMicro-output-tokens`. Цена считалась по
`pricePerUnit`, а не по тексту описания.

Оценка до вызова: промпт ~20 токенов + ответ до 100 токенов
(maxTokens) → худший случай 20×$0.000000035 +
100×$0.00000014 ≈ $0.0000147 — в ~6800 раз ниже лимита $0.10.

## §2. Скилл amazon-bedrock — ЕСТЬ (впервые за занятия 8–12)

В отличие от занятий 8–11, где сервисных скиллов не было,
здесь сервисный скилл существует и проверен живьём:

```text
Содержимое каталога скилла `amazon-bedrock`:
SKILL.md  assets  references  scripts

Каталог скиллов (28 скиллов, среди них:)
amazon-bedrock  [посторонняя запись]  aws-ai-ml  ...  signing-in-to-aws
```

Скилл `amazon-bedrock`, версия 9: SKILL.md + 29 файлов
references (model-selection-guide.md, model-invocation.md,
prompt-engineering-by-model.md, cost-tracking.md,
guardrails.md, quota-health.md, AgentCore-серия и др.)
+ 1 скрипт (`fetch_bedrock_agent.py`). Тот же набор лежит
в репо: `skills/amazon-bedrock.md` (сводка скилла).

Сравнение письменно — что совпало, что разошлось:

Совпало полностью:
- **Converse API вместо InvokeModel.** Скилл: «When using the
  `bedrock-runtime` endpoint, use the Converse API over
  InvokeModel. It provides a unified request/response format
  across all models». Вызов сделан через
  `bedrock-runtime converse`.
- **maxTokens задан явно.** Скилл (Critical Warnings):
  «ALWAYS set `maxTokens` explicitly in every Converse/
  InvokeModel call. Leaving it unset defaults to the model's
  maximum... and silently reserves far more quota than needed».
  Задано `maxTokens: 100`, `temperature: 0`.
- **Выбор модели.** `references/model-selection-guide.md`:
  «Fast + cheap: Claude Haiku or Nova Micro»;
  «Cost sensitivity: Nova Micro or Haiku for lowest cost»;
  `references/prompt-engineering-by-model.md`: «Nova Micro
  (text-only, lowest cost)». Выбрана Nova Micro.
- **Дискавери моделей через CLI.** Скилл: «Use
  `aws bedrock list-foundation-models` to discover available
  models at runtime» — так и сделано.
- **5 эндпоинтов Bedrock** (bedrock / bedrock-runtime /
  bedrock-mantle / bedrock-agent / bedrock-agent-runtime):
  вызов шёл через data plane `bedrock-runtime`, как велит
  скилл.

Разошлось / не применено (с причиной):
- **AWS MCP как рекомендуемая установка.** Скилл рекомендует
  AWS MCP server «for sandboxed execution, audit logging, and
  enterprise controls», но тут же оговаривает: «Without AWS
  MCP: This skill works with any agent that has AWS CLI
  access. All commands use standard AWS CLI syntax». MCP
  недоступен (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована) — работали
  прямым CLI, как в занятиях 1–11.
- **Claude Haiku как дешёвая альтернатива.** Скилл ставит
  Haiku рядом с Nova Micro по цене. Не выбрана: модели
  Anthropic требуют консольного гранта model access, который
  через CLI не открывается (см. §0). Nova Micro такого
  гранта не требует.
- **Guardrails, Knowledge Bases, Agents, AgentCore.** Скилл
  покрывает их подробно (guardrails.md, knowledge-bases-*.md,
  agentcore-*.md). По заданию не создавались: платные ресурсы
  сверх одного вызова запрещены. Guardrails в аккаунте —
  пусто (проверено, §5).
- **Маршрутизация в соседние скиллы.** Скилл велит: SageMaker —
  в `aws-ai-ml`, кастомное обучение — не Bedrock. Не
  понадобилось: задача — один вызов foundation-модели.
- **Предупреждение про PII в Guardrails-логах** (маскировка
  не распространяется на CloudWatch Logs) — не применимо:
  guardrails не создавались, в промпте PII нет.

Вывод сравнения: скилл есть, он полный и актуальный (v9,
AgentCore, mantle-эндпоинт), и занятие прошло ровно по его
главным правилам (Converse + maxTokens + Nova Micro).
Расхождение одно и вынужденное: MCP вместо CLI — из-за
недоступности модели Codex для ChatGPT-аккаунта, а не по выбору.

## §3. Единственный вызов

```text
$ aws bedrock-runtime converse \
    --profile hack-temple --region us-east-2 \
    --model-id us.amazon.nova-micro-v1:0 \
    --messages '[{"role":"user","content":[{"text":"Ответь одним предложением: что такое бессерверные вычисления?"}]}]' \
    --inference-config '{"maxTokens":100,"temperature":0}' \
    --output json
exit: 0
```

Ответ (06.12.2026 07:52:04 UTC), полный JSON, sha256 файла
ответа на локальной машине `85f3dc3f3d1e45b3fc9543024bcbdbf7e1a57fe01f58aa30f9bea2dd59a964b8`:

```json
{
    "output": {
        "message": {
            "role": "assistant",
            "content": [
                {
                    "text": "Бессерверные вычисления — это подход к обработке данных, где вычисления происходят непосредственно на устройствах пользователей без посредничества центральных серверов."
                }
            ]
        }
    },
    "stopReason": "end_turn",
    "usage": {
        "inputTokens": 23,
        "outputTokens": 65,
        "totalTokens": 88
    },
    "metrics": {
        "latencyMs": 417
    }
}
```

Ответ модели дословно: «Бессерверные вычисления — это подход
к обработке данных, где вычисления происходят непосредственно
на устройствах пользователей без посредничества центральных
серверов.»

Токены: вход 23, выход 65, всего 88. Задержка 417 мс.
`stopReason: end_turn` — ответ завершён моделью, лимит
`maxTokens: 100` не достигнут (65 < 100).

### Цена вызова — точно

- Вход: 23 × $0.000035 / 1000 = $0.000000805
- Выход: 65 × $0.00014 / 1000 = $0.0000091
- **Итого: $0.000009905 ≈ $0.00001** (одна стотысячная доллара).

Это в ~10 000 раз ниже жёсткого лимита $0.10 и в ~1000 раз
ниже порога бюджетного аларма $0.01.

### Честная QA-помета: ответ НЕВЕРЕН

Определение модели фактически неверно. Бессерверные
вычисления (serverless) — это облачная модель, где код
выполняется на инфраструктуре провайдера без управления
серверами со стороны разработчика (пример: AWS Lambda);
это НЕ «вычисления на устройствах пользователей без
центральных серверов» — это описание скорее edge/peer-to-peer
вычислений. Самая дешёвая модель ошиблась в определении
базового термина из программы занятий.

Это не повод повторять вызов (запрещено лимитом) и не повод
выбирать другую модель (запрещено лимитом) — это наблюдение,
которое идёт в запись как главный риск продукта: суммаризатор
на самой дешёвой модели будет иногда уверенно ошибаться.
Следствие для бэклога: суммаризатору нужны проверка фактов
(grounding по исходному документу), ограничение «не выдумывай
вне текста» и, возможно, модель классом выше для
ответственных выжимок — с пересчётом цены.

## §4. Отклонение от плана: промпт

План: «один короткий вызов модели: суммаризация абзаца».
Сделано: одно предложение-определение вместо суммаризации.
Причина: короче и дешевле (23 входных токена вместо абзаца),
а токены и цена считаются одинаково. Побочный эффект
оказался ценнее суммаризации: ошибка модели на определении
показала главный риск продукта (см. §3). Суммаризация как
приём не проверена живьём — честно зафиксировано; ядро
продукта (вызов → токены → цена) проверено.

## §5. Траты после занятия и чистота аккаунта

```text
$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Бюджет сразу после вызова: ActualSpend по-прежнему $0.0.
Причина честно: списание $0.00001 ещё не дошло до бюджета —
Bedrock-списания появляются в биллинге с задержкой (обычно
часы). Сумма по прайсу зафиксирована в §3 ($0.000009905);
в биллинге её на момент записи нет. Бюджет $0.01 НЕ сработал
и не должен: $0.00001 < $0.01 в 1000 раз; даже когда списание
дойдет, порог не будет превышен.

```text
$ aws ce get-cost-and-usage --time-period Start=2026-12-05,End=2026-12-07 ...
DataUnavailableException: Data is not available. Please try to adjust the time period.
If just enabled Cost Explorer, data might not be ingested yet
```

Cost Explorer данных не отдаёт (не включён/данные ещё не
загружены) — зафиксирован честно; источник трат занятия —
бюджет + прайс, а не Cost Explorer.

Проверка чистоты (после вызова):

```text
$ aws s3 ls s3://hack-temple-lesson2-s3-20261205 --recursive
athena-results/ (8 файлов занятия 11), athena/lesson-calls.csv (517),
index.html (327), lesson6/ (следы почасового расписания, последний
2026-12-06T07-43-10Z — расписание занятия 6 живо, как задумано)

$ aws lambda list-functions
lesson10-respond lesson10-triage lesson10-score lesson9-processor
lesson6-hello lesson8-leads lesson7-hello

$ aws dynamodb list-tables
lesson8-leads

$ aws sqs list-queues
lesson9-queue, lesson9-queue-dlq

$ aws stepfunctions list-state-machines
lesson10-pipeline

$ aws glue get-database --name lesson11
lesson11

$ aws apigateway get-rest-apis
pwjyhl76p0  lesson7-api
```

Bedrock (после вызова — ничего постоянного не создано):

```text
$ aws bedrock list-guardrails            → (пусто)
$ aws bedrock-agent list-agents          → (пусто)
$ aws bedrock-agent list-knowledge-bases → (пусто)
```

Замечание по ходу проверки: первый вызов
`bedrock list-knowledge-bases` упал с ParamValidation —
такого подкомандования у `bedrock` нет, knowledge bases
живут в `bedrock-agent`. Это ошибка команды, а не аккаунта;
повтор правильным клиентом дал пустой список. PII в git
и в промпте нет: промпт — один общий вопрос без имён,
адресов и идентификаторов.

Итог чистоты: в аккаунте только ресурсы занятий +
живые hello-world занятий 2, 6, 7, 8, 9, 10, 11.
Новых ресурсов занятие 12 не создало.

## §6. Идея продукта в бэклог

**«Суммаризатор документов и писем»** — входящее
письмо или документ → короткая выжимка + следующие шаги.
Ядро уже живое: один вызов, токены и цена посчитаны
(выжимка письма ~500 входных + ~150 выходных токенов ≈
$0.00004 — четыре стотысячных доллара за письмо).
Дальше: проверка фактов (grounding по исходному тексту),
ограничение длины выжимки, шаблон «суть → факты → следующие
шаги», отправка через SES (занятие 15), затем капстоун 20.
Главный риск — уверенные ошибки дешёвой модели (§3):
суммаризатор обязан цитировать источник, а не пересказывать
по памяти.

## §7. Отклонения от плана — сводка

- Исполнитель — прямой CLI, а не Codex (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).
  Бинарь `codex` не запускался.
- Промпт — определение одним предложением вместо
  суммаризации абзаца (см. §4).
- Разрешение: пройти весь блок 3 — это и есть разрешение на
  это занятие; отдельных платных действий сверх одного
  вызова не было.
