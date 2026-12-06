# AWS Deploy (CI/CD)

## Источник

- Путь исходника: `skills-src/aws-deployment/SKILL.md`
- Число строк: 100
- Версия скилла (frontmatter): 1
- Домен: devtools

## Описание

> «Configures CI/CD pipelines using AWS CodePipeline, CodeBuild, CodeDeploy, CodeConnections, and CodeArtifact. Covers CodePipeline V2 (triggers, variables, execution modes, cross-account), buildspec.yml (caching, VPC, Docker), CodeDeploy strategies (blue/green, canary, linear), CodeArtifact (private package registries, auth tokens, cross-account), and source connections (GitHub, GitLab, Bitbucket).»

Настройка CI/CD-пайплайнов с помощью AWS CodePipeline, CodeBuild, CodeDeploy, CodeConnections и CodeArtifact. Покрывает CodePipeline V2 (триггеры, переменные, режимы выполнения, cross-account), buildspec.yml (кэширование, VPC, Docker), стратегии CodeDeploy (blue/green, canary, linear), CodeArtifact (приватные реестры пакетов, auth-токены, cross-account) и source connections (GitHub, GitLab, Bitbucket).

Применяется, когда упомянуты CodePipeline, CodeBuild, CodeDeploy, CodeConnections, CodeArtifact, buildspec.yml, appspec.yml или оркестрация CI/CD-пайплайнов.

**Лучше всего работает** с AWS MCP server для запуска CLI-команд и прямой валидации конфигураций. Все рекомендации работают и со стандартным AWS CLI.

## Когда применять (триггеры)

- Упомянуты CodePipeline, CodeBuild, CodeDeploy, CodeConnections, CodeArtifact, buildspec.yml, appspec.yml или оркестрация CI/CD-пайплайнов.
- Создание пайплайна (V2, триггеры, переменные, режимы).
- Подключение GitHub/GitLab/Bitbucket как источника.
- Написание buildspec.yml / настройка сборок.
- Настройка приватного реестра пакетов для сборок.
- Настройка стратегии развёртывания (blue/green, canary).
- Cross-account или cross-region развёртывание.
- Исправление падающего пайплайна, сборки или развёртывания.

**НЕ покрывает:**

- ECS Fargate services или task definitions — использовать aws-containers.
- CDK Pipelines или `cdk deploy` — использовать aws-cdk.
- `sam deploy` — использовать aws-serverless.
- Amplify deployments — использовать aws-amplify.
- GitHub Actions / GitLab CI.

## Use cases

- Пайплайн GitHub → ECS: connection → CodeBuild Docker stage → CodeDeploy ECS blue/green.
- Lambda canary deployment: CodeBuild упаковывает → CodeDeploy Lambda с canary traffic shifting.
- Cross-account деплой: KMS + S3 bucket policy + cross-account роль, `RoleArn` в action.
- Приватный реестр пакетов (CodeArtifact) как кэш зависимостей из публичных реестров для CodeBuild.
- Откат неудачного развёртывания: auto-rollback по alarm/failure; вручную — `stop-deployment --auto-rollback-enabled`.
- Диагностика: пайплайн застрял на source, сборка падает по таймауту, деплой не завершается, ECS deployment завис.

## Процедуры и шаги

### Как сервисы компонуются

CodeConnections → CodeBuild → CodeDeploy, оркестрация — CodePipeline.

| Слой | Сервис | Роль |
|---|---|---|
| Source | CodeConnections | Аутентификация в GitHub/GitLab/Bitbucket, доставка кода |
| Packages | CodeArtifact | Приватный реестр пакетов, кэширование зависимостей из публичных реестров |
| Build/Test | CodeBuild | Компиляция, тесты, упаковка артефактов |
| Deploy | CodeDeploy | Развёртывание на EC2/ECS/Lambda со стратегиями traffic shifting |
| Orchestrator | CodePipeline | Связывает стадии, управляет переходами, approval gates |

Default: пайплайн типа V2 с режимом выполнения QUEUED. PARALLEL — только когда выполнения полностью независимы.

### Быстрая навигация

| Что нужно | Куда идти |
|---|---|
| Создать пайплайн (V2, триггеры, переменные, режимы) | references/codepipeline.md |
| Подключить GitHub/GitLab/Bitbucket | references/codeconnections.md |
| Написать buildspec.yml / настроить сборки | references/codebuild.md |
| Настроить приватный реестр пакетов для сборок | references/codeartifact.md |
| Настроить стратегию развёртывания (blue/green, canary) | references/codedeploy.md |
| Cross-account или cross-region деплой | references/codepipeline.md |
| Исправить падающий пайплайн, сборку или деплой | references/troubleshooting.md |

### Общие рабочие процессы

| Задача | Действие | Reference |
|---|---|---|
| Пайплайн GitHub → ECS | Создать connection → CodeBuild Docker stage → CodeDeploy ECS blue/green | codepipeline, codedeploy |
| Пайплайн застрял на source | Проверить статус connection; если PENDING — завершить OAuth в AWS Console | troubleshooting |
| Сборка падает по таймауту | Проверить VPC/NAT, увеличить `timeoutInMinutes`, проверить Docker privileged mode | codebuild |
| Деплой в другой аккаунт | Настроить KMS + S3 bucket policy + cross-account роль, добавить `RoleArn` в action | codepipeline |
| Откат неудачного деплоя | Auto-rollback по alarm/failure; вручную: `stop-deployment --auto-rollback-enabled` | codedeploy |
| Lambda canary deployment | CodeBuild упаковывает → CodeDeploy Lambda с canary traffic shifting | codedeploy |

### CodeDeploy: сравнение стратегий

| Стратегия | EC2/On-Premises | ECS | Lambda | Лучше всего для |
|---|---|---|---|---|
| In-place | Да | Нет | Нет | Простые приложения с допустимым downtime |
| Blue/green | Да (новый ASG) | Да (swap task set) | Да (alias shift) | Zero-downtime с мгновенным откатом |
| Canary | Нет | Да | Да | Рискованные изменения, нужен validation window |
| Linear | Нет | Да | Да | Постепенный rollout с ровным мониторингом |
| All-at-once | Да | Да | Да | Non-production или низкорисковые изменения |

**Рекомендация:** blue/green для production EC2; canary для production ECS/Lambda, где нужен validation window.

## Примеры

1. **Пайплайн GitHub → ECS (blue/green)** — создать connection → CodeBuild Docker stage → CodeDeploy ECS blue/green (references/codepipeline.md, references/codedeploy.md).
2. **Lambda canary deployment** — CodeBuild упаковывает артефакт → CodeDeploy Lambda с canary traffic shifting (references/codedeploy.md).
3. **Cross-account деплой** — настроить KMS key policy + S3 bucket policy + cross-account IAM-роль, добавить `RoleArn` в action (references/codepipeline.md).
4. **CodeBuild с Docker** — `privilegedMode: true` И запуск dockerd в buildspec; иначе `Cannot connect to daemon` (references/codebuild.md).
5. **CodeArtifact как кэш зависимостей** — приватный реестр с upstream в публичные реестры (npmjs, PyPI, Maven Central); пакеты кэшируются при первой загрузке; аутентификация CodeBuild через auth token (references/codeartifact.md).

## Hello-world

В скилле явного hello-world сценария нет — скилл описывает настройку и эксплуатацию CI/CD-сервисов, а не минимальный стартовый пайплайн.

## Ограничения и guardrails

### Критические предупреждения (дословно, с сохранением смысла)

- **CodeConnections PENDING trap**: соединения, созданные через CLI/CloudFormation, остаются в статусе `PENDING` бесконечно — ОБЯЗАТЕЛЬНО завершить OAuth в AWS Console. API-only пути не существует.
- **Cross-account triple requirement**: cross-account деплои требуют ВСЕ ТРИ компонента: (1) KMS key policy, дающая доступ целевому аккаунту (использовать key ID, а не alias), (2) S3 bucket policy для целевого аккаунта, (3) cross-account IAM-роль с trust policy. Отсутствие любого — загадочный `Access Denied`.
- **CodeDeploy ApplicationStop использует ПРЕДЫДУЩУЮ ревизию**: сломанные stop-скрипты в прошлом развёртывании блокируют ВСЕ будущие деплои. Делать stop-скрипты идемпотентными (exit 0, если сервис отсутствует). Разблокировать через `--ignore-application-stop-failures`.
- **CodeBuild VPC без NAT**: сборки в VPC-подсетях без NAT gateway молча зависают на `DOWNLOAD_SOURCE`. Приватные подсети ОБЯЗАНЫ иметь NAT gateway или VPC endpoints.
- **CodeConnections IAM**: использовать префикс `codeconnections:` для API-вызовов и IAM policy Actions. Resource ARN должны совпадать точно: новые ресурсы используют префикс `codeconnections`, существующие могут использовать префикс `codestar-connections`. При смешанных ресурсах указывать оба в Resource.
- **UseConnection избыточно permissive**: `codeconnections:UseConnection` даёт доступ ко ВСЕМ репозиториям, до которых дотягивается connection. ОБЯЗАТЕЛЬНО указывать condition keys (`codeconnections:FullRepositoryId`, `codeconnections:ProviderAction`, `codeconnections:BranchName`), чтобы ограничить CodeBuild только нужным репозиторием.

### Troubleshooting (таблица)

| Ошибка/симптом | Причина | Исправление |
|---|---|---|
| `YAML_FILE_ERROR` в CodeBuild | Отсутствует или повреждён `runtime-versions` в buildspec (рекомендуется для стандартных образов) | Добавить блок `runtime-versions` в фазу install |
| `file already exists` в CodeDeploy | Повторное развёртывание без overwrite-конфигурации | Задать `file_exists_behavior: OVERWRITE` |
| Триггер пайплайна не срабатывает | Фильтр путей проверяет только первые 100 файлов в diff | Сузить scope фильтра путей или мержить меньшими порциями |
| PARALLEL mode — неверная ревизия | Гонка между событием и source action | Использовать QUEUED для последовательной консистентности |
| Docker: `Cannot connect to daemon` | Нет privileged mode | Задать `privilegedMode: true` И запустить dockerd в buildspec |
| `CODEBUILD_CLONE_REF` permission error | У роли CodeBuild нет UseConnection | Добавить `codeconnections:UseConnection` в service role CodeBuild |
| Развёртывание никогда не завершается | MinimumHealthyHosts слишком высок для числа инстансов | Убедиться, что healthy threshold меньше общего числа инстансов |
| ECS deployment завис | Health check падает на новом task set | Проверить путь/порт health check target group |

Первые 5 проверок при сбое (references/troubleshooting.md): статус connection (`aws codeconnections get-connection`); состояние пайплайна (`aws codepipeline get-pipeline-state`); логи сборки (`aws codebuild batch-get-builds`, массив `phases`); статус развёртывания (`aws deploy get-deployment`); права service role (`aws iam simulate-principal-policy`).

### Безопасность

- ОБЯЗАТЕЛЬНО хранить секреты в Secrets Manager или Parameter Store; ссылаться через CodeBuild `type: SECRETS_MANAGER` — НЕ встраивать в buildspec как PLAINTEXT.
- ОБЯЗАТЕЛЬНО использовать customer-managed KMS keys для cross-account шифрования артефактов (default encryption не поддерживает cross-account).
- СЛЕДУЕТ ограничивать service roles CodeBuild/CodeDeploy конкретными resource ARN; НЕ использовать `*` для `s3:GetObject` или `kms:Decrypt`.
- ОБЯЗАТЕЛЬНО использовать CodeConnections (а не personal access tokens) для source connections; OAuth-токены нельзя ротировать автоматически.
- См. CodePipeline security best practices (ссылка ниже).

## Ссылки на документацию AWS

- AWS MCP server — https://docs.aws.amazon.com/aws-mcp/
- CodePipeline security best practices — https://docs.aws.amazon.com/codepipeline/latest/userguide/security-best-practices.html

## Связи с другими скиллами

- **aws-cdk** — явно НЕ покрывается: CDK Pipelines (`aws-cdk-lib/pipelines`) и `cdk deploy` относятся к `aws-cdk`; обратно, `aws-cdk` не покрывает CI/CD за пределами CDK Pipelines.
- **aws-cloudformation** — CloudFormation — механизм provisioning инфраструктуры; CodePipeline/CodeDeploy оркеструют развёртывание поверх него; диагностика упавших стеков дополняет troubleshooting пайплайнов.
- **aws-cdk-blocks** — деплой Blocks-приложений идёт через CDK/CloudFormation, а не через CodePipeline (см. deploying.md в aws-cdk-blocks); Amplify Gen 2 — через Amplify.
- **launch-with-aws** — мигрированные приложения получают CDK/Blocks-код и `DEPLOY.md`; дальнейший CI/CD-пайплайн для них строится по правилам этого скилла.

## Файлы скилла

- `.aws-skill-metadata` — служебный файл версии скилла ({"version": "v1"}).
- `SKILL.md` (100 строк) — основной файл: critical warnings, компоновка сервисов, quick navigation, common workflows, troubleshooting, безопасность, not covered.
- `references/codeartifact.md` (147 строк) — CodeArtifact: обзор, ключевые концепции (domain, repository, external connection, upstream repository), использование в CodeBuild, аутентификация, IAM-права роли CodeBuild.
- `references/codebuild.md` (179 строк) — CodeBuild: конфигурация source, обработка ошибок фаз (on-failure), конфигурация VPC, кэширование, сборки Docker-образов.
- `references/codeconnections.md` (172 строки) — CodeConnections: префиксы сервисов (codeconnections vs codestar-connections), сравнение провайдеров, создание connection, PENDING trap, авторизация (только Console).
- `references/codedeploy.md` (257 строк) — CodeDeploy: сравнение стратегий, EC2/On-Premises (appspec.yml, lifecycle hooks, deployment configurations), ECS, Lambda.
- `references/codepipeline.md` (350 строк) — CodePipeline V2: создание V2-пайплайна, deploy action providers, V1 vs V2, режимы выполнения, триггеры с Git-фильтрацией, cross-account/cross-region.
- `references/troubleshooting.md` (116 строк) — Troubleshooting: первые 5 проверок, таблица ошибок CodePipeline, CodeBuild, CodeDeploy.
