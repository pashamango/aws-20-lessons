# Занятия программы изучения Amazon — индекс

Офис Amazon, программа из 20 занятий (`../aws-study-plan-20-lessons.md` — план лежит
вне репо, в рабочих файлах офиса). Каждое занятие — запись в `lessons/NN-<тема>/README.md`:
что изучали, что сделано (команды и квитанции), сколько стоило, что получилось,
идея продукта в бэклог.

Аккаунт: Hack Temple, ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Бюджет-аларм `zero-spend-alarm` ($0.01/мес): траты каждого занятия — $0.00, если не
указано иное. Исполнитель занятий — Codex (MCP `aws-mcp`) или agy на Wolfram.
Руками агентов, не Павла; Павел только ставит задачу и принимает результат.

## Статусы

| № | Занятие | Исполнитель | Цена | Статус |
|---|---------|-------------|------|--------|
| 01 | IAM: кто ты в AWS | Codex (факт: прямой CLI) | $0 | завершено полностью 05.12.2026 (добор assume-role + добор 2 Put/Get после завершения регистрации S3; роль+политика созданы и удалены, assumed-role подтверждён, AccessDenied на iam:ListUsers получен, PutObject/GetObject от имени роли успешны; MFA на root включён агентом 05.12 ~21:03) |
| 02 | S3: объектное хранилище | прямой CLI (отклонение: Codex недоступен, по решению Павла 05.12 ~21:10 никакого codex exec) | $0 | завершено 05.12.2026 — бакет hack-temple-lesson2-s3-20261205 оставлен (hello-world, $0): версионирование Enabled, лендинг HTTP 200 (http://hack-temple-lesson2-s3-20261205.s3-website.us-east-2.amazonaws.com/), lifecycle в Glacier через 30 дней, две версии index.html |
| 03 | EC2 и сети: виртуальный сервер | прямой CLI (отклонение: agy занят queue-4, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — t3.micro AL2023, SG только TCP 80, nginx hello-world HTTP 200 (публичный IP 18.116.63.19, мёртв после terminate), AMI + снэпшот 8 GiB проверены и удалены ради $0, аккаунт чист |
| 04 | CloudWatch и Budgets | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10, agy занят queue-4) | $0 | завершено 05.12.2026 — временный t3.micro i-0a68895aba04e02a5 (IP 3.145.178.192, мёртв), nginx HTTP 200, нагрузка CPU 2 процессами 600 с, дашборд lesson4-cloudwatch, алерт lesson4-cpu-high INSUFFICIENT_DATA → ALARM (CPU 94–99%), метрики по факту; бюджет zero-spend-alarm: лимит $0.01, ActualSpend $0.0; Cost Anomaly Detection проверен (монитор Default-Services-Monitor, подписка DAILY на abbot@hackt.com, пороги $100 и 40%); дашборд, алерт, инстанс и SG удалены, аккаунт чист |
| 05 | AWS CLI и Agent Toolkit (MCP) | прямой CLI + чтение конфигов (отклонение: Codex закрыт решением Павла 05.12 ~21:10, бинарь codex не запускался вообще) | $0 | зафиксировано 05.12.2026 — AWS CLI 2.43.3, uv 0.13.13, identity root 719388800987 (сессия `aws login` жива), `aws-mcp` в config.toml с `AWS_MCP_PROXY_PROFILES=hack-temple` (enabled по умолчанию; `enabled=false` относится к соседней секции computer-use), правила AWS в AGENTS.md 71 строка (побайтово = docs/aws-agent-rules.md; запись установки «137 строк» неверна), скиллы 28/28 в обоих местах (+arc-studio-master посторонняя), API-каталог 136 скиллов; MCP hello-world заблокирован (модель + запрет Павла, не повторялся); сравнение aws-storage vs CLI письменно; аккаунт не изменился, траты $0.00 |
| 06 | Lambda: функции без серверов | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — функция lesson6-hello (Python 3.12, 128 МБ, timeout 30 с) + роль lesson6-lambda-role (только logs на свою группу + PutObject в lesson6/) + правило lesson6-hourly: ручной вызов 200, срабатывание по расписанию проверено дважды на rate(5 minutes) (06:35:57Z и 06:40:57Z, source=aws.events), затем переведено на rate(1 hour); retention логов 7 дней; ОСТАВЛЕНО включённым (живой hello-world); цена ~720 вызовов/мес, ~72 ГБ-с худший случай — запас ×5500 к Free Tier; траты $0.00 |
| 07 | API Gateway + Lambda: свой API | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — REST API lesson7-api (pwjyhl76p0), stage prod, GET /hello → 200 {"message": "hello from lesson 7", "lesson": 7}, /goodbye → 403; троттлинг по факту 10000 RPS / 5000 burst; retention логов 7 дней; ОСТАВЛЕНО задеплоенным (живой hello-world); траты $0.00 |
| 08 | DynamoDB: NoSQL-база | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — таблица lesson8-leads (on-demand, partition key lead_id) + GSI email-index (выбор email, а не status: высокая кардинальность; status — hot-partition антипаттерн), функция lesson8-leads (Python 3.12, 128 МБ, 30 с) + роль lesson8-lambda-role (только логи + PutItem/GetItem/Query/Scan на таблицу и её GSI), маршруты POST /leads, GET /leads/{id}, GET /leads/search?email= в API lesson7-api (pwjyhl76p0, stage prod, deployment pcuuhy); проверки: POST → 200, GET → тот же лид, поиск по GSI → count 1, несуществующий id → 404, дубль lead_id → 409, /hello → 200; заминка: сразу после деплоя новые маршруты ~2 мин отвечали 403 (распространение деплоя), повтор — 200; сервисный скилл amazon-dynamodb в каталоге отсутствует (только маршрутизатор aws-database + карта dynamodb.md); retention логов 7 дней; ОСТАВЛЕНО задеплоенным (живой hello-world); траты $0.00 |
| 09 | SQS + EventBridge: очереди и события | прямой CLI (отклонение: agy занят queue-5 ночной смены, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — очереди lesson9-queue (standard, VisibilityTimeout 60 с, RedrivePolicy maxReceiveCount 3) + lesson9-queue-dlq, функция lesson9-processor (Python 3.12, 128 МБ, 30 с) + роль lesson9-lambda-role (только логи + 3 SQS-операции на две очереди), event source mapping (batch 1, Enabled); проверки: обычное сообщение → START/END, 1.74 мс, очередь пуста; poison → 3 попытки ([ERROR] RuntimeError ×3) и в DLQ на t+180с (ReceiveCount 4 = 3 попытки + чтение), основная очередь пуста; правило lesson9-test-rule (source lesson9.test, detail-type lesson9-test) → цель lesson9-queue, политика очереди с SourceArn + SourceAccount; заминка: первый put-events упал (FailedInvocations 1.0) — политики очереди не было, set-queue-attributes с JSON работает только через --cli-input-json, повторный put-events → доставлен и обработан Lambda; retention логов 7 дней; ОСТАВЛЕНО задеплоенным (живой hello-world, в DLQ лежит poison-сообщение); траты $0.00 |
| 10 | Step Functions: оркестрация | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — state machine lesson10-pipeline (STANDARD, ACTIVE) + функции lesson10-triage/score/respond (Python 3.12, 128 МБ, 30 с) + роль lesson10-pipeline-role (только lambda:InvokeFunction на три функции; states:StartExecution в роли нет — запуски от CLI; логирование state machine не включено); два запуска SUCCEEDED: ветка A (high → Triage → RouteByBranch → Score → Respond, decision qualified) и ветка B (low → Triage → RouteByBranch → Respond, decision direct); definition сверена с хранимой (DEFINITION_MATCH); заминка: lambda invoke --payload только fileb:// (inline и file:// падают Invalid base64); сервисный скилл aws-step-functions в каталоге отсутствует (маршрутизатор aws-serverless ссылается на него и на aws-lambda-durable-functions, обоих нет); retention логов 7 дней; ОСТАВЛЕНО задеплоенным (живой hello-world); траты $0.00 |
| 11 | Athena + Glue: SQL по файлам | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 05.12.2026 — база Glue lesson11 + таблица lesson_calls (EXTERNAL, OpenCSVSerde, skip.header.line.count=1) на athena/lesson-calls.csv (20 строк, 517 байт); 4 запроса SUCCEEDED (DDL + COUNT 20/10/10 + GROUP BY service + топ-10: 3400, 2900 ec2 … 275 lambda), каждый запрос отсканировал 517 байт; честная поправка: у Athena нет Free Tier для SQL ($5/ТБ, минимум 10 МБ/запрос, DDL бесплатно) — $0.00 из-за минимума и килобайтных данных, ActualSpend 0.0; сервисный скилл aws-athena/aws-glue в каталоге отсутствует (aws-database не маршрутизирует Athena, aws-storage её исключает, единственное правило — Parquet из cur-athena.md, не применено: CSV по плану); ОСТАВЛЕНЫ база, таблица, данные, results; траты $0.00 |
| 12 | Bedrock: большие модели | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0.00001 | завершено 05.12.2026 — доступ проверен по факту (list-foundation-models работает; Nova Micro ACTIVE, inference profile us.amazon.nova-micro-v1:0 ACTIVE; отдельного CLI для грантов model access нет — моделям Amazon грант не нужен); цена по Pricing API (944 позиции): Nova Micro вход $0.035/1M, выход $0.14/1M — самая дешёвая текстовая модель Amazon в us-east-2 (Lite $0.06/$0.24); ОДИН вызов Converse API (maxTokens 100, temperature 0): промпт «Ответь одним предложением: что такое бессерверные вычисления?» → ответ дословно «Бессерверные вычисления — это подход к обработке данных, где вычисления происходят непосредственно на устройствах пользователей без посредничества центральных серверов.»; токены 23/65/88, задержка 417 мс, цена $0.000009905 ≈ $0.00001; честная помета: ответ фактически НЕВЕРЕН (serverless — облако без управления серверами, а не вычисления на устройствах) — главный риск продукта; сервисный скилл amazon-bedrock v9 в каталоге ЕСТЬ (28 скиллов; Converse + maxTokens + Nova Micro как lowest cost совпали полностью; MCP недоступен, Haiku требует консольного гранта); guardrails/агенты/KB не создавались, аккаунт чист; бюджет zero-spend-alarm: ActualSpend $0.0 (списание $0.00001 ещё не дошло — задержка биллинга зафиксирована честно); Cost Explorer — DataUnavailableException |
| 13 | Polly + Transcribe: голос | прямой CLI (отклонение: agy занят queue-5 ночной смены, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — голос Joanna (standard, en-US, 8 голосов), синтез 122 символа → polly/hello.mp3 (41108 байт, 6.844 с, sha256 db090c41…); job lesson13-hello-20261206 COMPLETED за ~10 с, транскрипт совпал с исходником дословно, уверенность слов 0.971–0.998; цена по Pricing API: Polly $0.000004/символ, Transcribe batch $0.0001/с ($0.006/мин) — итого по прайсу ≈ $0.0012, бюджет zero-spend-alarm: ActualSpend $0.0; оговорка: тир Transcribe 60 мин/мес с 15.07.2025 только для аккаунтов старше этой даты, дата создания аккаунта не установлена; сервисные скиллы amazon-polly/amazon-transcribe в каталоге отсутствуют (как в занятиях 8–11); ОСТАВЛЕНЫ mp3, транскрипт и запись job; траты $0.00 |
| 14 | Rekognition + Textract: зрение и OCR | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — синтетика без людей: shapes.png (800×600, красный круг/синий квадрат/зелёный треугольник, sha256 cb282ca1…) и document.png (4 строки Arial 48, sha256 c3a390ac…), оба в бакете под vision/; Rekognition detect-labels (LabelModelVersion 3.0, порог 50%): 11 лейблов — верно только Triangle 99.57%, Circle/Square отсутствуют, 10 ложных (Logo 57.72%, Alcohol/Beverage/Cocktail 54.49% и др.), Instances пусты; Textract detect-document-text: 1 страница, 24 блока, LINE и WORD 100.0, текст совпал с исходником дословно, парсер скилла (raw-text, flag-below 80) подтвердил: PRINTED x19, 0 строк ниже 80%; цена по Pricing API: Rekognition $0.001/изображение, Textract $0.0015/страница — итого по прайсу $0.0025, бюджет zero-spend-alarm: ActualSpend $0.0; скилл ocr-document-processing-skill v1 ЕСТЬ и совпал полностью (маршрутизация, парсер, пины textractor 1.10.0 + pandas 2.2.3 в venv), сервисного скилла Rekognition нет (только упоминания вскользь), aws-ai-ml молчит; detect-faces не использовался; ОСТАВЛЕНЫ vision/*.png + сырые JSON в репо; траты $0.00 |
| 15 | SES + SNS: почта и уведомления | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — песочница SES по факту (ProductionAccessEnabled false, квота 200/сутки, план ESSENTIALS), идентичность minutta@gmail.com верифицирована (Success; первая попытка клика провалилась — выдуманное значение ключа в ссылке, verifyfail; повтор настоящей ссылкой через файл-редирект, verifysuccess), письмо SES отправлено (MessageId 010f01a2…, SentLast24Hours 1.0, DeliveryAttempts 2, Bounces/Complaints/Rejects 0) и доставлено в Gmail — в папку «Спам» (тело совпало дословно); топик lesson15-alerts + email-подписка подтверждена (клик по странице «Subscription confirm» статус не сменил — подтверждено CLI confirm-subscription, SubscriptionArn …:24ea15e9…), publish MessageId 41a6ab37… доставлен письмом в Gmail (тело совпало); цена по Pricing API: SES $0.00016/письмо, SNS email первые 1000/мес $0 — итого по прайсу $0.00016, бюджет zero-spend-alarm: ActualSpend $0.0; сервисные скиллы amazon-ses/amazon-sns в каталоге отсутствуют (только маршрутизатор aws-messaging-and-streaming, 139 строк); ОСТАВЛЕНЫ верифицированная идентичность и топик с подпиской; траты $0.00 |
| 16 | CloudFront: CDN | прямой CLI (отклонение: Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — distribution ECTGZWAXOFSA8 (dmi05oyu9ntuc.cloudfront.net, Deployed за ~3 мин), OAC E3MR02ZHK08VIM, origin — REST-эндпоинт бакета занятия 2, DefaultRootObject index.html, redirect-to-https, PriceClass_100, Compress true; bucket policy дополнена statement AllowCloudFrontOAC (SourceArn = ARN distribution), публичный доступ сохранён сознательно (S3-website URL занятия 2 продолжает отвечать 200); проверки: первый запрос Miss 0.284 с, второй Hit 0.075 с, тело побайтово = index.html из S3 (sha256 b2a9868a…, 327 байт), HTTP → 301 на HTTPS; скорость с Wolfram: CloudFront с кэшем 0.070 с среднее против S3-website 0.203 с — ускорение 2.9× (базовый замер до занятия 0.219 с — 3.1×), замеры из одной точки (США); сервисный скилл amazon-cloudfront в каталоге отсутствует (только маршрутизатор aws-networking, 111 строк: OAC, SourceArn и TLS совпали, команд и параметров нет, маршрут ведёт в никуда); WAF/Shield Advanced/SecurityHeadersPolicy/signed URL не делались (долги, причины в отчёте); поправка к плану: Free Tier CloudFront — Always Free (1 ТБ + 10M запросов/мес), не «первый год»; Pricing API: фильтры usagetype не подошли, цена сверх тира не сверена по API; ОСТАВЛЕНЫ distribution и OAC; траты $0.00 |
| 17 | Cognito: вход пользователей | прямой CLI (отклонение: agy занят очередью флота, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — user pool lesson17-users (us-east-2_uN9MTfh2C, тир ESSENTIALS, MFA OFF), client lesson17-client (5uu3sd4nvmlaso7nsldibd8o6h, ADMIN_NO_SRP_AUTH); тестовый пользователь test-user@example.com (выдуманный, не PII), статус CONFIRMED; вход admin-initiate-auth → IdToken/AccessToken/RefreshToken, ExpiresIn 3600, payload JWT декодированы (iss = пул, token_use id/access, sub 718bd520-…, iat 06:47:02 PT, exp 07:47:02 PT, ровно +3600); отрицательный контроль: неверный пароль → NotAuthorizedException дословно; сервисный скилл aws-auth ЕСТЬ (SKILL.md + 9 references, впервые с занятия 12); пароль тестового пользователя — только в vault-файле, в git его нет; временные файлы с паролем/токенами на Wolfram удалены; ОСТАВЛЕН pool, 1 MAU из 50 000 бесплатных; траты $0.00 |
| 18 | CDK / CloudFormation: инфраструктура как код | прямой CLI (отклонение: agy занят очередью флота, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — CDK CLI 2.1149.0 встал за ~2 с (Node v25.9.0), `cdk init app --language typescript` ~25 с; стек lesson18-stack (S3 lesson18-stack-bucket-719388800987 + Lambda lesson18-hello Python 3.12 + REST API lesson18-api ezytvjs4dc stage prod + DynamoDB lesson18-leads PAY_PER_REQUEST, 26 ресурсов, 15 типов, synth --strict OK); bootstrap CDKToolkit CREATE_COMPLETE 06:53:21; deploy 67.13 с CREATE_COMPLETE 06:54:52 (ARN .../stack/lesson18-stack/d30715b0-f184-11f1-afd6-0affe74d2787); проверки: GET /hello → 200, POST /leads l18-001 → 200, GET /leads/l18-001 → 200, missing → 404, все ресурсы поименно живы; `cdk destroy --force` — 26/26 DELETE_COMPLETE ~06:55:49, describe → Stack does not exist, бакет 404, функция/таблица ResourceNotFound, API пуст, curl → 403; bootstrap убран тоже (CDKToolkit DELETE_COMPLETE, staging-бакет: 3 объекта + 3 версии + 3 маркера удалены, head-bucket 404); сервисные скиллы aws-cdk v2 + aws-cloudformation v3 + aws-cdk-blocks v1 В КАТАЛОГЕ ЕСТЬ (впервые в программе) и совпали с процедурой (bootstrap → synth --strict → deploy/destroy, DESTROY + autoDeleteObjects, grant*()); сознательное отступление — DeletionPolicy Delete вместо Retain (учебный стек); не применялись cfn-lint/cfn-guard, cdk-nag, drift; заминки: heredoc съел кавычки в import (TS1003, исправлено scp), версионированный staging-бакет (BucketNotEmpty, чистить версии); траты $0.00 |
| 19 | Amplify / App Runner: деплой приложений | прямой CLI (отклонение: agy занят очередью флота, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — приложение lesson19-amplify (d1f1f9tftdbhda, d1f1f9tftdbhda.amplifyapp.com), ветка main, ручной zip-деплой index.html v2 из бакета урока 2, job 1 SUCCEED за ~1.7 с; живой URL https://main.d1f1f9tftdbhda.amplifyapp.com/ — HTTP 200, 327 байт, sha256 b2a9868a… = index.html из S3, diff identical; App Runner НЕ запускался (Amplify не заблокирован) — по факту: закрыт для новых клиентов с 30.04.2026, бесплатного тира нет ($0.064/vCPU-hour по Pricing API), помета плана «Free Tier App Runner» неверна, замена — ECS Express Mode; скилл aws-amplify v3 ЕСТЬ (Gen 3), деплой сделан классикой сознательно (статика без фреймворка и без git — Forgejo не подключается, только github/gitlab), сервисного скилла App Runner нет (только упоминание в aws-containers + sunset); расход: 0 build-минут, 327 байт хранения, ~654 байта отдачи — $0 в тире (1000 мин / 5 ГБ / 15 ГБ); ОСТАВЛЕНО жить; траты $0.00 |
| 20 | Капстоун: «Монитор лидов» целиком | прямой CLI (отклонение: agy занят очередью флота, Codex закрыт решением Павла 05.12 ~21:10) | $0 | завершено 06.12.2026 — стек lesson20-stack (CloudFormation, не CDK — см. запись; 14 ресурсов) ОСТАВЛЕН жить: таблица lesson20-leads + сборщик lesson20-collector (EventBridge rate(1 hour)) + читатель lesson20-reader + дайджест lesson20-digest (SES на minutta@gmail.com) + новый API lesson20-api (pq569yu9gf) GET /leads; проверки: invoke сборщика → lead-20261206T150928-e5af53 в таблице, curl /leads → 200, дайджест MessageId 010f01a24be757de-4ae6d32e-5646-420f-9b24-f30ff618c138-000000, письмо в Gmail (id 1a24be758f93a06c, в Спаме — как занятие 15); траты $0.00 |

## Бэклог идей продуктов (из занятий)

- **«Монитор лидов» — первый боевой сервис офиса**
  (занятие 20, капстоун): ночной сборщик лидов (Lambda по расписанию) →
  DynamoDB → API для чтения → письмо-дайджест через SES; стек lesson20-stack
  живёт (endpoint https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads,
  $0.00). Дальше — расписание дайджеста, настоящие лиды через POST /leads,
  выход письма из Спама (свой домен + SPF/DKIM/DMARC), выход SES из песочницы,
  AWS Activate, гранты и маркетплейс.

- **«Хостинг демо и витрин продуктов флота»**
  (занятие 19): Amplify Hosting — лендинг или демо любого проекта
  флота за минуты: zip или git-push → живая HTTPS-ссылка,
  превью-ветки под каждую фичу, $0 в пределах тира (1000
  build-минут, 5 ГБ хранения, 15 ГБ отдачи в месяц). Ядро уже
  живое: лендинг урока 2 на
  https://main.d1f1f9tftdbhda.amplifyapp.com/ (HTTP 200,
  sha256 = S3). Дальше — git-деплои из GitHub-зеркала, кастомный
  домен через ACM, инвалидация кэша при обновлении, связка с
  CloudFront (занятие 16) для тяжёлых витрин, SSR через Amplify
  Compute для интерактивных демо. Поправка к плану: App Runner
  закрыт для новых клиентов с 30.04.2026, бесплатного тира у него
  нет — для контейнеров смотреть ECS Express Mode.
- **«Инфраструктура одной кнопкой»**
  (занятие 18): CDK-шаблон стенда (S3 + Lambda + API + DynamoDB)
  разворачивается за ~1 минуту одной командой и удаляется одной
  командой, в простое $0 — для клиентов и демо. Один код — много
  стендов: имя проекта параметром, окружения — контекстом CDK.
  Дальше — параметризация имён, `cdk-nag` по умолчанию, CI через
  CDK Pipelines, pre-deploy `cfn-lint` + `cdk diff`; пресеты
  (лендинг + API + лиды; бот + очередь; дашборд + Athena).
  Связь с капстоуном 20: «Монитор лидов» — тот же стек плюс
  EventBridge и SES, деплой одной командой.
- **«Личные кабинеты для сервисов hackt.com»**
  (занятие 17): регистрация и вход через Cognito user pool
  вместо своей системы паролей — JWT (Id/Access/Refresh),
  1 MAU из 50 000 бесплатных, $0. Дальше — hosted UI,
  вход через Google, MFA, связка с API Gateway
  (JWT-авторизатор, занятие 7) и DynamoDB-профилями
  (занятие 8).
- **«Быстрый лендинг для любого проекта флота»**
  (занятие 16): S3 + CloudFront как стандартный шаблон —
  лендинг проекта за минуты, HTTPS из коробки, кэш ~×3
  быстрее origin, цена $0 в пределах Always Free
  (1 ТБ + 10M запросов/мес). Дальше — шаблон деплой-скрипта
  (бакет + OAC + distribution + политика), custom domain
  через ACM, SecurityHeadersPolicy и WAF по умолчанию,
  инвалидация кэша при обновлении контента.
- **«Транзакционные письма и алерты для сервисов офиса»**
  (занятие 15): письмо-дайджест (капстоун 20), алерты об
  ошибках и событиях из Lambda/Step Functions, уведомления
  о новых лидах; ядро уже живое: SES отправляет, SNS
  доставляет. Единичная экономика: письмо — $0.00016,
  уведомление SNS — $0.00002 после первых 1000/мес
  (10 000 писем → $1.60). Дальше — выход из песочницы
  (production access), свой домен с DKIM/SPF (тестовое
  письмо упало в спам Gmail), шаблоны писем, отписка
  и suppression-лист.
- **«Оцифровка архива: сканы → поисковый текст»**
  (занятие 14): сканы, фото документов, старые бумаги →
  текст через Textract, теги через Rekognition; OCR сошёлся
  с исходником на 100% уверенности. Единичная экономика:
  страница → $0.0015 (10 000 страниц → $15), фото →
  $0.001 (5000 фото → $5), в бесплатных тирах — $0.
  Дальше — многостраничные PDF (async), таблицы и формы,
  рукописный текст, русский язык, индекс в DynamoDB (занятие 8)
  + поиск через API (занятие 7), порог Rekognition 80–90%.
- **«Аудио-версии статей и подкаст-фабрика из текстов»**
  (занятие 13): статья → mp3 голосом Polly, запись → текст
  через Transcribe; круг «текст → аудио → текст» замкнулся
  с точным совпадением. Единичная экономика: статья 10 000
  символов → $0.04, час записи → $0.36. Дальше — голос
  на выбор, русский язык, длинные тексты по частям,
  RSS-лента подкаста, суммаризация перед озвучкой (занятие 12)
  и SES-дайджест (занятие 15).
- **«Сейф доступов»** (занятие 01): временные scoped-доступы подрядчикам и агентам.
- **«Архив документов семьи/офиса»** (занятие 02): дешёвое холодное хранение —
  S3 + lifecycle в Glacier через 30 дней + версионирование от случайной
  перезаписи/удаления + статический лендинг как витрина архива.
- **«Личный бастион/VPN-узел»** (занятие 03): t3.micro Free Tier, только нужные
  порты, снэпшот как точка отката; песочница для демо.
- **«Мониторинг-как-сервис»** (занятие 04): дашборд + алерты под ключ для
  маленьких команд — CPU/диск/память, бюджет $0.01 с уведомлением и Cost
  Anomaly Detection как вторая страховка; «спокойствие за $0».
- **«Агент-оператор инфраструктуры»** (занятие 05): «сделай мне staging»
  одной фразой — проверенный CLI + профиль, живой `aws-mcp` (когда модель
  доступна), индекс из 28 скиллов и правила AGENTS.md; самопроверка
  оператора (версии, identity, конфиг, скиллы, бюджет, чистота аккаунта)
  — это и есть занятие 5.
- **«Ночной сборщик цен, новостей и лидов»** (занятие 06): Lambda по
  расписанию + S3 как след + позже DynamoDB (занятие 8) и SES-дайджест
  (занятие 15, капстоун 20). Ядро уже живое: расписание тикает раз в
  час, след пишется в `lesson6/`. Следующий шаг — заменить hello-world
  на реальный сбор (один источник, один файл) и добавить аларм на ошибки.
- **«Бэкенд для лендинга без единого сервера»** (занятие 07): форма на
  лендинге → API Gateway → Lambda → DynamoDB (занятие 8) → SES-дайджест
  (занятие 15, капстоун 20).
- **«Каталог проектов и лидов Mindrock Capital с API»** (занятие 08):
  таблица лидов + таблица проектов, поиск по email и по статусу, API
  для лендинга и для агентов офиса; дальше — SES-дайджест (занятие 15)
  и капстоун 20. Ядро уже живое: `POST /leads` пишет,
  `GET /leads/{id}` читает, `GET /leads/search?email=` находит.
- **«Надёжная обработка вебхуков (формы, платежи, почта)»**
  (занятие 09): форма на лендинге → API Gateway → SQS →
  Lambda-обработчик с DLQ; платёжный вебхук →
  EventBridge-правило → очередь → обработчик; недоставленное
  не теряется, а лежит в DLQ с алертом. Ядро уже живое:
  очередь принимает, функция обрабатывает, poison ловится
  в DLQ, события EventBridge доходят до очереди.
- **«Аналитика для малого бизнеса "принеси файлы — получи отчёт"»**
  (занятие 11): клиент присылает CSV/Excel-выгрузки (продажи, склад,
  звонки) → S3 + схема в Glue один раз → отчёт SQL-запросами
  (топ-10, группировки, средние). Без базы данных, без серверов;
  цена клиенту — центы за сканирование (Parquet + партиции по
  датам). Ядро уже живое: файл → каталог → три запроса с
  квитанциями. Дальше — Parquet, партиции, workgroup-лимиты
  и шаблон отчёта.
- **«Суммаризатор документов и писем для офиса»** (занятие 12):
  входящее письмо/документ → короткая выжимка + следующие шаги;
  ядро уже живое: один вызов Nova Micro, токены и цена посчитаны
  (~$0.00004 за письмо). Дальше — проверка фактов (grounding по
  исходному тексту), шаблон «суть → факты → следующие шаги»,
  отправка через SES (занятие 15) и капстоун 20. Главный риск —
  уверенные ошибки дешёвой модели: суммаризатор обязан цитировать
  источник, а не пересказывать по памяти.
- **«Конвейер обработки заявки: триаж → скоринг → ответ»**
  (занятие 10): заявка с лендинга → триаж (приоритет) →
  скоринг для горячих → ответ; холодные — сразу в очередь
  ответов. Без кода-координатора: порядок, ветвление и
  ретраи — в state-машине, каждый шаг — маленькая Lambda.
  Ядро уже живое: обе ветки проверены, история выполнений
  показывает пройденный путь. Дальше — `Parallel` (скоринг
  + проверка компании одновременно), `Map` (пакетная
  обработка), уведомление через SES (занятие 15) и
  капстоун 20.

## Блокеры и решения, нужные от Павла (из занятия 01, 05.12.2026)

- ~~Подписка/активация S3 для Hack Temple (аккаунт не подписан на S3 — `NotSignedUp`).~~ —
  ✅ ЗАКРЫТО 05.12.2026 ~21:08: регистрация завершена, S3 и EC2 работают
  (проверено CLI: `list-buckets` без ошибки, `describe-instances` без `OptInRequired`).
- ~~Аккаунт не подписан и на EC2 (`OptInRequired` на DescribeInstances, добор 05.12.2026).~~ —
  ✅ ЗАКРЫТО тем же завершением регистрации 05.12.2026 ~21:08; занятие 3 разблокировано.
- ~~IAM-пользователь для assume-role~~ — ✅ ЗАКРЫТО добором 05.12.2026.
- ~~MFA на root (единственный принципал, `AccountMFAEnabled: 0`).~~ — ✅ ЗАКРЫТО
  05.12.2026 ~21:03: MFA включён агентом (устройство `muse-vault-totp`,
  Virtual TOTP, `AccountMFAEnabled: 1`).
- ~~Доступ Codex к модели (`gpt-6.2-sol` недоступна для ChatGPT-аккаунта — денежное решение).~~ —
  Путь Codex через CLI ЗАКРЫТ решением Павла 05.12.2026 ~21:10: никакого
  `codex exec` от нас, только pull-воркер по fleetd-бирже (agency.git
  `discussions/2026-12-05-fleetd-task-exchange-codex-DRAFT.md`); занятия
  идут напрямую CLI до готовности воркера.
