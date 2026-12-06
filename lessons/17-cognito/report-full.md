# Занятие 17. Cognito: вход пользователей — полный отчёт

Дата: 06.12.2026 06:46–06:52 PT (06.12.2026 14:46–14:52 UTC).
Аккаунт: Hack Temple, 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой CLI с Wolfram (отклонение от плана: Codex закрыт
решением Павла 05.12.2026 ~21:10; бинарь `codex` не запускался
ни в каком виде).
Сессия Wolfram: re-auth 06.12 ~06:37, работа без пауз.

## 1. Что изучали

- **Что:** user pools, регистрация, вход, токены, соцсети.
- **Зачем:** кабинет пользователя без своей системы паролей.
- **Hello-world:** user pool + регистрация и вход одного тестового пользователя.
- **Идея продукта:** личные кабинеты для сервисов hackt.com.
- **Цена:** $0 (50 000 MAU Free Tier).

## 2. Проверки с квитанциями

### 2.1. Кто мы (перед началом)

```
aws sts get-caller-identity --profile hack-temple --region us-east-2
→ UserId 719388800987, Account 719388800987,
  Arn arn:aws:iam::719388800987:root
```

До начала занятия user pools в аккаунте не было:
`list-user-pools --max-results 10` → `"UserPools": []`.

### 2.2. User pool lesson17-users

```
aws cognito-idp create-user-pool --pool-name lesson17-users \
  --profile hack-temple --region us-east-2
```

Квитанция:
- Id: **`us-east-2_uN9MTfh2C`**
- ARN: `arn:aws:cognito-idp:us-east-2:719388800987:userpool/us-east-2_uN9MTfh2C`
- Тир: `ESSENTIALS`
- CreationDate / LastModifiedDate: `2026-12-06T06:46:31.362000-08:00`
- PasswordPolicy: MinimumLength 8, RequireUppercase/Lowercase/Numbers/
  Symbols = true, TemporaryPasswordValidityDays 7
- SignInPolicy: AllowedFirstAuthFactors = `["PASSWORD"]`
- MfaConfiguration: `OFF`
- EmailConfiguration: `COGNITO_DEFAULT`
- AdminCreateUserConfig: AllowAdminCreateUserOnly = false,
  UnusedAccountValidityDays 7
- DeletionProtection: `INACTIVE`
- KeyConfiguration: `AWS_OWNED_KEY`; IssuerConfiguration: `ORIGINAL`

Все настройки — дефолтные, ничего не менялось сознательно.

### 2.3. User pool client lesson17-client

```
aws cognito-idp create-user-pool-client --user-pool-id us-east-2_uN9MTfh2C \
  --client-name lesson17-client --explicit-auth-flows ADMIN_NO_SRP_AUTH \
  --profile hack-temple --region us-east-2
```

Квитанция: ClientId **`5uu3sd4nvmlaso7nsldibd8o6h`**, ClientName `lesson17-client`.

### 2.4. Регистрация тестового пользователя

```
aws cognito-idp admin-create-user --user-pool-id us-east-2_uN9MTfh2C \
  --username test-user@example.com \
  --user-attributes Name=email,Value=test-user@example.com \
  --message-action SUPPRESS --profile hack-temple --region us-east-2
→ Username test-user@example.com, UserStatus FORCE_CHANGE_PASSWORD
```

Затем сразу постоянный пароль (значение — только в vault-файле,
см. §5):

```
aws cognito-idp admin-set-user-password --user-pool-id us-east-2_uN9MTfh2C \
  --username test-user@example.com --password "$PW" --permanent \
  --profile hack-temple --region us-east-2
→ SET-PERMANENT-OK
```

Проверка состояния:

```
aws cognito-idp admin-get-user --user-pool-id us-east-2_uN9MTfh2C \
  --username test-user@example.com
→ Username test-user@example.com, UserStatus CONFIRMED, Enabled true

aws cognito-idp list-users --user-pool-id us-east-2_uN9MTfh2C
→ CONFIRMED  test-user@example.com
```

Временный пароль не использовался: письмо подавлено
(`--message-action SUPPRESS`), постоянный установлен сразу.
Пароль сгенерирован на Wolfram (`openssl rand -base64 18` + `aA1!`,
28 символов; проверено: верхний/нижний регистр, цифра, символ — есть).

### 2.5. Вход и токены

```
aws cognito-idp admin-initiate-auth --user-pool-id us-east-2_uN9MTfh2C \
  --client-id 5uu3sd4nvmlaso7nsldibd8o6h --auth-flow ADMIN_NO_SRP_AUTH \
  --auth-parameters USERNAME=test-user@example.com,PASSWORD="$PW"
→ AUTH-OK
```

Результат: IdToken, AccessToken, RefreshToken (длина 1824 символа),
`ExpiresIn: 3600`, `TokenType: Bearer`. Оба JWT — по 3 сегмента.

**IdToken payload** (декодирован base64url, без проверки подписи):

```json
{
  "acr": "urn:cognito:loa:1",
  "amr": ["pwd"],
  "aud": "5uu3sd4nvmlaso7nsldibd8o6h",
  "auth_time": 1796568422,
  "cognito:username": "test-user@example.com",
  "email": "test-user@example.com",
  "event_id": "eccdd0e9-13a3-4804-8d19-73c2bcabd2d6",
  "exp": 1796572022,
  "iat": 1796568422,
  "iss": "https://cognito-idp.us-east-2.amazonaws.com/us-east-2_uN9MTfh2C",
  "jti": "54e223b6-e76f-4d94-8d14-127d6dbac4bd",
  "origin_jti": "478948d2-456c-4431-b03e-22bbb023e0db",
  "sub": "718bd520-b0f1-7034-f354-907447290707",
  "token_use": "id"
}
```

**AccessToken payload:**

```json
{
  "acr": "urn:cognito:loa:1",
  "amr": ["pwd"],
  "auth_time": 1796568422,
  "client_id": "5uu3sd4nvmlaso7nsldibd8o6h",
  "event_id": "eccdd0e9-13a3-4804-8d19-73c2bcabd2d6",
  "exp": 1796572022,
  "iat": 1796568422,
  "iss": "https://cognito-idp.us-east-2.amazonaws.com/us-east-2_uN9MTfh2C",
  "jti": "323f2416-9acb-4a8b-bcb3-1a233b89d195",
  "origin_jti": "478948d2-456c-4431-b03e-22bbb023e0db",
  "scope": "aws.cognito.signin.user.admin",
  "sub": "718bd520-b0f1-7034-f354-907447290707",
  "token_use": "access",
  "username": "test-user@example.com"
}
```

Время: `iat` 1796568422 = 06:47:02 PT, `exp` 1796572022 = 07:47:02 PT
(ровно iat + 3600). `iss` в обоих токенах совпадает с Id пула.
`sub` в обоих токенах одинаковый. Подпись JWT не проверялась —
только содержимое payload (для проверки подписи нужен JWKS
пула; это отдельный шаг, не входивший в hello-world).

### 2.6. Отрицательный контроль

```
aws cognito-idp admin-initiate-auth ... --auth-parameters \
  USERNAME=test-user@example.com,PASSWORD="WrongPassword123!"
```

Дословный ответ:

```
aws: [ERROR]: An error occurred (NotAuthorizedException) when calling the
AdminInitiateAuth operation: Incorrect username or password.
```

### 2.7. Сравнение со скиллом Agent Toolkit (письменно)

Каталог скиллов на Wolfram: `~/.agents/skills/` — 28 записей
(совпадает с «28/28 скиллов» из занятия 5).

Скилл по теме ЕСТЬ — `aws-auth`:
- `SKILL.md`: «AWS Auth (Amazon Cognito)» — добавляет аутентификацию
  в веб- и мобильные приложения через Cognito: user pools, потоки
  входа, hosted UI / managed login, MFA, политики паролей, токены
  (ID/access/refresh, ротация, отзыв, хранение), Lambda-триггеры,
  пользователи, авторизация через Cognito/JWT authorizers.
- `references/`: `user-pools.md`, `tokens-and-sessions.md`,
  `managed-login-oauth.md`, `identity-pools.md`, `lambda-triggers.md`,
  `passkeys.md`, `threat-protection.md`, `api-authorization.md`,
  `troubleshooting.md`.
- Слово `cognito` встречается также в `aws-serverless` (architecture,
  api-gateway, lambda), `aws-iam`, `aws-amplify` (backend-auth-config,
  gen2-auth-*), `aws-sdk-js-v3-usage`, `amazon-bedrock`,
  `aws-app-monetization`, `launch-with-aws`, `aws-observability`
  — но ядро темы именно в `aws-auth`.

Отличие от занятий 8–11, 13, 15, 16: там подходящего скилла
не было и фиксировался пробел; здесь пробела нет. Работа выполнена
прямым CLI, скилл не вызывался — сверены только его наличие
и оглавление (первые строки `SKILL.md`). Для занятия 18–20
и капстоуна `aws-auth` — готовый справочник по auth.

### 2.8. Цена

- MAU: 1 из 50 000 бесплатных (Free Tier, тир Essentials) — $0.
- Бюджет `zero-spend-alarm` (лимит $0.01/мес, регион us-east-1),
  проверен 06.12.2026 ~06:50 PT: `ActualSpend: { Amount: "0.0",
  Unit: "USD" }` — **$0.00**.
- Оговорка: Cost Explorer `get-cost-and-usage` за 01–07.12.2026
  вернул `DataUnavailableException` (данные ещё не подгружены).
  Подтверждение трат — только по бюджету, как и в прошлых занятиях.

### 2.9. Живые hello-world прошлых занятий — перепроверены поименно

Проверено 06.12.2026 ~06:50 PT, всё на месте, лишнего нет:

| Занятие | Ресурс | Статус |
|---|---|---|
| 2 | S3 `hack-temple-lesson2-s3-20261205` | website HTTP 200 |
| 6 | Lambda `lesson6-hello` | на месте |
| 7 | Lambda `lesson7-hello`, API `lesson7-api` (`pwjyhl76p0`) | на месте |
| 8 | Lambda `lesson8-leads`, DynamoDB `lesson8-leads` | на месте |
| 9 | Lambda `lesson9-processor`, SQS `lesson9-queue`, `lesson9-queue-dlq` | на месте |
| 10 | Lambda `lesson10-triage/score/respond`, Step Functions `lesson10-pipeline` | на месте |
| 11 | Glue-база `lesson11`, Athena workgroup `primary` | на месте |
| 13 | постоянных ресурсов нет | нечего проверять |
| 14 | постоянных ресурсов нет | нечего проверять |
| 15 | SES `minutta@gmail.com`, SNS `lesson15-alerts` | на месте |
| 16 | CloudFront `ECTGZWAXOFSA8` (`Deployed`), `dmi05oyu9ntuc.cloudfront.net` | HTTP 200 |
| 17 | Cognito `lesson17-users` (`us-east-2_uN9MTfh2C`) | 1 пользователь CONFIRMED |

Других бакетов, функций, таблиц, очередей, топиков и distribution
в аккаунте нет — список полный (один S3-бакет, 7 Lambda, 1 API,
1 таблица, 2 очереди, 1 state machine, 1 SNS-топик, 1 distribution,
1 user pool).

## 3. Что не делали

- Hosted UI / managed login — страница входа Cognito не поднималась.
- Социальные IdP (Google/Facebook/Apple) — не подключались.
- MFA, Lambda-триггеры, identity pools — не настраивались.
- Проверка подписи JWT по JWKS — только декодирование payload.
- Refresh flow (обмен refresh-токена на новые токены) — не прогонялся.

## 4. Идея продукта

Личные кабинеты для сервисов hackt.com: регистрация и вход через
Cognito user pool вместо своей системы паролей. Следующие шаги
продукта: hosted UI, вход через Google, MFA; связка с API Gateway
(JWT-авторизатор, занятие 7) и DynamoDB (профиль пользователя,
занятие 8); уведомления через SES/SNS (занятие 15).
В бэклог офиса: «личные кабинеты для сервисов hackt.com».

## 5. Безопасность

- Значение постоянного пароля тестового пользователя — ТОЛЬКО в
  vault-файле `~/workspace/amazon-publishing/vault/cognito-lesson17-2026-12-06.md`
  (пометка «никогда не коммитить», chmod 600). Ни в git, ни в этом
  отчёте пароля нет.
- Временные файлы на Wolfram (`/tmp/cognito17.pw` с паролем,
  `/tmp/cognito17.tokens.json` с живыми токенами) удалены после
  использования; проверка `ls /tmp/cognito17.*` — файлов нет.
- PII нет: пользователь синтетический, `test-user@example.com` —
  выдуманный адрес.
- Никаких платежей, смены планов, публикации.

## 6. Статус сдачи (честно)

- **AWS — DONE.** Все проверки из плана выполнены с квитанциями.
- **Git — BLOCKED.** При чтении локального дерева репо
  (`~/workspace/amazon-publishing/amazon-git-build/repo/`) вывод
  получил execution-risk флаг системы. По правилу флага (прецедент
  занятий 7, 11–14): помеченное содержимое не обрабатывалось,
  git-команды внутри дерева не запускались, коммит и push
  НЕ выполнены. Запись занятия подготовлена локально в staging:
  `~/workspace/amazon-publishing/lesson17-staging/lessons/17-cognito/`
  (`README.md` + `report-full.md`), плюс ниже — текст правки
  для `lessons/INDEX.md`. После снятия блокировки файлы переносятся
  в `lessons/17-cognito/` репо и коммитятся обычным порядком
  (релей на Darwin, `~/amazon-push`, автор Muse <minutta@gmail.com>).
- Локальная копия репо дополнительно не сверялась с HEAD
  (`b56c16d`, занятие 16, 82 файла) — та же блокировка: `git log`
  в дереве не запускался. В дереве нет каталога `.git`
  (это плоская копия без git-метаданных) — это тоже требует
  проверки при разблокировке.
