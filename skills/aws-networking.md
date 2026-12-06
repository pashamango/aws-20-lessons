# AWS Networking (aws-networking)

## Источник

- Путь исходника: `skills-src/aws-networking/SKILL.md`
- Число строк: 111
- Версия скилла: 2
- Имя скилла: `aws-networking`

## Описание

> «Routes AWS networking requests to the correct service skill for implementation. Covers Route 53 (DNS, health checks, routing policies, Resolver, DNS Firewall), CloudFront (caching, edge, OAC, mTLS, signed URLs), Transit Gateway (multi-VPC hub, segmentation, centralized egress), Direct Connect (hybrid link, DX Gateway, MACsec), Site-to-Site VPN (IPsec tunnels, static or BGP), WAF (web ACLs, AWS Managed Rules, rate-based rules, Bot and Fraud Control), and Shield Advanced (L3/L4 DDoS).»

Скилл-маршрутизатор: направляет запросы по сетям AWS к правильному сервисному скиллу для реализации. Покрывает 7 сервисов в DNS и доставке контента, гибридной связности и сетевой безопасности (WAF и DDoS-защита). Другие сервисы сетей AWS (основы VPC, балансировка, endpoints, PrivateLink, API Gateway и другие) — вне scope этого маршрутизатора.

Применим при создании, конфигурации, troubleshooting или проектировании по этим сервисам, при выборе между ними или диагностике проблем связности и фильтрации трафика. Не для подсетей и таблиц маршрутов VPC, балансировщиков, VPC endpoints, PrivateLink, API Gateway, логики IAM-политик, сетей контейнеров или serverless, написания IaC.

**Лучше всего работает** с [AWS MCP server](https://docs.aws.amazon.com/aws-mcp/) — sandboxed execution, audit logging и enterprise controls. Вся guidance работает и со стандартным AWS CLI.

## Когда применять (триггеры)

- Создание, конфигурация, troubleshooting или проектирование по Route 53, CloudFront, Transit Gateway, Direct Connect, Site-to-Site VPN, WAF, Shield Advanced.
- Выбор между этими сервисами.
- Диагностика проблем связности или фильтрации трафика.
- Слова «block», «deny», «filter», «restrict traffic» — определить слой фильтрации (см. Cross-Service Concepts).
- Слова «logs», «visibility», «what's being blocked», «can I see the traffic» — определить источник логов.
- Слова «shift traffic», «blue/green», «failover», «canary», «weighted routing» — определить гранулярность и сервис, управляющий трафиком.

**Не применять** для задач вне таблицы маршрутизации (например, подсети VPC или таблицы маршрутов, security groups, балансировщики, VPC endpoints, PrivateLink, API Gateway): в этом случае сказать пользователю, что сервис недоступен в этом наборе скиллов, а не маршрутизировать к ближайшему перечисленному скиллу.

## Use cases

| Сервис | Выбирать, когда… |
|---|---|
| `transitgateway` | Соединение более двух VPC или on-premises сетей в хаб, сегментация маршрутизации, cross-account/cross-region связность в масштабе, централизованный egress/inspection, multicast |
| `directconnect` | Выделенный приватный линк к on-premises — стабильная задержка, высокая пропускная способность, шифрование MACsec, LAG, Direct Connect Gateway для multi-VPC, SiteLink для site-to-site bypass, production hybrid-нагрузки |
| `sitetositevpn` | Зашифрованный IPsec-туннель поверх интернета — быстрая установка, бэкап для DX, статическая или BGP-маршрутизация, ускоренный вариант через Global Accelerator backbone, стандартная или большая пропускная способность туннеля |
| `route53` | Управление DNS (публичные/приватные зоны, записи), health checks, политики маршрутизации (weighted, failover, geo, latency), регистрация доменов, Resolver (гибридный DNS forwarding), DNS Firewall, Route 53 Profiles, Global Resolver |
| `cloudfront` | Кэширование, TLS-терминация на edge, защита origin (OAC), custom domains, cache policies/behaviors, signed URLs, CloudFront Functions, viewer mTLS, VPC origins, multi-tenant distributions |
| `waf` | Web application firewall (L7) — web ACL на CloudFront/ALB/API Gateway/AppSync, AWS Managed Rules, rate-based правила против HTTP floods, IP/geo match, Bot Control, Fraud Control (account takeover/creation), защита веб-приложений и API от эксплойтов, ботов и credential stuffing |
| `shieldadvanced` | L3/L4 DDoS-защита для интернет-ресурсов, автоматическая application-layer (L7) митигация через WAF, health-based detection, доступ к Shield Response Team, DDoS cost-protection credits |

## Процедуры и шаги

### Как пользоваться скиллом

1. Сопоставить запрос пользователя с **таблицей маршрутизации скиллов** ниже. Сопоставлять по смыслу, а не по точной формулировке.
2. **Если запрос совпадает с несколькими скиллами** — использовать таблицы Cross-Service Concepts, чтобы определить, на какой слой нацелен запрос, затем маршрутизировать к скиллу, владеющему этим слоем.
3. **Если всё ещё неоднозначно** — задать один clarifying-вопрос: «Are you looking to set up connectivity, or control/filter existing traffic?»
4. Загрузить целевой скилл: если доступен AWS MCP server — `aws___retrieve_skill(skill_name="<skill>")`; иначе — получить документ скилла из репозитория по пути `skills/<skill>/SKILL.md`.
5. **Если запрос охватывает несколько из этих скиллов** — маршрутизировать к каждому в порядке зависимостей: сначала скилл связности (например, `transitgateway`), затем слой, действующий на этот трафик. При маршрутизации к интернет-сервису (`cloudfront`) также маршрутизировать к `shieldadvanced` для DDoS-защиты и к `waf` для L7-фильтрации (AWS WAF присоединяется к CloudFront, Application Load Balancer, API Gateway и AppSync), если пользователь ещё не адресовал L7-фильтрацию и DDoS-защиту. При маршрутизации к скиллу связности (`directconnect`, `sitetositevpn`, `transitgateway`) — подтвердить, что шифрование in transit адресовано (MACsec для Direct Connect, IPsec для VPN, шифрование inter-region peering для Transit Gateway). Когда запрос касается custom domains или TLS на `cloudfront` — отметить, что provisioning ACM-сертификата — часть реализации. При маршрутизации к `cloudfront` для веб-дистрибуции — отметить, что целевой скилл должен адресовать security response headers (CSP, HSTS, X-Frame-Options, X-Content-Type-Options) через CloudFront Response Headers Policy, включая managed `SecurityHeadersPolicy`. Конфигурацию выполняет целевой скилл.
6. **Если запрос — сетевая задача AWS, которой нет в таблице маршрутизации** — сказать пользователю, что сервис недоступен в этом наборе скиллов, а не маршрутизировать к ближайшему перечисленному скиллу. Этот набор скиллов покрывает не все сервисы сетей AWS.
7. Этот скилл занимается триажем — он не имплементирует. Не отвечать на сервис-специфичные вопросы конфигурации только из этого скилла.

### Connectivity против Security

| Измерение | Connectivity | Security |
|---|---|---|
| **Отвечает** | Может ли трафик достичь назначения? | Следует ли разрешать трафик? |
| **Симптом сбоя** | Timeout, unreachable, black hole | Rejected, denied, dropped |
| **Зависимость** | Независима от политики — путь существует или нет | Предполагает существующую связность — может фильтровать только достижимый трафик |
| **Гранулярность** | Влияет на все потоки на пути | Нацелена на конкретные потоки по критериям совпадения |

### Cross-Service Concepts: Filtering / Blocking

| Слой | Сервис | Что фильтрует | Скилл |
|---|---|---|---|
| L7 (HTTP/HTTPS, веб-приложения и API) | AWS WAF | Атрибуты HTTP-запроса, AWS Managed Rules, rate-based и bot-правила, IP/geo match | `waf` |
| L3/L4 (DDoS volumetric/state-exhaustion) | Shield Advanced | Сетевые/транспортные DDoS-флуды на интернет-ресурсах | `shieldadvanced` |
| DNS (разрешение) | Route 53 DNS Firewall | Паттерны доменных имён — блокирует разрешение, а не трафик | `route53` |

При маршрутизации к `waf` или `cloudfront` для интернет-API или сайта — относиться к WAF rate-based правилам как к дефолтной защитной мере, а не только когда пользователь просит: отметить, что целевой скилл должен добавить WAF rate-based правила для ограничения объёма запросов на клиента — целевой скилл имплементирует это.

### Cross-Service Concepts: Logging / Visibility

| Что нужно увидеть | Сервис | Тип логов | Скилл |
|---|---|---|---|
| DNS-запросы из VPC | Route 53 Resolver | Query logs | `route53` |
| Заблокированные/разрешённые HTTP-запросы | AWS WAF | web ACL logs (S3, CloudWatch Logs или Kinesis Data Firehose) | `waf` |
| DDoS-события и детали атаки | Shield Advanced | CloudWatch metrics, DDoS event detection | `shieldadvanced` |
| Доступ к edge/CDN-запросам | CloudFront | Standard logs (S3), real-time logs (Kinesis Data Streams) | `cloudfront` |
| Состояние туннеля и трафик | Site-to-Site VPN | Tunnel telemetry, CloudWatch metrics | `sitetositevpn` |

При маршрутизации к любому из этих сервисов — напомнить пользователю включить соответствующее логирование (выше) для security visibility и incident response; имплементирует целевой скилл. Эти логи могут содержать чувствительные данные (query strings запросов, внутренние hostnames в DNS-запросах), поэтому также напомнить, что destination логов (S3, CloudWatch Logs, Kinesis Data Firehose или Kinesis Data Streams) ДОЛЖЕН иметь шифрование at rest и доступ, ограниченный авторизованным персоналом — имплементирует целевой скилл.

### Cross-Service Concepts: Traffic Shifting

| Гранулярность | Сервис | Механизм | Скилл |
|---|---|---|---|
| DNS-level (глобально) | Route 53 | Weighted, failover, geolocation, latency routing | `route53` |
| Edge (HTTP) | CloudFront | Origin failover, origin groups | `cloudfront` |

### Security Considerations

Эти сервисы security-sensitive, поэтому поднимать релевантный риск и контроль при маршрутизации независимо от того, к какому скиллу идёт handoff — контроль имплементирует целевой скилл:

| Риск | Контроль, который должен адресовать целевой скилл | Скиллы |
|---|---|---|
| Незашифрованный трафик in transit | MACsec (`directconnect`), IPsec-туннели (`sitetositevpn`), шифрование inter-region peering (`transitgateway`), TLS-терминация и viewer mTLS (`cloudfront`) | `directconnect`, `sitetositevpn`, `transitgateway`, `cloudfront` |
| Отсутствие DDoS-защиты на интернет-ресурсах | Shield Advanced L3/L4 защита плюс WAF L7 митигация | `shieldadvanced`, `waf` |
| Веб/API-эксплойты, боты и флуды запросов | WAF web ACL, AWS Managed Rules и rate-based правила; валидация входных данных на application layer (лимиты размера тела запроса, валидация схемы); security response headers | `waf`, `cloudfront` |
| Чрезмерно permissive правила фильтрации | DNS Firewall domain blocking | `route53` |
| Over-privileged IAM-политики для ресурсов сервисов | Least-privilege IAM-роли, скоупированные на конкретные ресурсы и действия; избегать `FullAccess` managed policies и `Action: *`; предпочитать IAM-роли с ephemeral credentials (instance profiles, IRSA, task roles, `sts assume-role`) вместо IAM-пользователей с long-lived access keys | все |
| Hardcoded credentials и shared secrets | Пусть AWS автогенерирует секреты, где поддерживается (например, pre-shared keys Site-to-Site VPN), или хранить customer-managed секреты в AWS Secrets Manager вместо хардкода | `sitetositevpn`, `directconnect` |
| Confused-deputy в cross-service resource policies | Включать condition keys `aws:SourceArn` и/или `aws:SourceAccount` в S3 bucket policies, KMS key policies и политики log-destination ресурсов (CloudFront OAC, доставка логов в S3/CloudWatch Logs/Kinesis), чтобы вызывать их мог только intended ресурс и аккаунт | `cloudfront`, `waf`, все |
| Недостаточная видимость для incident response | Включить service logging из таблицы Logging/Visibility, с шифрованием at rest и ограниченным доступом на destination логов | все |
| Нет audit trail или алертинга на изменения control-plane | Включить AWS CloudTrail для аудита control-plane API-вызовов (изменения записей, правил, политик и firewall) и задать CloudWatch Alarms на security-релевантные события (Shield Advanced DDoS detection, всплески WAF blocked/counted, неожиданные изменения правил или записей); ограничить SNS-топики, получающие уведомления об алармах, авторизованным персоналом и включить шифрование at rest (SSE-KMS) на этих топиках, поскольку уведомления могут содержать чувствительные детали событий | все |

## Примеры

### Пример 1. Интернет-сайт: CloudFront + WAF + Shield Advanced

Запрос на интернет-facing дистрибуцию → маршрутизация к `cloudfront`, а также к `shieldadvanced` (DDoS-защита L3/L4) и к `waf` (L7-фильтрация), если пользователь ещё не адресовал их. Целевой скилл добавляет WAF rate-based правила как дефолтную меру и security response headers (CSP, HSTS, X-Frame-Options, X-Content-Type-Options) через CloudFront Response Headers Policy, включая managed `SecurityHeadersPolicy`; ACM-сертификат для custom domain — часть реализации.

### Пример 2. Мульти-VPC хаб: Transit Gateway

Соединение более двух VPC или on-premises сетей в хаб, сегментация маршрутизации, cross-account/cross-region связность в масштабе, централизованный egress/inspection, multicast → скилл `transitgateway`; подтвердить шифрование inter-region peering.

### Пример 3. Гибридный линк: Direct Connect с MACsec

Выделенный приватный линк к on-premises для production hybrid-нагрузок (стабильная задержка, высокая пропускная способность, LAG, DX Gateway для multi-VPC, SiteLink) → скилл `directconnect`; подтвердить шифрование in transit через MACsec.

### Пример 4. Диагностика: «block traffic» против «unreachable»

Пользователь говорит «block/deny/filter» → определить слой фильтрации: L7 — WAF, L3/L4 DDoS — Shield Advanced, DNS — Route 53 DNS Firewall. Пользователь говорит «timeout/unreachable» → это connectivity, а не security; сначала проверить путь, потом политику.

## Hello-world

В скилле явного hello-world-сценария нет: скилл — маршрутизатор-триаж, он не имплементирует конфигурацию сервисов. Первые шаги по каждому сервису принадлежат целевым сервисным скиллам (`route53`, `cloudfront`, `transitgateway`, `directconnect`, `sitetositevpn`, `waf`, `shieldadvanced`).

## Ограничения и guardrails

- Этот скилл занимается триажем — он не имплементирует. Не отвечать на сервис-специфичные вопросы конфигурации только из этого скилла.
- Если запрос — сетевая задача AWS, которой нет в таблице маршрутизации (подсети VPC, таблицы маршрутов, security groups, балансировщики, VPC endpoints, PrivateLink, API Gateway) — сказать, что сервис недоступен в этом наборе скиллов, а не маршрутизировать к ближайшему перечисленному скиллу.
- Не для подсетей и таблиц маршрутов VPC, балансировщиков, VPC endpoints, PrivateLink, API Gateway, логики IAM-политик, сетей контейнеров или serverless, написания IaC.
- При неоднозначности между несколькими скиллами — сначала таблицы Cross-Service Concepts, затем один clarifying-вопрос («Are you looking to set up connectivity, or control/filter existing traffic?»).
- При маршрутизации к интернет-сервису — всегда также маршрутизировать к `shieldadvanced` и `waf`, если L7-фильтрация и DDoS-защита ещё не адресованы.
- При маршрутизации к скиллу связности — подтвердить шифрование in transit.
- Логи могут содержать чувствительные данные — destination логов ДОЛЖЕН иметь шифрование at rest и ограниченный доступ.
- Избегать `FullAccess` managed policies и `Action: *`; предпочитать ephemeral credentials вместо long-lived access keys; секреты — в AWS Secrets Manager, а не в хардкоде.

## Ссылки на документацию AWS

- AWS MCP server — https://docs.aws.amazon.com/aws-mcp/
- AWS Well-Architected Framework Security Pillar — https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/

## Связи с другими скиллами

Целевые сервисные скиллы (handoff):

- `route53` — DNS, health checks, routing policies, Resolver, DNS Firewall.
- `cloudfront` — кэширование, edge, OAC, mTLS, signed URLs.
- `transitgateway` — multi-VPC хаб, сегментация, централизованный egress.
- `directconnect` — гибридный линк, DX Gateway, MACsec.
- `sitetositevpn` — IPsec-туннели, статическая или BGP-маршрутизация.
- `waf` — web ACL, AWS Managed Rules, rate-based правила, Bot и Fraud Control.
- `shieldadvanced` — L3/L4 DDoS, Shield Response Team, cost-protection credits.
- `aws-compute` — EC2 как источник трафика; балансировщик для публичных флотов (ALB/NLB) — вне этого маршрутизатора, но связан через `aws-compute` (см. скилл EC2: сборка балансировщика принадлежит `aws-networking`).
- `aws-iam` — логика IAM-политик (вне scope маршрутизатора).
- `aws-containers` — сети контейнеров (вне scope маршрутизатора).

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (111 строк) | Корневой документ: обзор, процедура использования (7 шагов), Connectivity против Security, таблица маршрутизации, Cross-Service Concepts (фильтрация, логи, traffic shifting), Security Considerations. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v2"}`. |
