# AWS Storage (aws-storage)

## Источник

- Путь исходника: `skills-src/aws-storage/SKILL.md`
- Число строк: 181
- Версия скилла: 2
- Имя скилла: `aws-storage`

## Описание

> «Selects, investigates, and compares AWS object, file, and block storage services, and answers cost, performance, configuration, security, and troubleshooting questions about storage services. Applies when a user asks where to store or archive data based on their usage patterns; which storage service to choose or how two compare; how to migrate data from on-premises or between AWS services; how to protect, replicate, or recover data; how to optimize storage costs; where to deploy shared NFS, SMB, or POSIX file systems; where to store vector embeddings or tabular data; what storage backs enterprise file shares, self-managed databases on EC2, VMware, or stateful containers; or asks what an AWS storage service can do or how it works.»

Скилл выбирает, исследует и сравнивает объектные, файловые и блочные сервисы хранения AWS и отвечает на вопросы о стоимости, производительности, конфигурации, безопасности и troubleshooting хранилищ. Покрывает объектное хранение (S3 General Purpose buckets и их классы хранения, S3 Express One Zone на directory buckets, S3 Tables, S3 Vectors), файловое хранение (Amazon EFS, S3 Files, FSx for Lustre, FSx for NetApp ONTAP, FSx for OpenZFS и FSx for Windows File Server), блочное хранение (типы томов EBS и EC2 instance store) и сервисы перемещения и защиты данных, которые их соединяют (DataSync, Storage Gateway, Transfer Family и AWS Backup). Не даёт советов по базам данных и аналитическим query-движкам.

Работает с AWS MCP server или без него; при наличии рекомендуется [AWS MCP server](https://docs.aws.amazon.com/agent-toolkit/) для проверки актуальных спецификаций и цен; вся guidance работает и со стандартным AWS CLI. Для глубоких задач по одному сервису — маршрутизация к специализированным скиллам из раздела Routing.

## Когда применять (триггеры)

- Пользователь спрашивает, где хранить или архивировать данные по паттернам использования.
- Какой сервис хранения выбрать или как два сервиса сравниваются.
- Как мигрировать данные с on-premises или между сервисами AWS.
- Как защитить, реплицировать или восстановить данные.
- Как оптимизировать стоимость хранения.
- Где развернуть общие NFS, SMB или POSIX файловые системы.
- Где хранить векторные эмбеддинги или табличные данные.
- Какое хранилище стоит за enterprise file shares, self-managed базами на EC2, VMware или stateful-контейнерами.
- Что умеет сервис хранения AWS или как он работает.
- Нагрузки: AI/ML, аналитика, EDA, HPC, медиа, геномика, финансовый трейдинг.

**Не применимо** для SQL query-движков (Athena, Spark, Redshift, EMR), ETL (Glue), стриминга (Kafka, MSK, Kinesis) или управляемых сервисов баз данных (RDS, Aurora, DynamoDB).

## Use cases

### Объектное хранение

| Сервис | Ключевые характеристики | Типовые нагрузки |
|---|---|---|
| S3 General Purpose | Практически безлимитное объектное хранилище, несколько классов хранения от частого доступа до дешёвого архива; lifecycle-правила переводят данные в более дешёвые классы. Региональная доступность. Доступ по REST/HTTP API откуда угодно. | Data lakes и аналитика, backup и archive, ML training data, медиа и content distribution, логи и события, статические сайты и ассеты, регуляторные архивы |
| S3 Express One Zone | Directory buckets в одной AZ, оптимизированы под однозначные миллисекунды задержки для часто доступных latency-sensitive данных. | Масштабное ML-обучение и инференс, Spark/EMR shuffle, ML checkpoints, scratch, загрузка моделей, ETL intermediate data, интерактивная аналитика по hot-партициям, observability и log analytics (hot tier), Kafka tiered storage, медиа и видео-монтаж, высокочастотный транзакционный доступ, кэширование для ML-инференса |
| S3 Tables | Управляемые Apache Iceberg-таблицы на S3 с автоматической компактификацией и оптимизацией запросов. Для структурированных табличных данных, запрашиваемых SQL-движками. | Data lake tables, структурированная аналитика, выходы ETL-пайплайнов, стриминг в таблицы для SQL-анализа, миграция open table format за пределы S3 или self-managed Iceberg на S3 |
| S3 Vectors | Векторное хранение и similarity search на S3 с нативной поддержкой экономичного хранения и запроса векторных эмбеддингов. Та же эластичность, долговечность и доступность, что у S3 General Purpose. | RAG-пайплайны, семантический поиск, рекомендательные системы, дедупликация и matching векторов, anomaly и fraud detection, память AI-агентов, экономичное хранение больших векторных датасетов |
| S3 Metadata | Запрашиваемые метаданные объектов в полностью управляемых read-only Apache Iceberg-таблицах: системные детали, пользовательские метаданные, теги объектов, аннотации. | Бизнес-аналитика, каталогизация контента, data governance и compliance, оптимизация хранения, real-time inference, AI-агенты |

### Файловое хранение

При назывании сервиса ВСЕГДА указывать полное имя (FSx for Lustre, FSx for Windows File Server, FSx for NetApp ONTAP или FSx for OpenZFS). EFS и S3 Files могут монтироваться Lambda и Fargate.

| Сервис | Ключевые характеристики | Типовые нагрузки |
|---|---|---|
| EFS | Классы EFS Standard, EFS Infrequent Access (IA) и EFS Archive, управляемые EFS Lifecycle Management. Serverless elastic NFS без планирования ёмкости, монтируется Lambda, Fargate, EC2, ECS и EKS. Multi-AZ по умолчанию (Regional) или One Zone. | Контейнеры (ECS, EKS, Fargate), cloud-native Linux-приложения, serverless persistent storage, аналитика и ML training data (включая SageMaker), big data, media processing, content management, shared home directories, веб-сервинг, dev/test, редко доступные файловые данные |
| FSx for Lustre | Классы SSD и Intelligent-Tiering (полностью elastic). Параллельная файловая система с очень высокой агрегатной пропускной способностью для массивно-параллельного доступа. | ML и GPU training/inference в масштабе, HPC, геномика и сейсмика, финансовое моделирование, медиа-рендеринг, back-end EDA |
| FSx for OpenZFS | Intelligent-Tiering и SSD, управление данными ZFS (мгновенные writable clones, снапшоты, компрессия, on-demand репликация). Очень низкая задержка и высокий IOPS. Single-AZ и Multi-AZ. S3-API доступ через S3 Access Points for FSx. | Базы данных (включая на EC2), dev/test с быстрыми клонами, миграции ZFS или Linux-NFS, front-end EDA, финансовое моделирование, media processing, latency-sensitive line-of-business приложения |
| FSx for NetApp ONTAP | Полное управление данными ONTAP (SnapMirror, FlexClone, dedup, компрессия, SnapLock WORM, QoS, vscan-антивирус, аудит доступа к файлам). Мультипротокольность: NFS, SMB, iSCSI, NVMe-over-TCP и S3-API через S3 Access Points for FSx. | Миграции enterprise NAS, мультипротокольные среды, общие файловые шары и home directories, бизнес-критичные базы на EC2 (SAP HANA, Oracle, SQL Server), VMware datastores, line-of-business приложения (медицинская визуализация, PLM), front-end EDA, hybrid и DR |
| FSx for Windows File Server | Полностью управляемое SMB-хранилище на Windows Server с AD-идентичностью (Kerberos, NTFS ACL), DFS namespaces, shadow copies, FSRM-квотами; шары доступны также с Linux и macOS. | Windows file/home/department shares, .NET-приложения, Microsoft SQL Server, миграции Windows Server |

### Блочное хранение

| Сервис | Ключевые характеристики | Типовые нагрузки |
|---|---|---|
| EBS | Высокопроизводительный виртуальный диск, подключается к EC2 по сети. Долговечный, изменяемый по размеру SSD или HDD, персистентен независимо от инстанса, снапшоты для бэкапа, time-based snapshot copy, на gp3 производительность независима от ёмкости (подтверждать актуальные лимиты томов). Поддерживает instant volume clones. AZ-scoped. | Базы данных, транзакционные приложения и файловые системы, boot volumes, dev/test, последовательная пакетная обработка, сканирование логов и data warehouse |
| EC2 Instance Store | Физически локальный SSD на хосте — минимальная задержка и максимальная пропускная способность. Эфемерен: данные теряются при остановке инстанса или отказе железа. | Временные scratch-данные, кэши и буферы, которые можно позволить себе потерять |

### Cross-service overlap

| Возможность | Что даёт | Что это |
|---|---|---|
| S3 Files | Делает данные S3 доступными файлоприложениям | Полностью управляемый NFS-доступ к бакету S3, построен на инфраструктуре EFS. Данные остаются в S3 как system of record. File locking, POSIX-права, полный read-write. Выбирать вместо EFS, когда данные уже живут в S3 и нужен файловый доступ наряду с объектным. |
| S3 Access Points for FSx | Делает данные FSx доступными S3-приложениям и сервисам | Открывает данные FSx for NetApp ONTAP или FSx for OpenZFS через S3 API без копирования в бакет. Показывать, когда файловые данные должны дойти до S3-native потребителей или когда serverless/S3-приложениям нужен доступ к данным на FSx. |

## Процедуры и шаги

### Общие правила (применяются ко всем ответам)

1. **Верифицировать актуальные числа.** При доступном AWS MCP server использовать `search_documentation` и `read_documentation` для перекрёстной проверки перед цитированием. Цитируя стоимость — ОБЯЗАТЕЛЬНО прикладывать ссылку на pricing page. Цитируя метрики производительности — ОБЯЗАТЕЛЬНО прикладывать ссылку на product page. Где reference-файл отсылает к документации за актуальным значением — ОБЯЗАТЕЛЬНО получить это значение со связанной страницы перед ответом. Не подменять запомнившуюся цифру и не предлагать приближение или диапазон вместо полученного значения. Если получить значение невозможно — назвать значение, которое не удалось верифицировать, а не цитировать по памяти.
2. **Извлекать соответствующий reference-файл** из раздела Routing перед ответом на вопросы о сервисе. Спецификации, лимиты и возможности меняются часто. НЕ отвечать только по памяти. Показывать в ответе релевантные troubleshooting guidance и gotchas из reference-файлов. Обосновывать рекомендации fit'ом к нагрузке, а не тем, что reference-файл «явно» упоминает нагрузку.
3. **Включать cost implications** при рекомендации сервисов или подходов. Не ждать, пока пользователь спросит. Не сравнивать сервисы только по storage charges; per-object fees, такие как metadata charges, могут материально менять TCO. Для глубокого cost-анализа, мониторинга или оптимизации сверх выбора хранилища — маршрутизация к скиллу `billing-and-cost-management`.
4. **Ясность потребности.** Соответствовать специфичности ответа специфичности запроса. Когда запрос определяет категорию хранения и релевантные сервисы — извлекать информацию и рекомендовать напрямую. Когда запрос не полностью специфицирован — ОБЯЗАТЕЛЬНО упомянуть допущения и ограничения рекомендации и включить дополнительные вопросы, которые подтвердили бы или изменили её. Задавать уточняющие вопросы вместо рекомендации только когда по запросу вообще нельзя определить категорию хранения. Рекомендовать best-fit сервис для нагрузки, даже если он вне scope скилла; релевантные in-scope опции добавить как альтернативы.

### Шаг 1: Классификация намерения

| Намерение | Примеры триггеров | Что это значит |
|---|---|---|
| SELECT | «What should I use?», «Which service?», «Compare Service A vs Service B», «Help me choose», «I want to migrate X to AWS» (описание нагрузки без названного сервиса) | Пользователю нужна помощь в выборе сервиса хранения или подхода |
| INVESTIGATE | «How do I configure Service X?», «Why is Service Y failing?», «What are the limits of Service Z?», «How do I get started with Service X?» (назван конкретный сервис, операционный вопрос) | Пользователь знает, что использует, и нуждается в старте, troubleshooting или операционной помощи |

Неоднозначные случаи: если первичный запрос — рекомендация, это SELECT независимо от контекста. Если нужна помощь в исполнении известного плана — INVESTIGATE.

### Шаг 2a: SELECT-путь

Факторы решения (обязательно использовать для рекомендации, задавая вопросы для заполнения пробелов, которые изменили бы выбор):

1. **Workload Context** — новая нагрузка или миграция существующей? Если миграция — исходная система (NetApp, ZFS, Windows File Server, Lustre, GPFS и т.д.)? Какое приложение/нагрузка будет обращаться к хранилищу? Как обращается (API, файловый протокол, блочное устройство)? Какая ОС/платформа у клиентов? Какая модель данных (структурированная/табличная, векторные эмбеддинги, неструктурированные объекты, файловая система)?
2. **Capacity and Access Patterns** — сколько данных, сколько файлов/объектов, типичные размеры? Последовательный или случайный доступ? Read-heavy, write-heavy или смешанный?
3. **Performance Requirements** — конкретные latency, throughput, IOPS? Ожидаемая конкурентность (число клиентов или compute-нод)?
4. **Durability and Data Protection** — RTO? RPO? Требования compliance retention? Cross-region resilience? Immutability?
5. **Availability** — Multi-AZ или Single-AZ допустим? Колокация со специфичным compute?

Использовать таблицу Storage Options для идентификации сервисов-кандидатов, а не для отсечения сервисов; совпадения ключевых слов со столбцом Common Workloads — не единственные ответы. ОБЯЗАТЕЛЬНО извлечь reference-файлы каждого сервиса-кандидата по разделу Routing. Рекомендуя конкретные сервисы: (1) ОБЯЗАТЕЛЬНО включить ясную аргументацию, привязанную к заявленным требованиям пользователя; (2) ОБЯЗАТЕЛЬНО представить альтернативы, где выбор близок или зависит от неуточнённой информации, объяснив tradeoff.

### Шаг 2b: INVESTIGATE-путь

1. Классифицировать домен вопроса:

| Домен вопроса | Примеры триггеров | Что уточнить |
|---|---|---|
| Migration and Data Transfer | «How do I move my data to AWS?», «Set up DataSync», «Sync from on-premises NFS to EFS» | Исходная система и протокол, сервис назначения, объём данных, сетевой путь в AWS (Direct Connect, VPN, интернет) |
| Data Protection and Resiliency | «Set up backup», «Cross-region replication», «What's my DR strategy?», «RTO under 1 hour» | Сценарий отказа (удаление, повреждение, потеря AZ/региона, compliance hold), цели RTO и RPO, scope репликации (same-region, cross-region, cross-account) |
| Cost and Lifecycle | «Reduce my storage bill», «Right-size my volumes», «Cost optimize», lifecycle rules, tiering | Текущий сервис и конфигурация, частота доступа, объём данных и траектория роста |
| Performance | «My reads are slow», «Throughput bottleneck», «Need more IOPS» | Наблюдаемое против требуемого (latency, IOPS, throughput), паттерн доступа, подозреваемый bottleneck — хранилище, compute или сеть |
| Security and Compliance | «Encrypt at rest», «Restrict bucket access», «Meet HIPAA» | Цель безопасности, compliance framework, если есть |
| Configuration and Guidance | «Mount EFS on EKS», «Set up replication», «Does Service X support Y?» | Окружение клиента (ОС, тип compute, VPC/on-premises), целевая операция или функция |
| Troubleshooting | «Getting AccessDenied errors», «Mount is hanging», «Unexpected latency spike», «Why is my lifecycle rule not transitioning?» | Сообщение об ошибке или симптом, что недавно изменилось, что уже пытались |

2. Задавать scoping-вопросы по столбцу «What to clarify» для информации, которой нет в запросе. Где недостающая деталь не изменила бы guidance — отвечать при заявленном допущении, а не ждать новых вопросов.
3. ОБЯЗАТЕЛЬНО извлечь reference-файлы из раздела Routing для всех сервисов-кандидатов.
4. Дать ответ с конкретными actionable guidance, gotchas и ссылками на документацию.
5. Отвечая на вопросы Configuration или Security, ОБЯЗАТЕЛЬНО рекомендовать включить access logging, CloudTrail data events и CloudWatch metrics для observability.

### Безопасность

Безопасность в облаке AWS — высший приоритет, shared responsibility между AWS и клиентом. ОБЯЗАТЕЛЬНО включать security guidance при рекомендации или конфигурации ресурсов хранения. ОБЯЗАТЕЛЬНО всегда рекомендовать шифрование at rest и in transit. Где шифрование at rest опционально или не дефолт — явно советовать включить его при создании, потому что потом это часто неизменяемо. ОБЯЗАТЕЛЬНО рекомендовать скоупинг IAM-политик на авторизованных principals с least-privileged правами. ОБЯЗАТЕЛЬНО рекомендовать condition keys (например, `aws:SourceArn`, `aws:SourceAccount`, `aws:SourceVpc`) в resource policies против cross-service confused deputy attacks. ОБЯЗАТЕЛЬНО рекомендовать шифрование log destinations: AWS KMS для CloudTrail trails и CloudWatch Logs groups, server-side encryption для server access log buckets, AWS KMS для SNS topics. Предпочитать short-lived credentials или IAM-аутентификацию (например, через custom IdP с временными токенами) вместо long-lived SSH-ключей. Где SSH-ключи требуются — enforce rotation policies и хранить приватные ключи в AWS Secrets Manager для поддерживаемых сервисов. ОБЯЗАТЕЛЬНО рекомендовать ограничение inbound-правил security group до самого узкого применимого источника (конкретная client security group или минимальный CIDR). Сервис-специфичные security controls, модели шифрования и ссылки на документацию — в строке Security таблицы Service Information каждого reference; ОБЯЗАТЕЛЬНО прочитать её перед советом по этому сервису.

## Примеры

### Пример 1. SELECT: выбор хранилища для новой нагрузки

Пользователь описывает нагрузку без названного сервиса («что использовать для ML training data?») → классифицировать как SELECT, собрать факторы решения (контекст нагрузки, ёмкость и паттерны доступа, требования к производительности, durability/защита, доступность), извлечь reference-файлы кандидатов (например, S3 General Purpose и S3 Express One Zone для ML), рекомендовать best-fit с аргументацией и альтернативами с tradeoff.

### Пример 2. INVESTIGATE: миграция NFS on-premises в EFS через DataSync

Пользователь знает источник и назначение («Sync from on-premises NFS to EFS») → домен Migration and Data Transfer; уточнить исходную систему и протокол, сервис назначения, объём данных, сетевой путь (Direct Connect, VPN, интернет); извлечь `references/data-movement-and-protection-knowledge.md` и `references/efs-knowledge.md`; дать actionable шаги, gotchas и ссылки.

### Пример 3. S3 Files вместо EFS, когда данные уже в S3

Данные уже живут в S3 и нужен файловый доступ наряду с объектным → S3 Files: полностью управляемый NFS-доступ к бакету, данные остаются в S3 как system of record, file locking, POSIX-права, полный read-write. Выбирать вместо EFS именно в этом случае.

### Пример 4. FSx for NetApp ONTAP для enterprise NAS-миграции

Миграция enterprise NAS с мультипротокольностью (NFS, SMB, iSCSI, NVMe-over-TCP) и управлением данными ONTAP (SnapMirror, FlexClone, dedup, SnapLock WORM) → FSx for NetApp ONTAP; данные при этом доступны S3-потребителям через S3 Access Points for FSx без копирования.

### Пример 5. EBS gp3 для баз данных на EC2

Базы данных, транзакционные приложения, boot volumes → EBS: долговечный, изменяемый по размеру диск, персистентен независимо от инстанса, на gp3 производительность независима от ёмкости; снапшоты для бэкапа, instant volume clones; AZ-scoped. Временный scratch — на EC2 Instance Store.

## Hello-world

В скилле явного hello-world-сценария нет: скилл — маршрутизатор выбора и исследования сервисов хранения (SELECT/INVESTIGATE), а не пошаговый первый запуск одного сервиса. Стартовые процедуры отдельных сервисов — в их reference-файлах (раздел 1. Overview и раздел 3. Troubleshooting каждого knowledge-файла).

## Ограничения и guardrails

- Не отвечать только по памяти: спецификации, лимиты и возможности меняются часто — ОБЯЗАТЕЛЬНО извлекать reference-файл сервиса перед ответом.
- Не цитировать запомнившиеся цифры: стоимость — только со ссылкой на pricing page, метрики производительности — только со ссылкой на product page; если значение не верифицировано — назвать его как непроверенное.
- Не сравнивать сервисы только по storage charges: per-object fees (например, metadata charges) могут материально менять TCO.
- Не давать рекомендации без ясности потребности: при неполной спецификации — упомянуть допущения и ограничения и включить вопросы, которые подтвердили бы или изменили выбор.
- При назывании сервиса ВСЕГДА указывать полное имя (FSx for Lustre, FSx for Windows File Server, FSx for NetApp ONTAP, FSx for OpenZFS).
- Шифрование at rest и in transit — всегда рекомендовать; где шифрование at rest опционально — советовать включить при создании (потом часто неизменяемо).
- Condition keys (`aws:SourceArn`, `aws:SourceAccount`, `aws:SourceVpc`) в resource policies — против confused deputy.
- Не выходить за scope: SQL query-движки (Athena, Spark, Redshift, EMR), ETL (Glue), стриминг (Kafka, MSK, Kinesis), управляемые базы (RDS, Aurora, DynamoDB) — вне этого скилла.
- Каждый knowledge-файл — не полная спецификация: авторитетный источник актуальных спецификаций, лимитов, квот и поведения API — User Guide, API Reference, product page и FAQs соответствующего сервиса.

## Ссылки на документацию AWS

- AWS MCP server / Agent Toolkit — https://docs.aws.amazon.com/agent-toolkit/
- Block, file, and object storage compared — https://aws.amazon.com/compare/the-difference-between-block-file-object-storage/
- Amazon S3 User Guide — https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html
- Amazon S3 API Reference — https://docs.aws.amazon.com/AmazonS3/latest/API/API_Operations_Amazon_Simple_Storage_Service.html
- Amazon S3 product page — https://aws.amazon.com/s3/
- Amazon S3 FAQs — https://aws.amazon.com/s3/faqs/
- Amazon S3 Express One Zone — User Guide (directory buckets) — https://docs.aws.amazon.com/AmazonS3/latest/userguide/directory-bucket-high-performance.html
- Amazon S3 Tables — User Guide — https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables.html
- Amazon S3 Vectors — User Guide — https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-vectors.html
- Amazon S3 Files — User Guide — https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-files.html
- Amazon EFS User Guide — https://docs.aws.amazon.com/efs/latest/ug/whatisefs.html
- Amazon FSx for Lustre User Guide — https://docs.aws.amazon.com/fsx/latest/LustreGuide/what-is.html
- Amazon FSx for NetApp ONTAP User Guide — https://docs.aws.amazon.com/fsx/latest/ONTAPGuide/what-is-fsx-ontap.html
- Amazon FSx for OpenZFS User Guide — https://docs.aws.amazon.com/fsx/latest/OpenZFSGuide/what-is-fsx.html
- Amazon FSx for Windows File Server User Guide — https://docs.aws.amazon.com/fsx/latest/WindowsGuide/what-is.html
- Amazon FSx API Reference — https://docs.aws.amazon.com/fsx/latest/APIReference/
- Amazon EBS User Guide — https://docs.aws.amazon.com/ebs/latest/userguide/what-is-ebs.html
- Amazon EC2 API Reference — https://docs.aws.amazon.com/AWSEC2/latest/APIReference/Welcome.html

## Связи с другими скиллами

- `billing-and-cost-management` — глубокий cost-анализ, мониторинг и оптимизация сверх выбора хранилища.
- `securing-s3-buckets` — безопасность S3.
- `creating-data-lake-table` — использование S3 Tables.
- `migrating-hive-tables-to-s3-tables` — миграция Glue Hive (Parquet) таблицы в S3 Tables через native migration API.
- `storing-and-querying-vectors` — использование S3 Vectors.
- `troubleshooting-s3-files` — troubleshooting S3 Files.
- `troubleshooting-efs` — troubleshooting EFS.
- `querying-aws-s3` — запросы к S3 System Tables.
- `ingesting-into-data-lake` — инжест данных в data lake.
- `finding-data-lake-assets` — поиск ассетов data lake.
- `querying-data-lake` — запросы к data lakes.
- `aws-database` — управляемые базы данных (RDS, Aurora, DynamoDB) — вне scope этого скилла.
- `aws-compute` — EBS и EC2 Instance Store как блочное хранение для EC2.

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (181 строка) | Корневой документ: правила, классификация SELECT/INVESTIGATE, факторы решения, таблицы Storage Options, cross-service overlap, безопасность, routing. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v2"}`. |
| `references/s3-general-purpose-knowledge.md` (39 строк) | Knowledge-карта S3 General Purpose: обзор, Service Information, troubleshooting; gotchas и FAQ, не полная спецификация. |
| `references/s3-express-knowledge.md` (35 строк) | Knowledge-карта S3 Express One Zone: directory buckets, однозначные миллисекунды задержки, обзор/информация/troubleshooting. |
| `references/s3-tables-knowledge.md` (45 строк) | Knowledge-карта S3 Tables: управляемые Apache Iceberg-таблицы на S3, обзор/информация/troubleshooting. |
| `references/s3-vectors-knowledge.md` (43 строки) | Knowledge-карта S3 Vectors: векторное хранение и similarity search на S3, обзор/информация/troubleshooting. |
| `references/s3-files-knowledge.md` (43 строки) | Knowledge-карта S3 Files: NFS-доступ к данным S3, обзор/информация/troubleshooting. |
| `references/efs-knowledge.md` (34 строки) | Knowledge-карта Amazon EFS: elastic NFS, классы хранения, обзор/информация/troubleshooting. |
| `references/fsx-lustre-knowledge.md` (46 строк) | Knowledge-карта FSx for Lustre: параллельная файловая система для HPC/ML, обзор/информация/troubleshooting. |
| `references/fsx-ontap-knowledge.md` (46 строк) | Knowledge-карта FSx for NetApp ONTAP: ONTAP-управление, мультипротокольность, обзор/информация/troubleshooting. |
| `references/fsx-openzfs-knowledge.md` (44 строки) | Knowledge-карта FSx for OpenZFS: ZFS-клоны/снапшоты/компрессия, низкая задержка, обзор/информация/troubleshooting. |
| `references/fsx-windows-knowledge.md` (43 строки) | Knowledge-карта FSx for Windows File Server: управляемый SMB на Windows Server с AD, обзор/информация/troubleshooting. |
| `references/ebs-knowledge.md` (45 строк) | Knowledge-карта Amazon EBS: типы томов, gp3, снапшоты, clones, обзор/информация/troubleshooting. |
| `references/data-movement-and-protection-knowledge.md` (56 строк) | Knowledge-карта перемещения и защиты данных: DataSync, Storage Gateway, Transfer Family, AWS Backup — обзор и сервисы. |
