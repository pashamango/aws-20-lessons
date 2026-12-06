# Занятие 20. Капстоун: «Монитор лидов» целиком

**Исполнитель:** прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md); сессия AWS CLI свежая,
повторная аутентификация 06.12 ~06:37, живёт ~12 часов).
**Дата:** 06.12.2026. **Цена:** $0. **Статус:** завершено с отступлением — стек ОСТАВЛЕН жить,
это первый боевой сервис курса. Отступления: стек собран через CloudFormation, а не CDK;
S3 в стек не входит; дайджест запускается только вручную (см. «Отступления от плана»).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 06 (Lambda), 07–08 (API Gateway + DynamoDB),
  15 (верифицированная SES-идентичность отправителя — дайджест
  уходит с неё; у читателя — своя), 18 (CloudFormation: стеки,
  деплой и удаление одной командой), 04 (бюджет) и 05 (CLI/профиль).
  Шаблон стека — `template.yaml` рядом (257 строк).

## Что изучали

Всё вместе — S3 + Lambda + EventBridge + DynamoDB + API Gateway + SES — как один
сервис, развёрнутый одним стеком одной командой. Цель капстоуна — доказать, что
блоки занятий 2–19 складываются в работающий продукт.

## Выбор стека: CloudFormation, не CDK

План требует «стек через CDK». Сделано иначе — чистый CloudFormation
(`template.yaml`, 257 строк), сознательно:

- CDK уже доказан в занятии 18 (синтез, bootstrap, deploy, destroy — всё
  сработало). Повторять CDK здесь — второй прогон того же доказательства.
- CloudFormation — тот же стек одной командой (`create-stack`), но без
  bootstrap-стека CDKToolkit и staging-бакета, которые пришлось бы чистить
  (урок занятия 18: версионированный staging-бакет, `BucketNotEmpty`).
- Шаблон лежит в git рядом с записью, деплой воспроизводим без Node/TS.
- Оставленный жить стек — чистый: 14 ресурсов, все `lesson20-*`.

## Что развёрнуто (стек `lesson20-stack`)

| Ресурс | Тип | Имя |
|---|---|---|
| Таблица | DynamoDB on-demand, PK `lead_id` | `lesson20-leads` |
| Сборщик | Lambda Python 3.12, 128 МБ, 30 с | `lesson20-collector` |
| Читатель | Lambda Python 3.12, 128 МБ, 30 с | `lesson20-reader` |
| Дайджест | Lambda Python 3.12, 128 МБ, 30 с | `lesson20-digest` |
| Расписание | EventBridge `rate(1 hour)`, ENABLED | `lesson20-collector-hourly` |
| API | REST API, stage `prod`, GET /leads | `lesson20-api` (pq569yu9gf) |
| Роли | IAM, least-privilege на свои ресурсы | `lesson20-*-role` (3 шт.) |

**StackId:** `arn:aws:cloudformation:us-east-2:719388800987:stack/lesson20-stack/b8a9bf40-f186-11f1-96a6-023893a1fa8d`
**Деплой:** `create-stack` 06.12 15:07:14Z → `CREATE_COMPLETE` 15:09:17Z (~2 мин),
14/14 ресурсов `CREATE_COMPLETE`.

**API — новый, не маршрут на lesson7-api.** Капстоун — отдельный сервис со своим
жизненным циклом и своим стеком; API занятия 7 остаётся нетронутым hello-world.
Endpoint: **https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads**

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
Деплой в отчёте дан как `create-stack --capabilities
CAPABILITY_NAMED_IAM` (шаблон — `template.yaml` рядом,
стек `lesson20-stack`, валидация `validate-template` — OK);
полная строка ниже восстановлена из этих зафиксированных
параметров (имя стека, шаблон, capability, регион `us-east-2`,
профиль `hack-temple`) — дословная строка в отчёте не
зафиксирована, поэтому [додумка модели: строка восстановлена по зафиксированным
параметрам; дословный оригинал не сохранился].

⚠️ **Параметр `DigestEmail` обязателен.** В текущем `template.yaml`
(раздел `Parameters`) у него нет значения по умолчанию — без
`--parameters` стек не создастся. Подставьте свой верифицированный
SES-адрес (тот же, что в занятии 15: дайджест уходит с него и на
него). В исходном прогоне `--parameters` не было: тогдашний шаблон
ещё содержал значение по умолчанию, поэтому деплой прошёл без него;
в текущем шаблоне это уже не сработает — см. помету в
[report-full.md](report-full.md) §3.

```bash
aws cloudformation create-stack --stack-name lesson20-stack --template-body file://template.yaml --capabilities CAPABILITY_NAMED_IAM --parameters ParameterKey=DigestEmail,ParameterValue=<свой верифицированный SES-адрес> --region us-east-2 --profile hack-temple
aws lambda invoke --function-name lesson20-collector --payload '{}' /tmp/lesson20-payload-out.json --profile hack-temple --region us-east-2
aws dynamodb scan --table-name lesson20-leads --profile hack-temple --region us-east-2
curl https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads
aws lambda invoke --function-name lesson20-digest --payload '{}' /tmp/lesson20-payload-out.json --profile hack-temple --region us-east-2
aws events describe-rule --name lesson20-collector-hourly
```

Помета к `invoke`: в записи занятия вызовы даны без `--payload`
и без файла вывода (`aws lambda invoke --function-name
lesson20-collector` / `lesson20-digest`). `--payload '{}'` —
минимальный пустой JSON: обе функции вход не читают (код inline
в `template.yaml`: сборщик и дайджест берут всё из окружения и
таблицы). Файл вывода `/tmp/lesson20-payload-out.json` добавлен для читателя, чтобы
тело ответа сохранялось, а не уходило в stdout. Дословная строка
вызова с `--payload` в отчёте не зафиксирована — [додумка модели: строка вызова
восстановлена по смыслу; дословный оригинал не сохранился].

✅ **Форма `--payload '{}'` проверена живым прогоном (06.12.2026 ~15:03 PT):** `aws lambda invoke --function-name lesson20-collector --payload '{}' /tmp/lesson20-payload-out.json` → `StatusCode: 200`, `ExecutedVersion: $LATEST`, exit 0; создан лид `lead-20261206T230358-44a8ef` (подтверждено `get-item`), счёт таблицы после вызова — 9. В исходном прогоне invoke были без `--payload`; в занятии 10 inline `--payload '{...}'` падал с `Invalid base64`, а рабочей оказалась только форма `fileb://` — здесь минимальная форма `'{}'` сработала. Если у вас упадёт так же — используйте файл: `printf '{}' > /tmp/payload.json` и `--payload fileb:///tmp/payload.json`.

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены

⚠️ **В `template.yaml` захардкожен account ID исходного прогона —
`719388800987` — в четырёх местах.** Сам шаблон в ходе упаковки
НЕ менялся (живого прогона по нему нет) — замены делает
читатель в своей копии перед `create-stack`. Заменить `719388800987`
на свой account ID (узнать свой: `aws sts get-caller-identity --query
Account --output text`) нужно в каждом из этих мест:

- **Строка 40** — политика роли сборщика (`Lesson20CollectorRole`):
  `Resource: arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson20-collector:*`
- **Строка 66** — политика роли читателя (`Lesson20ReaderRole`):
  `Resource: arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson20-reader:*`
- **Строка 94** — политика роли дайджеста (`Lesson20DigestRole`):
  `Resource: arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson20-digest:*`
- **Строка 241** — разрешение на вызов читателя
  (`Lesson20ApiReaderPermission`):
  `SourceArn: !Sub 'arn:aws:execute-api:us-east-2:719388800987:${Lesson20Api}/*/GET/leads'`

**Что сломается без замены.** Строка 241 — критичная: `SourceArn`
с чужим account ID не совпадёт с API Gateway читателя, и API Gateway
не сможет вызвать reader-Lambda — **GET /leads не заработает**
(вызов функции будет отклонён отсутствием разрешения). Строки 40,
66, 94 — политики логов ролей: без замены они разрешают запись
логов только в лог-группы чужого аккаунта и не совпадут с
лог-группами функций читателя (`/aws/lambda/lesson20-collector`,
`/aws/lambda/lesson20-reader`, `/aws/lambda/lesson20-digest`) —
функции не смогут писать логи в своём аккаунте.

Как и `DigestEmail` (см. помету выше), эти замены — обязательная
часть подготовки к деплою, а не косметика.

## Очистка (не часть прохождения)

⚠️ **Удаление стека — не шаг занятия.** Стек `lesson20-stack`
ОСТАВЛЕН жить: это первый боевой сервис курса (сборщик каждый час
пишет лидов, API отвечает, дайджест отправляет письма). Команда
ниже удаляет все 14 ресурсов стека, включая таблицу `lesson20-leads`
со всеми лидами, — выполнять только сознательно, когда сервис
больше не нужен:

```bash
aws cloudformation delete-stack --stack-name lesson20-stack --region us-east-2 --profile hack-temple
```

## Проверки (квитанции)

1. **Сборщик вручную:** `lambda invoke lesson20-collector` → 200,
   тело `{"lead_id": "lead-20261206T150928-e5af53", "created_at": "2026-12-06T15:09:28.320289+00:00"}`.
2. **Лид в таблице:** `dynamodb scan lesson20-leads` → 1 запись,
   `lead-20261206T150928-e5af53`, `source=lesson20-synthetic`, без PII.
3. **API:** `curl .../prod/leads` → **HTTP 200**,
   `{"count": 1, "leads": [{...тот же лид...}]}`.
4. **Дайджест вручную:** `lambda invoke lesson20-digest` → 200,
   тело `{"message_id": "010f01a24be757de-4ae6d32e-5646-420f-9b24-f30ff618c138-000000", "count": 1}`.
5. **Письмо в Gmail:** доставлено 06.12 15:09:42 UTC, id `1a24be758f93a06c`,
   тема `Leads Monitor digest: 1 lead(s) (lesson 20)`, тело — список из 1 лида
   (`lead-20261206T150928-e5af53 | 2026-12-06T15:09:28.320289+00:00 | lesson20-synthetic`).
   Оговорка: письмо легло в **Спам** (как SES-письмо занятия 15) — отправитель
   тот же верифицированный адрес, Gmail не доверяет новому отправителю SES.
   `SentLast24Hours` после отправки: 1.0.
6. **Расписание живо:** правило `lesson20-collector-hourly` — `ENABLED`, `rate(1 hour)`.
7. **Траты:** бюджет `zero-spend-alarm` ($0.01) — **ActualSpend $0.0**,
   проверено после всех вызовов. Математика цены — в `report-full.md`.
   По прайсу без тиров: правило `lesson20-collector-hourly` (`rate(1 hour)`)
   даёт 720 событий EventBridge в месяц — 720 × $1/1 000 000 = **$0.00072/мес**.
8. **Живые hello-world не тронуты:** CloudFront занятия 16 `ECTGZWAXOFSA8`
   Deployed, curl 200; user pool занятия 17 `us-east-2_uN9MTfh2C`
   (`lesson17-users`) на месте; Amplify занятия 19 `d1f1f9tftdbhda`
   (`lesson19-amplify`) — curl 200. Следа стека занятия 18 нет:
   `lesson18-stack does not exist` (удалён в занятии 18, как задумано).

## Отступления от плана (честно)

- **CDK → CloudFormation** — см. выбор выше; деплой одной командой сохранён.
- **S3 в стек не входит.** Для «Монитора лидов» файловое хранилище не нужно:
  лиды — в DynamoDB, письмо — текст SES. S3 покрыт занятиями 2 (бакет +
  лендинг) и 16 (CloudFront поверх него). Стек честно не содержит S3.
- **Дайджест — только ручной вызов.** План: «ночной сборщик → дайджест».
  Сборщик — по расписанию каждый час; дайджест запускается вручную (демо).
  Расписание дайджеста (например, раз в сутки) — первый шаг бэклога сервиса,
  а не часть капстоуна: ежедневное письмо в песочнице SES без расписания
  не имело смысла до демо.
- **Исполнитель — прямой CLI**, а не Codex + agy (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)). Как в занятиях 2–16, 18–19.

## Демо для проверки

1. Открыть API: `curl https://pq569yu9gf.execute-api.us-east-2.amazonaws.com/prod/leads` —
   живой JSON со списком лидов (каждый час добавляется новый синтетический лид).
2. Показать письмо-дайджест в Gmail: тема `Leads Monitor digest: 1 lead(s) (lesson 20)`,
   MessageId `010f01a24be757de-4ae6d32e-5646-420f-9b24-f30ff618c138-000000`
   (лежит в папке «Спам» — помета о доверии SES, не о недоставке).
3. Показать стек: один `template.yaml` → 14 ресурсов, деплой одной командой,
   цена $0.00. Удаление стека — только как очистка, см. раздел «Очистка»
   выше (не часть прохождения и не часть демо).
4. Что дальше: первый боевой сервис курса — дальше AWS Activate, гранты,
   маркетплейс (разбор после программы).

## Бэклог сервиса

- Расписание дайджеста (EventBridge раз в сутки, например 08:00 PT).
- Настоящие лиды вместо синтетики: приём через POST /leads (как в занятии 8).
- Вывести письмо из Спама: SPF/DKIM/DMARC на домене-отправителе вместо gmail.
- Выход SES из песочницы (production access) — только по решению.
