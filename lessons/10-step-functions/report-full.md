# Занятие 10. Step Functions — полный отчёт

Дата: 05.12.2026 ~23:29–23:34 PT (06.12.2026 07:29–07:34 UTC).
Аккаунт: 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI
(Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).

## §0. Исходное состояние

```
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws lambda list-functions --query "Functions[?starts_with(FunctionName, `lesson10`)]"   # пусто
$ aws stepfunctions list-state-machines --query "stateMachines[?contains(name, `lesson10`)]"  # пусто
$ aws iam list-roles --query "Roles[?starts_with(RoleName, `lesson10`)]"  # пусто
$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Локальная копия репо сверена с репозиторием курса до начала работ: HEAD `20d2bdb` (занятие 9),
рабочее дерево чистое, уроки 01–09 на месте; локальное
дерево `repo/` побайтово совпадает со списком файлов
коммита (58 файлов, `diff` пуст).

## §1. Код трёх функций

Файлы — рядом с этим отчётом: `lesson10-triage.py`,
`lesson10-score.py`, `lesson10-respond.py`.

Схема данных (зафиксирована):

- Вход триажа: `{"lead": {"name", "email", "company"},
  "priority": "high"|"low"}`.
- Выход триажа: `{"lead": ..., "priority": ...,
  "score": 80|30, "branch": "A"|"B", "stage": "triage"}`.
  Правило: `priority == "high"` → score 80, branch `A`;
  иначе → score 30, branch `B`. Детерминировано, внешних
  вызовов нет.
- Выход скоринга: выход триажа + `{"scored": true,
  "score_band": "high"|"low", "verdict": "qualified"|"review",
  "stage": "score"}`. Правило: score ≥ 50 → `qualified`.
- Выход ответа: `{"statusCode": 200, "decision": <verdict|"direct">,
  "via": "scored"|"direct", "message": ..., "lead": ...,
  "score": ..., "stage": "respond"}`. `via` определяется
  по наличию поля `scored` во входе.

sha256 исходников:

```
2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69  lesson10-triage.py
1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1  lesson10-score.py
9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6  lesson10-respond.py
```

Нюанс сборки: в zip каждая функция лежит как
`lambda_function.py` — копия исходника с переименованием.
Дефис в имени файла (`lesson10-triage.py`) не импортируется
как Python-модуль, поэтому handler — всегда
`lambda_function.lambda_handler`. Содержимое zip-файла
побайтово равно исходнику, меняется только имя файла.

sha256 zip:

```
5f73728cad971db3c40e4135825e0bcd976e71a2478ac9156f88c961695a0666  lesson10-triage.zip
38a9c06569a7afd36299995fcc97145ef2cf93a4ca19ddcc5ebb98c2c6bbc099  lesson10-score.zip
16486ec26aa2b0f4d7cff409496255c25e00a090d1a4d1e9ccb2bd26f4335f81  lesson10-respond.zip
```

Сборка zip — каноническая форма [додумка модели: команды сборки восстановлены по
зафиксированным sha256 готовых zip; точные команды в отчёте прогона не зафиксированы
(зафиксированы только нюанс переименования выше и sha256 готовых zip)]. Команды
выполняются из каталога занятия; после сборки промежуточный
`lambda_function.py` удаляется, в каталоге остаются только исходники
и zip:

```
cp lesson10-triage.py lambda_function.py
zip lesson10-triage.zip lambda_function.py
rm lambda_function.py
cp lesson10-score.py lambda_function.py
zip lesson10-score.zip lambda_function.py
rm lambda_function.py
cp lesson10-respond.py lambda_function.py
zip lesson10-respond.zip lambda_function.py
rm lambda_function.py
```

## §2. IAM-роли функций

Trust (общий для трёх, только `lambda.amazonaws.com`):

```json
{"Version": "2012-10-17", "Statement": [{"Effect": "Allow",
  "Principal": {"Service": "lambda.amazonaws.com"},
  "Action": "sts:AssumeRole"}]}
```

Inline-политика каждой роли — только логи на свою группу
(пример — triage; score/respond — аналогично со своим именем):

```json
{"Version": "2012-10-17", "Statement": [{"Effect": "Allow",
  "Action": ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
  "Resource": "arn:aws:logs:us-east-2:719388800987:log-group:/aws/lambda/lesson10-triage:*"}]}
```

Проверено `get-role-policy` дословно (вывод по трём ролям
совпал с задуманным — только три log-действия, только
своя лог-группа):

```
lesson10-triage-role  arn:aws:iam::719388800987:role/lesson10-triage-role
lesson10-score-role   arn:aws:iam::719388800987:role/lesson10-score-role
lesson10-respond-role arn:aws:iam::719388800987:role/lesson10-respond-role
```

Создание функций:

```
$ aws lambda create-function --function-name lesson10-triage \
    --runtime python3.12 \
    --role arn:aws:iam::719388800987:role/lesson10-triage-role \
    --handler lambda_function.lambda_handler \
    --zip-file fileb://lesson10-triage.zip --memory-size 128 --timeout 30 \
    --description "Lesson 10 Step Functions pipeline: triage step"
lesson10-triage  arn:aws:lambda:us-east-2:719388800987:function:lesson10-triage  python3.12  128  30  Pending
(lesson10-score и lesson10-respond — аналогично, со своими zip:
fileb://lesson10-score.zip, fileb://lesson10-respond.zip)

$ aws lambda get-function --function-name lesson10-<fn>
lesson10-triage   Active  Successful
lesson10-score    Active  Successful
lesson10-respond  Active  Successful
```

Между созданием ролей и функций — пауза 15 с на
распространение IAM (создание функций прошло с первой
попытки, без `role cannot be assumed`).

Прямая проверка триажа до state machine:

```
# Файл lesson10-direct-payload.json в прогоне назывался
# /tmp/lesson10-direct-payload.json и в репо не сохранился.
# Содержимое восстановлено по выводу invoke ниже (функция возвращает
# lead и priority без изменений) [додумка модели: содержимое файла восстановлено
# по выводу invoke; дословный оригинал не сохранился].
cat > lesson10-direct-payload.json <<'EOF'
{"lead": {"name": "Test High", "email": "high@example.com", "company": "Acme"}, "priority": "high"}
EOF

$ aws lambda invoke --function-name lesson10-triage \
    --payload fileb://lesson10-direct-payload.json lesson10-direct.json
200
{"lead": {"name": "Test High", "email": "high@example.com", "company": "Acme"},
 "priority": "high", "score": 80, "branch": "A", "stage": "triage"}
```

**Заминка (честно):** первый вариант вызова упал дважды.
`--payload '{"lead": ...}'` (inline JSON) → `aws: [ERROR]:
Invalid base64: "{...}"`. CLI v2 трактует `--payload` как
blob и пытается декодировать строку как base64. Второй
вариант `--payload file:///tmp/...json` упал с той же
ошибкой (файл читается, но содержимое всё равно идёт
как base64). Рабочая форма — `--payload fileb://...`.
Вывод для следующих занятий: у `lambda invoke` payload —
только `fileb://` (или base64-строка), `file://` здесь
не работает. Прямой invoke делался дважды (один раз
при отладке формы, один раз в скрипте) — в логах триажа
поэтому 4 строки TRIAGE: 2 прямых + 2 из запусков.

## §3. Роль state machine и определение

Trust роли исполнения (только `states.amazonaws.com`):

```json
{"Version": "2012-10-17", "Statement": [{"Effect": "Allow",
  "Principal": {"Service": "states.amazonaws.com"},
  "Action": "sts:AssumeRole"}]}
```

Политика `lesson10-pipeline-policy` (проверена
`get-role-policy` дословно):

```json
{"Version": "2012-10-17", "Statement": [{"Effect": "Allow",
  "Action": ["lambda:InvokeFunction"],
  "Resource": [
    "arn:aws:lambda:us-east-2:719388800987:function:lesson10-triage",
    "arn:aws:lambda:us-east-2:719388800987:function:lesson10-score",
    "arn:aws:lambda:us-east-2:719388800987:function:lesson10-respond"] }]}
```

Два осознанных «нет», зафиксированных здесь:

- `states:StartExecution` в роли НЕТ. Запуски выполняет
  вызывающий (CLI от root), а не роль исполнения state
  machine; право `StartExecution` роли исполнения не нужно,
  его добавление было бы избыточной привилегией.
- CloudWatch-логирование state machine НЕ включалось
  (нет `loggingConfiguration`). История выполнений типа
  STANDARD хранится 90 дней и доступна через API — для
  hello-world этого достаточно; включение логов потребовало
  бы отдельную лог-группу и права `logs:*` в роли.

Определение state machine (файл `state-machine.json`
рядом; дословно, как подано в `create-state-machine`):

```json
{
  "Comment": "Lesson 10: lead pipeline — triage -> Choice(branch) -> score | respond -> respond",
  "StartAt": "Triage",
  "States": {
    "Respond": {
      "End": true,
      "OutputPath": "$.Payload",
      "Parameters": {
        "FunctionName": "arn:aws:lambda:us-east-2:719388800987:function:lesson10-respond",
        "Payload.$": "$"
      },
      "Resource": "arn:aws:states:::lambda:invoke",
      "Retry": [
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "Lambda.ServiceException",
            "Lambda.SdkClientException"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        },
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "States.ALL"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        }
      ],
      "TimeoutSeconds": 35,
      "Type": "Task"
    },
    "RouteByBranch": {
      "Choices": [
        {
          "Next": "Score",
          "StringEquals": "A",
          "Variable": "$.branch"
        }
      ],
      "Default": "Respond",
      "Type": "Choice"
    },
    "Score": {
      "Next": "Respond",
      "OutputPath": "$.Payload",
      "Parameters": {
        "FunctionName": "arn:aws:lambda:us-east-2:719388800987:function:lesson10-score",
        "Payload.$": "$"
      },
      "Resource": "arn:aws:states:::lambda:invoke",
      "Retry": [
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "Lambda.ServiceException",
            "Lambda.SdkClientException"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        },
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "States.ALL"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        }
      ],
      "TimeoutSeconds": 35,
      "Type": "Task"
    },
    "Triage": {
      "Next": "RouteByBranch",
      "OutputPath": "$.Payload",
      "Parameters": {
        "FunctionName": "arn:aws:lambda:us-east-2:719388800987:function:lesson10-triage",
        "Payload.$": "$"
      },
      "Resource": "arn:aws:states:::lambda:invoke",
      "Retry": [
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "Lambda.ServiceException",
            "Lambda.SdkClientException"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        },
        {
          "BackoffRate": 2.0,
          "ErrorEquals": [
            "States.ALL"
          ],
          "IntervalSeconds": 1,
          "MaxAttempts": 2
        }
      ],
      "TimeoutSeconds": 35,
      "Type": "Task"
    }
  }
}
```

Решения по определению (осознанно):

- Интеграция `arn:aws:states:::lambda:invoke` (современная
  оптимизированная интеграция) вместо прямого ARN функции:
  вход — через `Parameters.Payload.$`, выход — `{"Payload": ...}`,
  поэтому у каждого Task `OutputPath: "$.Payload"` снимает
  обёртку и дальше идёт чистый выход функции.
- `Choice` по строковому полю `$.branch` (`A` → `Score`),
  `Default` → `Respond` — по требованию скилла у Choice
  всегда есть Default.
- `TimeoutSeconds: 35` на каждом Task — больше таймаута
  Lambda (30 с), чтобы таймаут сработал на стороне
  state machine, а не только внутри функции.
- `Retry`: сначала `Lambda.ServiceException` /
  `Lambda.SdkClientException`, затем `States.ALL` последним
  (порядок — по правилу скилла: `States.ALL` всегда
  последним в массиве). `MaxAttempts: 2`, `BackoffRate: 2.0`.

Создание:

```
$ aws stepfunctions create-state-machine --name lesson10-pipeline \
    --definition file://state-machine.json \
    --role-arn arn:aws:iam::719388800987:role/lesson10-pipeline-role \
    --type STANDARD
arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline  2026-12-05T23:32:01.416000-08:00

Примечание редактора: в прогоне определение подавалось как
`file:///tmp/lesson10-src/state-machine.json` — копия определения вне
репо. Путь выше приведён к файлу репо: `state-machine.json` рядом с
этим отчётом (его текст — в §3 выше); команды выполняются из каталога
занятия.

$ aws stepfunctions describe-state-machine --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline
lesson10-pipeline  STANDARD  ACTIVE  arn:aws:iam::719388800987:role/lesson10-pipeline-role
```

Сверка определения, хранимого в AWS, с файлом:
семантическое сравнение JSON (`json.load` с обеих сторон) —
`DEFINITION_MATCH`, состояния `['Respond', 'RouteByBranch',
'Score', 'Triage']`. (sha256 хранимого текста отличается
только форматированием — AWS хранит минифицированный JSON.)

## §4. Запуски: оба SUCCEEDED

```
$ aws stepfunctions start-execution \
    --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline \
    --name "exec-a-1796542322" \
    --input '{"lead": {"name": "Anna High", "email": "anna@example.com", "company": "Acme Corp"}, "priority": "high"}'
arn:aws:states:us-east-2:719388800987:execution:lesson10-pipeline:exec-a-1796542322  2026-12-05T23:32:03.318000-08:00

$ aws stepfunctions start-execution \
    --state-machine-arn arn:aws:states:us-east-2:719388800987:stateMachine:lesson10-pipeline \
    --name "exec-b-1796542323" \
    --input '{"lead": {"name": "Bob Low", "email": "bob@example.com", "company": "Beta LLC"}, "priority": "low"}'
arn:aws:states:us-east-2:719388800987:execution:lesson10-pipeline:exec-b-1796542323  2026-12-05T23:32:04.356000-08:00
```

Имена запусков — с epoch-суффиксом: имена выполнений
уникальны в пределах state machine 90 дней (по скиллу —
`ExecutionAlreadyExists` при повторе имени).

Результаты (`describe-execution`):

```
exec-a-1796542322  SUCCEEDED
{"statusCode":200,"decision":"qualified","via":"scored",
 "message":"Lead Anna High: qualified — contact within one business day.",
 "lead":{"name":"Anna High","email":"anna@example.com","company":"Acme Corp"},
 "score":80,"stage":"respond"}

exec-b-1796542323  SUCCEEDED
{"statusCode":200,"decision":"direct","via":"direct",
 "message":"Lead Bob Low accepted (low priority) — answered in queue order.",
 "lead":{"name":"Bob Low","email":"bob@example.com","company":"Beta LLC"},
 "score":30,"stage":"respond"}
```

## §5. История выполнений (дословно)

Ветка A — `exec-a-1796542322` (19 событий, Score пройден):

```
1  ExecutionStarted
2  TaskStateEntered        Triage
3  TaskScheduled
4  TaskStarted
5  TaskSucceeded
6  TaskStateExited         Triage
7  ChoiceStateEntered      RouteByBranch
8  ChoiceStateExited       RouteByBranch
9  TaskStateEntered        Score
10 TaskScheduled
11 TaskStarted
12 TaskSucceeded
13 TaskStateExited         Score
14 TaskStateEntered        Respond
15 TaskScheduled
16 TaskStarted
17 TaskSucceeded
18 TaskStateExited         Respond
19 ExecutionSucceeded
```

Ветка B — `exec-b-1796542323` (14 событий, Score не входил):

```
1  ExecutionStarted
2  TaskStateEntered        Triage
3  TaskScheduled
4  TaskStarted
5  TaskSucceeded
6  TaskStateExited         Triage
7  ChoiceStateEntered      RouteByBranch
8  ChoiceStateExited       RouteByBranch
9  TaskStateEntered        Respond
10 TaskScheduled
11 TaskStarted
12 TaskSucceeded
13 TaskStateExited         Respond
14 ExecutionSucceeded
```

Доказательство ветвления — именно следующий после
`RouteByBranch` шаг: в запуске A это `Score`, в запуске B —
сразу `Respond`.

Логи функций (подтверждают прохождение шагов):

```
/aws/lambda/lesson10-triage
TRIAGE: {"lead": {"name": "Anna High", "email": "anna@example.com", "company": "Acme Corp"}, "priority": "high", "score": 80, "branch": "A", "stage": "triage"}
TRIAGE: {"lead": {"name": "Bob Low", "email": "bob@example.com", "company": "Beta LLC"}, "priority": "low", "score": 30, "branch": "B", "stage": "triage"}

/aws/lambda/lesson10-score
SCORE: {"lead": {"name": "Anna High", ...}, "priority": "high", "score": 80, "branch": "A", "stage": "score", "scored": true, "score_band": "high", "verdict": "qualified"}

/aws/lambda/lesson10-respond
RESPOND: {"statusCode": 200, "decision": "qualified", "via": "scored", "message": "Lead Anna High: qualified — contact within one business day.", "lead": {"name": "Anna High", ...}, "score": 80, "stage": "respond"}
RESPOND: {"statusCode": 200, "decision": "direct", "via": "direct", "message": "Lead Bob Low accepted (low priority) — answered in queue order.", "lead": {"name": "Bob Low", ...}, "score": 30, "stage": "respond"}
```

(В логах триажа также 2 строки прямого invoke из §2 —
`Test High`, обе `score: 80, branch: "A"`.)

Нюанс чтения логов: `filter-log-events --filter-pattern
"TRIAGE: ..."` падает с `InvalidParameterException:
Invalid character(s) in term ':'` — двоеточие в термине
фильтра недопустимо. Рабочий способ — фильтр без паттерна
+ `grep` по выводу.

## §6. Retention логов

```
$ aws logs put-retention-policy --log-group-name /aws/lambda/lesson10-triage --retention-in-days 7
$ aws logs put-retention-policy --log-group-name /aws/lambda/lesson10-score --retention-in-days 7
$ aws logs put-retention-policy --log-group-name /aws/lambda/lesson10-respond --retention-in-days 7
$ aws logs describe-log-groups --log-group-name-prefix /aws/lambda/lesson10-<fn>
/aws/lambda/lesson10-triage   7
/aws/lambda/lesson10-score    7
/aws/lambda/lesson10-respond  7
```

## §7. Сравнение со скиллом Agent Toolkit

Каталог: `skills-src/` — 28 скиллов, `repo/skills/` — 28 файлов.
Отдельного сервисного скилла `aws-step-functions` НЕТ.
Маршрутизатор `aws-serverless` (`skills-src/aws-serverless/
SKILL.md`, 215 строк; компилированная страница
`repo/skills/aws-serverless.md`) в Step 3 («Orchestration:
Durable Functions vs Step Functions») и в
`references/orchestration.md` (157 строк) ссылается на
скиллы реализации `aws-step-functions` и
`aws-lambda-durable-functions` — обоих в каталоге нет.
Тот же паттерн, что в занятии 8 (ссылка на несуществующий
`amazon-dynamodb`) и в занятии 9 (нет `amazon-sqs` /
`amazon-eventbridge`). Дополнительно: таблица ошибок
Step Functions в `references/troubleshooting.md`
(раздел «Step Functions errors»).

Что в скилле есть по нашей теме (SKILL.md Step 3 +
orchestration.md):

- Сигнал выбора: явный запрос ASL/state-машины, визуальный/
  аудируемый workflow, общий контракт между командами,
  JSONata, Distributed Map, TestState — → Step Functions.
  Code-first сигналы (код на Lambda, Python 3.13+,
  durable-ожидания) — → Durable Functions. Наш план
  явно требует state-машину (ASL) — сигнал Step Functions,
  выбор однозначен по скиллу; Durable Functions упомянута
  одной строкой как альтернатива.
- Standard vs Express: Standard — до 1 года, exactly-once,
  история 90 дней, `.sync`/`waitForTaskToken`/Distributed
  Map поддерживаются; Express — до 5 минут, at-least-once/
  at-most-once, история только в CloudWatch Logs.
  Мы взяли STANDARD (долгоживущий конвейер, exactly-once,
  история доступна без включения логов).
- Лимиты: payload между состояниями ≤ 256 KiB (наши ~200
  байт — хранить в S3 нечего); Inline Map ≤ 40 конкурентных;
  Distributed Map до 10 000 (только Standard); 25 000 записей
  истории (наши запуски — 19 и 14); выход `Parallel` — массив
  (Parallel не использовали).
- `Choice` — всегда с `Default` (у нас `Default` → `Respond`).
- Ошибки: `States.ALL` НЕ ловит `States.DataLimitExceeded`
  и `States.Runtime` (терминальные, проектируются вокруг,
  а не ретраятся); `Retry`: `States.ALL` — всегда последним,
  ретраи — до `Catch`; `TimeoutSeconds` — на каждом Task;
  всегда ретраить `Lambda.ServiceException` /
  `Lambda.SdkClientException`; `JitterStrategy: "FULL"`
  против thundering herd (у нас дефолт `NONE` — два ретрая
  с интервалом 1 с, hello-world); слушать падения верхнего
  уровня через EventBridge (`source: aws.states`,
  `detail-type: Step Functions Execution Status Change`,
  `status: [FAILED, TIMED_OUT, ABORTED]`).
- `ExecutionAlreadyExists` — имена выполнений уникальны
  90 дней (мы — `exec-a-<epoch>` / `exec-b-<epoch>`).
- `States.Permissions` — у роли исполнения не хватает прав
  на целевой сервис (наша роль — ровно `lambda:InvokeFunction`
  на три функции).
- Безопасность (SKILL.md, конец): состояние workflow хранит
  полный вход/выход в истории — включить execution logging,
  аларм на падения, least-privilege роли, никогда не гнать
  секреты/токены/PII через состояние (только указатели
  Secrets Manager/ARN), customer-managed KMS при
  чувствительности. Наши payload'ы — тестовые лиды на
  `example.com`, реальных PII нет.
- Troubleshooting: `States.TaskFailed` → Retry/Catch;
  `States.Timeout` → `TimeoutSeconds` (+ `HeartbeatSeconds`
  для долгих задач); `States.DataLimitExceeded` → S3 + ключи.

Чего в скилле нет: пошаговой процедуры создания ролей,
функций и state machine — команды брались из прямого CLI
и документации AWS.

Расхождения с рекомендациями скилла (зафиксированы как долг):
execution logging не включён, аларма на падения и слушателя
EventBridge `aws.states` нет; `JitterStrategy` оставлен
дефолтным; вместо JSONata для снятия обёртки использован
`OutputPath: "$.Payload"` (осознанный минимум);
предпочтение прямых SDK-интеграций вместо Lambda-посредников
к hello-world неприменимо — шаги по условию именно Lambda.
Вывод, как в занятиях 5–9: процедура прямым CLI дословно
воспроизводит модель скилла, но скилл как исполнительный
инструмент для Step Functions в каталоге отсутствует.

## §8. Цена

```
$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

ActualSpend 0.0 при лимите $0.01. Математика: Step Functions
Standard — 4000 переходов/мес бесплатно, наших — 7
(4 в запуске A: Triage, RouteByBranch, Score, Respond;
3 в запуске B: Triage, RouteByBranch, Respond); Lambda —
1 млн вызовов/мес бесплатно, наших — 7 (triage ×4,
score ×1, respond ×2); CloudWatch Logs — единицы КБ
в пределах Free Tier. Траты занятия: $0.00.

## §9. Чистота аккаунта (инвентаризация после занятия)

```
S3 buckets:      hack-temple-lesson2-s3-20261205
Lambda:          lesson6-hello, lesson7-hello, lesson8-leads,
                 lesson9-processor, lesson10-triage, lesson10-score,
                 lesson10-respond
StateMachines:   lesson10-pipeline
SQS queues:      lesson9-queue, lesson9-queue-dlq
DynamoDB:        lesson8-leads
EventBridge:     lesson6-hourly (ENABLED), lesson9-test-rule (ENABLED)
API Gateways:    pwjyhl76p0 lesson7-api
EC2 instances:   нет
IAM roles:       lesson6/7/8/9-lambda-role,
                 lesson10-triage-role, lesson10-score-role,
                 lesson10-respond-role, lesson10-pipeline-role
Budget:          ActualSpend 0.0
```

Только ресурсы занятия 10 + живые hello-world занятий
2, 6, 7, 8, 9. Лишнего нет. Живые hello-world проверены
поименно: бакет занятия 2 на месте, `lesson6-hourly`
ENABLED, `lesson7-api` на месте, таблица `lesson8-leads`
ACTIVE (проверено в занятии 9, состояние не менялось),
в DLQ занятия 9 по-прежнему лежит отравленное сообщение
(`ApproximateNumberOfMessages: 1`).

## §10. Что оставлено живым

- State machine `lesson10-pipeline` (STANDARD, ACTIVE).
- Функции `lesson10-triage`, `lesson10-score`,
  `lesson10-respond` (Active, Python 3.12, 128 МБ, 30 с).
- Роли `lesson10-triage-role`, `lesson10-score-role`,
  `lesson10-respond-role`, `lesson10-pipeline-role`.
- Retention логов трёх функций — 7 дней.
- Два завершённых запуска в истории (`exec-a-1796542322`,
  `exec-b-1796542323`, оба SUCCEEDED).

## §11. Долги

- CloudWatch-логирование state machine не включено; нет
  аларма на `FAILED` и слушателя EventBridge (`aws.states`).
- У Task'ов только `Retry`, нет `Catch` в состояние-обработчик
  ошибок.
- Отрицательный контроль прав роли исполнения не делался.
- `Parallel` и `Map` не упражнялись — только `Choice`.
- `JitterStrategy` — дефолт `NONE` вместо рекомендованного
  скиллом `FULL`.
