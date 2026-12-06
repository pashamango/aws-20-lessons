# AWS Auth (Amazon Cognito)

## Источник

- Путь исходника: `skills-src/aws-auth/SKILL.md`
- Число строк: 127
- Версия скилла: 1
- Всего файлов в скилле: 11 (SKILL.md + 9 файлов в `references/` + `.aws-skill-metadata`)

## Описание

> Adds user authentication to web and mobile apps with Amazon Cognito (user pools and identity pools) and the AWS Amplify client auth libraries. Covers sign-up/sign-in flows and the login page (Cognito-hosted UI / managed login), MFA, password policies, OAuth 2.0 / OIDC flows (auth-code + PKCE, client credentials), social/SAML federation, tokens (ID/access/refresh, rotation, revocation, storage), Cognito Lambda triggers, identity pools (temp AWS creds), and gating API Gateway (or ALB) routes to signed-in users via Cognito/JWT authorizers.

Аутентификация пользователей приложений (web/mobile) через Amazon Cognito (user pools и identity pools) и клиентские auth-библиотеки AWS Amplify. Дословно из скилла: «Application-level user authentication and authorization with Amazon Cognito and the Amplify client auth libraries. Verify specific limits, quotas, and exact API shapes against official AWS documentation when precision matters; trust the docs over memory when they conflict.»

Рекомендован AWS MCP server (упрощённый доступ к Cognito API); без него работают прямые команды AWS CLI — жёсткой зависимости от MCP нет.

## Когда применять (триггеры)

- Добавление страницы login/sign-up.
- Настройка user pool или app client.
- Выбор user pool vs identity pool.
- Подключение social/SAML federation.
- Обновление токенов (refresh), требование sign-in на API Gateway или ALB.
- Отладка ошибок redirect_uri / token / MFA / CORS / federation.

Когда НЕ использовать: Amplify Gen2 backend-код (`defineAuth`, `amplify/auth.ts`, `npx ampx`); IAM policy/role/trust-policy authoring, STS, IAM Identity Center console SSO (→ aws-iam); настройка маршрутов/интеграций API Gateway и реализация Lambda (скилл покрывает только конфигурацию Cognito/JWT authorizer и назначение Cognito Lambda triggers).

### User Pool vs Identity Pool — выбрать сначала

Это разные сервисы, их часто путают. Большинству приложений нужен **user pool**; identity pool добавляется, только если клиент должен напрямую вызывать сервисы AWS.

| Нужно… | Использовать | Почему |
|--------|--------------|--------|
| Sign-up / sign-in, каталог пользователей, выдача JWT | **User pool** | Аутентифицирует пользователей, является OIDC IdP |
| Подписанный клиент напрямую вызывает S3/DynamoDB и т.д. с AWS credentials | **Identity pool** | Обменивает токен на временные AWS credentials через STS |
| И то, и другое | User pool → identity pool | Identity pool доверяет user pool как своему IdP |

Если приложение вызывает только свой backend/API, identity pool НЕ нужен — токен user pool отправляется в API.

## Use cases

1. **«Add sign-up and login to my React app»** — user pool + публичный app client (без секрета), hosted UI / managed login с authorization code grant + PKCE, клиентская библиотека Amplify.
2. **«Add Google / social login»** — регистрация social IdP в user pool, маппинг атрибутов, добавление провайдера в app client и hosted UI.
3. **«Only authenticated users should call my API»** — HTTP API → JWT authorizer; REST API → Cognito user pools authorizer.
4. **«Let the browser upload to S3 after login»** — user pool для sign-in, затем identity pool для scoped временных credentials.
5. **Machine-to-machine auth** — client credentials grant, resource servers, custom scopes.
6. **Группы user pool** — `cognito:groups`, `Precedence`, добавление пользователей в группы.
7. **Кастомизация claims, custom auth challenge, миграция пользователей, валидация sign-up** — Cognito Lambda triggers.
8. **Passkey / WebAuthn sign-in** — `USER_AUTH` flow, `AllowedFirstAuthFactors`, enrollment WebAuthn.
9. **Threat protection** — блок скомпрометированных credentials, adaptive auth (risk-based MFA), доставка логов в CloudWatch.
10. **Отладка** — redirect, token, MFA, CORS, social login (таблица в troubleshooting).

## Процедуры и шаги

### Critical Warnings (дословно, основное)

- **`update-user-pool-client` и `set-identity-pool-roles` — FULL REPLACE, а не частичное обновление.** Любое опущенное поле сбрасывается в default: вызов `update-user-pool-client` только с изменяемыми полями молча стирает `ExplicitAuthFlows`, валидность токенов, `EnableTokenRevocation`, ротацию refresh-токенов, read/write-атрибуты; `set-identity-pool-roles` аналогично заменяет всю структуру roles + `RoleMappings`. **Всегда read-modify-write:** сначала `describe-user-pool-client` (или `get-identity-pool-roles`), затем повторно отправить ВСЕ существующие поля плюс изменение. В агентном контексте стирание невидимо — вызов успешен, а ломается позже, когда пользователь натыкается на отсутствующий flow.
- **Не использовать implicit grant для новых приложений.** Implicit grant (`response_type=token`) — legacy, токены возвращаются во фрагменте URL. Использовать **authorization code grant с PKCE** (`response_type=code` + `code_challenge`) для SPA и mobile — публичные клиенты, без client secret.
- **Не хранить refresh-токены в localStorage для high-value приложений.** `localStorage` читается любым внедрённым скриптом (XSS). Amplify по умолчанию использует `localStorage`; переключиться на `cookieStorage`, держать короткое время жизни refresh-токена, включить **refresh token rotation** + **token revocation** на app client.
- **Кастомизация claims access-токена требует платного feature plan.** Pre token generation trigger кастомизирует **ID token** на entry-level плане (V1), а кастомизация **access token** (V2/V3) требует **платного feature plan** — проверить актуальный план в документации Cognito feature plans; не предполагать, что claims access-токена работают на entry-level плане.
- **App client secret + SPA = сломанная аутентификация.** Публичный клиент (браузер/mobile) должен быть **без client secret**. Если секрет задан, вызовы токенов падают без `SECRET_HASH`, который браузер защитить не может. Секрет — только для confidential (server-side) клиентов.
- **Не делать массовый `admin-confirm-sign-up` для UNCONFIRMED-пользователей.** Предпочитать `resend-confirmation-code`, чтобы каждый пользователь повторно верифицировался через `confirm-sign-up` и доказал владение email. `admin-confirm-sign-up` мгновенно переводит статус, но подтверждает аккаунт **без верификации email** — атрибут остаётся unverified, что опасно, когда email управляет сбросом пароля или связыванием аккаунтов. Оставлять его для доверенных/мигрированных аккаунтов.

### Навигация по процедурам

| Хочу… | Идти в… |
|-------|---------|
| Создать user pool, sign-up/sign-in, MFA, password policy, app clients | `user-pools.md` |
| Hosted UI / managed login, OAuth, social/SAML, callback URL, **custom domain (ACM в us-east-1)** | `managed-login-oauth.md` |
| ID/access/refresh токены, rotation, revocation, **завершение сессии (global sign-out vs revoke vs disable)** | `tokens-and-sessions.md` |
| Временные AWS credentials для клиента, guest-доступ, role mapping | `identity-pools.md` |
| Защитить API Gateway API токенами Cognito (**и enforce custom claims в backend**) | `api-authorization.md` |
| Cognito login перед ALB (`authenticate-cognito`) | `api-authorization.md` |
| Machine-to-machine (client credentials), resource servers, custom scopes | `managed-login-oauth.md` |
| Группы user pool (`cognito:groups`, `Precedence`) | `user-pools.md` |
| Кастомизация claims, custom auth challenge, миграция пользователей, валидация sign-up | `lambda-triggers.md` |
| **Passkey / WebAuthn** (`USER_AUTH`, `AllowedFirstAuthFactors`, enrollment) | `passkeys.md` |
| **Threat protection** — compromised-credentials block, adaptive auth, логи в CloudWatch | `threat-protection.md` |
| Что-то сломалось (redirect, token, MFA, CORS, social login) | `troubleshooting.md` |

### Ключевые процедурные детали

- **Создание user pool:** НЕ передавать `--mfa-configuration ON|OPTIONAL` в `create-user-pool` — на этапе создания это требует `--sms-configuration` (SmsConfiguration с SnsCallerArn), иначе `InvalidParameterException`. MFA включается после создания через `set-user-pool-mfa-config`. Сильный default из референса: пароль 12+ символов, все классы символов, обязательный TOTP MFA.
- **App clients:** публичный клиент (SPA/mobile) — БЕЗ секрета, token revocation + refresh rotation включены; при включённой ротации НЕ включать `ALLOW_REFRESH_TOKEN_AUTH` (несовместим с ротацией; refresh — через GetTokensFromRefreshToken). Confidential клиент (server-side) — С секретом; `--explicit-auth-flows` задавать явно, чтобы не подхватился default-набор с `ALLOW_REFRESH_TOKEN_AUTH`.
- **Identity pool:** `create-identity-pool` с `--no-allow-unauthenticated-identities` по умолчанию; trust policy authenticated-роли ДОЛЖНА быть привязана к пулу (`StringEquals: cognito-identity.amazonaws.com:aud = <identity-pool-id>`, `ForAnyValue:StringLike: cognito-identity.amazonaws.com:amr = authenticated`).
- **Authorizer по типу API:** HTTP API — JWT authorizer (issuer `https://cognito-idp.{region}.amazonaws.com/{userPoolId}`, audience = app client id); REST API — Cognito user pools authorizer. JWT authorizer НЕ enforce'ит custom claims — это делает backend.
- **Токены:** три JWT (ID, access, refresh); ротация refresh-токенов; завершение сессии — global sign-out vs revoke vs disable (разные API); hosted-UI session cookie — ОТДЕЛЬНА от токенов.

## Примеры

1. **Sign-up и login в React-приложении.** `aws cognito-idp create-user-pool --pool-name my-app-users --auto-verified-attributes email --username-attributes email --policies '{"PasswordPolicy":{"MinimumLength":12,"RequireUppercase":true,"RequireLowercase":true,"RequireNumbers":true,"RequireSymbols":true}}'`; затем `set-user-pool-mfa-config --mfa-configuration ON --software-token-mfa-configuration Enabled=true`; публичный app client без секрета + hosted UI / managed login с code + PKCE + Amplify client library.
2. **Google social login.** Секрет — из Secrets Manager во временный файл с ограниченными правами (`aws secretsmanager get-secret-value`), передача по file reference (никогда в командной строке), затем удаление файла; регистрация IdP, маппинг атрибутов, добавление провайдера в app client.
3. **Защита API Gateway.** HTTP API → JWT authorizer (`https://cognito-idp.{region}.amazonaws.com/{userPoolId}`, audience = app client id); REST API → Cognito user pools authorizer; валидация JWT по JWKS (`iss`, `aud`/`client_id`, `token_use`, `exp`) через `aws-jwt-verify`, а не hand-rolled проверкой.
4. **Загрузка в S3 из браузера после login.** `aws cognito-identity create-identity-pool --identity-pool-name my_app_identities --no-allow-unauthenticated-identities --cognito-identity-providers ProviderName=cognito-idp.<region>.amazonaws.com/<pool-id>,ClientId=<app-client-id>`; `set-identity-pool-roles --roles authenticated=<auth-role-arn>` (full replace — сначала `get-identity-pool-roles`).

## Hello-world

Явного раздела hello-world в исходнике нет. Ближайший минимальный first-run сценарий — пример 1: создать user pool с email sign-in, публичный app client без секрета, включить hosted UI / managed login и выполнить первый вход через authorization code + PKCE. Это и есть «первый логин» приложения на Cognito.

## Ограничения и guardrails

- Доверять документации AWS, а не памяти, когда важна точность (лимиты, квоты, точные формы API).
- `update-user-pool-client` / `set-identity-pool-roles` — full replace; всегда read-modify-write.
- Implicit grant — legacy, не использовать в новых приложениях.
- Refresh-токены — не в `localStorage` для high-value приложений; `cookieStorage` + короткое время жизни + rotation + revocation.
- Кастомизация access-токена — только на платном feature plan.
- Публичный клиент — без client secret.
- Массовый `admin-confirm-sign-up` для UNCONFIRMED — не делать; предпочитать `resend-confirmation-code`.
- Не покрывает: Amplify Gen2 backend, IAM/STS/Identity Center, маршруты/интеграции API Gateway и реализацию Lambda.
- Security considerations скилла: публичные клиенты — без секрета, code + PKCE, least-privilege scopes; MFA (TOTP/SMS), сильная парольная политика, threat protection; короткий access-токен, rotation + revocation, `cookieStorage`; identity pool — тесно scoped authenticated-роль, guest-доступ отключён без необходимости; валидация JWT по JWKS на каждом запросе; security headers (CSP, HSTS, X-Frame-Options/frame-ancestors, nosniff); логирование CloudTrail + CloudWatch alarms на failed/throttled auth; HTTPS/TLS только; KMS-шифрование логов, SNS-топиков MFA и upload-бакетов; в SMS/email — минимум PII.

## Ссылки на документацию AWS

- [Amazon Cognito Developer Guide](https://docs.aws.amazon.com/cognito/latest/developerguide/)
- [Cognito User Pools API](https://docs.aws.amazon.com/cognito-user-identity-pools/latest/APIReference/)
- [Cognito Identity API](https://docs.aws.amazon.com/cognitoidentity/latest/APIReference/)
- [Cognito quotas](https://docs.aws.amazon.com/cognito/latest/developerguide/limits.html)
- [Cognito feature plans](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-sign-in-feature-plans.html)
- [Amazon Cognito pricing](https://aws.amazon.com/cognito/pricing/)
- [aws cognito-idp CLI](https://docs.aws.amazon.com/cli/latest/reference/cognito-idp/), [aws cognito-identity CLI](https://docs.aws.amazon.com/cli/latest/reference/cognito-identity/)
- [Amazon Cognito security features (user pools)](https://docs.aws.amazon.com/cognito/latest/developerguide/managing-security.html)
- [Amazon Cognito security (top-level, incl. identity pools)](https://docs.aws.amazon.com/cognito/latest/developerguide/security.html)
- [IAM/STS best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [API Gateway: integrate with Cognito](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-integrate-with-cognito.html), [HTTP API JWT authorizer](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-jwt-authorizer.html)
- [Cognito user pool Lambda triggers](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-identity-pools-working-with-aws-lambda-triggers.html)
- [Token endpoint](https://docs.aws.amazon.com/cognito/latest/developerguide/token-endpoint.html), [Token revocation](https://docs.aws.amazon.com/cognito/latest/developerguide/token-revocation.html)
- [aws-jwt-verify (GitHub)](https://github.com/awslabs/aws-jwt-verify)

## Связи с другими скиллами

- **aws-iam** — IAM policy/role/trust-policy authoring, STS, IAM Identity Center console SSO — в aws-iam, а не сюда. Identity pool требует IAM-ролей; authoring ролей — в aws-iam, а условие привязки trust policy к пулу (`:aud`/`:amr`) — здесь.
- **aws-serverless** (вне группы 4) — маршруты/интеграции API Gateway и реализация Lambda-функций (включая тела Cognito Lambda triggers) — туда; здесь только authorizer и назначение триггеров.
- **aws-amplify** (вне группы 4) — Amplify Gen2 backend (`defineAuth`) — туда, а не сюда; здесь — Amplify client auth libraries.
- **signing-in-to-aws** — получение CLI-credentials для выполнения команд Cognito; аутентификация разработчика vs аутентификация конечных пользователей приложения — разные задачи.
- **aws-security** — threat protection Cognito и общий контур безопасности; детекция угроз на уровне аккаунта — в aws-security.

## Файлы скилла

- `SKILL.md` (127 строк) — user pool vs identity pool, critical warnings, навигация, common workflows, troubleshooting-таблица, security considerations.
- `.aws-skill-metadata` — метаданные версии (`{"version": "v1"}`).
- `references/user-pools.md` (168 строк) — создание user pool, app clients (публичный/конфиденциальный), MFA, sign-up/sign-in flows, custom attributes.
- `references/managed-login-oauth.md` (299 строк) — hosted UI / managed login v1/v2, домены и custom domain, OAuth на app client (read-modify-write), выбор flow, client credentials, code + PKCE, social/SAML federation, multi-tenant SAML, правила callback URL.
- `references/tokens-and-sessions.md` (206 строк) — три токена, rotation refresh-токенов, завершение сессии, revocation, хранение токенов во фронтенде, Amplify client library.
- `references/identity-pools.md` (110 строк) — создание и wiring identity pool, два credential flow, выбор ролей, trust policy с `:aud`/`:amr`, ошибки.
- `references/api-authorization.md` (110 строк) — защита API Gateway (HTTP JWT authorizer, REST Cognito authorizer), ALB `authenticate-cognito`, самостоятельная проверка токенов, defense in depth.
- `references/lambda-triggers.md` (160 строк) — каталог триггеров, миграция пользователей (lazy import), pre token generation и feature plan, custom auth challenge, уведомления.
- `references/passkeys.md` (122 строки) — passkeys FIDO2/WebAuthn как first-factor, feature-plan gate, два пути интеграции, `USER_AUTH` flow, enrollment.
- `references/threat-protection.md` (156 строк) — AdvancedSecurityMode, compromised credentials, adaptive auth, EventAction, доставка логов в CloudWatch.
- `references/troubleshooting.md` (63 строки) — частые сбои по симптомам: redirect/hosted UI, client secret/auth flow, токены/сессии, MFA/sign-up, federation, identity pools.
