# Занятие 17. Cognito: вход пользователей

Дата: 06.12.2026 06:46–06:52 PT (06.12.2026 14:46–14:52 UTC).
Аккаунт: 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Предыдущих занятий по ресурсам не требуется; пройдены занятия 04
  (бюджет) и 05 (CLI/профиль).
- Пароль тестового пользователя — примерный, детерминированный:
  `Cognito-Read-2026!` (18 символов, верхний + нижний регистр,
  цифры, символы — удовлетворяет политике пула: мин. 8 символов,
  все четыре класса). Читатель использует его дословно в своём
  собственном аккаунте или берёт свой. Это тестовый пароль,
  публикуется намеренно; паролем живого тестового пользователя
  из исходного прогона он НЕ является (тот — только в локальном
  защищённом хранилище исполнителя, вне репо, см. «Безопасность»).

## Что изучали

User pools, регистрация, вход, токены, соцсети. Кабинет пользователя
без своей системы паролей: Cognito хранит пользователей, проверяет
пароли и выдаёт JWT (IdToken / AccessToken / RefreshToken).

## Что сделано

1. **User pool создан.** `lesson17-users`, Id **`us-east-2_uN9MTfh2C`**,
   ARN `arn:aws:cognito-idp:us-east-2:719388800987:userpool/us-east-2_uN9MTfh2C`,
   тир `ESSENTIALS`, создан 2026-12-06T06:46:31-08:00.
   Политика паролей по умолчанию: мин. 8 символов, верхний + нижний
   регистр, цифры, символы; временный пароль живёт 7 дней. MFA — OFF.
2. **User pool client создан.** `lesson17-client`,
   Id `5uu3sd4nvmlaso7nsldibd8o6h`, explicit auth flow
   `ADMIN_NO_SRP_AUTH` (только он; SRP и прочие потоки не включались).
3. **Тестовый пользователь зарегистрирован и вошёл.**
   `test-user@example.com` (выдуманный адрес, не PII).
   `admin-create-user` с `--message-action SUPPRESS` (письмо не слалось),
   затем сразу `admin-set-user-password --permanent` — временный пароль
   не использовался и не нужен. Статус после установки: `CONFIRMED`,
   `Enabled: true` (проверено `admin-get-user` и `list-users`).
4. **Вход — по факту.** `admin-initiate-auth` (`ADMIN_NO_SRP_AUTH`)
   вернул все три токена: IdToken, AccessToken, RefreshToken
   (длина refresh — 1824 символа), `ExpiresIn: 3600`, `TokenType: Bearer`.
   Payload JWT декодирован (только содержимое, без проверки подписи):
   - IdToken: `iss` = `https://cognito-idp.us-east-2.amazonaws.com/us-east-2_uN9MTfh2C`,
     `token_use` = `id`, `aud` = `5uu3sd4nvmlaso7nsldibd8o6h`,
     `sub` = `718bd520-b0f1-7034-f354-907447290707`,
     `cognito:username` = `test-user@example.com`,
     `email` = `test-user@example.com`, `acr` = `urn:cognito:loa:1`,
     `amr` = `["pwd"]`, `iat` = `1796568422` (06:47:02 PT),
     `exp` = `1796572022` (07:47:02 PT, ровно iat + 3600).
   - AccessToken: тот же `iss`, `token_use` = `access`,
     `client_id` = `5uu3sd4nvmlaso7nsldibd8o6h`,
     `username` = `test-user@example.com`, тот же `sub`,
     `scope` = `aws.cognito.signin.user.admin`,
     `iat`/`exp` — те же, что у IdToken.
5. **Отрицательный контроль — по факту.** Вход с неверным паролем
 → дословно:
   `An error occurred (NotAuthorizedException) when calling the
   AdminInitiateAuth operation: Incorrect username or password.`
6. **Сравнение со скиллом Agent Toolkit — письменно.**
   В отличие от занятий 8–11, 13, 15, 16, где подходящего скилла
   не было, здесь скилл ЕСТЬ: `aws-auth` в каталоге Agent Toolkit
   (каталог скиллов агента, `aws-auth/`): `SKILL.md` —
   «AWS Auth (Amazon Cognito)», плюс references: `user-pools.md`,
   `tokens-and-sessions.md`, `managed-login-oauth.md`,
   `identity-pools.md`, `lambda-triggers.md`, `passkeys.md`,
   `threat-protection.md`, `api-authorization.md`,
   `troubleshooting.md`. Покрытие совпадает с проделанным:
   user pools, токены (ID/access/refresh, ротация, отзыв),
   hosted UI / managed login, MFA, триггеры, соцсети.
   Работа выполнена прямым CLI, скилл не вызывался — только сверено
   его наличие и оглавление. Вывод: пробела нет; для занятий 18–20
   и капстоуна этот скилл — готовый справочник по auth.
7. **Pool ОСТАВЛЕН жить** (по плану занятия). Пользователь один,
   математика цены: 1 MAU из 50 000 бесплатных — $0.

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
Пароль тестового пользователя — примерный, литеральный:
`Cognito-Read-2026!` (18 символов, верхний + нижний регистр,
цифры, символы — по политике пула). Пример, используйте его
дословно или свой. Внимание: это пример для аккаунта читателя,
а не пароль из исходного прогона (тот не раскрывается).
ID пула (`us-east-2_uN9MTfh2C`) и client id — из нашего прогона;
у читателя будут свои.

```bash
aws cognito-idp create-user-pool --pool-name lesson17-users --profile hack-temple --region us-east-2
aws cognito-idp create-user-pool-client --user-pool-id us-east-2_uN9MTfh2C --client-name lesson17-client --explicit-auth-flows ADMIN_NO_SRP_AUTH --profile hack-temple --region us-east-2
aws cognito-idp admin-create-user --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com --user-attributes Name=email,Value=test-user@example.com --message-action SUPPRESS --profile hack-temple --region us-east-2
aws cognito-idp admin-set-user-password --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com --password 'Cognito-Read-2026!' --permanent --profile hack-temple --region us-east-2
aws cognito-idp admin-get-user --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com
```

Вход — отдельным блоком: пароль здесь — тот же, что задан командой
выше (`Cognito-Read-2026!` — пример; если задавали свой, подставьте
свой). Блок разнесён при редактуре, чтобы копирование не ломало вход:
пароль входа обязан совпадать с заданным выше. Сам пример пароля
не менялся.

```bash
aws cognito-idp admin-initiate-auth --user-pool-id us-east-2_uN9MTfh2C --client-id 5uu3sd4nvmlaso7nsldibd8o6h --auth-flow ADMIN_NO_SRP_AUTH --auth-parameters USERNAME=test-user@example.com,PASSWORD='Cognito-Read-2026!'
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `admin-get-user` → `Username test-user@example.com`,
  `UserStatus CONFIRMED`, `Enabled true`; `list-users` → CONFIRMED.
- `admin-initiate-auth` → все три токена: IdToken, AccessToken,
  RefreshToken (длина refresh — 1824 символа), `ExpiresIn: 3600`,
  `TokenType: Bearer`. IdToken: `token_use: id`,
  `aud` = client id, `iss` =
  `https://cognito-idp.us-east-2.amazonaws.com/us-east-2_uN9MTfh2C`,
  `cognito:username` = `test-user@example.com`; `exp` ровно
  `iat` + 3600 (06:47:02 PT → 07:47:02 PT).
- Отрицательный контроль — вход с неверным паролем → дословно:
  `An error occurred (NotAuthorizedException) when calling the
  AdminInitiateAuth operation: Incorrect username or password.`
- Бюджет: ActualSpend **$0.0** (1 MAU из 50 000 бесплатных).

## Что не делали

- Hosted UI / managed login (страница входа Cognito) — не поднималась.
- Соцсети (Google/Facebook/Apple как IdP) — не подключались.
- MFA, Lambda-триггеры, identity pools — не настраивались.
- Проверка подписи JWT по JWKS — только декодирование payload.

## Траты

ActualSpend **$0.00** — бюджет `zero-spend-alarm` (лимит $0.01/мес,
регион us-east-1), проверен 06.12.2026 ~06:50 PT.
Оговорка: Cost Explorer `get-cost-and-usage` за 01–07.12.2026 вернул
`DataUnavailableException` (данные ещё не подгружены) — подтверждение
только по бюджету, как и в прошлых занятиях.

## Живые hello-world прошлых занятий — перепроверены 06.12.2026 ~06:50 PT

Поимённо, всё на месте, лишнего в аккаунте нет:
- Занятие 2: бакет `hack-temple-lesson2-s3-20261205`, S3-website — HTTP 200.
- Занятие 6: Lambda `lesson6-hello`.
- Занятие 7: Lambda `lesson7-hello`, API `lesson7-api` (`pwjyhl76p0`).
- Занятие 8: Lambda `lesson8-leads`, таблица DynamoDB `lesson8-leads`.
- Занятие 9: Lambda `lesson9-processor`, очереди `lesson9-queue`
  и `lesson9-queue-dlq`.
- Занятие 10: Lambda `lesson10-triage` / `lesson10-score` /
  `lesson10-respond`, state machine `lesson10-pipeline`.
- Занятие 11: Glue-база `lesson11`, Athena workgroup `primary`.
- Занятие 13: постоянных ресурсов нет (Polly/Transcribe — вызовы
  по требованию), перепроверять нечего.
- Занятие 14: постоянных ресурсов нет (Rekognition/Textract — вызовы
  по требованию), перепроверять нечего.
- Занятие 15: SES-identity верифицированного адреса, SNS-топик
  `lesson15-alerts`.
- Занятие 16: distribution `ECTGZWAXOFSA8` (`Deployed`),
  `dmi05oyu9ntuc.cloudfront.net` — HTTP 200.

## Идея продукта

Личные кабинеты для ваших сервисов: регистрация и вход через
Cognito user pool вместо своей системы паролей; дальше — hosted UI,
вход через Google, MFA, и связка с API Gateway (JWT-авторизатор,
занятие 7) и DynamoDB (профиль пользователя, занятие 8).
В бэклог идей: «личные кабинеты для ваших сервисов».

## Безопасность

- Значение постоянного пароля тестового пользователя исходного
  прогона — ТОЛЬКО в локальном защищённом хранилище вне репозитория
  (пометка «никогда не коммитить», chmod 600). Ни в git, ни в этом
  отчёте его нет. Пароль `Cognito-Read-2026!`, приведённый в
  «Ключевых командах» выше, — примерный, для аккаунта читателя;
  паролем живого пользователя из исходного прогона он не является.
- Временные файлы с паролем и токенами на локальной машине (`/tmp/cognito17.pw`,
  `/tmp/cognito17.tokens.json`) удалены после использования.
- PII нет: пользователь синтетический, адрес выдуман.
