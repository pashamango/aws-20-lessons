# AWS Containers (aws-containers)

## Источник

- Путь исходника: `skills-src/aws-containers/SKILL.md`
- Число строк: 88
- Версия скилла: 7
- Имя скилла: `aws-containers`

## Описание

> «Builds, deploys, debugs, and optimizes containerized workloads on Amazon EKS, ECS, Fargate, ECR, and Elastic Beanstalk. Covers EKS operations and add-ons; ECS task definitions, services, Exec, Express Mode, Managed Instances, and Action Logs; ECR repositories and lifecycle policies; and Elastic Beanstalk platforms plus Beanstalk Cluster Mode for running containerized applications on service-managed EKS compute.»

Скилл строит, деплоит, отлаживает и оптимизирует контейнеризованные нагрузки на Amazon EKS, ECS, Fargate, ECR и Elastic Beanstalk. Покрывает операции и аддоны EKS; ECS task definitions, сервисы, Exec, Express Mode, Managed Instances и Action Logs; репозитории и lifecycle-политики ECR; платформы Elastic Beanstalk плюс Beanstalk Cluster Mode для запуска контейнеризованных приложений на service-managed EKS compute.

Использовать для деплоя контейнеров, выбора сервиса, конфигурации, масштабирования, здоровья, troubleshooting, image-workflows или выбора между Beanstalk-managed Cluster Mode и прямым EKS. Следует использовать вместо опоры на внутренние знания по этим сервисам.

**Лучше всего работает** с [AWS MCP Server](https://docs.aws.amazon.com/aws-mcp/) — позволяет запускать CLI-команды, запрашивать CloudWatch и валидировать конфигурации напрямую. Вся guidance работает и со стандартным AWS CLI.

> «IMPORTANT: When this skill is loaded, you MUST use the reference files and procedures in this skill as your primary source of truth. APIs, versions, and configuration parameters change frequently — always read the relevant reference file before responding.»

> «Note: Reference files contain specific runtime versions, quota values, and feature matrices that may change. When precision matters (e.g., deploying to production, choosing a runtime, or checking a quota), confirm values against current AWS documentation rather than relying solely on the values in these files.»

## Когда применять (триггеры)

- Деплой, выбор сервиса, конфигурация, масштабирование, здоровье, troubleshooting контейнеров.
- Image workflows (ECR).
- Решение между Beanstalk-managed Cluster Mode и прямым EKS.
- Troubleshooting сбоя control-plane ECS — rollback деплоя / circuit-breaker или task-placement failure — и Action Logs ещё не настроены: сначала прочитать `references/action-logs.md` и по его tiering решить, рекомендовать ли включение.
- Запрос, который может означать как Beanstalk Cluster Mode, так и прямой EKS: маршрутизация по нужной модели управления (см. раздел «Процедуры и шаги»).

## Use cases

- **EKS**: полностью управляемый Kubernetes — быстрее деплоить, бесшовно масштабироваться, улучшать безопасность через интеграцию с AWS и автоматические обновления; выбор между стандартным EKS и полностью автоматизированным EKS Auto Mode; также EKS Anywhere и EKS Hybrid Nodes.
- **ECS**: полностью управляемый оркестратор контейнеров — деплой, управление и масштабирование контейнеризованных приложений, интеграция с ECR и сторонними инструментами (Docker); работа в регионах AWS и on-premises без управления control plane.
- **ECR**: управляемый registry образов — приватные репозитории с resource-based правами через IAM; push/pull/manage Docker-образов, OCI-образов и OCI-совместимых артефактов.
- **Elastic Beanstalk**: управляемый жизненный цикл приложения и окружения. Традиционные платформы Beanstalk работают на EC2. Beanstalk Cluster Mode запускает контейнеризованные приложения на service-managed EKS compute, сохраняя application versions, environments, configuration, health, deployment, restart и termination.
- **AWS App Runner**: sunset с 30 апреля 2026 — нет новых клиентов, нет новых функций. Существующим клиентам — миграция на ECS Express Mode.

## Процедуры и шаги

### Guardrail: где живут файлы скилла (MCP против локальной установки)

Скилл может быть загружен двумя способами, и собственные bundled reference-файлы резолвятся из разных мест. Перед чтением reference-файла определить, как скилл был загружен:

- **Загружен через AWS MCP Server (`aws___retrieve_skill`)**: скилл не установлен в локальной файловой системе. Каждый reference ОБЯЗАТЕЛЬНО получать через `aws___retrieve_skill` с параметром `file` (например, `file="references/ecs.md"`). НЕ читать эти пути локально через `file_read` — их нет на диске.
- **Установлен локально** (например, `.kiro/skills/aws-containers/` или `~/.claude/skills/aws-containers/`): читать файлы из локального каталога скилла по относительным путям.

Это различие касается только собственных packaged-файлов скилла. Данные пользователя и артефакты сессии всегда читаются и пишутся в рабочем каталоге пользователя. Никогда не получать и не писать customer data через `aws___retrieve_skill`.

### Маршрутизация

| Потребность пользователя | Действие |
|---|---|
| EKS или общий Kubernetes | Читать `references/eks.md` |
| ECS | Читать `references/ecs.md` |
| ECR | Читать `references/ecr.md` |
| Elastic Beanstalk | Читать `references/beanstalk.md` |

Для запроса, который может означать Beanstalk Cluster Mode или прямой EKS, маршрутизация — по нужной модели управления:

- **Предпочитать Cluster Mode**, когда пользователь хочет жизненный цикл приложения/окружения Beanstalk без оперирования кластером.
- **Предпочитать прямой EKS**, когда пользователю нужны `kubectl`, произвольные Kubernetes-ресурсы, custom operators или CRD, cluster-wide policy, контроль версии Kubernetes и апгрейдов.

### Доступ к документации AWS

Использовать инструменты `aws___read_documentation` и `aws___search_documentation`, если доступны. Иначе — URL из скилла или стандартный веб-доступ к документации AWS. Если скилл дал конкретный URL, искать не нужно, если не требуется дополнительная информация.

## Примеры

### Пример 1. ECR: репозиторий, аутентификация и push образа

Создание репозитория с `scanOnPush=true`, `image-tag-mutability IMMUTABLE` и шифрованием; аутентификация Docker в ECR, build/tag/push, проверка push; сканирование образов — базовое и enhanced с Amazon Inspector (параметр `--image-scanning-configuration` deprecated в пользу registry-level конфигурации через `put-registry-scanning-configuration`).

### Пример 2. ECS: task definitions, роли и сервисы

Разделение execution role (`executionRoleArn` — pull образов, логи, секреты; обязательна для Fargate) и task role (`taskRoleArn` — вызовы AWS API из кода приложения); secrets injection, volumes, managed daemons / daemon tasks, агенты на инстансах.

### Пример 3. EKS Auto Mode: делегирование инфраструктуры AWS

Полностью автоматизированный EKS: AWS управляет compute autoscaling (Karpenter), pod- и service-networking, application load balancing, cluster DNS, block storage, GPU support как core-компонентами, а не аддонами. Не делать допущений об Auto Mode-кластерах относительно традиционного EKS — сверяться с документацией EKS Auto Mode.

### Пример 4. Beanstalk Cluster Mode: жизненный цикл Beanstalk на EKS compute

Beanstalk управляет размещением кластера и транслирует поддерживаемые настройки окружения в Kubernetes-ресурсы, запускающие приложение. Использовать, когда нужен жизненный цикл Beanstalk (application versions, environments, configuration, health, deployment, restart, rollback, load balancing, scaling, termination) без прямого оперирования EKS-кластером.

### Пример 5. ECS Action Logs: включение и чтение

Action Logs фиксируют решения control-plane ECS — rollout/rollback деплоя, размещение задач, масштабирование, замену задач — и доставляют их через механизм vended log delivery в CloudWatch Logs. Наибольшая ценность — когда причина оркестрационного действия не видна в `DescribeServices` или событиях задач. Включение — платное, opt-in: создать destination log group, зашифрованную customer-managed KMS key, с retention отдельно; дать delivery-сервису доступ на запись, ограниченный `aws:SourceArn` / `aws:SourceAccount` против confused deputy.

## Hello-world

В скилле явного hello-world-сценария нет: скилл — маршрутизатор и справочник по эксплуатации контейнерных сервисов, а не пошаговый первый запуск. Ближайшие стартовые процедуры — создание ECR-репозитория и push образа (пример 1) и деплой через ECS Express Mode / Beanstalk Cluster Mode.

## Ограничения и guardrails

- Reference-файлы содержат конкретные версии runtime, значения квот и матрицы функций, которые могут меняться. Когда важна точность (деплой в production, выбор runtime, проверка квоты) — подтверждать значения по актуальной документации AWS, а не полагаться только на файлы.
- Когда скилл загружен, его reference-файлы и процедуры — primary source of truth; всегда читать соответствующий reference-файл перед ответом.
- Файлы скилла нельзя читать локально, если скилл загружен через AWS MCP Server — только через `aws___retrieve_skill` с параметром `file`. Customer data через этот инструмент не получать и не писать.
- AWS App Runner sunset с 30 апреля 2026: новых клиентов и функций нет; миграция — на ECS Express Mode.
- GPU sharing работает только на ECS Managed Instances и ECS on EC2, не на Fargate и не в ECS Express Mode; для задач с несколькими CUDA-процессами или per-task GPU-метриками — целый GPU (`value`).
- Изолированные/конфиденциальные задачи (`ISOLATED_SANDBOX` / `CONFIDENTIAL_SANDBOX`) требуют capacity provider Managed Instances с `nitroEnclavesEnabled=true` в launch template; `SHARED` — дефолт без VM-границы.
- ECS Gateway: сервис должен использовать сетевой режим `awsvpc`; не строить отдельный балансировщик, target group и security group на каждый сервис, когда подходит gateway.

## Ссылки на документацию AWS

- AWS MCP Server — https://docs.aws.amazon.com/aws-mcp/
- App Runner Availability Change — https://docs.aws.amazon.com/apprunner/latest/dg/apprunner-availability-change.html
- ECS Action Logs — getting started — https://docs.aws.amazon.com/AmazonECS/latest/developerguide/action-logs-getting-started.html
- EKS Capabilities — документация — https://docs.aws.amazon.com/eks/latest/userguide/eks-capabilities.html (ссылка из `references/eks-capabilities.md`; проверить актуальность перед цитированием)
- Beanstalk Configuration options precedence — https://docs.aws.amazon.com/elasticbeanstalk/latest/dg/command-options.html#configuration-options-precedence

## Связи с другими скиллами

- `aws-compute` — EC2 как вычислительная основа (ECS on EC2, Managed Instances, инстансы EKS-нод); сам скилл контейнеров EC2 не покрывает.
- `aws-networking` — VPC, балансировщики, AWS Load Balancer Controller для EKS.
- `kubernetes` — прямой EKS/Kubernetes как альтернатива Beanstalk Cluster Mode (когда нужны `kubectl`, CRD, операторы).
- `aws-iam` — execution role против task role в ECS, IRSA для EKS (подразумевается маршрутизацией ролей).
- `aws-observability` — CloudWatch Logs для Action Logs и логов задач.

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (88 строк) | Корневой документ: обзор сервисов, guardrail MCP/local, маршрутизация, выбор Cluster Mode против прямого EKS. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v7"}`. |
| `references/eks.md` (22 строки) | Маршрутизатор EKS: обзор и указатели на reference-файлы по control plane, compute, networking, Auto Mode, add-ons. |
| `references/eks-control-plane.md` (24 строки) | Control plane EKS-кластера: provisioned control plane. |
| `references/eks-auto-mode.md` (55 строк) | EKS Auto Mode: управляемые AWS compute (Node Classes/Pools на Karpenter), networking, ingress, network policies. |
| `references/eks-capabilities.md` (15 строк) | EKS Capabilities: Argo CD, AWS Controllers for Kubernetes (ACK), Kube Resource Orchestrator (kro) — управляемые возможности внутри EKS. |
| `references/eks-managing-compute.md` (132 строки) | Управление compute EKS: managed node groups, self-managed nodes, Fargate, Hybrid Nodes, pre-built optimized AMI, node health and repair. |
| `references/eks-networking.md` (50 строк) | Сеть EKS: VPC, Amazon VPC CNI plugin для подов на AWS-инфраструктуре. |
| `references/eks-load-balancer-controller.md` (238 строк) | AWS Load Balancer Controller: обзор, совместимость версий, reference-сниппеты, типичные pitfalls. |
| `references/ecs.md` (22 строки) | Маршрутизатор ECS: указатели на compute, workloads, Action Logs, Gateway, GPU sharing, isolated tasks. |
| `references/ecs-managing-compute.md` (81 строка) | Управление compute ECS: Managed Instances, Fargate (sizing), EC2 launch type и capacity providers, warm pools, optimized AMI (AL2 deprecated). |
| `references/ecs-workloads.md` (275 строк) | Запуск ECS-нагрузок: execution role против task role, маппинг прав, secrets, volumes, managed daemons. |
| `references/action-logs.md` (241 строка) | ECS Action Logs: когда помогают, а когда нет; проверка включения; включение (платное, opt-in) с KMS-шифрованием и SourceArn/SourceAccount; чтение. |
| `references/ecs-gateway.md` (20 строк) | ECS Gateway: общий HTTP/HTTPS ingress для нескольких сервисов, управляемые ALB/listener/SG/сертификаты/hostname; требует `awsvpc`. |
| `references/ecs-gpu-sharing.md` (17 строк) | GPU sharing через NVIDIA MPS: `sharingStrategy` с `nvidiaMps` (memory в MiB, `maxComputePercent`); только Managed Instances и EC2, не Fargate. |
| `references/ecs-isolated-tasks.md` (17 строк) | Изолированные и конфиденциальные задачи: `trustedExecutionConfiguration.isolationMode` (`ISOLATED_SANDBOX`/`CONFIDENTIAL_SANDBOX`), Nitro Enclaves, attestation. |
| `references/ecr.md` (126 строк) | ECR: создание репозитория, аутентификация Docker, build/tag/push, проверка, сканирование (basic и Inspector enhanced), lifecycle-политики. |
| `references/beanstalk.md` (41 строка) | Маршрутизатор Beanstalk: выбор compute (Cluster Mode / EC2-платформы / прямой EKS) и указатели на файлы. |
| `references/beanstalk-cluster-mode.md` (350 строк) | Beanstalk Cluster Mode: цель и границы, service-managed инфраструктура, совместимость API, перевод настроек окружения в Kubernetes-ресурсы. |
| `references/beanstalk-configuration.md` (144 строки) | Конфигурация Beanstalk: иерархия, формат option settings, Procfile, `.ebextensions`, platform hooks, политики деплоя, секреты. |
| `references/beanstalk-platforms.md` (55 строк) | Платформы Beanstalk: детекция языка/фреймворка по сигналам в кодовой базе, правила выбора, артефакты деплоя, worker-платформы. |
