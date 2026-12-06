# Занятие 20. Капстоун «Монитор лидов» — полный отчёт

Дата: 06.12.2026. Аккаунт: 719388800987, регион us-east-2, профиль `hack-temple`.
Исполнитель: прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована). Сессия AWS CLI
свежая (повторная аутентификация 06.12 ~06:37, живёт ~12 часов).

## 1. Сравнение с планом капстоуна

| Пункт плана | По факту | Совпало? |
|---|---|---|
| Всё вместе: S3 + Lambda + EventBridge + DynamoDB + API Gateway + SES | Lambda + EventBridge + DynamoDB + API Gateway + SES; S3 в стек не входит | Частично (см. §2) |
| Стек через CDK | Стек через чистый CloudFormation (`template.yaml`) | Иначе, сознательно (§2) |
| Ночной сборщик (Lambda по расписанию) → DynamoDB | Сборщик `lesson20-collector`, EventBridge `rate(1 hour)`, ENABLED | Да (час вместо «ночной» — как занятие 6) |
| API для чтения | Новый REST API `lesson20-api`, GET /leads, stage prod | Да (новый API, не маршрут на lesson7-api) |
| Письмо-дайджест через SES | `lesson20-digest` → SES на верифицированный адрес | Да |
| Деплой одной командой, демо | `create-stack` одной командой, ~2 мин; демо — §6 | Да |
| Первый боевой сервис курса; дальше Activate, гранты, маркетплейс | Стек ОСТАВЛЕН жить | Да |
| Цена $0 в пределах Free Tier | ActualSpend $0.0 (бюджет $0.01) | Да |

## 2. Что сделано иначе и почему

1. **CDK → CloudFormation.** CDK доказан занятием 18 (synth, bootstrap, deploy,
   destroy). Чистый CloudFormation даёт тот же стек одной командой, но без
   bootstrap-стека CDKToolkit и версионированного staging-бакета (в занятии 18
   его чистка — отдельный шаг с `BucketNotEmpty`). Шаблон в git, деплой
   воспроизводим без Node/TS. Выбор зафиксирован.
2. **S3 не в стеке.** Лидам файловое хранилище не нужно: данные — в DynamoDB,
   письмо — текст SES. S3 покрыт занятиями 2 и 16 и не дублируется ради галочки.
3. **Дайджест — ручной вызов, не по расписанию.** Сборщик — каждый час;
   дайджест запускается вручную (демо). Ежедневное расписание дайджеста —
   первый пункт бэклога сервиса.
4. **API — новый (`lesson20-api`, pq569yu9gf), а не маршрут на `lesson7-api`.**
   Капстоун — отдельный сервис со своим жизненным циклом; API занятия 7
   остаётся нетронутым hello-world.
5. **Исполнитель — прямой CLI**, как в занятиях 2–16, 18–19.

## 3. Стек

- Имя: `lesson20-stack`
- StackId: `arn:aws:cloudformation:us-east-2:719388800987:stack/lesson20-stack/b8a9bf40-f186-11f1-96a6-023893a1fa8d`
- Шаблон: `template.yaml` (257 строк), валидация `validate-template` — OK.
- Деплой: `create-stack --capabilities CAPABILITY_NAMED_IAM` 06.12 15:07:14Z →
  `CREATE_COMPLETE` 15:09:17Z. Ресурсов: 14, все `CREATE_COMPLETE`.
- ⚠️ Расхождение с текущим шаблоном (читателю — обязательно к учёту):
  в исходном прогоне `--parameters` не передавался — тогдашний
  `template.yaml` содержал значение по умолчанию для `DigestEmail`,
  поэтому деплой прошёл без него. В текущем `template.yaml` значения
  по умолчанию нет (раздел `Parameters`), параметр обязателен:
  повтор деплоя — только с
  `--parameters ParameterKey=DigestEmail,ParameterValue=<свой верифицированный SES-адрес>`
  (полная команда — в README того же занятия). Сам адрес дайджеста
  исходного прогона в протоколе не зафиксирован, поэтому здесь
  приведён только плейсхолдер, а не значение.
- Ресурсы (все с префиксом `lesson20-`):
  - `Lesson20LeadsTable` — DynamoDB `lesson20-leads`, PAY_PER_REQUEST, PK `lead_id` (S)
  - `Lesson20CollectorFunction` — Lambda `lesson20-collector`, python3.12, 128 МБ, 30 с
  - `Lesson20ReaderFunction` — Lambda `lesson20-reader`, python3.12, 128 МБ, 30 с
  - `Lesson20DigestFunction` — Lambda `lesson20-digest`, python3.12, 128 МБ, 30 с
  - `Lesson20CollectorRole` / `Lesson20ReaderRole` / `Lesson20DigestRole` — IAM,
    least-privilege: логи только на свою группу + PutItem (сборщик) / Scan+Query+GetItem
    (читатель) / Scan + ses:SendEmail/SendRawEmail (дайджест, Resource `*` — ограничение
    SES: SendEmail не поддерживает resource-level permissions)
  - `Lesson20CollectorRule` — EventBridge `lesson20-collector-hourly`, `rate(1 hour)`, ENABLED
  - `Lesson20CollectorInvokePermission` — events.amazonaws.com → collector
  - `Lesson20Api` — REST API `lesson20-api`, REGIONAL
  - `Lesson20ApiLeadsResource` — `/leads`; `Lesson20ApiGetLeads` — GET, AWS_PROXY → reader
  - `Lesson20ApiReaderPermission` — apigateway.amazonaws.com → reader (только GET /leads)
  - `Lesson20ApiDeployment` — stage `prod`
- Выходы стека: `ApiEndpoint=https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads`,
  `TableName=lesson20-leads`, `CollectorFunction=lesson20-collector`, `DigestFunction=lesson20-digest`.

Код функций — inline (`ZipFile` в шаблоне), без внешних зависимостей (только boto3
из рантайма). Сборщик пишет синтетического лида: `lead_id=lead-<UTC-timestamp>-<6 hex>`,
`source=lesson20-synthetic`, `name=Synthetic Lead`, `created_at=ISO`, `note` — без PII.

## 4. Проверки end-to-end (все квитанции — 06.12.2026, время UTC)

1. `aws lambda invoke --function-name lesson20-collector` → `StatusCode 200`,
   `ExecutedVersion $LATEST`; тело:
   `{"statusCode": 200, "body": "{\"lead_id\": \"lead-20261206T150928-e5af53\", \"created_at\": \"2026-12-06T15:09:28.320289+00:00\"}"}`.
2. `aws dynamodb scan --table-name lesson20-leads` → 1 запись:
   `lead-20261206T150928-e5af53 | 2026-12-06T15:09:28.320289+00:00 | lesson20-synthetic`.
3. `curl https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads` →
   **HTTP 200**, `{"count": 1, "leads": [{"source": "lesson20-synthetic", "note": "Synthetic test lead, no PII (lesson 20 capstone).", "created_at": "2026-12-06T15:09:28.320289+00:00", "lead_id": "lead-20261206T150928-e5af53", "name": "Synthetic Lead"}]}`.
4. `aws lambda invoke --function-name lesson20-digest` → `StatusCode 200`; тело:
   `{"statusCode": 200, "body": "{\"message_id\": \"010f01a24be757de-4ae6d32e-5646-420f-9b24-f30ff618c138-000000\", \"count\": 1}"}`.
   SES `SentLast24Hours` после отправки: 1.0. SES — песочница
   (`ProductionAccessEnabled false`, квота 200/сутки), идентичность
   Верифицированный адрес — `VerificationStatus SUCCESS` (с занятия 15).
5. Gmail (проверено чтением почты): письмо найдено —
   id `1a24be758f93a06c`, 06.12 15:09:42 UTC, от верифицированного адреса,
   тема `Leads Monitor digest: 1 lead(s) (lesson 20)`, тело полностью:
   `Leads Monitor — digest (lesson 20 capstone) / Leads in lesson20-leads: 1 /
   - lead-20261206T150928-e5af53 | 2026-12-06T15:09:28.320289+00:00 | lesson20-synthetic`.
   Оговорка: письмо в папке **«Спам»** (поиск в обычной выдаче не нашёл, нашёлся
   через `in:spam` / `in:anywhere`) — та же картина, что у SES-письма занятия 15.
   Доставка подтверждена чтением тела; причина — Gmail не доверяет новому
   SES-отправителю с gmail-адреса; лечение — свой домен + SPF/DKIM/DMARC (бэклог).
6. `aws events describe-rule --name lesson20-collector-hourly` →
   `ENABLED  rate(1 hour)`.

Помета редактора о расхождении invoke, историческая
запись выше не переписывается: в исходном прогоне вызовы даны
без `--payload` и без файла вывода (`aws lambda invoke
--function-name lesson20-collector` / `lesson20-digest`, пп. 1
и 4 выше). Каноническая форма для читателя — в README того же
занятия: `aws lambda invoke --function-name lesson20-collector
--payload '{}' /tmp/lesson20-payload-out.json --profile hack-temple --region us-east-2` (и аналогично для digest). `--payload
'{}'` — минимальный пустой JSON (обе функции вход не читают),
`/tmp/lesson20-payload-out.json` — файл вывода для читателя, чтобы тело ответа
сохранялось, а не уходило в stdout.

Живой прогон формы `--payload '{}'` (06.12.2026 ~15:03 PT):
`aws lambda invoke --function-name lesson20-collector --payload '{}' /tmp/lesson20-payload-out.json`
→ `StatusCode: 200`, `ExecutedVersion: $LATEST`, exit 0; тело ответа:
`{"statusCode": 200, "body": "{\"lead_id\": \"lead-20261206T230358-44a8ef\", \"created_at\": \"2026-12-06T23:03:58.696369+00:00\"}"}`;
запись подтверждена `get-item` (`lead-20261206T230358-44a8ef` в таблице),
счёт таблицы после вызова — 9. Форма, падавшая в занятии 10 с
`Invalid base64` при большем JSON, с минимальным `'{}'` здесь
сработала. Временный файл вывода удалён после проверки.

## 5. Цена — математика $0

Бюджет `zero-spend-alarm` ($0.01/мес, регион us-east-1): **ActualSpend $0.0**,
проверено после всех вызовов 06.12.2026. По сервисам (прогноз на месяц):

| Сервис | Использование | Free Tier | Цена |
|---|---|---|---|
| Lambda (3 функции) | ~720 вызовов сборщика/мес (1/час) + демо; 128 МБ, ~0.2 с → ~20 ГБ-с/мес | 1M вызовов + 400 000 ГБ-с/мес | $0 |
| DynamoDB on-demand | ~720 записей/мес + сканы демо; байты данных | 25 ГБ хранения + 25 RCU/WCU | $0 |
| API Gateway REST | десятки вызовов | 1M вызовов/мес (12 мес) | $0 |
| EventBridge | 720 событий/мес (rate) | тарификация $1.00/1M событий → $0.00072/мес | $0.00 (округление) |
| SES | ~1 письмо/день при ручном дайджесте | $0.10/1000 писем; 62 000/мес бесплатно с EC2/Lambda | $0 |
| CloudFormation | 1 стек | бесплатно | $0 |
| CloudWatch Logs | килобайты логов | 5 ГБ ingestion/мес | $0 |
| **Итого** | | | **$0.00** |

Честная помета: EventBridge — единственный сервис без нулевого тира на
пользовательские события, но 720 событий/мес стоят $0.00072 и в бюджете
отражаются как $0.00.

## 6. Демо для проверки

1. `curl https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads` — живой
   JSON со списком лидов; каждый час таблица пополняется новым синтетическим лидом.
2. Письмо-дайджест в Gmail: тема `Leads Monitor digest: 1 lead(s) (lesson 20)`,
   MessageId `010f01a24be757de-4ae6d32e-5646-420f-9b24-f30ff618c138-000000`
   (папка «Спам» — см. оговорку в §4.5).
3. Один `template.yaml` → 14 ресурсов; деплой одной командой.
   Удаление стека — не часть прохождения и не часть демо, а только
   очистка (команда — в README занятия, раздел «Очистка»,
   с предупреждением: удаляются все 14 ресурсов, включая таблицу
   с лидами).
4. Дальше: первый боевой сервис курса — разбор после программы (AWS Activate,
   гранты, маркетплейс).

## 7. Живые hello-world не тронуты (проверка 06.12.2026)

- CloudFront занятия 16: `ECTGZWAXOFSA8`, `Deployed`, `dmi05oyu9ntuc.cloudfront.net`, curl 200.
- Cognito занятия 17: user pool `us-east-2_uN9MTfh2C`, имя `lesson17-users`, на месте.
- Amplify занятия 19: приложение `lesson19-amplify`, `d1f1f9tftdbhda`,
  `d1f1f9tftdbhda.amplifyapp.com`, curl на `https://main.d1f1f9tftdbhda.amplifyapp.com/` — 200.
- Следа стека занятия 18 нет: `describe-stacks --stack-name lesson18-stack` →
  `ValidationError: Stack with id lesson18-stack does not exist` (удалён в занятии 18).
- Других стеков в `CREATE_COMPLETE`/`UPDATE_COMPLETE` до деплоя не было
  (список пуст) — капстоун единственный живой стек аккаунта.

## 8. Бэклог сервиса (первый боевой сервис курса)

- Расписание дайджеста (EventBridge раз в сутки).
- Настоящие лиды: POST /leads (приём, как в занятии 8) вместо синтетики.
- Вывести письмо из Спама: свой домен-отправитель + SPF/DKIM/DMARC.
- Выход SES из песочницы (production access) — только по решению.
- Следующий круг после программы: Activate, гранты, маркетплейс.
