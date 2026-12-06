# Отчёт: hello-world занятие 1 (IAM), курс — 05.12.2026

Исполнитель: напрямую AWS CLI. Дата/время работ: 2026-12-05 ~20:44–20:52 PT (лог UTC 2026-12-06 04:47–04:48).

## Путь выполнения: MCP — НЕ УДАЛОСЬ, CLI — fallback (отклонение)

**Codex через MCP не запустился вообще.** `codex exec` (Codex CLI 0.153.4) завершился ошибкой до начала работы:

```
ERROR: {"type":"error","status":400,"error":{"type":"invalid_request_error","message":"The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account.","code":"model_not_found","subreason":"model_not_in_accessible_catalog"}}
```

Дополнительно в логе: `warning: Model metadata for 'gpt-6.2-sol' not found`, и ошибки авторизации сторонних MCP-серверов (Cloudflare, Canva, Notion — `AuthRequired`, invalid_token). MCP-сервер `aws-mcp` в `codex mcp list` показан как `enabled`, но проверить его работу не удалось — Codex не дошёл до вызова инструментов. Перезапуск Codex не пробовался, т.к. причина — модель недоступна для ChatGPT-аккаунта, а не зависший MCP-сервер; перезапуск эту ошибку не исправил бы.

**Отклонение: все 7 шагов выполнены напрямую AWS CLI, профиль `hack-temple`, регион us-east-2.** Скрипт: `/tmp/lesson1-run.sh` на локальной машине, полный лог: `/tmp/lesson1-cli.log` на локальной машине.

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

## Итог по шагам (первый проход; добор — ниже)

| Шаг | Статус |
|---|---|
| 1. Бакет `hack-temple-lesson1-iam-20261205-a1` | ❌ НЕ СОЗДАН — `NotSignedUp` (аккаунт не подписан на S3) |
| 2. Роль + least-privilege политика | ✅ созданы (ARN выше), затем удалены |
| 3. Assume-role + Put/Get от имени роли | ❌ НЕ ВЫПОЛНЕН — `Roles may not be assumed by root accounts` (закрыт добором, см. ниже) |
| 4. Негативный тест (AccessDenied) | ❌ НЕ ВЫПОЛНЕН — нет кредов роли (закрыт добором, см. ниже) |
| 5. MFA (только чтение) | ✅ проверен: **AccountMFAEnabled = 0**, MFA-устройств 0 |
| 6. Удаление тестовых сущностей | ✅ удалено, проверено (NoSuchEntity / 404 / NoSuchEntity) |
| 7. Бюджет | ✅ ActualSpend **$0.0** |

## Добор: assume-role от IAM-пользователя — 05.12.2026 ~20:55–20:58 PT

Решение «Разбираем все четыре», вопрос №2. Исполнитель — напрямую AWS CLI,
профиль `hack-temple`. Скрипт: `/tmp/lesson1-dobor2.sh` (фактически — второй запуск),
логи: `/tmp/lesson1-dobor.log` (провальная первая попытка), `/tmp/lesson1-dobor2.log`.

### Провальная первая попытка — ошибка порядка (честно)

Роль создавалась ДО пользователя. IAM отклонил trust policy:

```
aws: [ERROR]: An error occurred (MalformedPolicyDocument) when calling the CreateRole operation: Invalid principal in policy: "AWS":"arn:aws:iam::719388800987:user/lesson1-iam-tester"
```

Следствия: политика `lesson1-iam-agent-policy` (ANPA2O7XJ67N2T5OYYWUG) создалась,
но `attach-role-policy` — `NoSuchEntity` (роли нет); `get-caller-identity` от имени
пользователя — `InvalidClientTokenId` (ключ только что создан, не распространился);
`assume-role` дважды — `AccessDenied: User: arn:aws:iam::719388800987:user/lesson1-iam-tester is not authorized to perform: sts:AssumeRole on resource: arn:aws:iam::719388800987:role/lesson1-iam-agent-role`.
Всё временное из первой попытки удалено (пользователь, ключ, политика — `get-policy`
после удаления: `NoSuchEntity`), аккаунт проверен чистым, порядок исправлен.

### Вторая попытка — успех

- Пользователь `lesson1-iam-tester` создан ПЕРВЫМ: UserId `AIDA2O7XJ67NZI2E2ATN7`,
  ARN `arn:aws:iam::719388800987:user/lesson1-iam-tester`, 2026-12-06T04:57:23Z.
  Inline-политика `lesson1-iam-assume`: только `sts:AssumeRole` на роль.
  Программный ключ `AKIA...M4H4` (секрет не покидал локальную машину).
- Роль `lesson1-iam-agent-role` (RoleId `AROA2O7XJ67N4JA6GZGS5`, 2026-12-06T04:57:35Z),
  trust — только этот пользователь; политика `lesson1-iam-agent-policy`
  (PolicyId `ANPA2O7XJ67NTKYDK6XJ6`) — те же least-privilege права, прикреплена.
- `get-caller-identity` от имени пользователя (после ретрая на распространение ключа):
  `{"UserId": "AIDA2O7XJ67NZI2E2ATN7", "Account": "719388800987", "Arn": "arn:aws:iam::719388800987:user/lesson1-iam-tester"}`.
- `assume-role` — успех. `get-caller-identity` от имени роли:
  `{"UserId": "AROA2O7XJ67N4JA6GZGS5:lesson1-test", "Account": "719388800987", "Arn": "arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test"}`.
- Негативный тест 1 — `iam:ListUsers` от имени роли, дословный AccessDenied:
  `User: arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::719388800987:user/ because no identity-based policy allows the iam:ListUsers action.`
- Негативный тест 2 — `ec2:DescribeInstances`: `OptInRequired: You are not subscribed to this service. Please go to http://aws.amazon.com to subscribe.` — **новое открытие: EC2 тоже не подписан** (занятие 3 под вопросом).
- Негативные тесты 3–4 (S3 `ListBuckets`, `GetObject` из чужого бакета): `NotSignedUp` — S3 по-прежнему недоступен.
- Позитивный контроль — `ListObjectsV2` на бакете занятия: `NoSuchBucket` — бакета нет, но запрос прошёл проверку прав.
- Put/Get объекта от имени роли не выполнены — бакет не существует (S3 NotSignedUp, вопрос №1).
- Удаление: пользователь, ключ, inline-политика, роль, политика — всё удалено;
  проверки `get-user` / `get-role` / `get-policy` → `NoSuchEntity`; `list-users` —
  пусто; `list-roles` — только 2 штатные service-linked роли; `list-policies --scope Local` — пусто.
- Бюджет: `zero-spend-alarm`, ActualSpend **0.0 USD**.

## Итог по шагам (после добора) — обновлён добором 2

| Шаг | Статус |
|---|---|
| 1. Бакет `hack-temple-lesson1-iam-20261205-a1` | ❌ НЕ СОЗДАН — `NotSignedUp` (аккаунт не подписан на S3) |
| 2. Роль + least-privilege политика | ✅ созданы (ARN выше), затем удалены |
| 3. Assume-role + Put/Get от имени роли | ✅ assume-role ВЫПОЛНЕН (добор); **Put/Get ВЫПОЛНЕНЫ (добор 2, ниже)** |
| 4. Негативный тест (AccessDenied) | ✅ ПОЛУЧЕН (добор, дословно выше) |
| 5. MFA (только чтение) | ✅ проверен: **AccountMFAEnabled = 0**, MFA-устройств 0 (на момент занятия; MFA включён агентом 05.12.2026 ~21:03, см. ниже) |
| 6. Удаление тестовых сущностей | ✅ удалено, проверено (NoSuchEntity / 404 / NoSuchEntity) |
| 7. Бюджет | ✅ ActualSpend **$0.0** |

## Добор 2: Put/Get после завершения регистрации (05.12.2026 ~21:13–21:15 PT)

S3 заработал (регистрация завершена 05.12.2026 ~21:08; `list-buckets` — пусто
без ошибки; EC2 тоже ожил). Put/Get от имени роли добраны в бакете занятия 2
(`hack-temple-lesson2-s3-20261205`). Исполнитель — напрямую AWS CLI.

**Честно, с двумя ошибками исполнителя.** (1) Создание роли упало с
`MalformedPolicyDocument: Invalid principal in policy:
"AWS":"arn:aws:iam::719388800987:user/lesson1-iam-tester-2"` — хотя
пользователь был создан первым: IAM ещё не распространил принципала; повтор
через ~30 секунд прошёл. (2) Одинарные кавычки в Python-коде внутри команды оболочка съела (`d['AccessKeyId']` → `d[AccessKeyId]` → NameError),
файл с ключами не создался, `assume-role` упал с `NoCredentials`.
Исправлено двойными кавычками; повтор прошёл.

- Пользователь `lesson1-iam-tester-2`
  (`arn:aws:iam::719388800987:user/lesson1-iam-tester-2`, UserId
  `AIDA2O7XJ67N6VBUOIOFO`). Inline-политика `lesson1-iam-tester-2-assume-only`:
  только `sts:AssumeRole` на роль. Программный ключ создан (ID не записывается,
  секрет не покидал локальную машину), удалён вместе с пользователем.
- Роль `lesson1-iam-agent-role` пересоздана (RoleId `AROA2O7XJ67NRKMADZZYQ`),
  trust — только этот пользователь; политика `lesson1-iam-agent-policy`
  пересоздана (PolicyId `ANPA2O7XJ67NRUW6Z4LPG`), scope — бакет занятия 2:
  `s3:GetObject`, `s3:PutObject`, `s3:ListBucket` на
  `arn:aws:s3:::hack-temple-lesson2-s3-20261205` и `/*`.
- `assume-role` — успех. `get-caller-identity` от имени роли:
  `{"UserId": "AROA2O7XJ67NRKMADZZYQ:lesson1-tail-test", "Account": "719388800987", "Arn": "arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-tail-test"}`.
- **PutObject от имени роли — успех**: `lesson1-tail-test.txt`,
  `lesson1-tail test object` (25 байт), ETag `"4c9ff1d3e2139bac133284e47ad38ceb"`,
  VersionId `YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC`, SSE AES256.
- **GetObject от имени роли — успех**: тот же VersionId, содержимое возвращено
  дословно: `lesson1-tail test object`.
- Негативный контроль — `iam:ListUsers` от имени роли, дословный AccessDenied:
  `User: arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-tail-test is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::719388800987:user/ because no identity-based policy allows the iam:ListUsers action.`
- Удаление: тестовый объект (delete marker `anVzvx61jIGRK.qXxHT3w0mJTN2pN29n`,
  версия осталась в истории по семантике версионирования), ключ,
  inline-политика, пользователь, роль, политика; `get-user` / `get-role` /
  `get-policy` → `NoSuchEntity`; `list-users` — пусто; `list-roles` — только
  2 штатные service-linked роли; `list-policies --scope Local` — пусто.
- Бюджет: `zero-spend-alarm`, ActualSpend **0.0 USD**.

## Что нужно решить для прохождения занятия 1 — закрыто полностью

1. **Подписка на S3** — ✅ ЗАКРЫТО 05.12.2026 ~21:08 (регистрация завершена,
   S3 и EC2 работают; Put/Get добраны добором 2).
2. **IAM-пользователь для assume-role** — ✅ ЗАКРЫТО добором 05.12.2026.
3. **MFA на root** — ✅ ЗАКРЫТО 05.12.2026 ~21:03: MFA включён агентом
   (устройство виртуальное TOTP-устройство, Virtual TOTP, `AccountMFAEnabled: 1`,
   секрет в репозитории не хранится).
4. **Codex lane** — путь через CLI недоступен (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована);
   занятия идут напрямую CLI.

Ничего не выдумано: шаги 1, 3, 4 не удались по указанным причинам; дословные тексты ошибок приведены выше.
