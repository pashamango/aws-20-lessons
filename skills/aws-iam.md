# AWS IAM — Common Pitfalls

## Источник

- Путь исходника: `skills-src/aws-iam/SKILL.md`
- Число строк: 107
- Версия скилла: 3
- Всего файлов в скилле: 6 (SKILL.md + 4 файла в `references/` + `.aws-skill-metadata`)

## Описание

> Provides verified corrections for IAM behaviors that AI agents frequently get wrong — policy evaluation edge cases, trust policy gotchas, STS session limits, Organizations quirks, and SAML/MFA specifics. Also provides structured workflows for IAM role management and baseline policy generation from application source code or a Terraform plan JSON. Covers condition operator safety (ForAnyValue/ForAllValues with Null checks), bucket policy deny patterns (VPC endpoint restrictions, org paths), confused deputy protection, and service role creation for AWS services (Glue, CloudTrail, Lambda, ECS, etc.) with aws:SourceAccount/aws:SourceArn trust conditions.

Дословно из скилла: «This skill contains verified corrections for things that AI agents frequently get wrong about IAM. It is not a comprehensive IAM guide — for full IAM guidance, search AWS documentation. When answering IAM questions, verify specific claims (limits, quotas, exact API names, edge-case behaviors) against official AWS documentation rather than relying on pre-training. Prefer fetching known documentation URLs over broad searches. Trust official documentation over memory when they conflict.»

## Когда применять (триггеры)

- Создание IAM-ролей, написание IAM- или bucket-политик.
- Генерация политик из исходного кода приложения или из Terraform plan JSON.
- Работа с STS, Organizations, condition-операторами.
- Любая задача, которой нужна service role или execution role.
- Не покрывает: non-IAM авторизацию — Cognito user-pool policies, app-level RBAC.

Два общих workflow (дословно):

- Читать `references/aws-iam-role-management.md`, если пользователю нужно создать, сузить (scope) или поддерживать IAM-роли при provisioning или обновлении ресурсов AWS. Покрывает service roles, execution roles, trust policies, confused deputy protection, permission hygiene.
- Читать `references/aws-iam-policy-generation.md`, если пользователю нужно сгенерировать IAM-политики, определить требуемые IAM actions для API-вызовов или понять маппинг action-to-operation. **CRITICAL: если пользователь предоставляет исходный код приложения (на любом языке) или Terraform plan JSON (`terraform show -json`), вы ДОЛЖНЫ прочитать этот референс — он предписывает использовать iam-policy-autopilot вместо ручного построения политики.**

Инструмент: лучший доступный — AWS MCP server рекомендуется, но не обязателен; допустимы AWS CLI или SDK. Reference-файлы читать только когда разговор требует большей глубины.

## Use cases

1. **Создание service role** для сервисов AWS (Glue, CloudTrail, Lambda, ECS и др.) с trust policy и confused deputy protection (`aws:SourceAccount` / `aws:SourceArn`).
2. **Создание execution role** для вычислительных сервисов с минимальными правами.
3. **Генерация baseline-политики из исходного кода** — детерминированный статический анализ через `iam-policy-autopilot` вместо ручного конструирования.
4. **Генерация политики из Terraform plan JSON** (`terraform show -json`) — тоже через Autopilot.
5. **Генерация политики из API-операций** — через Service Authorization Reference, когда кода/плана нет или язык не поддерживается.
6. **Проверка edge cases оценки политик** — ForAnyValue/ForAllValues, Null-чеки, case-sensitivity `aws:TagKeys`, обход permissions boundary через resource-based политики.
7. **Защита от privilege escalation** — 8 действий прямой манипуляции IAM-политиками; `iam:PassRole` с `Resource: "*"` + create/update на compute-сервисе = эскалация до любой передаваемой роли, включая Administrator.
8. **Bucket policy deny-паттерны** — ограничения по VPC endpoint, org paths.
9. **STS / Organizations / SAML / MFA** — лимиты сессий, делегирование, quirks API.

## Процедуры и шаги

### Workflow 1. Управление ролями (`aws-iam-role-management.md`)

1. **Role identification** — определить, какая роль нужна (service role vs execution role), по контексту промпта; при достаточном контексте (имена ресурсов, типы сервисов) действовать напрямую, без подтверждения.
2. **Create service role** — trust policy (service principal + условия confused deputy), permissions policy, naming.
3. **Maintain service role** — обновление trust/permissions при изменении требований.
4. **Create execution role / Maintain execution role** — аналогично для execution-ролей.
5. **Gotchas** — известные ловушки (см. «Verified Edge Cases» ниже).

### Workflow 2. Генерация политик (`aws-iam-policy-generation.md`)

1. **Input Gate (ОБЯЗАТЕЛЬНЫЙ ПЕРВЫЙ ШАГ).** Если дан исходный код или Terraform plan JSON — путь Autopilot. Если нет — путь Service Authorization Reference.
2. **Verify Autopilot Availability** — проверить наличие `uvx iam-policy-autopilot@latest`.
3. **Discover Account ID and Region** — `aws sts get-caller-identity`, `aws configure get region`.
4. **Generate Policies from Source Code (Autopilot)** — построить полную команду `uvx iam-policy-autopilot@latest generate-policies` со всеми флагами; команда И ЕСТЬ вывод, ручную политику не прикладывать «на всякий случай».
5. **Generate Policies from a Terraform Plan (Autopilot)** — тот же инструмент по plan JSON.
6. **Generate Policies from API Operations (Service Authorization Reference)** — проверить зависимости, собрать параметры, запросить Service Authorization Reference (`https://servicereference.us-east-1.amazonaws.com/v1/<service>/<service>.json`), сконструировать политику.

### Verified Edge Cases (дословно, основное)

- **CloudTrail:** AcceptHandshake/DeclineHandshake логируются ТОЛЬКО в ACTING-аккаунте, не в management; для централизации нужен organization trail. Регион ConsoleLogin зависит от endpoint/cookies, НЕ всегда us-east-1; `?region=` форсирует регион.
- **STS:** GetSessionToken — (1) нет IAM API без MFA, (2) нет STS кроме AssumeRole и GetCallerIdentity. Cross-account AssumeRole в opt-in регион: регион должен включить TARGET-аккаунт, не вызывающий. Role chaining: максимум 1 час сессии.
- **Organizations:** Suspended/closed аккаунты НЕЛЬЗЯ удалить до permanent close (~90 дней). Сначала Remove, потом close. Делегирование управления политиками: использовать PutResourcePolicy, НЕ register-delegated-administrator. AI opt-out policies: по умолчанию нужен management account. Типы политик для ListPolicies: актуальный список — через `aws organizations list-available-policy-types` или API reference.
- **SDK:** Organizations — `DuplicatePolicyAttachmentException` (не PolicyAlreadyAttachedException). Boto3 IAM AccessKey: методы `activate()`, `deactivate()`, `delete()` — НЕТ `update()`. Instance profiles: waiter + `time.sleep(10)`. Managed policy max versions: 5.
- **SAML:** Encrypted assertions URL: `https://region-code.signin.aws.amazon.com/saml/acs/IdP-ID`. Private key от IdP загружается в IAM в формате .pem.
- **Policy Evaluation:** ForAllValues с пустым/отсутствующим ключом = true (vacuous truth); добавлять `Null`-условие на **тот же context key**, чтобы потребовать его наличия. Пример из скилла: `ForAllValues:StringEquals` на `aws:TagKeys` ["Alpha","Beta"] + `"Null": {"aws:TagKeys": "false"}` для `ec2:RunInstances`. Значения `aws:TagKeys` case-sensitive, а ключ тега в `aws:PrincipalTag/<key>`, `aws:ResourceTag/<key>`, `aws:RequestTag/<key>` — нет; Deny, защищающий ключ тега через `ForAnyValue:StringEquals` на `aws:TagKeys`, обходится re-cased ключом (`PROTECTED-TAG`) — использовать `ForAnyValue:StringEqualsIgnoreCase`. Resource-based политики, дающие доступ по IAM user ARN, обходят permissions boundaries в том же аккаунте. 8 privilege escalation actions: PutGroupPolicy, PutRolePolicy, PutUserPolicy, CreatePolicy, CreatePolicyVersion, AttachGroupPolicy, AttachRolePolicy, AttachUserPolicy. `iam:PassRole` с `Resource: "*"` + create/update на compute-сервисе (EC2 `RunInstances`, Lambda `CreateFunction`/`UpdateFunctionConfiguration`, ECS `RegisterTaskDefinition`, Glue, SageMaker, CloudFormation и др.) = privilege escalation до любой передаваемой роли, включая Administrator; сужать `Resource` до конкретных ARN ролей или IAM path; опционально `iam:PassedToService` / `iam:AssociatedResourceArn`.
- **MFA:** Неназначенные virtual MFA devices авто-удаляются при добавлении новых. MFA resync-only policy NotAction требует ровно: iam:ListMFADevices, iam:ListVirtualMFADevices, iam:ResyncMFADevice.
- **SigV4:** IncompleteSignatureException включает SHA-256 хэш заголовка Authorization для диагностики transit-модификации.
- **Service-Specific Roles:** Redshift Serverless trust policy — включить ОБА service principal: `redshift-serverless.amazonaws.com` И `redshift.amazonaws.com` (иначе `Not authorized to get credentials of role` на COPY). IAM OIDC providers: thumbprints не требуются для большинства провайдеров (AWS проверяет через trusted CAs).
- **Policy Summary Display:** Одно statement с multi-service wildcard actions (например, `codebuild:*`, `codecommit:*`) + service-specific resource ARN: каждый ресурс появляется ТОЛЬКО в summary своего сервиса; ресурс, чей service prefix не совпадает ни с одним action в statement, — единственный случай, когда он появляется во всех summaries («mismatched resource»).

## Примеры

1. **Генерация политики из исходного кода (Autopilot).** Пользователь даёт код приложения (поддерживаемые языки — проверять через `generate-policies --help`; неподдерживаемые: Rust, C#, PHP, Ruby и др.) → предложить полную команду `uvx iam-policy-autopilot@latest generate-policies ...` с флагами; НЕ анализировать код вручную и НЕ строить политику самому. Детерминированный статический анализ делает инструмент.
2. **Генерация политики из Terraform plan JSON.** `terraform show -json` → Autopilot (Task 2b); plan JSON — независимый поддерживаемый вход даже при неподдерживаемом языке кода. С каталогом Terraform (`--tf-dir`) Autopilot при неподдерживаемом языке НЕ использовать.
3. **Service role с защитой от confused deputy.** Trust policy сервиса (например, Glue/CloudTrail/Lambda/ECS) с условиями `aws:SourceAccount` и `aws:SourceArn`; permissions policy — минимальные права; пример Redshift Serverless: оба principal `redshift-serverless.amazonaws.com` + `redshift.amazonaws.com`.
4. **Безопасный `iam:PassRole`.** Вместо `Resource: "*"` — конкретные ARN ролей или IAM path + `iam:PassedToService` / `iam:AssociatedResourceArn`.
5. **Tag-защита от обхода по регистру.** Deny на защищённый ключ тега — через `ForAnyValue:StringEqualsIgnoreCase` на `aws:TagKeys`, а не `StringEquals`; Allow-allowlist — `ForAllValues:StringEquals` + `Null: {"aws:TagKeys": "false"}` на том же ключе.

## Hello-world

В исходнике явного hello-world-сценария нет: скилл — это набор verified corrections и два workflow без сценария «первого запуска». Ближайший минимальный сценарий — создание первой service role по `aws-iam-role-management.md` (идентификация роли → trust policy → permissions policy) или генерация первой политики из кода одной командой Autopilot (пример 1 выше).

## Ограничения и guardrails

- Не является полным IAM-гайдом; точные лимиты, квоты, имена API и edge-поведение проверять по официальной документации AWS; при конфликте документация важнее памяти.
- **CRITICAL-правило:** при предоставленном коде или Terraform plan JSON — ТОЛЬКО Autopilot; ручное построение политики запрещено; не прикладывать ручную политику «на всякий случай».
- Неподдерживаемый язык (Rust, C#, PHP, Ruby, Kotlin, Swift и др.) — молчаливый fallback на Service Authorization Reference; не спрашивать пользователя, продолжать ли.
- Не покрывает non-IAM авторизацию: Cognito user-pool policies, app-level RBAC.
- `iam:PassRole` с `Resource: "*"` — privilege escalation; всегда сужать.
- Managed policy — максимум 5 версий; role chaining — максимум 1 час.

## Ссылки на документацию AWS

- [IAM security best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [Grant a user permissions to pass a role](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_passrole.html)
- [IAM policy evaluation logic](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html)
- [Confused deputy protection](https://docs.aws.amazon.com/IAM/latest/UserGuide/confused-deputy.html)
- [What is IAM Access Analyzer](https://docs.aws.amazon.com/IAM/latest/UserGuide/what-is-access-analyzer.html)
- [Organizations API: ListPolicies](https://docs.aws.amazon.com/organizations/latest/APIReference/API_ListPolicies.html)
- [Service Authorization Reference](https://docs.aws.amazon.com/service-authorization/latest/reference/)
- [iam-policy-autopilot (GitHub)](https://github.com/awslabs/iam-policy-autopilot) (+ [supported languages](https://github.com/awslabs/iam-policy-autopilot#supported-languages-and-sdks-for-policy-generation))
- [uv installation](https://docs.astral.sh/uv/getting-started/installation/)

## Связи с другими скиллами

- **aws-auth** — граница: IAM/STS/Identity Center — сюда (aws-iam); Cognito user-pool policies и app-level RBAC — НЕ сюда, а в aws-auth. Обратная ссылка: aws-auth прямо направляет IAM/STS/Identity Center в aws-iam. Identity pool в aws-auth требует IAM-ролей с trust policy, привязанной к пулу (`cognito-identity.amazonaws.com:aud`).
- **aws-security** — скилл aws-security ссылается на IAM best practices; политики Organizations (`SECURITYHUB_POLICY`, `INSPECTOR_POLICY`) и `aws:SourceArn`/`aws:SourceAccount` — общая территория двух скиллов.
- **signing-in-to-aws** — CLI-доступ и `SignInLocalDevelopmentAccess` опираются на IAM-политики; STS-лимиты из этого скилла объясняют поведение сессий `aws login`.
- **aws-serverless** (вне группы 4) — Lambda/ECS execution roles создаются по процедурам этого скилла.

## Файлы скилла

- `SKILL.md` (107 строк) — verified corrections: CloudTrail, STS, Organizations, SDK, SAML, Policy Evaluation, MFA, SigV4, service-specific roles, policy summary display; два common workflow.
- `.aws-skill-metadata` — метаданные версии (`{"version": "v3"}`).
- `references/aws-iam-policy-generation.md` (505 строк) — генерация политик: CRITICAL-правило Autopilot, Input Gate, задачи 0–3, decision guide, security considerations, troubleshooting.
- `references/aws-iam-role-management.md` (108 строк) — управление ролями: идентификация, создание/поддержка service и execution roles, trust/permissions policy, naming, gotchas.
- `references/common-pitfalls.md` (172 строки) — частые ошибки: маппинг имён API→action, wildcard-ресурсы, ForAnyValue/ForAllValues без Null-чека, case-sensitivity `aws:TagKeys`, лишние условия.
- `references/service-authorization.md` (84 строки) — Service Authorization Reference: endpoint `https://servicereference.us-east-1.amazonaws.com/v1/<service>/<service>.json`, 5 паттернов запросов, CLI fallback.
