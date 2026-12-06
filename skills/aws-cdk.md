# AWS CDK

## Источник

- Путь исходника: `skills-src/aws-cdk/SKILL.md`
- Число строк: 91
- Версия скилла (frontmatter): 2
- Домен: devtools

## Описание

> «Authors, deploys, and troubleshoots AWS infrastructure using CDK with TypeScript or Python. Covers best practices, stack architecture, and construct patterns.»

Доменная экспертиза по авторству CDK-конструктов, рабочим процессам развёртывания, комплаенсу, дрифту, импорту ресурсов, безопасному рефакторингу и устранению ошибок CDK CLI / CloudFormation.

Скилл работает с AWS CDK на TypeScript или Python: написание конструктов, bootstrap окружений, `cdk deploy/synth/diff`, исправление ошибок CDK и CloudFormation, планирование структуры стеков, импорт существующих ресурсов, разрешение дрифта, рефакторинг стеков без замены ресурсов (resource replacement).

## Когда применять (триггеры)

Применять, когда:

- пишутся CDK-конструкты;
- выполняется bootstrap окружений;
- запускаются `cdk deploy` / `cdk synth` / `cdk diff`;
- исправляются ошибки CDK или CloudFormation;
- планируется структура стеков;
- импортируются существующие ресурсы;
- разрешается дрифт;
- выполняется рефакторинг стеков без замены ресурсов.

**Когда НЕ применять:**

- Сырой CloudFormation YAML/JSON.
- SAM.
- Terraform / Pulumi.
- CI/CD за пределами CDK Pipelines.

Для этих случаев — встроенные знания или специализированные скиллы.

## Use cases

- Bootstrap аккаунта/региона и создание нового CDK-проекта (TypeScript или Python).
- Развёртывание стеков по цепочке `synth → diff → deploy` с обязательной проверкой diff перед продом.
- Быстрая итерация в разработке (`--hotswap`, `cdk watch`, `--express`) — только для dev.
- Проверка комплаенса через `cdk-nag` и контроль дрифта через `cdk drift`.
- Импорт существующих ресурсов в CDK (`cdk import`, `--import-existing-resources`).
- Безопасный рефакторинг (переименование/перемещение конструктов) без замены ресурсов.
- Диагностика ошибок synth, credentials и deployment.
- Миграция с CDK v1 на v2.

## Процедуры и шаги

### Основные рабочие процессы

| Задача | Быстрая команда | Подробности |
|---|---|---|
| Bootstrap | `cdk bootstrap aws://$ACCOUNT/$REGION` | `references/bootstrap-and-project-setup.md` |
| Новый TS-проект | `cdk init app --language typescript` — использовать `tsx`, `eslint-plugin-awscdk` | `references/bootstrap-and-project-setup.md` |
| Новый Python-проект | `cdk init app --language python` — закрепить зависимости, использовать virtualenv | `references/bootstrap-and-project-setup.md` |
| Deploy | `cdk synth --strict` → `cdk diff` → `cdk deploy` | Всегда делать diff перед deploy в production |
| Быстрая dev-итерация | `cdk deploy --hotswap-fallback`, `cdk watch` или `cdk deploy --express` — только dev, никогда production | `references/fast-deployments.md` |
| cdk-nag | `Aspects.of(app).add(new AwsSolutionsChecks())` | `references/compliance-and-drift.md` |
| Дрифт | `cdk drift $STACK` (в CI — с `--fail`) | `references/compliance-and-drift.md` |
| Импорт ресурса | `cdk import` (интерактивно или `--resource-mapping` для CI), `cdk deploy --import-existing-resources` | `references/import-and-migrate.md` |
| Безопасный рефакторинг | `cdk refactor --unstable=refactor` — без изменения свойств в том же deploy | `references/refactor-and-prevent-replacement.md` |

### Диагностика ошибок развёртывания

1. `cdk deploy $STACK --verbose`.
2. `cdk --unstable=diagnose diagnose $STACK` (CLI ≥ 2.1120.0); иначе `aws cloudformation describe-events --stack-name $STACK --filters FailedEvents=true` — первое событие `_FAILED` и есть причина.
3. Ошибка CDK почти никогда не является первопричиной — смотреть события стека CloudFormation.

### Паттерны конструктов

Предпочитать L2-конструкты. Использовать L1 с Mixins/Facades, когда у L2 нет нужного свойства. Escape hatches: `node.defaultChild` → `addPropertyOverride`. См. `references/construct-patterns.md`.

## Примеры

1. **Bootstrap окружения** — `cdk bootstrap aws://$ACCOUNT/$REGION`; что создаёт bootstrap, cross-account trust, custom qualifier, permissions boundary, custom bootstrap template — см. `references/bootstrap-and-project-setup.md`.
2. **Новый TypeScript-проект** — `cdk init app --language typescript`, `tsx`, `eslint-plugin-awscdk`.
3. **Новый Python-проект** — `cdk init app --language python`, закреплённые зависимости, virtualenv.
4. **Deploy по цепочке** — `cdk synth --strict` → `cdk diff` → `cdk deploy`; diff перед production обязателен.
5. **Комплаенс через cdk-nag** — `Aspects.of(app).add(new AwsSolutionsChecks())`; rule packs, suppression patterns, интеграция в CI.
6. **Импорт существующего ресурса** — `cdk import` (интерактивно или `--resource-mapping` для CI) либо `cdk deploy --import-existing-resources`; миграция через `cdk migrate` из стека, шаблона или live-сканирования аккаунта.

## Hello-world

В скилле явного hello-world сценария нет (минимальный стартовый пример не приведён). Ближайший аналог — создание нового проекта командой `cdk init app --language typescript` (или `--language python`) и первый `cdk synth` / `cdk deploy` после bootstrap.

## Ограничения и guardrails

### Критические предупреждения (дословно, в сокращении с сохранением смысла)

- **Deadly embrace (смертельное объятие)**: удаление cross-stack reference приводит к deadlock развёртывания (`Export ... cannot be deleted as it is in use by ...`). Предпочтительное исправление: сначала ослабить ссылку — `CrossStackReferences.of($RESOURCE).produce(ReferenceStrength.BOTH)`, затем `WEAK`, затем удалить (три deploy). Legacy-вариант: двухdeployный рецепт с `this.exportValue()`. См. `references/troubleshooting-deployment.md`.
- **Смена ID конструкта вызывает замену ресурса**: переименование/перемещение конструкта меняет его logical ID → CloudFormation заменяет ресурс (потеря данных для stateful-ресурсов). Всегда делать `cdk diff` перед deploy. См. `references/refactor-and-prevent-replacement.md`.
- **UPDATE_ROLLBACK_FAILED**: стек застрял. Исправление: `cdk rollback $STACK` или `cdk rollback $STACK --orphan <LogicalId>`. Исключение — стеки в express mode: их вообще нельзя откатить. См. `references/troubleshooting-deployment.md`.
- **Hotswap и express mode — только для разработки**: `--hotswap` / `--hotswap-fallback` обходят CloudFormation и намеренно создают дрифт; `--express` сообщает об успехе до стабилизации ресурсов и отключает автоматический rollback. НЕЛЬЗЯ использовать ни то, ни другое в production. Неудачный `--express` deploy нельзя откатить — восстанавливаться нужно накатом вперёд очередным `--express` deploy. См. `references/fast-deployments.md`.
- **Непустые S3-бакеты сохраняются после destroy**: обязательно задать И `removalPolicy: DESTROY`, И `autoDeleteObjects: true`. Версионированные бакеты хуже — delete markers сохраняются даже после видимого удаления.

### Выбор между hotswap и express

Использовать `--hotswap` / `--hotswap-fallback` для самого быстрого цикла, когда работа идёт в основном с hotswappable-ресурсами и дрифт не важен. Использовать `--express`, когда дрифт недопустим или ресурсы не hotswappable. Восстановление (дрифт от hotswap через `--revert-drift`, накат вперёд после неудачного `--express`), правила hotswappable-ресурсов и IAM/monitoring-запрет на prod — в полном гайде `references/fast-deployments.md`.

### Типовые ошибки и исправления

| Ошибка | Причина → исправление |
|---|---|
| DeployFailed / DeploymentError | Ошибка CDK — не первопричина; `--verbose`, `cdk diagnose`, `describe-events` |
| NoCredentials / ExpiredToken / AssumeRoleFailed | `aws sts get-caller-identity` + `cdk doctor`; истёкший SSO, отсутствующий `env`, отсутствующий `sts:AssumeRole` |
| Asset errors (CannotFindAsset, FailedToBundleAsset, AssetBuildFailed, AssetPublishFailed) | Неверный путь, не запущен Docker или права на bootstrap-бакет; использовать `path.join(__dirname, ...)` |
| AppRequired | Добавить `"app": "npx tsx bin/my-app.ts"` в `cdk.json` |
| AnnotationErrors | Исправить первопричину; подавлять через `NagSuppressions` только в крайнем случае |
| ConcurrentReadLock / ConcurrentWriteLock | `rm -rf cdk.out`, затем повторить; в параллельном CI — `--output ./cdk.out.$BUILD_ID` |
| BootstrapVersionValidation | Перезапустить bootstrap; `--qualifier` должен совпадать везде |
| DependencyCycle | Вынести общий ресурс в третий стек или использовать SSM для late-binding |
| UnresolvedAccount | Задать явный `env: { account, region }` на стеке; закоммитить `cdk.context.json` |
| NoStacksMatched | CDK использует logical ID (2-й аргумент конструктора), а не имя CFN; `cdk list` для поиска ID |
| Cannot find module (synth) | `npx tsc --noEmit`, проверить путь app в `cdk.json` и `outDir` в `tsconfig.json`, удалить stale `.js`; Python — активировать venv |
| V1 import paths / duplicate aws-cdk-lib | Импорты `@aws-cdk/*` от v1, неверный импорт `Construct`, дубли lib в монорепо |
| Lambda Cannot find module (runtime) | Неверный handler, пропущена миграция на AWS SDK v3, зависимости Python не собраны |
| API Gateway multi-stage conflicts | Задать `deploy: false` на `RestApi`, создать `Deployment` и `Stage` явно |
| Изменение не задеплоилось под `--hotswap` | Изменения не-hotswappable ресурсов молча игнорируются и только логируются, а команда всё равно сообщает об успехе; читать вывод; использовать `--hotswap-fallback` |
| Неудачный `--express` deploy / нельзя откатить | Express mode не может использовать Rollback Stack API; стандартный deploy для восстановления НЕЛЬЗЯ использовать; накат вперёд: исправить причину, затем `cdk deploy $STACK --express` |
| Неожиданный дрифт на dev-стеке | Hotswap и `cdk watch` создают дрифт по дизайну; примирить: `cdk deploy $STACK --revert-drift` (Drift Aware Changesets приводят живые ресурсы в соответствие шаблону; записи CFN под дрифт не переписываются) |

### Безопасность

- OIDC для CI/CD credentials (без статических ключей).
- `--custom-permissions-boundary` на bootstrap.
- `grant*()` для межресурсного IAM.
- `cdk-nag` + `--strict` в CI.
- Stateful-ресурсы — в отдельном стеке с `terminationProtection: true`.
- Коммитить `cdk.context.json`.

## Ссылки на документацию AWS

- CDK Developer Guide — поиск в документации AWS по запросу «CDK Developer Guide» (прямая ссылка в скилле не приведена).
- CDK API Reference — поиск в документации AWS по запросу «CDK API Reference».
- CDK Pipelines — поиск в документации AWS по запросу «CDK Pipelines».

## Связи с другими скиллами

- **aws-cloudformation** — CDK синтезирует шаблоны CloudFormation и разворачивает их через CloudFormation; ошибки развёртывания диагностируются по событиям стека CloudFormation; express mode в CDK (`cdk deploy --express`) — тот же механизм, что и Express mode CloudFormation, но это НЕ hotswap.
- **aws-cdk-blocks** — CDK Blocks расширяет AWS CDK (Infrastructure-from-Code поверх CDK); деплой Blocks-приложений идёт через CDK/CloudFormation.
- **aws-deployment** — явно НЕ покрывается этим скиллом: CDK Pipelines и `cdk deploy` относятся к `aws-cdk`, а не к `aws-deployment`; обратно, `aws-deployment` не покрывает CDK Pipelines.
- **launch-with-aws** — мигрированные приложения получают AWS Blocks / CDK-инфраструктуру (`aws-blocks/`, `DEPLOY.md`, `npx cdk deploy --all`).

## Файлы скилла

- `.aws-skill-metadata` — служебный файл версии скилла (`{"version": "v2"}`).
- `SKILL.md` (91 строка) — основной файл скилла: overview, критические предупреждения, workflows, troubleshooting, паттерны конструктов, безопасность.
- `references/bootstrap-and-project-setup.md` (257 строк) — bootstrap: что он создаёт, команда, cross-account trust, qualifier, permissions boundary, custom template; настройка TS- и Python-проектов.
- `references/compliance-and-drift.md` (193 строки) — cdk-nag: установка, rule packs, suppression; детекция дрифта (`cdk drift` vs `cdk diff`), стратегии разрешения, CI-интеграция и strict mode.
- `references/construct-patterns.md` (315 строк) — scope и ID конструктов, выбор уровней L1/L2/L3, смешивание L1 и L2, cross-stack references, кастомные конструкты, тестирование инфраструктуры.
- `references/fast-deployments.md` (191 строка) — hotswap vs express mode: выбор режима, hotswappable-ресурсы, дрифт и восстановление, запрет на production.
- `references/import-and-migrate.md` (184 строки) — read-only ссылки (`from*`), полный импорт (`cdk import`), CI-импорт, миграция `cdk migrate` из стека/шаблона/live-сканирования, пост-импорт верификация.
- `references/refactor-and-prevent-replacement.md` (198 строк) — детекция замены ресурсов, `cdk refactor`, техники предотвращения (без хардкода имён, `overrideLogicalId`, юнит-тесты на logical ID, изоляция stateful с RETAIN).
- `references/troubleshooting-credentials.md` (183 строки) — ошибки аутентификации и окружения: NoCredentials/ExpiredToken/AssumeRoleFailed, bootstrap version, unresolved account, токены account/region.
- `references/troubleshooting-deployment.md` (309 строк) — ошибки после успешного synth: root-cause анализ, deadly embrace, UPDATE_ROLLBACK_FAILED, удаление непустых бакетов.
- `references/troubleshooting-synth.md` (274 строки) — ошибки `cdk synth`: модули, ассеты, AppRequired, аннотации, блокировки, dependency cycle, NoStacksMatched.
- `references/v1-to-v2-migration.md` (119 строк) — миграция CDK v1 → v2: пути импортов, неверный импорт `Construct`, дубликат `aws-cdk-lib`.
