# Занятие 17 — Швейцар: узнавай каждого пользователя в лицо

**Уровень 17. Цена: $0.00. Время: 6 минут.
Награда: живой швейцар — user pool с зарегистрированным пользователем и тремя токенами.**

**Исполнитель — прямой CLI** (Codex недоступен: модель недоступна для
ChatGPT-аккаунта; agy — см. [дисклеймер плана](../../aws-study-plan-20-lessons.md)).

## Зачем

У сервиса появляются пользователи — и им нужен вход. Писать свою
систему паролей — значит хранить чужие секреты и отвечать за их
утечку. Cognito делает это за тебя: хранит пользователей, проверяет
пароли и выдаёт JWT — три токена, по которым твой API узнает,
кто стучится.

Метафора простая: user pool — это швейцар у дверей твоего дома.
Он не строит дом и не готовит ужин. Он знает всех жильцов в лицо,
проверяет пароль и выдаёт пропуск — а дальше дверь открывает уже
твой сервис.

## Загадка

Что весит ноль, живёт ровно час, а без него тебя не пускают даже
в собственный дом? Ответ — в разделе «Проверка»: ты увидишь его
своими глазами, когда токен вернётся с тремя ключами и сроком
годности.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и
  команды в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Предыдущих занятий по ресурсам не требуется; пройдены занятия 04
  (бюджет) и 05 (CLI/профиль).
- Пароль тестового пользователя — примерный:
  `Cognito-Read-2026!` (18 символов, верхний + нижний регистр,
  цифры, символы — удовлетворяет политике пула: мин. 8 символов,
  все четыре класса). Используй его дословно в своём собственном
  аккаунте или бери свой. Это тестовый пароль, публикуется
  намеренно; паролем живого тестового пользователя из исходного
  прогона он НЕ является — тот только в локальном защищённом
  хранилище исполнителя, вне репо. Временные файлы с паролем
  и токенами (`/tmp/cognito17.pw`, `/tmp/cognito17.tokens.json`)
  удалены после использования.

## Шаги

**1.** Создай user pool:

```bash
aws cognito-idp create-user-pool --pool-name lesson17-users --profile hack-temple --region us-east-2
```

В прогоне: Id **`us-east-2_uN9MTfh2C`**, ARN
`arn:aws:cognito-idp:us-east-2:719388800987:userpool/us-east-2_uN9MTfh2C`,
тир `ESSENTIALS`, создан 2026-12-06T06:46:31-08:00. Политика
паролей по умолчанию: мин. 8 символов, верхний + нижний регистр,
цифры, символы; временный пароль живёт 7 дней. MFA — OFF.

**2.** Создай user pool client:

```bash
aws cognito-idp create-user-pool-client --user-pool-id us-east-2_uN9MTfh2C --client-name lesson17-client --explicit-auth-flows ADMIN_NO_SRP_AUTH --profile hack-temple --region us-east-2
```

В прогоне client Id — `5uu3sd4nvmlaso7nsldibd8o6h`, explicit auth
flow `ADMIN_NO_SRP_AUTH` (только он; SRP и прочие потоки
не включались). ID пула и client id — из нашего прогона;
у читателя будут свои.

**3.** Зарегистрируй тестового пользователя и сразу задай ему
постоянный пароль. Временный пароль не используется и не нужен:

```bash
aws cognito-idp admin-create-user --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com --user-attributes Name=email,Value=test-user@example.com --message-action SUPPRESS --profile hack-temple --region us-east-2
aws cognito-idp admin-set-user-password --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com --password 'Cognito-Read-2026!' --permanent --profile hack-temple --region us-east-2
aws cognito-idp admin-get-user --user-pool-id us-east-2_uN9MTfh2C --username test-user@example.com
```

`--message-action SUPPRESS` — письмо не слалось. Адрес
`test-user@example.com` — выдуманный, не PII.

**4.** Войди. Блок входа отделён намеренно: пароль здесь обязан
совпадать с заданным шагом выше (`Cognito-Read-2026!` — пример;
если задавал свой, подставь свой):

```bash
aws cognito-idp admin-initiate-auth --user-pool-id us-east-2_uN9MTfh2C --client-id 5uu3sd4nvmlaso7nsldibd8o6h --auth-flow ADMIN_NO_SRP_AUTH --auth-parameters USERNAME=test-user@example.com,PASSWORD='Cognito-Read-2026!'
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

- `admin-get-user` → `Username test-user@example.com`,
  `UserStatus CONFIRMED`, `Enabled true`; `list-users` → CONFIRMED.
- `admin-initiate-auth` → все три токена: IdToken, AccessToken,
  RefreshToken (длина refresh — 1824 символа), `ExpiresIn: 3600`,
  `TokenType: Bearer`. IdToken: `token_use: id`,
  `aud` = client id, `iss` =
  `https://cognito-idp.us-east-2.amazonaws.com/us-east-2_uN9MTfh2C`,
  `cognito:username` = `test-user@example.com`,
  `sub` = `718bd520-b0f1-7034-f354-907447290707`,
  `email` = `test-user@example.com`, `acr` = `urn:cognito:loa:1`,
  `amr` = `["pwd"]`; `exp` ровно `iat` + 3600
  (06:47:02 PT → 07:47:02 PT). AccessToken: тот же `iss`,
  `token_use` = `access`, `client_id` = client id,
  `username` = `test-user@example.com`, тот же `sub`,
  `scope` = `aws.cognito.signin.user.admin`. Payload JWT
  декодирован (только содержимое, без проверки подписи).
- Отрицательный контроль — вход с неверным паролем → дословно:
  `An error occurred (NotAuthorizedException) when calling the
  AdminInitiateAuth operation: Incorrect username or password.`
- Бюджет: ActualSpend **$0.0** (1 MAU из 50 000 бесплатных).
  Оговорка: Cost Explorer `get-cost-and-usage` за 01–07.12.2026
  вернул `DataUnavailableException` (данные ещё не подгружены) —
  подтверждение только по бюджету, как и в прошлых занятиях.

Ответ на загадку: токен. Он ничего не весит, живёт ровно час —
`ExpiresIn: 3600` — а без него швейцар тебя не узнает, даже если
ты хозяин дома.

## Награда

Живой артефакт: user pool `lesson17-users`
(`us-east-2_uN9MTfh2C`) ОСТАВЛЕН жить, в нём один пользователь
CONFIRMED. Скилл по теме ЕСТЬ — `aws-auth` в каталоге Agent
Toolkit («AWS Auth (Amazon Cognito)», плюс references:
`user-pools.md`, `tokens-and-sessions.md`, `managed-login-oauth.md`,
`identity-pools.md`, `lambda-triggers.md`, `passkeys.md`,
`threat-protection.md`, `api-authorization.md`,
`troubleshooting.md`). Работа выполнена прямым CLI, скилл
не вызывался — только сверены его наличие и оглавление.
Для занятий 18–20 и капстоуна этот скилл — готовый справочник
по auth. Идея продукта в бэклог: «личные кабинеты для ваших
сервисов» — регистрация и вход через Cognito вместо своей
системы паролей; дальше — hosted UI, вход через Google, MFA
и связка с API Gateway (JWT-авторизатор, занятие 7)
и DynamoDB (профиль пользователя, занятие 8).

## Приз за уникальную ошибку: «Неверный пароль»

Вход с неверным паролем — и система отвечает дословно:
`An error occurred (NotAuthorizedException) when calling the
AdminInitiateAuth operation: Incorrect username or password.`
Никаких подсказок, какой именно символ не тот, никакого
«попробуйте ещё раз, может, опечатка». Швейцар не объясняет,
почему не пускает, — он просто не пускает. Сохрани отказ
дословно. Это приз: доказательство, что проверка пароля
работает, а не притворяется.

## Side comment

Наставник на полях: в этом занятии ты впервые встретил скилл,
который не врёт про свою тему, — `aws-auth` покрывает ровно
то, что ты проделал: пулы, токены, hosted UI, MFA, триггеры,
соцсети. В занятиях 8–11, 13, 15, 16 подходящего скилла не было
вовсе. Запомни разницу: когда скилл есть — сверяйся с ним,
когда его нет — иди прямым CLI и фиксируй пробел как долг.

## Что дальше

Переходи к занятию 18. Швейцар на посту — теперь опиши весь
дом одной страницей чертежа, чтобы его можно было построить
заново одной командой.
