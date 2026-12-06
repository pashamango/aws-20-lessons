# Занятие 10. Step Functions: оркестрация

Дата: 05.12.2026 (~23:29–23:34 PT). Аккаунт: 719388800987,
регион us-east-2, CLI-профиль `hack-temple`.

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 06 (Lambda), 04 (бюджет) и 05 (CLI/профиль).
  Код трёх функций — `lesson10-triage.py`, `lesson10-score.py`,
  `lesson10-respond.py` рядом; определение state machine —
  `state-machine.json` рядом.

## Что изучали

State-машины, ветвления, повторы, параллельные шаги.
Многошаговые процессы без кода-оркестратора: порядок шагов,
условия перехода и ретраи описываются декларативно (Amazon
States Language), а выполнение, checkpoint'ы и история —
на стороне Step Functions.

## Что сделано

1. **Три функции** (Python 3.12, 128 МБ, timeout 30 с),
   каждая со своей least-privilege ролью (только
   `logs:CreateLogGroup/CreateLogStream/PutLogEvents`
   на свою лог-группу — проверено `get-role-policy`
   дословно, см. `report-full.md` §2):
   - `lesson10-triage` — `arn:aws:lambda:us-east-2:719388800987:function:lesson10-triage`.
     Принимает заявку `{"lead": {...}, "priority": "high"|"low"}` и
     возвращает `{"lead": ..., "priority": ..., "score": 80|30,
     "branch": "A"|"B", "stage": "triage"}`. Правило: `high` →
     score 80, branch `A` (нужен скоринг); иначе → score 30,
     branch `B` (сразу к ответу).
   - `lesson10-score` — ветка A:
     `arn:aws:lambda:us-east-2:719388800987:function:lesson10-score`.
     Принимает выход триажа, добавляет `scored: true`,
     `score_band: high|low`, `verdict: qualified|review`
     (score ≥ 50 → qualified).
   - `lesson10-respond` — общий финал:
     `arn:aws:lambda:us-east-2:719388800987:function:lesson10-respond`.
     Возвращает `{"statusCode": 200, "decision": ...,
     "via": "scored"|"direct", "message": ..., "lead": ...,
     "score": ..., "stage": "respond"}`.
   Код — в `lesson10-triage.py`, `lesson10-score.py`,
   `lesson10-respond.py` рядом. Нюанс: в zip каждая функция
   лежит как `lambda_function.py` (копия с переименованием —
   дефис в имени файла не импортируется как Python-модуль,
   handler `lambda_function.lambda_handler`).
2. **IAM-роль state machine `lesson10-pipeline-role`**
   (trust — только `states.amazonaws.com`) + политика
   `lesson10-pipeline-policy`: только `lambda:InvokeFunction`
   на эти три функции. `states:StartExecution` в роли НЕТ —
   зафиксировано: запуски выполняются от имени вызывающего
   (CLI, root), а не от роли исполнения; добавлять это право
   в роль было бы избыточным. CloudWatch-логирование
   state machine НЕ включалось (история выполнений Standard
   хранится 90 дней и так; см. «Сравнение со скиллом»).
3. **State machine `lesson10-pipeline`** (тип STANDARD,
   статус ACTIVE, создана 2026-12-05T23:32:01-08:00),
   ARN: `arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline`.
   Определение — в `state-machine.json` рядом; дословный текст с
   account ID исходного прогона — в `report-full.md` §3, а в файле
   рядом account ID заменён плейсхолдером `<YOUR_ACCOUNT_ID>`
   (см. «ОБЯЗАТЕЛЬНЫЕ замены» ниже). Сверка с хранимым в AWS
   (`DEFINITION_MATCH`, семантическое сравнение JSON) делалась
   по исходному определению из отчёта.
   Схема: `Triage` → `RouteByBranch` (Choice по `$.branch`:
   `A` → `Score`, `Default` → `Respond`) → `Score` →
   `Respond` (финал). У каждого Task — `TimeoutSeconds: 35`
   (больше таймаута Lambda 30 с) и Retry по рецепту скилла
   (`Lambda.ServiceException`/`Lambda.SdkClientException`,
   затем `States.ALL` последним). `OutputPath: "$.Payload"`
   снимает обёртку `lambda:invoke`, дальше идёт чистый
   выход функции.

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
⚠️ **Профиль и регион.** Команды ниже приведены дословно из отчёта —
без `--profile`/`--region`. Выполняйте все команды AWS CLI этого
занятия с `--profile hack-temple --region us-east-2`, подставляя свои
значения.
У `lambda invoke` payload — проверенный путь для больших JSON:
`fileb://` (или base64-строка). В занятии 10 inline `--payload '{...}'`
и `--payload file://...` падали с `Invalid base64`
(см. report-full.md §2). Минимальный inline `--payload '{}'` проверен
живым прогоном в [занятии 20](../20-capstone/README.md) (06.12.2026 ~15:03 PT):
`StatusCode: 200`, создан лид `lead-20261206T230358-44a8ef` в таблице
`lesson20-leads` — для больших payload форма inline не применялась.

```bash
# Команды выполняются из каталога занятия (lessons/10-step-functions/).
# Сборка zip — каноническая форма [додумка модели: команды сборки восстановлены
# по зафиксированным sha256 готовых zip; точные команды в отчёте прогона не зафиксированы,
# см. report-full.md §1]:
cp lesson10-triage.py lambda_function.py && zip lesson10-triage.zip lambda_function.py && rm lambda_function.py
cp lesson10-score.py lambda_function.py && zip lesson10-score.zip lambda_function.py && rm lambda_function.py
cp lesson10-respond.py lambda_function.py && zip lesson10-respond.zip lambda_function.py && rm lambda_function.py
# Роли трёх функций — lesson10-triage-role, lesson10-score-role,
# lesson10-respond-role — создаются ДО create-function (между
# созданием ролей и функций в прогоне была пауза 15 с на
# распространение IAM, report-full.md §2). Дословных строк
# create-role / put-role-policy в report-full.md нет: в отчёте §2 —
# только общий trust JSON (только lambda.amazonaws.com) и JSON
# inline-политики каждой роли (только логи на свою лог-группу) плюс
# квитанции get-role-policy — [додумка модели: строки create-role / put-role-policy
# восстановлены по зафиксированным JSON и квитанциям; дословный оригинал не сохранился].
# Отдельных файлов trust/policy.json для занятия 10 в репо нет,
# JSON — только в report-full.md §2.
aws lambda create-function --function-name lesson10-triage --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson10-triage-role --handler lambda_function.lambda_handler --zip-file fileb://lesson10-triage.zip --memory-size 128 --timeout 30 --description "Lesson 10 Step Functions pipeline: triage step"
# Payload прямого invoke (файл в прогоне назывался /tmp/lesson10-direct-payload.json
# и в репо не сохранился; содержимое восстановлено по выводу invoke [додумка модели:
# содержимое файла восстановлено по выводу invoke; дословный оригинал не сохранился]):
cat > lesson10-direct-payload.json <<'EOF'
{"lead": {"name": "Test High", "email": "high@example.com", "company": "Acme"}, "priority": "high"}
EOF
aws lambda invoke --function-name lesson10-triage --payload fileb://lesson10-direct-payload.json lesson10-direct.json
# Роль исполнения lesson10-pipeline-role (только lambda:InvokeFunction
# на три функции) создаётся ДО create-state-machine; её trust JSON
# (только states.amazonaws.com) и JSON политики — в report-full.md §3.
# Дословных строк create-role / put-role-policy для неё в отчёте тоже
# нет — [додумка модели: строки create-role / put-role-policy восстановлены по зафиксированным
# JSON; дословный оригинал не сохранился].
aws stepfunctions create-state-machine --name lesson10-pipeline --definition file://state-machine.json --role-arn arn:aws:iam::719388800987:role/lesson10-pipeline-role --type STANDARD
aws stepfunctions describe-state-machine --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline
aws stepfunctions start-execution --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline --name "exec-a-1796542322" --input '{"lead": {"name": "Anna High", "email": "anna@example.com", "company": "Acme Corp"}, "priority": "high"}'
```

Функции `lesson10-score` и `lesson10-respond` создаются аналогично
(см. report-full.md §2; их zip — `fileb://lesson10-score.zip` и
`fileb://lesson10-respond.zip`, сборка — выше). Полный протокол команд
и выводов — в [report-full.md](report-full.md).

Примечание редактора: в прогоне пути вели в `/tmp`
(`fileb:///tmp/lesson10-triage.zip`, `/tmp/lesson10-direct-payload.json`,
`/tmp/lesson10-src/state-machine.json`) — этих файлов в репо нет.
Пути выше приведены к файлам репо: исходники и `state-machine.json`
лежат в каталоге занятия, zip собираются из них же. Не путать
`lesson10-direct-payload.json` (прямой invoke триажа, вход `Test High`)
с `payload.json` рядом — это вход запуска ветки A (`exec-a-1796542322`,
`Anna High`).

Файл-артефакт: [payload.json](payload.json) — входной payload запуска ветки A (`exec-a-1796542322`) дословно из report-full.md §4.

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

В занятии нет файла `policy.json` — политики ролей файлами не
сохранены (проверялись чтением `get-role-policy`, см.
`report-full.md` §2). Account ID исходного прогона захардкожен
в определении state machine:

- **`state-machine.json` — свой account ID.** В трёх `FunctionName`
  подставьте свой account ID вместо `<YOUR_ACCOUNT_ID>`:
  `arn:aws:lambda:us-east-2:<YOUR_ACCOUNT_ID>:function:lesson10-triage`,
  `...:function:lesson10-score`,
  `...:function:lesson10-respond` (в исходном прогоне — `719388800987`).
  Имена функций менять не нужно — это функции этого занятия, они
  создаются командами из «Ключевых команд».
- **Что сломается без замены.** Без замены state machine будет
  вызывать Lambda-функции чужого аккаунта — шаги `Triage`,
  `Score` и `Respond` упадут с ошибкой доступа, и оба запуска
  (`exec-a`, `exec-b`) завершатся FAILED.
- ARN ролей в командах «Ключевых команд»
  (`--role-arn arn:aws:iam::719388800987:role/...`) — тоже из
  исходного прогона: подставляйте ARN своих ролей, созданных
  в этом занятии.

## Проверка hello-world

Два запуска — по одному на каждую ветку, оба `SUCCEEDED`:

**Ветка A** (`exec-a-1796542322`, вход `priority: "high"`):

```
Triage → RouteByBranch → Score → Respond
{"statusCode":200,"decision":"qualified","via":"scored",
 "message":"Lead Anna High: qualified — contact within one business day.",
 "lead":{"name":"Anna High","email":"anna@example.com","company":"Acme Corp"},
 "score":80,"stage":"respond"}
```

История выполнения (19 событий): `ExecutionStarted`,
`TaskStateEntered Triage` … `ChoiceStateEntered RouteByBranch`,
`TaskStateEntered Score` … `TaskStateEntered Respond` …,
`ExecutionSucceeded`.

**Ветка B** (`exec-b-1796542323`, вход `priority: "low"`):

```
Triage → RouteByBranch → Respond
{"statusCode":200,"decision":"direct","via":"direct",
 "message":"Lead Bob Low accepted (low priority) — answered in queue order.",
 "lead":{"name":"Bob Low","email":"bob@example.com","company":"Beta LLC"},
 "score":30,"stage":"respond"}
```

История выполнения (14 событий): `ExecutionStarted`,
`TaskStateEntered Triage` … `ChoiceStateEntered RouteByBranch`,
`TaskStateEntered Respond` …, `ExecutionSucceeded` — шаг `Score`
в этом запуске не входил ни разу.

Полные истории дословно — в `report-full.md` §5. Прямая
проверка триажа до state machine: `lambda invoke` → 200,
`{"score": 80, "branch": "A"}`.

**Заминка (честно):** `aws lambda invoke --payload '{...}'`
падает с `Invalid base64` — CLI v2 трактует `--payload`
как blob и ждёт base64; та же ошибка и у `--payload
file://...` (файл читается, но содержимое всё равно
пытается декодироваться как base64). Рабочая форма —
`--payload fileb://...`. Зафиксировано для следующих
занятий.

## Цена

Траты занятия: **$0.00** (бюджет `zero-spend-alarm` $0.01,
ActualSpend 0.0 — проверено после всех тестов). Математика:
Step Functions Standard — 4000 переходов/мес бесплатно,
наших — 7 (4 в запуске A + 3 в запуске B); Lambda — 1 млн
вызовов/мес бесплатно, наших — 7 (triage ×4: 2 прямых +
2 в запусках, score ×1, respond ×2); CloudWatch Logs —
единицы КБ. Итог по факту: ActualSpend 0.0.

## Живой hello-world

State machine `lesson10-pipeline` и три функции
**ОСТАВЛЕНЫ задеплоенными** (как очереди и функция занятия 9,
таблица и функция занятия 8, API занятия 7 и функция
занятия 6). Retention логов трёх функций — 7 дней
(выставлен `put-retention-policy`, проверено: `7`).

## Сравнение со скиллом Agent Toolkit

Отдельного сервисного скилла `aws-step-functions` в каталоге
НЕТ (проверено списком `skills-src/`: 28 скиллов; в
`repo/skills/` — те же 28 файлов). Маршрутизатор
`aws-serverless` (215 строк) ссылается на него и на
`aws-lambda-durable-functions` как на скиллы реализации
(«For implementation guidance use the aws-lambda-durable-functions
or aws-step-functions skill») — но обоих в каталоге нет.
Тот же паттерн, что в занятиях 8 (ссылка на несуществующий
`amazon-dynamodb`) и 9 (нет `amazon-sqs`/`amazon-eventbridge`).

Поэтому сравнение — с маршрутизатором `aws-serverless`
(SKILL.md, Step 3) и его reference `orchestration.md`
(157 строк) + таблица ошибок Step Functions в
`troubleshooting.md`.

Совпало: выбор Standard (долгоживущие, exactly-once,
история 90 дней; Express — до 5 минут, at-least-once —
нам не подходит); Choice всегда с `Default` (у нас
`Default` → `Respond`); `TimeoutSeconds` на каждом Task
(35 > 30 у Lambda); Retry `Lambda.ServiceException` /
`Lambda.SdkClientException` + `States.ALL` последним
(ровно так и выставлено); `States.ALL` НЕ ловит
`States.DataLimitExceeded` и `States.Runtime` — мы на
это не полагаемся; `ExecutionAlreadyExists` — имена
уникальны 90 дней (имена запусков `exec-a-<epoch>` /
`exec-b-<epoch>`); `States.Permissions` — роль исполнения
имеет ровно `lambda:InvokeFunction` на три функции;
лимит payload 256 KiB между состояниями — наши payload'ы
~200 байт; сигнал выбора по SKILL.md Step 3 — явный
запрос ASL/state-машины → Step Functions (а не Durable
Functions, которые — code-first). Расхождение: скилл
советует включать execution logging, аларм на падения
и слушать `aws.states` через EventBridge — мы этого не
делали (hello-world, история выполнений доступна и так);
зафиксировано как долг. Также скилл предпочитает прямые
SDK-интеграции и JSONata вместо Lambda-посредников — к
нашему hello-world неприменимо: шаги по условию задачи
именно Lambda, а `OutputPath: "$.Payload"` вместо JSONata —
осознанный минимум.

## Долги

- CloudWatch-логирование state machine не включено;
  нет аларма на `FAILED` и слушателя EventBridge
  (`source: aws.states`, `Step Functions Execution Status Change`).
- У Task'ов есть только `Retry`, нет `Catch` в состояние-обработчик
  ошибок (при исчерпании ретраев выполнение просто FAILED).
- Отрицательный контроль прав роли исполнения не делался
  (позитивная проверка есть — оба запуска прошли, роль
  вызывает только три функции).
- Параллельные шаги (`Parallel`) и повторы (`Map`) в
  hello-world не упражнялись — только `Choice`; это тема
  для расширения конвейера.
- Тестовые лиды — `example.com`, реальных PII в состояниях нет
  (по правилу скилла: секреты и PII через workflow state
  не гонять).

## Идея продукта (в бэклог)

**«Конвейер обработки заявки: триаж → скоринг → ответ»** —
заявка с лендинга → триаж (приоритет) → скоринг для
горячих → ответ; холодные — сразу в очередь ответов.
Без кода-оркестратора: порядок, ветвление и ретраи —
в state-машине, каждый шаг — маленькая Lambda. Ядро уже
живое: обе ветки проверены, история выполнений показывает
пройденный путь. Дальше — `Parallel` (скоринг + проверка
компании одновременно), `Map` (пакетная обработка),
уведомление через SES (занятие 15) и капстоун 20.

## Исполнитель

Прямой CLI. **Отклонение от плана:** по плану исполнитель —
Codex, но Codex недоступен: модель недоступна для ChatGPT-аккаунта; про agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md). Бинарь `codex` в этом занятии не запускался.
