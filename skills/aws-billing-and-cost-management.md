# Billing and Cost Management

## Источник

- Исходник: `skills-src/aws-billing-and-cost-management/SKILL.md`, 164 строки, версия 2.
- Всего файлов в скилле: 17 (SKILL.md + 15 файлов `references/` + `.aws-skill-metadata`).

## Описание

Анализ затрат AWS, поиск экономии, управление бюджетами, оценка Savings Plans и Reserved Instances, right-sizing EC2/Lambda/RDS/EBS через Compute Optimizer, поиск цен сервисов, запрос CUR через Athena, детекция аномалий затрат, скоупинг затрат на billing views и мониторинг использования Free Tier.

Дословно из описания: «Analyze AWS costs, find savings, manage budgets, evaluate Savings Plans and Reserved Instances, right-size EC2/Lambda/RDS/EBS with Compute Optimizer, look up service pricing, query CUR with Athena, detect cost anomalies, scope costs to billing views, and monitor Free Tier usage».

Скилл кодирует экспертизу по продуктам управления затратами AWS — gotchas, корректные паттерны использования API и workflow оптимизации, которые модели часто понимают неверно.

## Когда применять (триггеры)

- AWS bill, cost analysis, reduce spend, savings plan, reserved instance, right-size, budget alert, cost optimization, pricing, free tier, cost anomaly, CUR, cost audit, billing view, billing view ARN.
- Анализ трат AWS, трендов затрат или разбивки затрат.
- Настройка или управление budget alerts.
- Оценка покупок Savings Plans или Reserved Instances.
- Right-sizing EC2, Lambda, RDS или EBS.
- Поиск цен сервисов AWS.
- Аудит затрат или расследование всплесков затрат.
- Запрос CUR-данных через Athena.
- Скоупинг анализа затрат на конкретный billing view.
- Проверка использования Free Tier.

## Основные понятия

- **Cost Explorer** — запрос данных о затратах/использовании по сервису, аккаунту, тегу или диапазону времени.
- **Budgets** — пороги трат с алертами; поддерживает billing view scoping.
- **Billing Views** — скоупинг данных о затратах на подмножество биллинга (custom view, billing group или primary).
- **Compute Optimizer** — рекомендации по right-sizing для EC2, Lambda, EBS, RDS.
- **Cost Optimization Hub** — агрегированные рекомендации по экономии по сервисам.
- **Savings Plans / Reserved Instances** — скидки на основе обязательств.
- **CUR 2.0** — детальные построчные данные биллинга, запрашиваемые через Athena.

**Рекомендуемая настройка:** использовать AWS MCP-сервер для песочного исполнения, audit logging и enterprise-контролей (https://docs.aws.amazon.com/aws-mcp/). **Без AWS MCP:** все команды — стандартный синтаксис AWS CLI и работают с любым агентом, у которого есть доступ к CLI.

## Use cases

- «Что я трачу? Куда уходят растущие затраты?» — Cost Explorer.
- «Сколько стоит сервис?» — Price List API.
- «Сколько будет стоить запланированная нагрузка/архитектура в месяц?» — Pricing Calculator (загрузить скилл `estimating-aws-workload-costs`).
- «Где сэкономить?» (начать здесь) — Cost Optimization Hub.
- «Покупать ли Savings Plans?» — рекомендации CE SP.
- «Покупать ли Reserved Instances?» — рекомендации CE RI.
- Глубокий разбор конкретной рекомендации EC2/Lambda/EBS/RDS — Compute Optimizer.
- Настройка budget alerts — Budgets.
- «Что вызвало всплеск затрат?» — Cost Anomaly Detection.
- «В пределах ли я Free Tier?» — Free Tier API.
- «Как снизить счёт?» — workflow аудита затрат.
- Запрос детальных данных биллинга — CUR 2.0 + Athena.
- Оптимизация конкретных сервисов — per-service паттерны.
- Скоупинг затрат на billing view — Billing Views.

## Процедуры и шаги

### Критическое правило: всегда проверять текущую дату

**Перед ЛЮБЫМ вызовом Cost Explorer, Budgets или Savings Plans API НЕОБХОДИМО определить текущую дату.** Использовать инструмент для получения текущих даты и времени — НЕ предполагать и НЕ угадывать год. LLM часто по умолчанию берут даты из своих обучающих данных вместо фактической текущей даты, выдавая анализы устаревших данных, которые выглядят правильно, но полностью неверны.

### Критическое правило: детерминированные вычисления

**НИКОГДА не выполнять числовые вычисления (суммы, средние, проценты, сравнения, подсчёты, min/max) рассуждениями в ответе.** Арифметика LLM ненадёжна и даёт неверные ответы на данных о затратах.

**ВСЕГДА использовать скрипт или инструмент-калькулятор** для любой математики по данным, возвращённым API-вызовами. Написать Python-скрипт, который выполняет вычисление и печатает результат. Если доступен инструмент `run_script` AWS MCP-сервера — использовать его. Иначе — запускать скрипт локально. Читать `references/deterministic-calculations.md` с паттернами и примерами.

### Анализ затрат по сервису

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-03-01,End=2026-04-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE
```

По умолчанию — `UnblendedCost`. Исключать Credits/Refunds фильтром `--filter '{"Not":{"Dimensions":{"Key":"RECORD_TYPE","Values":["Credit","Refund"]}}}'`. Дата окончания — эксклюзивная.

### Аудит затрат

Читать `references/cost-audit.md` для полного 7-шагового workflow: главные драйверы затрат → сравнение месяц к месяцу → рекомендации по оптимизации → idle-ресурсы → покрытие обязательствами → per-service quick wins → отчёт.

### Рекомендации по right-sizing

Compute Optimizer требует сначала opt-in: `aws compute-optimizer update-enrollment-status --status Active`. Затем читать `references/ec2-rightsizing.md` для EC2 или соответствующий reference по ресурсу.

### Поиск цен сервисов

Читать `references/pricing-lookup.md` с кодами сервисов и фильтрами атрибутов. Распространённая ловушка: коды сервисов Price List API отличаются от имён сервисов Cost Explorer.

### Billing Views

Billing view скоупит данные о затратах и использовании на конкретный срез биллинга аккаунта (например, billing group, custom view или дефолтный primary view). Когда пользователь хочет анализировать затраты через конкретный billing view, добавлять `--billing-view-arn` в поддерживаемые API-вызовы.

Обнаружение доступных billing views:

```bash
aws billing list-billing-views \
  --billing-view-types PRIMARY CUSTOM BILLING_GROUP
```

Требуется разрешение `billing:ListBillingViews`.

Использование billing view с Cost Explorer:

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-03-01,End=2026-04-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --billing-view-arn arn:aws:billing::ACCOUNT_ID:billingview/BILLING_VIEW_ID
```

Создание бюджета, скоупленного на billing view — в JSON `--budget` включить поле `BillingViewArn`:

```bash
aws budgets create-budget --account-id ACCOUNT_ID \
  --budget '{
    "BudgetName": "TeamX-Monthly",
    "BudgetLimit": {"Amount": "1000", "Unit": "USD"},
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST",
    "BillingViewArn": "arn:aws:billing::ACCOUNT_ID:billingview/BILLING_VIEW_ID"
  }'
```

Поддержка `--billing-view-arn`:

| Поддерживают `--billing-view-arn` | НЕ поддерживают |
|---|---|
| `ce get-cost-and-usage` | `ce get-reservation-coverage` |
| `ce get-cost-and-usage-with-resources` | `ce get-reservation-utilization` |
| `ce get-cost-forecast` | `ce get-savings-plans-coverage` |
| `ce get-usage-forecast` | `ce get-savings-plans-utilization` |
| `ce get-dimension-values` | |
| `ce get-tags` | |
| `ce get-cost-comparison-drivers` | |
| `budgets create-budget` (в JSON бюджета) | |

## Примеры

1. **Анализ затрат по сервисам** — `aws ce get-cost-and-usage` с группировкой по `SERVICE`, метрика `UnblendedCost`, фильтр `RECORD_TYPE` без Credit/Refund (см. процедуру выше).
2. **Аудит затрат (7 шагов)** — `references/cost-audit.md`: главные драйверы затрат → сравнение с прошлым месяцем (процент изменения — скриптом; флаг сервисов с ростом >20%) → рекомендации → idle-ресурсы → покрытие обязательствами → per-service quick wins → отчёт. Приоритет: немедленное (удалить неиспользуемое) → краткосрочное (right-size, настроить) → долгосрочное (обязательства).
3. **Right-sizing EC2** — opt-in в Compute Optimizer, затем рекомендации; метрики памяти критичны — без них инстансы с низкой загрузкой памяти могут выглядеть оптимизированными; метрики памяти дают до 4x больше возможностей экономии; рекомендовать установку CloudWatch agent.
4. **Бюджет с алертом на команду** — `aws budgets create-budget` с `BillingViewArn` команды, лимит $1000/мес, тип `FORECASTED` для поимки разгона затрат до достижения порога; каждый порог — отдельная запись в `NotificationsWithSubscribers`, не класть несколько порогов в один объект уведомления.
5. **Запрос CUR через Athena** — определить формат биллинговых данных (их три); всегда использовать PARQUET — запросы Athena в 10–100 раз дешевле, чем CSV; `INCLUDE_RESOURCES=TRUE` — только если нужен per-resource анализ (резко увеличивает объём данных).

## Hello-world

**В скилле нет hello-world сценария.** Минимальный рабочий пример, ближайший к hello-world, — один вызов Cost Explorer из раздела «Анализ затрат по сервисам» (см. пример 1 выше). Отдельного демо-сценария, образца аккаунта или «первого запуска» скилл не содержит.

## Ограничения и guardrails

- **Дата — всегда сначала.** Перед любым вызовом Cost Explorer/Budgets/Savings Plans — получить текущую дату инструментом; не угадывать год.
- **Никакой арифметики рассуждением.** Все суммы/средние/проценты/сравнения — только скриптом (Python) или калькулятором; читать `references/deterministic-calculations.md`.
- **Budgets API — только us-east-1.** Вызовы Budgets вне us-east-1 падают — ставить `--region us-east-1`.
- **Hourly-гранулярность** требует включения в настройках Cost Explorer (иначе `AccessDeniedException`).
- **Compute Optimizer требует opt-in** (`update-enrollment-status --status Active`), иначе «Account not registered».
- **Cost Explorer `Total` пуст при GroupBy** — по дизайну; итоги исключаются при группировке: делать отдельный вызов без GroupBy или суммировать сгруппированные результаты скриптом.
- **Фильтры — только точными значениями**: пустые результаты с фильтром — значение не совпадает точно; сначала вызвать `GetDimensionValues` для валидных значений. Для типа начисления использовать ключ `RECORD_TYPE`, а не `CHARGE_TYPE` (иначе `ValidationException`).
- **Billing views**: не все API их поддерживают (см. таблицу выше); неверный ARN или неподдерживаемый API — `ValidationException`. `list-billing-views` требует `billing:ListBillingViews`. Бюджет со статусом `UNHEALTHY` — доступ к billing view отозван или view удалён: проверить `HealthStatus.StatusReason` в `describe-budget`; убедиться, что выдано `billing:GetBillingViewData`.
- **Коды сервисов Price List API отличаются от имён Cost Explorer** — использовать точные коды из `references/pricing-lookup.md`.
- **Free Tier**: с 15 июля 2025 AWS перешла с time-based на credit-based free tier; ~30 сервисов Always Free остаются доступными бессрочно для всех типов аккаунтов.

## Ссылки на документацию AWS

- AWS Cost Management User Guide: https://docs.aws.amazon.com/cost-management/
- AWS Pricing Calculator: https://calculator.aws/
- Compute Optimizer User Guide: https://docs.aws.amazon.com/compute-optimizer/
- Well-Architected Cost Optimization Pillar: https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/
- AWS MCP: https://docs.aws.amazon.com/aws-mcp/
- CUR 2.0: таблица-словарь CUR2 https://docs.aws.amazon.com/cur/latest/userguide/table-dictionary-cur2.html и FOCUS 1.2 https://docs.aws.amazon.com/cur/latest/userguide/table-dictionary-focus-1-2-aws.html

## Связи с другими скиллами

- `estimating-aws-workload-costs` — оценка стоимости запланированной нагрузки/архитектуры в месяц через Pricing Calculator (Decision Guide прямо отсылает к этому скиллу).
- `aws-well-architected-review` — Well-Architected Cost Optimization Pillar как источник принципов оптимизации затрат (связь `related`).
- `aws-app-monetization` — опциональная проверка затрат (фаза 2) использует Price List API и cost-анализ — те же источники ставок, что и этот скилл (связь `related`).

## Файлы скилла

- `budgets.md` (50 строк) — AWS Budgets: тип уведомления `FORECASTED` для поимки разгона затрат до порога; каждый порог — отдельная запись в `NotificationsWithSubscribers`.
- `cost-audit.md` (75 строк) — workflow аудита затрат: 7 шагов от главных драйверов затрат до отчёта; приоритет немедленное → краткосрочное → долгосрочное.
- `cost-explorer.md` (130 строк) — паттерны Cost Explorer API: метрика `USAGE_QUANTITY`, затраты на передачу данных размазаны по нескольким usage type паттернам — фильтровать скриптом с regex, а не широким keyword matching.
- `cost-optimization-hub.md` (140 строк) — Cost Optimization Hub: **рекомендуемая стартовая точка** поиска экономии; консолидирует и дедуплицирует рекомендации из нескольких источников (Compute Optimizer, Cost Explorer rightsizing, Savings Plans и др.).
- `cur-athena.md` (103 строки) — CUR и AWS Data Exports: три формата биллинговых данных; всегда PARQUET (запросы Athena в 10–100 раз дешевле CSV); `INCLUDE_RESOURCES=TRUE` — только при нужде в per-resource анализе.
- `deterministic-calculations.md` (62 строки) — детерминированные вычисления: после `aws ce get-cost-and-usage` извлекать числа и считать скриптом — паттерны и примеры.
- `ebs-optimization.md` (49 строк) — оптимизация EBS-томов: io2 предпочтительнее io1 при той же цене ($0.125/GB + $0.065/PIOPS в us-east-1); prerequisites — поддерживаемый тип, attached и in-use, ≥24ч метрик CloudWatch.
- `ec2-rightsizing.md` (86 строк) — right-sizing EC2 через Compute Optimizer: сначала opt-in; метрики памяти критичны — без них до 4x меньше возможностей экономии.
- `free-tier.md` (34 строки) — Free Tier: с 15 июля 2025 переход с time-based на credit-based free tier; ~30 сервисов Always Free бессрочно.
- `lambda-optimization.md` (46 строк) — оптимизация Lambda: CPU выделяется пропорционально памяти; формула Cost = Invocations × Duration(ms) × Memory(GB) × Price/GB-ms + Request charges.
- `pricing-lookup.md` (78 строк) — поиск цен AWS: коды сервисов Price List API отличаются от имён Cost Explorer; точные коды; фильтр хранилища `productFamily: "Storage"`, `volumeType` (не `storageClass`).
- `rds-optimization.md` (39 строк) — оптимизация RDS: поддерживаемые движки MySQL, PostgreSQL, Aurora MySQL, Aurora PostgreSQL.
- `reserved-instances.md` (62 строки) — Reserved Instances: All Upfront (максимальная скидка) > Partial Upfront > No Upfront; региональные RI автоматически применяются по размерам инстансов внутри семейства через normalization factors.
- `savings-plans.md` (69 строк) — Savings Plans: дефолтная рекомендация — **Compute SP** для большинства (разрыв скидки 6% vs EC2 Instance SP не стоит негибкости); дефолтная оплата — **No Upfront** для первых покупателей, чтобы минимизировать риск.
- `service-optimization.md` (58 строк) — per-service оптимизация затрат: quick wins без обязательств; NAT Gateway ~$0.045/час (~$32/мес) + ~$0.045/GB — часто главная неожиданная статья затрат.
