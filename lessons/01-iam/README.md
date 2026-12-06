# Занятие 01 — IAM: кто ты в AWS

- **Дата:** 05.12.2026, ~20:44–20:52 PT
- **Аккаунт:** Hack Temple, ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** Codex — не запустился; все шаги выполнены напрямую AWS CLI (отклонение, см. ниже)
- **Цена:** $0.00 (ActualSpend $0.0, бюджет `zero-spend-alarm` $0.01, HEALTHY)
- **Статус занятия: ЧАСТИЧНО** — 3 шага из 7 выполнены полностью, 3 заблокированы
  внешними причинами, 1 выполнен как создание-и-удаление. Полный отчёт исполнителя:
  `lessons/01-iam/report-full.md`. Лог команд и скрипт — на Wolfram
  (`/tmp/lesson1-cli.log`, `/tmp/lesson1-run.sh`, эфемерны).

## Что изучали

IAM по нашему индексу (`skills/aws-iam.md`, `skills/aws-security.md` в этом репо):
root, IAM-пользователи, роли, политики, least privilege, MFA, trust policy,
confused deputy protection (`aws:SourceAccount` / `aws:SourceArn`), STS-лимиты
(role chaining — максимум 1 час), `iam:PassRole` с `Resource: "*"` — privilege
escalation. Директива скилла aws-security — дословно: «STOP — Do not answer from
general knowledge», только read-only API.

## Путь выполнения (отклонение от плана)

План требовал Codex через MCP `aws-mcp`. Codex CLI 0.153.4 не запустился вообще —
умер до вызова инструментов:

```
ERROR: {"type":"error","status":400,"error":{"type":"invalid_request_error","message":"The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account.","code":"model_not_found","subreason":"model_not_in_accessible_catalog"}}
```

`aws-mcp` в `codex mcp list` показан как `enabled`, но проверить его не удалось.
Перезапуск не пробовался: причина — недоступность модели для ChatGPT-аккаунта,
а не зависший MCP. **Отклонение: все 7 шагов выполнены напрямую AWS CLI,
профиль `hack-temple`, регион us-east-2.** Это та же ошибка модели, что убила
cloud-лейн Codex ранее; лечится доступом Павла к ChatGPT / API-ключом (денежное
решение) — см. «Решения, нужные от Павла».

## Шаги и квитанции

| Шаг | Статус | Квитанция |
|-----|--------|-----------|
| 1. Бакет `hack-temple-lesson1-iam-20261205-a1` | ❌ НЕ СОЗДАН | `An error occurred (NotSignedUp) when calling the CreateBucket operation: Your account is not signed up for the S3 service. You must sign up before you can use S3.` Подтверждено и от root: `aws s3 ls` → тот же `NotSignedUp` на `ListBuckets`. |
| 2. Роль + least-privilege политика | ✅ созданы, затем удалены | Роль `lesson1-iam-agent-role`, ARN `arn:aws:iam::719388800987:role/lesson1-iam-agent-role`, RoleId `AROA2O7XJ67NQMQV7UD5E`, создана 2026-12-06T04:47:28Z. Политика `lesson1-iam-agent-policy`, ARN `arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy`, PolicyId `ANPA2O7XJ67NQIBBCTYTY`. Trust: `sts:AssumeRole` для root. Права только: `s3:GetObject`, `s3:PutObject` на `arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1/*`, `s3:ListBucket` на сам бакет. |
| 3. Assume-role + Put/Get от имени роли | ❌ НЕ ВЫПОЛНЕН | `An error occurred (AccessDenied) when calling the AssumeRole operation: Roles may not be assumed by root accounts.` Временных кредов нет, `get-caller-identity` от имени роли не выполнен (ARN assumed-role отсутствует), Put/Get не выполнены. |
| 4. Негативный тест (AccessDenied) | ❌ НЕ ВЫПОЛНЕН | От имени роли выполнить не удалось (нет кредов, см. шаг 3). Дословного текста AccessDenied от роли нет. Без кредов — только `NoCredentialsError`, это не тест прав. |
| 5. MFA (только чтение) | ✅ проверен | `AccountMFAEnabled: 0`, `MFADevices: 0`, `MFADevicesInUse: 0`. **Root без MFA.** Root не трогался. |
| 6. Удаление тестовых сущностей | ✅ удалено, проверено | `get-role` → `NoSuchEntity: The role with name lesson1-iam-agent-role cannot be found.`; `head-bucket` → `404 Not Found`; `get-policy` → `NoSuchEntity`. Финальная сверка: только 2 штатные service-linked роли (`AWSServiceRoleForSupport`, `AWSServiceRoleForTrustedAdvisor`), 0 локальных политик, 0 пользователей. |
| 7. Бюджет | ✅ $0.00 | `zero-spend-alarm`: BudgetLimit 0.01 USD/мес, CalculatedSpend.ActualSpend **0.0 USD**, HealthStatus HEALTHY. |

## Открытия занятия

1. **Профиль работает от root.** `aws sts get-caller-identity`:
   `{"UserId": "719388800987", "Account": "719388800987", "Arn": "arn:aws:iam::719388800987:root"}`.
   В аккаунте 0 IAM-пользователей — единственный принципал это root.
2. **Аккаунт не подписан на S3.** `NotSignedUp` на CreateBucket и ListBuckets.
   Блокирует шаги 1, 3 и S3-часть шага 4 любым способом выполнения. Вероятно,
   ограничение Free plan (часть сервисов недоступна) — требует проверки/активации.
   Это же открытие касается занятий 2 (S3), 11 (Athena по S3) и всех, где нужен S3.
3. **Root без MFA — главный риск.** Единственная учётная запись аккаунта,
   `AccountMFAEnabled: 0`, MFA-устройств 0. Включать MFA — только по решению Павла.
4. **Codex-лейн мёртв на уровне аккаунта** (модель `gpt-6.2-sol` недоступна
   для ChatGPT-аккаунта). Работа занятия шла напрямую CLI.

## Идея продукта (в бэклог)

**«Сейф доступов»** — выдача временных scoped-доступов подрядчикам и агентам:
роль с least-privilege политикой на конкретный ресурс, assume-role на время
задачи, автоматическое удаление после. Занятие показало механику (создание
роли и политики работает), но и границы: без IAM-пользователя assume-role
не работает, а без подписки на сервис — и сам ресурс недоступен.

## Решения, нужные от Павла (для полного прохождения занятия)

1. **Подписка/активация S3** для аккаунта Hack Temple — иначе бакет не создать.
2. **IAM-пользователь для assume-role** (root роли принимать не может) — создать
   временного пользователя с программным доступом в рамках занятия и удалить
   после, либо другой механизм.
3. **MFA на root** — включать или нет (единственный принципал без MFA).
4. **Доступ Codex к модели** (ChatGPT / API-ключ) — денежное решение, иначе
   занятия идут напрямую CLI, а не через MCP.
