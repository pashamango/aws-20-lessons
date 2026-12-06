# Занятие 10 — Дирижёр: три музыканта, одна партитура

**Уровень 10. Цена: $0.00. Время: 15 минут.
Награда: живой конвейер, который сам ведёт заявку от триажа до ответа.**

## Зачем

Одна Lambda — это музыкант с одной нотой. Три Lambda без
дирижёра — это три музыканта, которые не слышат друг друга:
кто-то должен решить, кто играет первым, куда идти после
триажа и что делать, если шаг упал. Step Functions — дирижёр:
порядок шагов, ветвление и ретраи описываются декларативно,
на языке Amazon States Language, а выполнение, контрольные
точки и история — на стороне сервиса. Кода-оркестратора нет
вообще: партитура — это JSON.

## Загадка

Что играет три мелодии по очереди, но ни разу не берёт
инструмент в руки? Ответ — в разделе «Проверка»: ты увидишь
его своими глазами, когда оба запуска пройдут до конца.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно:
  Step Functions Standard — 4000 переходов в месяц бесплатно,
  Lambda — 1 млн вызовов в месяц бесплатно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- ID своего аккаунта. В командах ниже стоит ID исходного прогона
  `719388800987` — замени его на свой везде, где встретишь.
- Регион `us-east-2` (в примерах — он; свой регион допустим,
  но ID и команды даны для `us-east-2`).
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 06 (Lambda), 04 (бюджет) и 05 (CLI/профиль).
  Код трёх функций — `lesson10-triage.py`, `lesson10-score.py`,
  `lesson10-respond.py` рядом; определение state machine —
  `state-machine.json` рядом.

## Шаги

Команды выполняются из каталога занятия
(`lessons/10-step-functions/`). Команды AWS CLI — с флагами
`--profile hack-temple --region us-east-2` (свои значения
подставляй вместо значений прогона).

**1.** Собери три zip. В каждом zip функция лежит как
`lambda_function.py` — копия исходника с переименованием:
дефис в имени файла (`lesson10-triage.py`) не импортируется
как Python-модуль, поэтому handler — всегда
`lambda_function.lambda_handler`. [додумка модели: команды
сборки восстановлены по зафиксированным sha256 готовых zip;
точные команды в отчёте прогона не зафиксированы, см.
report-full.md §1.]

```bash
cp lesson10-triage.py lambda_function.py && zip lesson10-triage.zip lambda_function.py && rm lambda_function.py
cp lesson10-score.py lambda_function.py && zip lesson10-score.zip lambda_function.py && rm lambda_function.py
cp lesson10-respond.py lambda_function.py && zip lesson10-respond.zip lambda_function.py && rm lambda_function.py
```

**2.** Создай три роли функций — `lesson10-triage-role`,
`lesson10-score-role`, `lesson10-respond-role` — ДО
`create-function`. Между созданием ролей и функций в прогоне
была пауза 15 с на распространение IAM. Trust каждой роли —
только `lambda.amazonaws.com`; inline-политика каждой —
только `logs:CreateLogGroup/CreateLogStream/PutLogEvents`
на свою лог-группу (проверено `get-role-policy` дословно,
см. report-full.md §2). [додумка модели: строки create-role /
put-role-policy восстановлены по зафиксированным JSON и
квитанциям; дословный оригинал не сохранился. Отдельных
файлов trust/policy.json для занятия 10 в репо нет, JSON —
только в report-full.md §2.]

**3.** Создай три функции (Python 3.12, 128 МБ, timeout 30 с).
Показана команда триажа; score и respond — аналогично,
со своими zip (`fileb://lesson10-score.zip`,
`fileb://lesson10-respond.zip`).

```bash
aws lambda create-function --function-name lesson10-triage --runtime python3.12 --role arn:aws:iam::719388800987:role/lesson10-triage-role --handler lambda_function.lambda_handler --zip-file fileb://lesson10-triage.zip --memory-size 128 --timeout 30 --description "Lesson 10 Step Functions pipeline: triage step" --profile hack-temple --region us-east-2
```

Что делает каждая функция:

- `lesson10-triage` — принимает заявку
  `{"lead": {...}, "priority": "high"|"low"}` и возвращает
  `{"lead": ..., "priority": ..., "score": 80|30,
  "branch": "A"|"B", "stage": "triage"}`. Правило: `high` →
  score 80, branch `A` (нужен скоринг); иначе → score 30,
  branch `B` (сразу к ответу).
- `lesson10-score` — ветка A: принимает выход триажа,
  добавляет `scored: true`, `score_band: high|low`,
  `verdict: qualified|review` (score ≥ 50 → qualified).
- `lesson10-respond` — общий финал: возвращает
  `{"statusCode": 200, "decision": ..., "via": "scored"|"direct",
  "message": ..., "lead": ..., "score": ..., "stage": "respond"}`.

**4.** Проверь триаж напрямую, до state machine. Payload —
только `fileb://` (или base64-строка): inline `--payload '{...}'`
и `--payload file://...` падают с `Invalid base64` (см. «Приз»).
Файл `lesson10-direct-payload.json` в прогоне назывался
`/tmp/lesson10-direct-payload.json` и в репо не сохранился;
содержимое восстановлено по выводу invoke [додумка модели:
содержимое файла восстановлено по выводу invoke; дословный
оригинал не сохранился]. Не путай его с `payload.json` рядом —
это вход запуска ветки A (`exec-a-1796542322`, `Anna High`).

```bash
cat > lesson10-direct-payload.json <<'EOF'
{"lead": {"name": "Test High", "email": "high@example.com", "company": "Acme"}, "priority": "high"}
EOF
aws lambda invoke --function-name lesson10-triage --payload fileb://lesson10-direct-payload.json lesson10-direct.json --profile hack-temple --region us-east-2
```

**5.** Создай роль исполнения state machine
`lesson10-pipeline-role` (trust — только `states.amazonaws.com`)
+ политика `lesson10-pipeline-policy`: только
`lambda:InvokeFunction` на эти три функции. `states:StartExecution`
в роли НЕТ — зафиксировано осознанно: запуски выполняются от
имени вызывающего (CLI, root), а не от роли исполнения;
добавлять это право было бы избыточным. [додумка модели: строки
create-role / put-role-policy восстановлены по зафиксированным
JSON; дословный оригинал не сохранился.] CloudWatch-логирование
state machine НЕ включалось: история выполнений Standard
хранится 90 дней и так.

**6.** Создай state machine `lesson10-pipeline` (тип STANDARD).
Определение — в `state-machine.json` рядом; дословный текст
с account ID исходного прогона — в report-full.md §3, а в файле
рядом account ID заменён плейсхолдером `<YOUR_ACCOUNT_ID>`.
Схема: `Triage` → `RouteByBranch` (Choice по `$.branch`:
`A` → `Score`, `Default` → `Respond`) → `Score` → `Respond`
(финал). У каждого Task — `TimeoutSeconds: 35` (больше таймаута
Lambda 30 с) и Retry по рецепту скилла
(`Lambda.ServiceException`/`Lambda.SdkClientException`,
затем `States.ALL` последним). `OutputPath: "$.Payload"`
снимает обёртку `lambda:invoke`, дальше идёт чистый выход
функции. Сверка с хранимым в AWS — `DEFINITION_MATCH`
(семантическое сравнение JSON).

```bash
aws stepfunctions create-state-machine --name lesson10-pipeline --definition file://state-machine.json --role-arn arn:aws:iam::719388800987:role/lesson10-pipeline-role --type STANDARD --profile hack-temple --region us-east-2
aws stepfunctions describe-state-machine --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline --profile hack-temple --region us-east-2
```

**7.** Запусти ветку A — горячий лид. Вход запуска — в файле
`payload.json` рядом (дословно из report-full.md §4).

```bash
aws stepfunctions start-execution --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline --name "exec-a-1796542322" --input '{"lead": {"name": "Anna High", "email": "anna@example.com", "company": "Acme Corp"}, "priority": "high"}' --profile hack-temple --region us-east-2
```

Ветка B запускается так же, с именем `exec-b-1796542323`
и входом `{"lead": {"name": "Bob Low", "email": "bob@example.com",
"company": "Beta LLC"}, "priority": "low"}`.

**Обязательная замена перед запуском:** в `state-machine.json`
подставь свой account ID вместо `<YOUR_ACCOUNT_ID>` в трёх
`FunctionName` (`arn:aws:lambda:us-east-2:<YOUR_ACCOUNT_ID>:function:lesson10-triage`,
`...:function:lesson10-score`, `...:function:lesson10-respond`;
в исходном прогоне — `719388800987`). Без замены state machine
будет вызывать Lambda-функции чужого аккаунта — шаги `Triage`,
`Score` и `Respond` упадут с ошибкой доступа, и оба запуска
завершатся FAILED. ARN ролей в командах выше — тоже из
исходного прогона: подставляй ARN своих ролей.

## Проверка

Прямой invoke триажа: `200`,
`{"score": 80, "branch": "A"}`.

Оба запуска — `SUCCEEDED`:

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

Полные истории дословно — в `report-full.md` §5.

Ответ на загадку: дирижёр — это state machine. Она не
выполняет ни одного шага сама: три Lambda играют, а партитура
решает, кто вступает, куда повернуть на развилке и что
повторить при падении. Доказательство ветвления — шаг
сразу после `RouteByBranch`: в запуске A это `Score`,
в запуске B — сразу `Respond`.

Цена: **$0.00** (бюджет `zero-spend-alarm` $0.01, ActualSpend
0.0 — проверено после всех тестов). Математика: Step Functions
Standard — 4000 переходов/мес бесплатно, всего — 7 (4 в запуске
A + 3 в запуске B); Lambda — 1 млн вызовов/мес бесплатно,
всего — 7 (triage ×4: 2 прямых + 2 в запусках, score ×1,
respond ×2); CloudWatch Logs — единицы КБ.

## Награда

Живой артефакт: state machine `lesson10-pipeline`
(STANDARD, ACTIVE) и три функции — **ОСТАВЛЕНЫ задеплоенными**
(как очереди и функция занятия 9, таблица и функция занятия 8,
API занятия 7 и функция занятия 6). Retention логов трёх
функций — 7 дней (выставлен `put-retention-policy`, проверено:
`7`). Два завершённых запуска в истории (`exec-a-1796542322`,
`exec-b-1796542323`, оба SUCCEEDED) — партитура сыграна,
запись осталась.

## Приз за уникальную ошибку: «Invalid base64»

Попробуй сначала вызвать триаж inline-payload:

```bash
aws lambda invoke --function-name lesson10-triage --payload '{"lead": ...}' lesson10-direct.json
```

Получишь дословно: `aws: [ERROR]: Invalid base64: "{...}"`.
CLI v2 трактует `--payload` как blob и ждёт base64; та же
ошибка и у `--payload file://...` (файл читается, но содержимое
всё равно пытается декодироваться как base64). Рабочая форма —
`--payload fileb://...`. Сохрани отказ дословно: это артефакт
о том, что один и тот же флаг в CLI означает разные вещи
в разных командах. Зафиксировано для следующих занятий:
у `lambda invoke` payload — проверенный путь для больших JSON —
`fileb://` (или base64-строка). Минимальный inline
`--payload '{}'` проверен живым прогоном в занятии 20
(06.12.2026 ~15:03 PT): `StatusCode: 200`, создан лид
`lead-20261206T230358-44a8ef` в таблице `lesson20-leads` —
для больших payload форма inline не применялась.

## Side comment

Наставник на полях: обрати внимание, чего в роли исполнения
нет, — `states:StartExecution`. Дирижёр не запускает сам
себя: запуски — дело вызывающего, а роль исполнения только
зовёт музыкантов. Least privilege — это не только про то,
что разрешено, но и про то, что сознательно не выдано.

## Скилл

Отдельного сервисного скилла `aws-step-functions` в каталоге
НЕТ (проверено списком `skills-src/`: 28 скиллов; в `repo/skills/` —
те же 28 файлов). Маршрутизатор `aws-serverless` ссылается на
него и на `aws-lambda-durable-functions` как на скиллы реализации —
но обоих в каталоге нет. Тот же паттерн, что в занятиях 8
(ссылка на несуществующий `amazon-dynamodb`) и 9 (нет
`amazon-sqs`/`amazon-eventbridge`). Сравнение велось
с маршрутизатором `aws-serverless` и его reference
`orchestration.md`: совпало — выбор Standard, Choice всегда
с `Default`, `TimeoutSeconds` на каждом Task, Retry
`Lambda.ServiceException`/`Lambda.SdkClientException` +
`States.ALL` последним, имена запусков уникальны 90 дней.
Расхождение — скилл советует включать execution logging,
аларм на падения и слушать `aws.states` через EventBridge;
этого не делалось (hello-world, история выполнений доступна
и так) — зафиксировано как долг.

## Долги

- CloudWatch-логирование state machine не включено; нет аларма
  на `FAILED` и слушателя EventBridge (`source: aws.states`).
- У Task'ов есть только `Retry`, нет `Catch` в состояние-обработчик
  ошибок (при исчерпании ретраев выполнение просто FAILED).
- Отрицательный контроль прав роли исполнения не делался
  (позитивная проверка есть — оба запуска прошли).
- Параллельные шаги (`Parallel`) и повторы (`Map`) не упражнялись —
  только `Choice`.
- Тестовые лиды — `example.com`, реальных PII в состояниях нет.

## Идея продукта

**«Конвейер обработки заявки: триаж → скоринг → ответ»** —
заявка с лендинга → триаж (приоритет) → скоринг для горячих →
ответ; холодные — сразу в очередь ответов. Дальше — `Parallel`
(скоринг + проверка компании одновременно), `Map` (пакетная
обработка), уведомление через SES (занятие 15) и капстоун 20.

## Что дальше

Переходи к занятию 11. Конвейер собран и играет обе ветки —
теперь посчитаем, как он играл: SQL по файлам.
