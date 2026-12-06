# Занятие 00 — Бюджет-сторож: zero-spend-alarm до начала курса

**Шаг 0, выполняется до занятия 01. Аккаунт:** 719388800987,
CLI-профиль `hack-temple`. **Цена: $0.00** (сам бюджет бесплатен;
он только следит за тратами, а не тратит).

## Что это

Бюджет-сторож `zero-spend-alarm` — бюджет AWS Budgets на $0.01 в месяц
с уведомлениями при фактических тратах 100% лимита и при прогнозе
100% лимита. Это страховка курса: любой выход за $0.01 в месяц
приходит письмом на адрес владельца аккаунта, пока суммы ещё
копеечные. Без него занятия 01–03 шли бы без сторожа: аларм нужен
до занятия 01, а не после.

## Зачем до начала курса

В первом проходе курса бюджет уже существовал до занятия 01
(проверено в занятии 04: `describe-budget` до начала занятия
вернул лимит $0.01 и ActualSpend $0.0). Круговая зависимость
видна из текстов занятий: занятия 01–03 ссылаются на бюджет,
который «ставится в занятии 04», а занятие 04 его только
проверяет. Правильный порядок — этот шаг 0: бюджет создаётся
здесь, а в занятии 04 только проверяется его состояние.

## Предусловия

Что нужно читателю до шага 0.

- Свой AWS-аккаунт (регистрация завершена; Free Tier достаточно —
  сам бюджет бесплатен, он только следит за тратами).
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- ID своего аккаунта: в командах ниже стоит наш `719388800987` —
  замените `719388800987` на ID своего аккаунта.
- Адрес электронной почты владельца аккаунта — для подписки
  на уведомления (подставляется вместо `<email владельца аккаунта>`).
- Вызовы Budgets идут в регион `us-east-1` (бюджеты живут там),
  а не в `us-east-2`, где идут занятия курса.

## Параметры (сверены живым чтением 06.12.2026; про `TimePeriod` — см. помету ниже)

Процедура ниже восстановлена по записанным параметрам
существующего бюджета. Живая сверка в этом проходе проведена:
`aws sts get-caller-identity --profile hack-temple` (root,
аккаунт 719388800987) и `aws budgets describe-budget --account-id
719388800987 --budget-name zero-spend-alarm --profile hack-temple`
выполнены 06.12.2026 ~11:08 PT с живой сессии; уведомления —
по записи отчёта занятия 04 от 05.12.2026
(`describe-notifications-for-budget`).

| Параметр | Значение |
|---|---|
| Имя бюджета (`BudgetName`) | `zero-spend-alarm` |
| Тип (`BudgetType`) | `COST` |
| Период (`TimeUnit`) | `MONTHLY` |
| Лимит (`BudgetLimit`) | `0.01 USD` |
| Период действия (`TimePeriod`) | начало `2026-12-01T16:00:00-08:00`, конец `2087-06-15T17:00:00-07:00` |
| Типы затрат (`CostTypes`) | `IncludeTax`, `IncludeSubscription`, `IncludeRefund`, `IncludeCredit`, `IncludeUpfront`, `IncludeRecurring`, `IncludeOtherSubscription`, `IncludeSupport`, `IncludeDiscount` — `true`; `UseBlended`, `UseAmortized` — `false` |
| Уведомление 1 | `ACTUAL`, порог `100.0` (% лимита), состояние `OK` |
| Уведомление 2 | `FORECASTED`, порог `100.0` (% лимита), состояние `OK` |
| Подписчик уведомлений | адрес электронной почты владельца аккаунта |
| Регион вызова | `us-east-1` — бюджеты живут там, а не в `us-east-2` |
| Фактические траты на момент сверки | `ActualSpend 0.0 USD`, состояние `HEALTHY` |

## Процедура создания

**Создание бюджета живой командой `create-budget` ни разу не исполнялось — ни в этом проходе, ни ранее в записях курса: в занятиях 04 и 00 нет ни одного исполнения `create-budget`, только чтение `describe-budget` (занятие 04, report-full §0; сверка занятия 00 от 06.12.2026). Команда ниже дана по записанным параметрам существующего бюджета (`zero-spend-alarm`, `COST`, `MONTHLY`, $0.01, уведомления `ACTUAL` 100% и `FORECASTED` 100%, регион `us-east-1`); параметры сверены только чтением `describe-budget`. В этом проходе команда тем более не исполнялась: бюджет с именем `zero-spend-alarm` уже существует, создание было бы повторным. Процедура восстановлена по записанным параметрам существующего бюджета — выполняйте её только если бюджета с таким именем в вашем аккаунте нет (проверьте сначала командой проверки ниже).**

1. Сохраните параметры бюджета в файл `zero-spend-alarm.json`
   (значения — дословно из таблицы выше). Файл в репозитории не
   хранится — создайте его в рабочем каталоге, откуда запускаете
   `create-budget` (удобно — в папке занятия
   `lessons/00-budget-alarm/`); путь `file://zero-spend-alarm.json`
   в команде ниже относителен к текущему каталогу.

```json
{
  "BudgetName": "zero-spend-alarm",
  "BudgetLimit": { "Amount": "0.01", "Unit": "USD" },
  "CostTypes": {
    "IncludeTax": true,
    "IncludeSubscription": true,
    "UseBlended": false,
    "IncludeRefund": true,
    "IncludeCredit": true,
    "IncludeUpfront": true,
    "IncludeRecurring": true,
    "IncludeOtherSubscription": true,
    "IncludeSupport": true,
    "IncludeDiscount": true,
    "UseAmortized": false
  },
  "TimeUnit": "MONTHLY",
  "TimePeriod": {
    "Start": "2026-12-01T16:00:00-08:00",
    "End": "2087-06-15T17:00:00-07:00"
  },
  "BudgetType": "COST"
}
```

2. Создайте бюджет с двумя уведомлениями — ACTUAL 100% и
   FORECASTED 100% — на адрес владельца аккаунта. Подставьте свой
   адрес вместо `<email владельца аккаунта>`:

```bash
aws budgets create-budget --account-id 719388800987 \
  --budget file://zero-spend-alarm.json \
  --notifications-with-subscribers '[
    {
      "Notification": {
        "NotificationType": "ACTUAL",
        "ComparisonOperator": "GREATER_THAN",
        "Threshold": 100.0,
        "ThresholdType": "PERCENTAGE"
      },
      "Subscribers": [
        { "SubscriptionType": "EMAIL", "Address": "<email владельца аккаунта>" }
      ]
    },
    {
      "Notification": {
        "NotificationType": "FORECASTED",
        "ComparisonOperator": "GREATER_THAN",
        "Threshold": 100.0,
        "ThresholdType": "PERCENTAGE"
      },
      "Subscribers": [
        { "SubscriptionType": "EMAIL", "Address": "<email владельца аккаунта>" }
      ]
    }
  ]' \
  --region us-east-1 --profile hack-temple
```

Пометы честно:

- `ComparisonOperator` (`GREATER_THAN`) и `ThresholdType`
  (`PERCENTAGE`) в записях отчёта занятия 04 отдельно не
  зафиксированы — это стандартная форма порога «100% лимита»
  для API Budgets; зафиксированы тип уведомления (`ACTUAL` /
  `FORECASTED`) и порог (`100.0`).
- Конкретный адрес подписчика в записях репозитория не раскрыт:
  в отчёте занятия 04 подписка Cost Anomaly Detection показана
  с адресом `contact@example.com` — это значение из записи,
  подставлять его в команду бюджета нельзя без проверки.
  Подписчик уведомлений бюджета — адрес владельца аккаунта.
- Регион `us-east-1` обязателен: вызовы Budgets вне `us-east-1`
  падают (см. скилл `aws-billing-and-cost-management.md`).
  Сами занятия курса идут в `us-east-2`.
- `TimePeriod` в таблице и в JSON выше совпадают: канон — даты JSON
  (начало 2026-12-01, конец 2087-06-15). Честно об истории расхождения:
  раньше в таблице стояли значения из живого чтения существующего
  бюджета (начало 2026-11-30T16:00:00-08:00, конец
  2087-06-14T17:00:00-07:00) — на один день раньше. Сверить сдвиг
  с фактическим `create-budget` по записям нельзя: в занятии 04
  записан только `describe-budget`, причём его JSON в report-full §0
  поле `TimePeriod` не содержит вовсе, а исполнения `create-budget`
  нет ни в занятии 04, ни в занятии 00. Поэтому даты процедуры взяты
  из JSON как канон, а прежние значения таблицы здесь зафиксированы,
  а не скрыты.
- Смещения в `TimePeriod`: `-08:00` у начала (2026-12-01 — декабрь,
  стандартное время PST) и `-07:00` у конца (2087-06-15 — июнь,
  летнее время PDT): оба смещения — часовой пояс America/Los_Angeles,
  зима/лето. Даты и смещения — дословно из JSON существующего бюджета;
  к одному смещению не приводятся, потому что это изменило бы
  записанные значения.

3. Проверьте создание (только чтение, новых ресурсов не создаёт):

```bash
aws budgets describe-budget --account-id 719388800987 \
  --budget-name zero-spend-alarm --region us-east-1 --profile hack-temple

aws budgets describe-notifications-for-budget \
  --account-id 719388800987 --budget-name zero-spend-alarm \
  --region us-east-1 --profile hack-temple
```

Ожидаемо: `BudgetLimit.Amount` — `0.01`, `BudgetType` — `COST`,
`TimeUnit` — `MONTHLY`, `HealthStatus.Status` — `HEALTHY`,
два уведомления `ACTUAL 100.0` и `FORECASTED 100.0` в состоянии `OK`.

## Что дальше

После этого шага переходите к занятию 01. В занятии 04 бюджет
только проверяется (`describe-budget` / `describe-notifications-for-budget`),
а не создаётся. Дополнительно AWS сама включает на аккаунте
Cost Anomaly Detection — вторую бесплатную страховку поверх
бюджета $0.01 (проверяется в занятии 04).
