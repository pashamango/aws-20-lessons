# AWS Security

## Источник

- Путь исходника: `skills-src/aws-security/SKILL.md`
- Число строк: 115
- Версия скилла: 1
- Всего файлов в скилле: 25 (SKILL.md + 23 файла в `references/` + `.aws-skill-metadata`)

## Описание

> Covers AWS security services and workflows — Security Hub V2 (OCSF) findings, connectors, aggregators, automation rules, and security posture summaries; Security Hub CSPM (V1/ASFF) controls and compliance standards; GuardDuty threat findings; Inspector vulnerability findings; Macie sensitive data findings; Detective investigation; and Security Lake configuration and data aggregation.

Скилл покрывает сервисы безопасности AWS и рабочие процессы по ним: находки Security Hub V2 (OCSF), коннекторы, агрегаторы, правила автоматизации и сводки posture; контроли и стандарты соответствия Security Hub CSPM (V1/ASFF); находки угроз GuardDuty; находки уязвимостей Inspector; находки чувствительных данных Macie; расследования Detective; конфигурация и агрегация данных Security Lake.

Дословно из скилла: «AWS Security services provide threat detection (GuardDuty), vulnerability management (Inspector), unified security dashboard and exposure analysis (Security Hub), compliance posture management (Security Hub CSPM), sensitive data discovery (Macie), investigation (Detective), and centralized log storage (Security Lake). Each service has dedicated reference procedures for configuration review and findings/investigation summarization.»

Скилл работает как с AWS MCP server, так и без него; при наличии MCP server рекомендуется для sandboxed execution и audit logging. Процедуры используют стандартный синтаксис AWS CLI (`aws <service> <command>`).

## Когда применять (триггеры)

Применяется, когда вопросы касаются security posture, Exposure-находок, failed controls CSPM, threat-находок, vulnerability-находок, sensitive data-находок, automation rules или кросс-сервисной конфигурации безопасности в средах AWS.

Ключевая директива скилла (дословно): «**STOP — Do not answer from general knowledge.** Before responding to any security service question, match the user's request against the sub-skill registry below and follow its procedure. If the procedure says to load a reference file, you MUST read it before providing operational guidance. Never skip the routing step.»

Реестр под-скиллов (15 штук) — маршрутизация по смыслу, а не по точной формулировке:

| ID | Когда маршрутизировать |
|----|------------------------|
| `guardduty-configuration` | «is GuardDuty configured», «check detector», «GuardDuty features enabled», «runtime monitoring setup» — проверка полноты развёртывания GuardDuty |
| `guardduty-findings` | «summarize GuardDuty findings», «what threats», «GuardDuty severity breakdown», «attack sequences» — снимок posture по находкам |
| `inspector-configuration` | «is Inspector scanning», «Inspector enabled», «scan types», «coverage gaps» — проверка развёртывания Inspector |
| `inspector-findings` | «vulnerabilities found», «Inspector findings», «CVE summary», «vulnerability posture» — обзор уязвимостей |
| `security-hub-configuration` | «Security Hub integrations», «aggregation configured», «connectors», «automation rules», «V2 automation rules», «OCSF automation rules» — проверка настройки Security Hub V2 (OCSF) |
| `security-hub-findings` | «risk overview», «exposure findings», «attack paths», «OCSF findings», «security posture trends» — обзор находок Security Hub V2 |
| `security-hub-cspm-configuration` | «standards enabled», «controls», «FSBP», «CIS», «PCI-DSS», «NIST», «compliance setup», «AI security», «CSPM automation rules», «ASFF automation rules» — проверка настройки стандартов соответствия |
| `security-hub-cspm-findings` | «compliance posture», «failed controls», «pass rate», «ASFF findings», «third-party findings» — обзор compliance-находок |
| `macie-configuration` | «Macie configured», «data discovery setup», «classification jobs», «Macie enabled» — проверка развёртывания Macie |
| `macie-findings` | «sensitive data found», «Macie findings», «data classification results», «PII detected» — обзор чувствительных данных |
| `detective-configuration` | «Detective configured», «behavior graph», «Detective members», «data sources» — проверка развёртывания Detective |
| `detective-investigations` | «Detective investigations», «investigation status», «indicators», «finding groups» — обзор ландшафта расследований |
| `security-lake-configuration` | «Security Lake configured», «log sources enabled», «subscribers», «data lake setup» — проверка развёртывания Security Lake |
| `security-lake-sources` | «what's flowing into Security Lake», «ingestion status», «source health», «data lake exceptions» — здоровье data lake |
| `organization-policies` | «organization policies», «org policies», «SECURITYHUB_POLICY», «INSPECTOR_POLICY», «list-policies», «policy targets», «policy enforcement» — ревью политик AWS Organizations |

Дизамбигуация (дословно по смыслу): «automation rules» неоднозначны — у Security Hub V2 и у CSPM свои правила; если клиент на V2 (OCSF) — в Security Hub config, если на CSPM (ASFF) — в CSPM config; если неясно — спросить. Ключевые слова «standards», «controls», «compliance», «FSBP», «CIS», «PCI», «NIST», «ASFF» — в CSPM; «integrations», «risk score», «attack path», «OCSF», «exposure», «connectors» — в Security Hub; «threat detection», «GuardDuty», «detector», «runtime monitoring», «attack sequence» — в GuardDuty; «vulnerability», «CVE», «Inspector», «scanning» — в Inspector; «sensitive data», «classification», «Macie», «PII» — в Macie; «investigation», «behavior graph», «Detective» — в Detective; «data lake», «log sources», «Security Lake», «subscribers» — в Security Lake; «organization policies», «policy type», «list-policies --filter» — в Organization Policies.

Примечание скилла: если клиент использует Security Hub V2 (OCSF), он должен использовать Security Hub automation rules (`list-automation-rules-v2`) и НЕ должен использовать функции Security Hub CSPM для новых правил, хотя CSPM технически остаётся доступным.

## Use cases

1. **Проверка конфигурации сервиса** — полнота развёртывания GuardDuty, Inspector, Macie, Detective, Security Hub V2, CSPM, Security Lake в одном аккаунте или в организации (delegated administrator).
2. **Сводка находок** — posture-снимок: распределение по severity, разбивка по типам, затронутые ресурсы (GuardDuty, Inspector, Macie, Security Hub V2).
3. **Compliance-сводка CSPM** — включённые стандарты (FSBP, CIS, PCI-DSS, NIST 800-53, NIST 800-171, AI Best Practices, Resource Tagging), статус контролей, pass rate, failed controls, сторонние ASFF-находки.
4. **Exposure-анализ** — attack paths и экспозиция ресурсов в Security Hub V2 (OCSF).
5. **Расследования Detective** — статус расследований, severity, типы индикаторов, finding groups по behavior graph.
6. **Здоровье Security Lake** — что поступает в data lake, статус ingestion, здоровье источников, подписчики, исключения.
7. **Политики организации** — обнаружение и ревью service-политик Organizations (`SECURITYHUB_POLICY`, `INSPECTOR_POLICY` и др.), их цели (roots, OU, аккаунты).
8. **Кросс-сервисный обзор posture** — общий обзор по нескольким сервисам, начиная с `references/services-overview.md`.

## Процедуры и шаги

Общая процедура скилла («How this skill works»):

1. **Find the sub-skill** — сопоставить запрос пользователя с реестром под-скиллов по смыслу, а не по точной формулировке. Если неоднозначно — спросить: «Are you checking configuration, or do you need a findings summary?»
2. **If a sub-skill matches** — прочитать `references/{sub-skill-id}.md` и следовать его процедуре.
3. **If no sub-skill matches** — отвечать по service reference-файлам: загрузить `references/services-overview.md` для кросс-сервисного контекста или соответствующий service reference (например, `references/guardduty.md`) для вопросов об API и severity scoring.
4. **Cross-service overview** — при вопросе об общем posture по нескольким сервисам начать с `references/services-overview.md`, затем маршрутизировать в релевантные под-скиллы.

Типовой workflow под-скилла (на примере GuardDuty Findings): Workflow A — сводка находок аккаунта (`list-detectors` → `get-findings-statistics --groupBy SEVERITY` → `list-findings` с сортировкой по severity DESC → `get-findings` по ID); Workflow B — обзор по организации (та же цепочка по member-аккаунтам через delegated administrator). Аналогичная двухпоточная структура (single account / organization coverage) повторяется во всех configuration- и findings-референсах.

Глобальные правила (дословно, 9 штук):

1. **Read-only APIs only.** «This skill and all its references use exclusively non-mutating APIs. NEVER reference, recommend, or invoke any API that creates, modifies, deletes, enables, disables, or otherwise mutates resource state or configuration — not even in prose recommendations.»
2. **No severity judgements on configuration state.** Представлять, что настроено, а что нет, фактически. Не присваивать severity-ярлыки, gap-оценки или редакционные формулировки («critical gap», «security issue») состоянию конфигурации.
3. **No false-positive suppression recommendations.** Не рекомендовать suppression filters, archival rules или dismissal находок; помогать понять находки.
4. **Prioritize Attack Sequences in GuardDuty.** Находки с префиксом типа `AttackSequence:` — коррелированные многошаговые атаки; показывать первыми, до разбивки по severity.
5. **Prioritize Exposure findings in Security Hub.** Exposure-находки (attack paths, resource exposure) — уникальная кросс-сервисная корреляция Security Hub; показывать первыми в любой сводке находок.
6. **Expensive operations require explicit request.** НЕ пагинировать по всем member-аккаунтам по умолчанию; перечисление по аккаунтам — только по явному запросу детальной информации. Использовать statistics/count API, где доступно (например, `get-coverage-statistics`).
7. **Match the user's language.** Отвечать на том языке, на котором пишет пользователь.
8. **Verify, don't guess.** Если факт нельзя подтвердить по reference-файлу или выводу API — так и сказать.
9. **Sensitive data disclosure.** Если процедура даёт вывод, который может содержать чувствительную информацию (полные тела находок, IP-адреса, идентификаторы ресурсов, сетевые конфигурации, threat intelligence), сначала показать сводку, отметить, какие чувствительные данные содержит полный вывод, и показывать полный raw-ответ только по явному запросу.

API-ограничения по версиям: Security Hub V2 — ТОЛЬКО V2 API (с суффиксом `-v2`); запрещены V1 API (`describe-hub`, `get-findings`, `list-finding-aggregators`, `get-enabled-standards`). CSPM — ТОЛЬКО V1 API (без `-v2`); запрещены V2 API. Security Hub V2 использует исключительно Organizations для membership — без invitation-based membership.

## Примеры

1. **Сводка находок GuardDuty (аккаунт).** `aws guardduty list-detectors`; `aws guardduty get-findings-statistics --detector-id <DETECTOR_ID> --groupBy SEVERITY --finding-criteria '{"Criterion":{"service.archived":{"Eq":["false"]}}}'`; `aws guardduty list-findings --detector-id <DETECTOR_ID> --sort-criteria '{"AttributeName":"severity","OrderBy":"DESC"}' ...`; `aws guardduty get-findings --detector-id <DETECTOR_ID> --finding-ids <IDS>`. Находки `AttackSequence:` — первыми.
2. **Сводка находок Security Hub V2 (exposure первыми).** `aws securityhub get-finding-statistics-v2 --group-by-rules '[{"GroupByField":"severity"}]'`; `... --group-by-rules '[{"GroupByField":"class_name"}]'`; `aws securityhub get-findings-v2 --filters '{"CompositeFilters":[{"StringFilters":[{"FieldName":"class_name","Filter":{"Value":"Exposure","Comparison":"EQUALS"}}]}]}' --max-results 50`; тренды — `aws securityhub get-findings-trends-v2 --start-time <ISO-8601> --end-time <ISO-8601>`.
3. **CSPM: failed controls по стандартам.** `aws securityhub get-enabled-standards`; сводки по стандартам FSBP/CIS/PCI-DSS/NIST со статусами PASSED/FAILED/NOT_AVAILABLE; Workflow C — сторонние ASFF-находки.
4. **Inspector: CVE-сводка.** `aws inspector2 list-finding-aggregations --aggregation-type ACCOUNT|FINDING_TYPE|AWS_EC2_INSTANCE|AWS_LAMBDA_FUNCTION|AWS_ECR_CONTAINER|REPOSITORY|AMI`; severity по CVSS + exploitability-контекст.
5. **Macie: чувствительные данные.** `aws macie2 get-finding-statistics`; сводки по severity, типу, bucket и категориям чувствительных данных (PII, финансовые данные, credentials).
6. **Detective: ландшафт расследований.** Сводка активных расследований, распределение severity, типы индикаторов, finding groups; источники — CloudTrail management events, VPC Flow Logs, EKS Audit Logs, Security Hub findings (S3 data events НЕ поддерживаются).
7. **Security Lake: здоровье источников.** `aws securitylake list-data-lakes`; `aws securitylake list-log-sources`; `aws securitylake list-subscribers`; обзор исключений data lake.
8. **Политики организации.** `aws organizations list-policies --filter <POLICY_TYPE>`; `aws organizations describe-policy`; проверка, на какие roots/OU/аккаунты нацелены политики (`SECURITYHUB_POLICY`, `INSPECTOR_POLICY`).

## Hello-world

В исходнике явного hello-world-сценария нет: скилл — это маршрутизатор по 15 под-скиллам только для чтения, без сценария «первого запуска». Ближайший эквивалент минимальной первой проверки — сводка находок GuardDuty для одного аккаунта (пример 1 выше): `list-detectors` → статистика по severity → список находок.

## Ограничения и guardrails

- Только read-only API; никаких мутирующих вызовов — даже в prose-рекомендациях.
- Никаких severity-суждений о состоянии конфигурации; никаких рекомендаций по suppression/archival/dismissal находок.
- Никакой пагинации по всем member-аккаунтам без явного запроса; использовать statistics/count API.
- V2 и V1 API Security Hub не смешивать (см. «Процедуры и шаги»).
- Чувствительные данные в выводе: сначала сводка, полный raw — только по явному запросу.
- Не отвечать из общих знаний (general knowledge) — сначала маршрутизация по реестру.
- Security considerations скилла: проверять, что CloudTrail включён для security service и Organizations API, валидация лог-файлов активна, есть CloudWatch metric filters/alarms на аномальные привилегированные read-паттерны; destinations (S3, SNS, CloudWatch Logs) — KMS at rest + TLS in transit, resource policies с `aws:SourceArn` и `aws:SourceAccount`; подписчики SNS — только уполномоченный security-персонал; CLI — только временные credentials (IAM roles / AWS SSO); секреты интеграций — в Secrets Manager / Parameter Store, не в plaintext.

## Ссылки на документацию AWS

- [AWS Security Hub best practices](https://docs.aws.amazon.com/securityhub/latest/userguide/securityhub-v2-recommendations.html)
- [AWS CloudTrail security best practices](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/best-practices-security.html)
- [IAM security best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Well-Architected Security Pillar](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/)
- [GuardDuty User Guide](https://docs.aws.amazon.com/guardduty/latest/ug/) (+ [llms.txt](https://docs.aws.amazon.com/guardduty/latest/ug/llms.txt), [severity](https://docs.aws.amazon.com/guardduty/latest/ug/guardduty_findings-severity.html))
- [Inspector User Guide](https://docs.aws.amazon.com/inspector/latest/user/) (+ [llms.txt](https://docs.aws.amazon.com/inspector/latest/user/llms.txt), [severity](https://docs.aws.amazon.com/inspector/latest/user/findings-understanding-severity.html))
- [Macie User Guide](https://docs.aws.amazon.com/macie/latest/user/) (+ [llms.txt](https://docs.aws.amazon.com/macie/latest/user/llms.txt), [severity](https://docs.aws.amazon.com/macie/latest/user/findings-severity.html))
- [Detective User Guide](https://docs.aws.amazon.com/detective/latest/userguide/) (+ [llms.txt](https://docs.aws.amazon.com/detective/latest/userguide/llms.txt))
- [Security Hub User Guide](https://docs.aws.amazon.com/securityhub/latest/userguide/) (+ [llms.txt](https://docs.aws.amazon.com/securityhub/latest/userguide/llms.txt))
- [Security Lake User Guide](https://docs.aws.amazon.com/security-lake/latest/userguide/) (+ [llms.txt](https://docs.aws.amazon.com/security-lake/latest/userguide/llms.txt))
- [Organizations: Security Hub policies](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_security_hub.html), [Inspector policies](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_inspector.html)
- OCSF schema: https://schema.ocsf.io/objects

## Связи с другими скиллами

- **aws-iam** — скилл ссылается на IAM security best practices; политики организаций и управление доступом к security-сервисам опираются на IAM; `aws:SourceArn`/`aws:SourceAccount` в resource policies destinations.
- **aws-auth** — косвенная связь через общий контур безопасности (Cognito/угрозы — не покрываются здесь; скилл фокусируется на детекции и posture, а не на аутентификации приложений).
- **signing-in-to-aws** — выполнение процедур требует рабочих CLI-credentials; их получение — задача скилла signing-in-to-aws.
- **AWS MCP server** — рекомендован, но не обязателен (sandboxed execution, audit logging).
- **aws-observability / aws-investigation** (вне группы 4) — смежные: CloudTrail/CloudWatch-мониторинг и расследования; в тексте прямо не поименованы.

## Файлы скилла

- `SKILL.md` (115 строк) — маршрутизатор: STOP-директива, глобальные правила, реестр 15 под-скиллов, дизамбигуация, service reference, security considerations.
- `.aws-skill-metadata` — метаданные версии (`{"version": "v1"}`).
- `references/services-overview.md` (110 строк) — кросс-сервисные связи, форматы данных, membership-модели, admin discovery, API-конвенции.
- `references/guardduty.md` (80 строк) — GuardDuty: API, severity scoring, заметки сервиса.
- `references/guardduty-configuration.md` (152 строки) — ревью конфигурации GuardDuty (detector, features, destinations, org coverage).
- `references/guardduty-findings.md` (128 строк) — сводка находок GuardDuty (severity, типы, ресурсы; AttackSequence первыми).
- `references/inspector.md` (77 строк) — Inspector: API, severity scoring (CVSS), заметки сервиса.
- `references/inspector-configuration.md` (132 строки) — ревью конфигурации Inspector (типы сканирования, coverage, suppression rules, member status).
- `references/inspector-findings.md` (115 строк) — сводка находок Inspector (CVE, типы, ресурсы).
- `references/security-hub.md` (91 строка) — Security Hub V2 (OCSF): API, severity scoring, заметки сервиса.
- `references/security-hub-configuration.md` (159 строк) — ревью конфигурации Security Hub V2 (интеграции, агрегация, коннекторы, automation rules; только V2 API).
- `references/security-hub-findings.md` (147 строк) — сводка находок Security Hub V2 (статистика, тренды, exposure первыми; только V2 API).
- `references/security-hub-cspm.md` (108 строк) — Security Hub CSPM (V1/ASFF): API, стандарты, severity scoring.
- `references/security-hub-cspm-configuration.md` (137 строк) — ревью конфигурации CSPM (стандарты FSBP/CIS/PCI/NIST, контроли, automation rules, политики org).
- `references/security-hub-cspm-findings.md` (117 строк) — сводка compliance-находок CSPM (по стандартам, failed controls, сторонние ASFF).
- `references/macie.md` (72 строки) — Macie: API, severity scoring, заметки сервиса.
- `references/macie-configuration.md` (158 строк) — ревью конфигурации Macie (enablement, automated discovery, classification jobs, allow lists).
- `references/macie-findings.md` (124 строки) — сводка находок Macie (severity, тип, bucket, категории чувствительных данных).
- `references/detective.md` (68 строк) — Detective: источники данных, read-only API, severity scoring (не генерирует находки — даёт контекст расследования).
- `references/detective-configuration.md` (127 строк) — ревью конфигурации Detective (behavior graph, источники данных, member coverage).
- `references/detective-investigations.md` (97 строк) — сводка расследований Detective (статус, severity, индикаторы, finding groups).
- `references/security-lake.md` (53 строки) — Security Lake: источники данных, read-only API, заметки сервиса.
- `references/security-lake-configuration.md` (132 строки) — ревью конфигурации Security Lake (enablement, log sources, subscribers, org rollout).
- `references/security-lake-sources.md` (117 строк) — сводка источников Security Lake (ingestion, подписчики, исключения).
- `references/organization-policies.md` (58 строк) — политики Organizations: типы политик, discovery-паттерн, read-only API.
