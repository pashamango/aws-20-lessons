# Amazon EC2 Compute (aws-compute)

## Источник

- Путь исходника: `skills-src/aws-compute/SKILL.md`
- Число строк: 97
- Версия скилла: 2
- Имя скилла: `aws-compute`

## Описание

> «Provisions, scales, and operates Amazon EC2 virtual-machine workloads: instance-type selection (Graviton/Arm64, burstable T credits, GPU, instance store vs EBS), launch templates, Auto Scaling groups (scaling policies, instance refresh, mixed instances, Spot, warm pools, lifecycle hooks), IMDSv2, placement groups, Elastic IPs, AMI lifecycle, and Systems Manager fleet operations (Session Manager, Run Command, Patch Manager).»

Скилл покрывает предоставление, масштабирование и эксплуатацию EC2-нагрузок на виртуальных машинах: выбор типа инстанса (Graviton/Arm64, burstable T с кредитами, GPU, instance store против EBS), launch templates, Auto Scaling groups (политики масштабирования, instance refresh, mixed instances, Spot, warm pools, lifecycle hooks), IMDSv2, placement groups, Elastic IPs, жизненный цикл AMI и fleet-операции Systems Manager (Session Manager, Run Command, Patch Manager).

Лучший опыт — с AWS MCP server; работает и только с AWS CLI — жёсткой зависимости ни от того, ни от другого нет.

## Когда применять (триггеры)

Применяется к вопросам об EC2-инстансах и флоте, а также к симптомам:

- `InsufficientInstanceCapacity`;
- CPU-credit / surplus charges (списания за избыточные кредиты CPU);
- IMDSv2 401;
- инстансы застряли в `Pending:Wait`;
- ASG не заменяет нездоровые (unhealthy) инстансы;
- status-check failures;
- SSH refused / timed out;
- инстансы отсутствуют как SSM managed nodes.

**Не покрывает:** Lambda, ECS/Fargate, EKS, проектирование VPC/ALB/NLB, написание IAM-политик. Для запуска одного защищённого инстанса уместнее скилл `launching-ec2-instance-with-best-practices`; для instance profiles — `setting-up-ec2-instance-profiles`; для Image Builder — `amazon-ec2-image-builder`.

## Use cases

- Подбор семейства/размера инстанса, Graviton против x86, burstable-кредиты, GPU, instance store против EBS.
- Определение инстансов один раз и переиспользование (launch template).
- Запуск множества инстансов с автоматическим масштабированием (ASG).
- Доступ к инстансам, их патчинг и управление без SSH-ключей (Systems Manager).
- Создание, шаринг и вывод из эксплуатации AMI (deprecate / disable / deregister).
- Диагностика поломок: нет подключения, status-check fail, ошибка capacity, застрявшие инстансы.

## Процедуры и шаги

### Критические предупреждения (дословно, суть)

1. **Launch configurations deprecated** — не поддерживают актуальные типы инстансов; новые аккаунты не могут их создавать. Для каждой новой Auto Scaling group — launch templates.
2. **ASG по умолчанию игнорируют ELB health checks**: ASG использует только EC2 status checks, пока не задан `--health-check-type ELB`. Без этого инстансы, не проходящие health check балансировщика, остаются в сервисе навсегда.
3. **IMDSv2 hop limit ломает контейнеры**: дефолтный `HttpPutResponseHopLimit` = 1 — ответ на PUT токена IMDSv2 не доходит до процесса в контейнере (лишний hop превышает TTL ответа), запрос токена таймаутится. Для bridge/awsvpc-контейнеров ставить `HttpPutResponseHopLimit=2`. (Если IMDSv2 *обязателен*, последующий GET без токена вернёт `401`; если опционален — молча откатится к IMDSv1.)
4. **T3/T3a/T4g по умолчанию в unlimited mode**: в отличие от T2 (standard), они бурстят без троттлинга, но списывают surplus CPU credits, когда средний CPU за 24 ч превышает baseline — тихая утечка денег.
5. **Instance store эфемерен**: данные теряются при stop, hibernate, terminate, смене типа инстанса и отказе хоста — переживают только reboot. Всё долговечное — на EBS/EFS/S3.

### Навигация по решениям

| Если решаете… | Куда идти |
|---|---|
| Семейство/размер/Graviton/GPU/burstable | `references/instance-selection.md` — начать с таблицы «workload → family» |
| Определение инстансов один раз и переиспользование (launch template) | `references/provisioning.md` |
| Множество инстансов с автомасштабированием | `references/auto-scaling.md` |
| Доступ/патчинг/управление инстансами без SSH-ключей | `references/systems-manager.md` |
| Создание, шаринг, вывод AMI из эксплуатации | `references/ami-management.md` |
| Починка сломанного (нет подключения, status-check, capacity, застрявшие инстансы) | `references/troubleshooting.md` |

## Примеры

### Пример 1. Автомасштабируемый веб-флот

«Stand up an autoscaling web fleet» → создать launch template (AMI, тип, IMDSv2), затем ASG, ссылающуюся на него, с `--health-check-type ELB` и target-tracking policy. Публичную точку входа защитить: TLS/ACM, WAF, security response headers; сама сборка балансировщика принадлежит скиллу `aws-networking`.

### Пример 2. Раскатка нового AMI по флоту

«Roll out a new AMI to my fleet» → новая версия launch template → instance refresh; закрепить числовую версию launch template, чтобы работал rollback.

### Пример 3. Подключение к приватному инстансу без бастиона

«Connect to a private instance without a bastion» → дать инстансу SSM-права (instance profile с `AmazonSSMManagedInstanceCore` или account-level DHMC) плюс сетевой путь, затем использовать Session Manager.

### Пример 4. Снижение стоимости EC2

«Cut EC2 cost» → right-size (burstable против fixed-performance), Graviton там, где приложение поддерживает Arm64, Spot с `price-capacity-optimized` для отказоустойчивых флотов, освобождение простаивающих Elastic IPs.

### Диагностика по симптомам

| Симптом | Вероятная причина | Быстрое исправление |
|---|---|---|
| SSH «Connection timed out» | Сетевой путь (SG/NACL/route/нет публичного IP) | Открыть TCP 22 со своего IP; проверить маршрут к IGW; проверить публичный IP |
| SSH «Connection refused» | Хост: sshd не работает или ещё грузится | Подождать загрузки; проверить sshd/порт через Session Manager или serial console |
| `InsufficientInstanceCapacity` | У AWS нет capacity этого типа в AZ (НЕ квота) | Другая AZ / тип инстанса / повтор; не запрашивать увеличение квоты |
| `InstanceLimitExceeded` | Достигнута vCPU-квота (это квота) | Запросить увеличение Service Quotas для семейства |
| ASG никогда не заменяет LB-unhealthy инстансы | Тип health check всё ещё EC2 | Задать `--health-check-type ELB` |
| Инстансы застряли в `Pending:Wait`, терминируются через ~1 ч | Lifecycle hook никогда не завершён (heartbeat 3600 с, default ABANDON) | Вызвать `complete-lifecycle-action` CONTINUE или задать DefaultResult CONTINUE |
| System status check failed | Хост/железо AWS | Stop/start для миграции на новое железо (reboot не поможет) |
| Instance status check failed | ОС/сетевая конфигурация инстанса | Reboot или исправление ОС/сети |

## Hello-world

В скилле явного hello-world-сценария нет: скилл ориентирован на эксплуатацию существующего флота, а не на первый запуск. Для запуска одного защищённого инстанса с best-practice-дефолтами скилл сам отсылает к отдельному скиллу `launching-ec2-instance-with-best-practices`.

## Ограничения и guardrails

- Launch configurations deprecated — не использовать для новых ASG.
- ASG без `--health-check-type ELB` не заменяет инстансы, нездоровые по мнению балансировщика.
- IMDSv2: принудительно `HttpTokens=required` в launch templates для блокировки SSRF-кражи credentials; задать account-level default по региону (действует только на новые запуски).
- Предпочитать Session Manager входящему SSH — нет открытого порта 22, нет управления ключами, есть запись CloudTrail о вызовах session API; логирование сессий Session Manager в CloudWatch Logs/S3 по умолчанию выключено — включить, чтобы фиксировать сами команды в сессии.
- Использовать instance profiles, никогда — встроенные (embedded) credentials; роль — по least privilege.
- Шифровать EBS/AMI; для шаринга зашифрованного AMI между аккаунтами — перешифровать под customer-managed KMS key (дефолтный ключ `aws/ebs` шарить нельзя).
- Включить CloudTrail во всех регионах для аудита EC2/ASG/SSM API; алармы на чувствительные действия (изменения security group, `RunInstances`/`TerminateInstances` от неожиданных principals).
- Для публичных веб-флотов — шифрование трафика в пути через ACM-сертификат на HTTPS-listener балансировщика и AWS WAF для защиты в глубину; сама настройка балансировщика/WAF — в `aws-networking`.
- Instance store переживает только reboot; долговечные данные — только на EBS/EFS/S3.
- T3/T3a/T4g в unlimited mode списывают surplus-кредиты при превышении baseline — следить за средним CPU за 24 ч.

## Ссылки на документацию AWS

- AWS EC2 security best practices — https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-security.html
- CIS Benchmarks для гостевой ОС (упоминаются как источник hardening сверх данного руководства).
- Launch configurations (AWS docs, из `references/provisioning.md`) — https://docs.aws.amazon.com/autoscaling/ec2/userguide/launch-configurations.html

## Связи с другими скиллами

- `launching-ec2-instance-with-best-practices` — запуск одного защищённого инстанса (вне этого скилла).
- `setting-up-ec2-instance-profiles` — IAM-роли / instance profiles для EC2.
- `amazon-ec2-image-builder` — построение AMI через Image Builder pipeline.
- `aws-serverless` — Lambda / serverless (вне этого скилла).
- `aws-containers` — ECS/Fargate (вне этого скилла).
- `kubernetes` — EKS/Kubernetes (вне этого скилла).
- `aws-networking` — VPC, подсети, ALB/NLB, endpoints; сборка балансировщика и WAF для публичных флотов.
- `aws-iam` — логика IAM-политик.
- `aws-observability` — CloudWatch dashboards / агент.

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (97 строк) | Корневой документ: описание, критические предупреждения, навигация, workflows, диагностика, безопасность. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v2"}`. |
| `references/instance-selection.md` (63 строки) | Выбор типа инстанса: таблица workload → family (M/T, C, R/X, I, D, P/G, Inf/Trn, Hpc), burstable-кредиты, instance store против EBS. |
| `references/provisioning.md` (85 строк) | Launch templates (вместо deprecated launch configurations), IMDSv2 и hop limit, user data, key pairs и EC2 Instance Connect, placement groups, Elastic IPs. |
| `references/auto-scaling.md` (114 строк) | Создание ASG, health checks (ELB против EC2), scaling policies (step/simple/predictive), instance refresh и rollback, Spot, lifecycle hooks, warm pools. |
| `references/systems-manager.md` (61 строка) | Managed node (instance profile `AmazonSSMManagedInstanceCore` или DHMC), Session Manager без ключей, Run Command, Patch Manager, State Manager. |
| `references/ami-management.md` (52 строки) | Создание custom AMI (`create-image`, `--no-reboot` и риск), retire: deprecate против disable против deregister, шаринг AMI между аккаунтами/регионами. |
| `references/troubleshooting.md` (54 строки) | Диагностика: точная строка ошибки SSH, system против instance status check, capacity против quota, Spot interruptions, бурстинг T-инстансов, остановка сразу после запуска. |
