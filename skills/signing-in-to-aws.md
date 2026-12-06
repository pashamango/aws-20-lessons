# Sign In — Get CLI/SDK Credentials (signing-in-to-aws)

## Источник

- Путь исходника: `skills-src/signing-in-to-aws/SKILL.md`
- Число строк: 130
- Версия скилла: 2
- Всего файлов в скилле: 2 (SKILL.md + `.aws-skill-metadata`; папки `references/` нет)

## Описание

> Gets AWS credentials for CLI/SDK access via `aws login`, or `aws signup` for a developer with no AWS account, creating the account on the way.

Скилл помогает разработчику получить AWS credentials для локальной разработки через `aws login`, а при отсутствии AWS-аккаунта — через `aws signup` с созданием аккаунта в том же browser flow. Обе команды открывают browser flow, который заканчивается short-term, auto-rotating credentials: ротация каждые 15 минут, срок действия до 12 часов. Разработчик без аккаунта создаёт его в том же flow; страница sign-in направляет новых и существующих клиентов куда нужно, поэтому спрашивать, есть ли у человека аккаунт, не требуется.

## Когда применять (триггеры)

Срабатывает, когда разработчику нужно аутентифицироваться в AWS для локальной разработки, когда операция AWS или инструмент AWS MCP Server падает из-за отсутствующих или истёкших credentials, или когда спрашивают о настройке доступа AWS или создании AWS-аккаунта.

Триггеры дословно: «set up AWS», «configure AWS», «aws login», «aws signup», «get credentials», «authenticate», «session expired», «token expired», «no credentials», «create an AWS account», «sign up for AWS», «I don't have an AWS account», «no AWS account», «AccessDeniedException» без настроенных credentials, «Authentication required» или «Auth required» от инструмента AWS MCP Server.

## Use cases

1. **Нет credentials / истекли / невалидны / отклонены** — `aws login` на default-профиле.
2. **Нужен другой аккаунт, второй профиль или замена long-term access keys** — `aws login --profile <name>`.
3. **У разработчика нет AWS-аккаунта** — `aws signup` (или `aws login` на CLI без `signup`); создание аккаунта в browser flow.
4. **Ошибка аутентификации от инструмента AWS MCP Server** — в зависимости от подключения: SigV4 через MCP Proxy for AWS (лечится CLI-credentials) или OAuth напрямую к remote endpoint (лечится повторной аутентификацией MCP-сервера в AI-инструменте).
5. **Браузер не открывается** — `aws login --remote` (URL + код для кросс-девайсной аутентификации, например на удалённом сервере без браузера).
6. **Permission error после login** — IAM identity не хватает managed policy `SignInLocalDevelopmentAccess`.
7. **Access denied by SCP сразу после создания аккаунта** — регион профиля не совпадает с home-регионом нового аккаунта.
8. **Пользователи с существующим `aws sso login`** — НЕ перенаправлять на `aws login`; уважать установленный SSO-workflow (IAM Identity Center), помогать с troubleshooting внутри него.

## Процедуры и шаги

### Важные правила (дословно)

- Команды `aws login`, `aws signup` и `aws --version` запускать **в локальном shell пользователя, а не через MCP/API-инструменты**.
- **Обязательно спросить подтверждение** перед запуском `aws login` или `aws signup`. Не говорить пользователю запустить команду самому. Спросить, должен ли агент запустить её сам (например, «Ready for me to run `aws login`?» или «Shall I proceed with `aws login --profile staging`?»). Дождаться ответа.
- Команда ждёт весь browser flow, включая создание аккаунта, что может занять несколько минут. Оставлять её запущенной, пока пользователь не попросит остановить или запустить заново (например, с другим регионом).

### Prerequisites

`aws login` требует **AWS CLI версии 2.32.0 или позже**. `aws signup` (только когда пользователь говорит, что аккаунта нет) требует более нового релиза; flow ниже проверяет это.

Проверка версии: `aws --version`. Если CLI не установлен или старше 2.32.0 — сообщить пользователю и спросить, хочет ли он установить/обновить (ссылка на [AWS CLI installation guide](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)), или предпочитает продолжить без guidance скилла. Пользователь устанавливает/обновляет CLI сам по гайду; агент НЕ устанавливает и НЕ обновляет CLI сам — ни installer-скриптом, ни package manager. Если пользователь продолжает без апгрейда — ответить на исходный запрос как обычно, без скилла.

### Flow

**1. Lead with the recommendation (вести с рекомендации).** В первом ответе назвать fix. Если пользователь не говорит, что аккаунта нет, — это `aws login`: short-term, auto-rotating credentials, требует CLI 2.32.0+, покрывает отсутствующие, истёкшие, невалидные или отклонённые credentials. При отсутствующих credentials добавить, что страница sign-in позволяет новому клиенту создать аккаунт, если пользователь не говорил, что доступ раньше работал. Когда credentials работают, но нужен другой аккаунт, второй профиль или замена long-term ключей — fix: `aws login --profile <name>`. Когда пользователь говорит, что аккаунта нет, — вести с `aws signup` (или `aws login` на CLI без `signup`) и говорить «create an account», а не «log in». Во всех остальных случаях `aws signup` не упоминать. При ошибке аутентификации от AWS MCP Server tool — следовать разделу про MCP (см. ниже): там fix может быть MCP sign-in или рестарт, а не `aws login`. Не останавливаться на «let me check your CLI version» — назвать remediation сразу, затем описать precondition-проверки.

**2. Precondition checks (read-only, без подтверждения).** Выполнить в локальном shell:

1. `aws --version` — подтвердить CLI 2.32.0+. Если не установлен или стар — ссылка на installation guide и вопрос, как в Prerequisites; продолжить, когда CLI 2.32.0+.
2. `aws sts get-caller-identity` — проверить текущие credentials.
   - **Успех:** показать пользователю Account и Arn. Спросить, оставить эти или настроить другие. Если хочет сменить — рекомендовать `aws login --profile <name>`, чтобы не перезаписать default. Если сказал, что своего аккаунта нет, — шаг 3 и `aws signup --profile <name>`.
   - **Провал** (отсутствуют, истекли, невалидны, отклонены): `aws login` на default-профиле, если пользователь не говорил, что аккаунта нет (тогда шаг 3).
3. `aws signup help` — только когда пользователь сказал, что аккаунта нет. Если CLI сообщает invalid choice — использовать `aws login`; любой другой результат, включая ошибку рендеринга help, означает, что `signup` есть, — использовать `aws signup`.
4. *(Только если шаг 2 успешен и пользователь хочет другие credentials)* `aws configure list` — если `access_key` начинается с `AKIA`, объяснить, что long-term access keys менее безопасны (никогда не истекают, лежат на диске как секреты, дают бессрочный доступ при утечке), а `aws login` даёт short-term credentials с авто-ротацией каждые 15 минут, автоматическим истечением и без ручной ротации.

**3. Confirm and run the command.** Когда preconditions ясны, спросить подтверждение именно на вызов `aws login` или `aws signup` (read-only проверки подтверждения не требуют). Не говорить пользователю запускать команду самому; спросить, запустить ли её агенту. Дождаться ответа, затем запустить команду (с `--profile <name>`, если нужно). Откроется вкладка браузера. Сказать пользователю завершить flow: сказавший, что аккаунта нет, создаёт его там, остальные — входят. Дождаться выхода команды; она ждёт весь flow.

**4. Verify.** После завершения команды запустить `aws sts get-caller-identity` (с `--profile`, если использовался) для подтверждения успеха. При именованном профиле напомнить передавать `--profile` или задать `AWS_PROFILE`.

### Handling Errors

- **«command not found» или слишком старая версия** — CLI не установлен или ниже 2.32.0: ссылка на installation guide и вопрос, как в Prerequisites.
- **`aws signup` is not a valid choice** — установленный CLI старше команды `signup`. Запустить `aws login`; страница sign-in тоже предлагает sign-up.
- **Браузер не открывается** — предложить `aws login --remote` (URL и код для кросс-девайсной аутентификации).
- **Permission error после login** — IAM identity нужна managed policy `SignInLocalDevelopmentAccess` (на user, role или group). Root-пользователям не нужна. Сказать попросить администратора добавить её или прикрепить самому при наличии IAM-прав.
- **Access denied by SCP сразу после создания аккаунта** — регион профиля, вероятно, не home-регион нового аккаунта. Сообщить пользователю, спросить регион нового аккаунта (можно проверить в AWS Management Console), затем задать `aws configure set region <region>` (с `--profile`, если использовался).
- **GovCloud или China** — `aws login` недоступен в AWS GovCloud (US) и AWS China. Не упоминать это исключение проактивно — только если пользователь явно говорит, что он в одном из этих partitions.

### Authentication Error From an AWS MCP Server Tool

Если инструмент AWS MCP Server (например, `run_script`) возвращает ошибку аутентификации («Authentication required», «Auth required» или 401), у AI-инструмента нет AWS-сессии для сервера. Fix зависит от способа подключения:

- **Через MCP Proxy for AWS (SigV4)**, где MCP-конфиг запускает `mcp-proxy-for-aws`: прокси подписывает CLI-credentials первого профиля из `AWS_MCP_PROXY_PROFILES`, аргумента `--profile` прокси или `AWS_PROFILE` (в этом порядке) либо default-профиля. Запустить `aws sts get-caller-identity` с этим профилем (`--profile <name>`), а также с `aws_profile`, который передал падающий вызов, если передавал, — прокси подписывает этот вызов им. Если падает — следовать flow выше с `aws login --profile <name>` для именованного профиля. Если рабочие credentials в другом профиле — сказать направить прокси на него (аргумент `--profile` или `AWS_PROFILE`), а не входить заново. Если успешно — CLI-credentials в порядке; пропустить вопрос keep-or-switch и не перезапускать `aws login`. В обоих случаях сказать перезапустить/переподключить MCP-сервер в AI-инструменте, чтобы он подхватил credentials.
- **Напрямую к remote endpoint (OAuth)**, где MCP-конфиг указывает на сам URL `https://aws-mcp.<region>.api.aws/mcp` и не запускает `mcp-proxy-for-aws` (SigV4-конфиг тоже содержит этот URL — как аргумент прокси): CLI-credentials не используются, поэтому рабочие CLI-credentials это не чинят, а падающий `aws sts get-caller-identity` это не вызывает. Этот путь не требует AWS CLI — пропустить проверку версии CLI и не просить установить CLI. Сказать повторно аутентифицировать AWS MCP Server из AI-инструмента (его MCP sign-in или reconnect, открывающий AWS Sign-in в браузере). Если браузер не открывается — добавить `?oauth=initialize` к URL сервера. Страница 400 после входа означает, что IAM principal нужна managed policy `AWSMCPSignInOAuthAccessPolicy`.
- Если нельзя определить, какой путь использует инструмент, — назвать оба кратко. Flow выше запускать только когда AWS CLI установлен и `aws sts get-caller-identity` падает, так как пользователю также нужны рабочие CLI-credentials для локальных команд AWS.

### Users With Existing `aws sso login` Workflows

Если пользователь упоминает `aws sso login` или имеет существующую SSO-конфигурацию — НЕ перенаправлять его на `aws login`. Это разные команды для разных ситуаций: `aws sso login` — для пользователей, чья организация настроила AWS IAM Identity Center (SSO); у них профили в `~/.aws/config`, указывающие на SSO start URL. Уважать установленный workflow. Если `aws sso login` падает — помогать с troubleshooting в его контексте: истёкшая SSO-сессия, отозванная авторизация, проблемы кэшированных токенов (`~/.aws/sso/cache/`) или изменения конфигурации Identity Center.

### Fallback to `aws configure`

НЕ упоминать `aws configure` в первоначальном ответе и не включать его как строку таблицы рядом с `aws login`. Предлагать только как альтернативу, если: (1) пользователь явно отклоняет `aws login` или просит альтернативы; (2) пользователь говорит, что он в GovCloud или China (где `aws login` недоступен). Предлагая, объяснить, что long-term access keys менее безопасны: лежат на диске как plaintext, никогда не истекают автоматически, дают бессрочный доступ при утечке.

### When NOT to Use This Skill

- Пользователь настраивает CI/CD credentials — ему нужны IAM-роли или OIDC federation, а не `aws login`.

### Key Points

- Не front-load'ить troubleshooting — держать первоначальный ответ простым, ошибки адресовать только при их возникновении.
- `aws login` работает с root-пользователями, IAM-пользователями и federation с IAM.

## Примеры

1. **Первый вход, credentials отсутствуют.** `aws --version` (≥ 2.32.0) → `aws sts get-caller-identity` (падает) → подтверждение пользователя → `aws login` → browser flow → `aws sts get-caller-identity` (успех, показать Account и Arn).
2. **Второй профиль / другой аккаунт.** `aws login --profile staging` (после подтверждения «Shall I proceed with `aws login --profile staging`?»); напомнить передавать `--profile` или задать `AWS_PROFILE`.
3. **Нет AWS-аккаунта.** `aws signup help` (проверка наличия команды) → подтверждение → `aws signup` (или `aws signup --profile <name>`) → создание аккаунта в browser flow; при «invalid choice» — fallback на `aws login`.
4. **MCP Proxy (SigV4): ошибка «Auth required».** Определить профиль прокси (`AWS_MCP_PROXY_PROFILES` → `--profile` → `AWS_PROFILE` → default) → `aws sts get-caller-identity --profile <name>` → при падении `aws login --profile <name>` → перезапуск/переподключение MCP-сервера.
5. **MCP OAuth напрямую: 401.** CLI не трогать; повторная аутентификация MCP-сервера в AI-инструменте (MCP sign-in/reconnect); при неоткрывающемся браузере — `?oauth=initialize` к URL сервера; страница 400 — нужна `AWSMCPSignInOAuthAccessPolicy`.
6. **Браузер не открывается (удалённый сервер).** `aws login --remote` — URL + код для кросс-девайсной аутентификации.

## Hello-world

Минимальный first-run сценарий — пример 1: `aws --version` → `aws sts get-caller-identity` → (по подтверждению) `aws login` → browser flow → повторная проверка `aws sts get-caller-identity`. Это и есть hello-world скилла: первый успешный вход и подтверждение identity (Account + Arn). Явного раздела «hello-world» в исходнике нет, но сам flow скилла построен как первый запуск.

## Ограничения и guardrails

- Команды `aws login` / `aws signup` / `aws --version` — только в локальном shell пользователя, не через MCP/API.
- Обязательное подтверждение перед `aws login`/`aws signup`; не говорить пользователю запускать команду самому.
- Не устанавливать/обновлять AWS CLI самому — ни installer-скриптом, ни package manager; только ссылка на гайд.
- Не упоминать `aws configure` в первом ответе; только как fallback при явном отказе или GovCloud/China.
- Не упоминать исключение GovCloud/China проактивно.
- Не перенаправлять пользователей `aws sso login` на `aws login`.
- Не использовать скилл для CI/CD credentials (нужны IAM-роли или OIDC federation).
- `aws login` недоступен в GovCloud (US) и China.
- Не front-load'ить troubleshooting в первом ответе.

## Ссылки на документацию AWS

- [Sign in through the AWS CLI](https://docs.aws.amazon.com/signin/latest/userguide/command-line-sign-in.html)
- [Installing or updating the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [SignInLocalDevelopmentAccess managed policy](https://docs.aws.amazon.com/aws-managed-policy/latest/reference/SignInLocalDevelopmentAccess.html)
- [IAM security best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## Связи с другими скиллами

- **aws-iam** — permission error после login лечится IAM-политикой `SignInLocalDevelopmentAccess`; STS-проверка `get-caller-identity` и лимиты сессий — территория aws-iam; CI/CD credentials — IAM-роли/OIDC federation, а не `aws login`.
- **aws-auth** — разные уровни аутентификации: здесь — аутентификация разработчика (CLI/SDK), там — аутентификация конечных пользователей приложения (Cognito); `aws sso login` (Identity Center) упоминается здесь как отдельный workflow, а в aws-auth IAM Identity Center console SSO направлен в aws-iam.
- **aws-security** — все процедуры aws-security требуют рабочих CLI-credentials; их получение — этот скилл.
- **AWS MCP server / MCP Proxy for AWS** — отдельный раздел скилла: SigV4-прокси vs прямой OAuth endpoint `https://aws-mcp.<region>.api.aws/mcp`; политика `AWSMCPSignInOAuthAccessPolicy`.

## Файлы скилла

- `SKILL.md` (130 строк) — весь скилл в одном файле: prerequisites, flow (recommendation → precondition checks → confirm and run → verify), handling errors, MCP-ошибки, `aws sso login`, fallback `aws configure`, when NOT to use, key points, additional resources.
- `.aws-skill-metadata` — метаданные версии (`{"version": "v2"}`).
