# Отчёт: hello-world занятие 1 (IAM), офис Amazon — 05.12.2026

Исполнитель: subagent (Muse) по SSH на Wolfram. Дата/время работ: 2026-12-05 ~20:44–20:52 PT (лог UTC 2026-12-06 04:47–04:48).

## Путь выполнения: MCP — НЕ УДАЛОСЬ, CLI — fallback (отклонение)

**Codex через MCP не запустился вообще.** `codex exec` (Codex CLI 0.153.4) завершился ошибкой до начала работы:

```
ERROR: {"type":"error","status":400,"error":{"type":"invalid_request_error","message":"The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account.","code":"model_not_found","subreason":"model_not_in_accessible_catalog"}}
```

Дополнительно в логе: `warning: Model metadata for 'gpt-6.2-sol' not found`, и ошибки авторизации сторонних MCP-серверов (Cloudflare, Canva, Notion — `AuthRequired`, invalid_token). MCP-сервер `aws-mcp` в `codex mcp list` показан как `enabled`, но проверить его работу не удалось — Codex не дошёл до вызова инструментов. Перезапуск Codex не пробовался, т.к. причина — модель недоступна для ChatGPT-аккаунта, а не зависший MCP-сервер; перезапуск эту ошибку не исправил бы.

**Отклонение: все 7 шагов выполнены напрямую AWS CLI, профиль `hack-temple`, регион us-east-2.** Скрипт: `/tmp/lesson1-run.sh` на Wolfram, полный лог: `/tmp/lesson1-cli.log` на Wolfram.

## Ключевое открытие №1: профиль работает от ROOT

```
$ aws sts get-caller-identity --profile hack-temple --region us-east-2
{
    "UserId": "719388800987",
    "Account": "719388800987",
    "Arn": "arn:aws:iam::719388800987:root"
}
```

Принципал — **root-аккаунт**. В аккаунте 0 IAM-пользователей.

## Ключевое открытие №2: аккаунт не подписан на S3

Шаг 1 — создание бакета — **НЕ УДАЛСЯ**:

```
aws: [ERROR]: An error occurred (NotSignedUp) when calling the CreateBucket operation: Your account is not signed up for the S3 service. You must sign up before you can use S3.
```

Подтверждено и от root: `aws s3 ls` даёт ту же ошибку `NotSignedUp` на `ListBuckets`. Это блокирует шаги 1, 3 (Put/Get объекта) и S3-часть шага 4 — независимо от способа выполнения.

## Шаг 2 — роль и политика: СОЗДАНЫ (затем удалены)

- Роль `lesson1-iam-agent-role`, ARN: `arn:aws:iam::719388800987:role/lesson1-iam-agent-role`, RoleId `AROA2O7XJ67NQMQV7UD5E`, создана 2026-12-06T04:47:28Z.
- Trust policy: `sts:AssumeRole` для `arn:aws:iam::719388800987:root` (текущий принципал).
- Политика `lesson1-iam-agent-policy`, ARN: `arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy`, PolicyId `ANPA2O7XJ67NQIBBCTYTY`, создана 2026-12-06T04:47:29Z.
- Политика least privilege, только:
  - `s3:GetObject`, `s3:PutObject` на `arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1/*`
  - `s3:ListBucket` на `arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1`
- Политика прикреплена к роли (`attach-role-policy`, exit 0).

## Шаг 3 — assume-role: НЕ УДАЛСЯ (root не может принимать роли)

```
aws: [ERROR]: An error occurred (AccessDenied) when calling the AssumeRole operation: Roles may not be assumed by root accounts.
```

Вследствие этого временные креды не получены, `sts get-caller-identity` от имени роли **не выполнен** (нет ARN assumed-role), Put/Get тестового объекта **не выполнены** (плюс бакет всё равно не существует). Ошибка в скрипте привела к пустым переменным кредов: последующие `aws s3 cp` дали `NoCredentialsError: Unable to locate credentials`.

**Для прохождения шага нужен IAM-пользователь** (root принимать роли не может). IAM-пользователь не создавался — это выходит за scope задания (создавать разрешалось только бакет, роль, политику).

## Шаг 4 — негативный тест: НЕ ВЫПОЛНЕН как задумано

От имени роли выполнить не удалось (нет кредов роли — см. шаг 3). Команды `aws s3 ls` и `aws ec2 describe-instances` от имени роли не запускались; дословного текста AccessDenied от роли **нет**. Попытка запуска без кредов дала только `NoCredentialsError` (не AccessDenied — это не тест прав). Как root запускать негативный тест бессмысленно (у root все права; `s3 ls` от root даёт `NotSignedUp`, а не AccessDenied).

## Шаг 5 — MFA (только чтение): root БЕЗ MFA

`aws iam get-account-summary --profile hack-temple` (полный SummaryMap в логе):

- `AccountMFAEnabled`: **0** — MFA на root НЕ включён
- `MFADevices`: 0, `MFADevicesInUse`: 0
- `Users`: 0, `Groups`: 0 — IAM-пользователей нет вообще, поэтому `list-mfa-devices` по пользователям неприменимо (попытка с `--user-name arn:...:root` дала `ValidationError: The specified value for userName is invalid`)
- `Roles`: 3 на момент проверки (включая нашу тестовую роль), `Policies`: 1 (наша тестовая политика)
- `AccountAccessKeysPresent`: 0, `AccountPasswordPresent`: 1, `AccountSigningCertificatesPresent`: 0

**Вывод: единственная учётная запись аккаунта — root, и у неё нет MFA.** Это главный риск, найденный занятием. Root не трогался, ничего не менялось.

## Шаг 6 — удаление: ВЫПОЛНЕНО, проверено

Удалены: объект (не существовал — `NoSuchBucket`), detach policy, delete policy, delete role, delete bucket (`NoSuchBucket` — бакет не был создан).

Проверки удаления (дословно):

```
$ aws iam get-role --profile hack-temple --role-name lesson1-iam-agent-role
aws: [ERROR]: An error occurred (NoSuchEntity) when calling the GetRole operation: The role with name lesson1-iam-agent-role cannot be found.

$ aws s3api head-bucket --profile hack-temple --region us-east-2 --bucket hack-temple-lesson1-iam-20261205-a1
aws: [ERROR]: An error occurred (404) when calling the HeadBucket operation: Not Found

$ aws iam get-policy --profile hack-temple --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy
aws: [ERROR]: An error occurred (NoSuchEntity) when calling the GetPolicy operation: Policy arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy was not found.
```

Финальная сверка аккаунта: `list-roles` — только 2 штатные service-linked роли (`AWSServiceRoleForSupport`, `AWSServiceRoleForTrustedAdvisor`); `list-policies --scope Local` — пусто; `get-account-summary`: Roles 2, Policies 0, Users 0, AccountMFAEnabled 0, MFADevicesInUse 0. **Аккаунт чист, ничего тестового не осталось.**

## Шаг 7 — бюджет: $0.00

`aws budgets describe-budget --profile hack-temple --account-id 719388800987 --budget-name zero-spend-alarm --region us-east-1`:

- BudgetLimit: 0.01 USD / MONTHLY
- **CalculatedSpend.ActualSpend: 0.0 USD**
- HealthStatus: HEALTHY, LastUpdatedTime 2026-12-05T19:56:17-08:00

## Итог по шагам

| Шаг | Статус |
|---|---|
| 1. Бакет `hack-temple-lesson1-iam-20261205-a1` | ❌ НЕ СОЗДАН — `NotSignedUp` (аккаунт не подписан на S3) |
| 2. Роль + least-privilege политика | ✅ созданы (ARN выше), затем удалены |
| 3. Assume-role + Put/Get от имени роли | ❌ НЕ ВЫПОЛНЕН — `Roles may not be assumed by root accounts` |
| 4. Негативный тест (AccessDenied) | ❌ НЕ ВЫПОЛНЕН — нет кредов роли |
| 5. MFA (только чтение) | ✅ проверен: **AccountMFAEnabled = 0**, MFA-устройств 0 |
| 6. Удаление тестовых сущностей | ✅ удалено, проверено (NoSuchEntity / 404 / NoSuchEntity) |
| 7. Бюджет | ✅ ActualSpend **$0.0** |

## Что нужно решить для прохождения занятия 1

1. **Подписка на S3** — аккаунт Hack Temple не подписан на сервис S3 (нужна регистрация/активация S3; возможно, аккаунт новый и не завершил signup). Без этого бакет не создать никаким способом.
2. **IAM-пользователь для assume-role** — root не может принимать роли. Нужен IAM-пользователь (с программным доступом) как принципал для trust policy, либо другой механизм (например, временный пользователь создаётся и удаляется в рамках занятия).
3. **MFA на root — 0.** Отдельный вопрос безопасности: единственный принципал аккаунта без MFA. Включать MFA — только по решению Павла, сам не трогал.
4. **Codex lane мёртв на уровне аккаунта** — модель `gpt-6.2-sol` недоступна для ChatGPT-аккаунта (та же ошибка, что и у cloud codex ранее: "model is not supported when using Codex with a ChatGPT account"). Лечится доступом Павла к ChatGPT / API-ключом — денежное решение.

Ничего не выдумано: шаги 1, 3, 4 не удались по указанным причинам; дословные тексты ошибок приведены выше.
