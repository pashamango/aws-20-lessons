# Занятие 18. CDK / CloudFormation — полный отчёт

Дата: 06.12.2026, ~06:50–07:00 PT. Аккаунт: Hack Temple, ID 719388800987,
регион us-east-2, CLI-профиль `hack-temple`. Сессия AWS свежая
(re-auth 06.12 ~06:37, живёт ~12 часов).

## 1. Отклонение исполнителя (зафиксировано честно)

По плану исполнитель — agy, но agy занят очередью флота ночной смены.
Codex закрыт решением Павла 05.12.2026 ~21:10 — никакого `codex exec`
ни в каком виде; бинарь codex не запускался вообще. Работа — напрямую
через AWS CLI на Wolfram (SSH-туннель), как в занятиях 2–17.

## 2. Выбор инструмента: CDK, а не голый CloudFormation

Условие задачи: если CDK ставится чисто и быстро — CDK, иначе
CloudFormation YAML с фиксацией причины. Проверка по факту:

- `npm install -g aws-cdk` — 1 пакет за ~2 с, версия **2.1149.0**
  (build c3b0413). Node v25.9.0 (`/opt/homebrew/bin/node`), npm рядом.
- `cdk init app --language typescript` — ~25 с, `npm install`
  зависимостей прошёл (предупреждение только о deprecated `glob@10.5.0`,
  на работу не влияет). `aws-cdk-lib` ^2.277.0, `constructs` ^10.5.0,
  `tsx` ^4.23.0, TypeScript ~7.0.2.
- `cdk synth --strict` — OK с первой успешной попытки (см. заминку
  §7.1 про кавычки в heredoc).

Вывод: CDK. Причина — установка заняла секунды, а CDK даёт ровно то,
что изучает занятие: инфраструктура как код с синтезом в CloudFormation.
Синтезированный шаблон приложен как `template.yaml` (17 677 байт;
исходный JSON 20 707 байт) — roundtrip-проверка `json == yaml`
пройдена, 26 ресурсов. CDK-приложение — в `cdk-app/`.

## 3. Стек lesson18-stack: что в коде

Файлы: `cdk-app/bin/lesson18-cdk.ts` (stackName `lesson18-stack`,
env account 719388800987 / region us-east-2),
`cdk-app/lib/lesson18-cdk-stack.ts` (стек),
`cdk-app/lib/lambda/index.py` (код функции),
`cdk-app/cdk.json`, `cdk-app/package.json`.

Ресурсы (имена — с префиксом `lesson18-`, чтобы не пересекаться
с живыми ресурсами уроков 6–8):

| Ресурс | Имя | Свойства |
|---|---|---|
| S3 Bucket | `lesson18-stack-bucket-719388800987` | BlockPublicAccess (все 4), SSE-S3 (AES256), `removalPolicy: DESTROY`, `autoDeleteObjects: true` |
| DynamoDB Table | `lesson18-leads` | partition key `lead_id` (STRING), `PAY_PER_REQUEST`, `removalPolicy: DESTROY` |
| Lambda Function | `lesson18-hello` | Python 3.12, 128 МБ, 30 с, код — asset `lib/lambda/index.py`, env `TABLE_NAME` |
| REST API | `lesson18-api` | stage `prod`, `GET /hello`, `POST /leads`, `GET /leads/{id}`, Lambda proxy |
| IAM Role/Policy | авто (CDK) | только логи + `grantReadWriteData` на таблицу + `grantReadWrite` на бакет |
| LogGroup | `/aws/lambda/lesson18-hello` | авто (CDK) |

Поведение функции (один handler, маршрутизация по
`httpMethod` + `path`): `GET /hello` → `{"message": "hello from
lesson 18", "lesson": 18}`; `POST /leads` → валидация JSON,
`lead_id` обязателен, дубль → 409, иначе `PutItem` → 200;
`GET /leads/{id}` → `GetItem`, нет — 404; прочее — 404.

Синтезированный шаблон: 26 ресурсов, 15 типов
(`AWS::S3::Bucket`, `AWS::S3::BucketPolicy`,
`Custom::S3AutoDeleteObjects`, `AWS::DynamoDB::Table`,
`AWS::Lambda::Function` ×2 — наша + провайдер auto-delete,
`AWS::Lambda::Permission` ×6, `AWS::IAM::Role` ×2,
`AWS::IAM::Policy`, `AWS::Logs::LogGroup`,
`AWS::ApiGateway::RestApi/Resource` ×3/`Method` ×3/
`Deployment/Stage`, `AWS::CDK::Metadata`). Один feature-flag
не настроен (`cdk flags` — информационное замечание synth,
не ошибка).

Bootstrap: `cdk bootstrap aws://719388800987/us-east-2` —
`CDKToolkit` CREATE_COMPLETE 06:53:21 (12/12), staging-бакет
`cdk-hnb659fds-assets-719388800987-us-east-2`.

## 4. Проверки с квитанциями

### 4.1 Деплой

```text
$ npx cdk deploy --require-approval never
lesson18-stack | 27/27 | 6:54:52 AM | CREATE_COMPLETE | AWS::CloudFormation::Stack | lesson18-stack
✅  Lesson18CdkStack (lesson18-stack)
✨  Deployment time: 67.13s
Outputs:
Lesson18CdkStack.ApiUrl = https://ezytvjs4dc.execute-api.us-east-2.amazonaws.com/prod/
Lesson18CdkStack.BucketName = lesson18-stack-bucket-719388800987
Lesson18CdkStack.FunctionName = lesson18-hello
Lesson18CdkStack.TableName = lesson18-leads
Stack ARN: arn:aws:cloudformation:us-east-2:719388800987:stack/lesson18-stack/d30715b0-f184-11f1-afd6-0affe74d2787
```

`describe-stacks` → `CREATE_COMPLETE`. `describe-stack-resources` →
26 ресурсов, все `CREATE_COMPLETE`.

### 4.2 Живые проверки API (curl с Wolfram)

```text
GET  /hello          → 200 {"message": "hello from lesson 18", "lesson": 18}
POST /leads {"lead_id":"l18-001","name":"Test Lead","email":"test@example.com"}
                     → 200 {"lead_id": "l18-001", "stored": true}
GET  /leads/l18-001  → 200 {"email": "test@example.com", "lead_id": "l18-001", "name": "Test Lead"}
GET  /leads/nope     → 404 {"error": "not found"}
```

### 4.3 Ресурсы поименно

- S3: `head-bucket --bucket lesson18-stack-bucket-719388800987` →
  `BucketArn: arn:aws:s3:::lesson18-stack-bucket-719388800987`,
  `BucketRegion: us-east-2`.
- Lambda: `get-function --function-name lesson18-hello` →
  `lesson18-hello  python3.12  Active`.
- DynamoDB: `describe-table --table-name lesson18-leads` →
  `lesson18-leads  ACTIVE  PAY_PER_REQUEST`.
- API Gateway: `get-rest-apis --query items[?name=='lesson18-api']` →
  `ezytvjs4dc  lesson18-api`.

### 4.4 Удаление одной командой

```text
$ npx cdk destroy --force
lesson18-stack | 26 | 6:55:49 AM | DELETE_COMPLETE | AWS::CloudFormation::Stack | lesson18-stack
✅  Lesson18CdkStack (lesson18-stack): destroyed
```

Проверка пустоты (всё — ожидаемые ошибки «нет такого»):

- `describe-stacks --stack-name lesson18-stack` → `ValidationError:
  Stack with id lesson18-stack does not exist`.
- `head-bucket` → 404 Not Found.
- `get-function` → `ResourceNotFoundException: Function not found`.
- `describe-table` → `ResourceNotFoundException: Table: lesson18-leads
  not found`.
- `get-rest-apis` по имени `lesson18-api` → пусто.
- `curl .../prod/hello` → HTTP 403 (API больше не существует).

### 4.5 Уборка bootstrap (чтобы аккаунт остался чистым)

- `delete-stack --stack-name CDKToolkit` + `wait
  stack-delete-complete` → `CDKTOOLKIT-DELETED`.
- Staging-бакет: `s3 rm --recursive` удалил 3 объекта
  (2 zip ассетов + 1 JSON шаблона, ~26 КБ); первый
  `delete-bucket` упал `BucketNotEmpty` — бакет версионированный,
  `s3 rm` версии не трогает. Удалены 3 версии + 3 delete-маркера
  (`list-object-versions` → `delete-object --version-id`),
  повторный `delete-bucket` → OK, `head-bucket` → 404.
- `list-stacks`: живых стеков нет; в DELETE_COMPLETE — только
  `lesson18-stack` и `CDKToolkit` (исторические записи, не ресурсы).

### 4.6 Живые hello-world уроков 2, 6–17 — на месте

- CloudFront (урок 16): `ECTGZWAXOFSA8  Deployed
  dmi05oyu9ntuc.cloudfront.net`.
- Cognito (урок 17): `us-east-2_uN9MTfh2C  lesson17-users`.
- S3 (урок 2): `hack-temple-lesson2-s3-20261205` — `head-bucket` OK.
- Lambda: `lesson6-hello`, `lesson7-hello`, `lesson8-leads`,
  `lesson9-processor`, `lesson10-triage/score/respond` — все на месте.
- DynamoDB: `lesson8-leads`.

## 5. Сравнение со скиллами Agent Toolkit (письменно)

Каталог на Wolfram: `~/.openclaw/skills/` — **28 записей**,
`~/.agents/skills/` — 28 записей (включая посторонний
`arc-studio-master` вне AWS-набора). Впервые в программе
релевантные сервисные скиллы **ЕСТЬ** (в занятиях 8–11, 13, 15, 16
их не было — фиксировалось как пробел):

- `aws-cdk` v2 — 91 строка: bootstrap, `synth --strict` → `diff` →
  `deploy`, `destroy`, `removalPolicy: DESTROY` + `autoDeleteObjects`,
  `grant*()` для межресурсных прав, cdk-nag, drift, Express/hotswap
  только для dev.
- `aws-cloudformation` v3 — 251 строка: авторство шаблонов с secure
  defaults (S3: PublicAccessBlock + шифрование + запрет не-HTTPS,
  `DeletionPolicy: Retain` для stateful), валидация (cfn-lint,
  cfn-guard, `validate-template`), Express mode, диагностика падений,
  таблица «CloudFormation vs CDK» (CloudFormation — когда шаблонов
  YAML/JSON уже есть и ресурсов < 50; CDK — когда нужны переиспользуемые
  абстракции).
- `aws-cdk-blocks` v1 — 131 строка: CDK Blocks (инфраструктура +
  код приложения в одном пакете) — к уроку не применялся, это
  следующий уровень абстракции; отмечен как кандидат для капстоуна.

Что совпало с нашей процедурой:

- Bootstrap перед первым деплоем; `synth --strict` до деплоя;
  `cdk deploy` / `cdk destroy` — те же команды.
- S3 secure defaults: BlockPublicAccess все 4, SSE-S3 — в стеке есть.
- `removalPolicy: DESTROY` + `autoDeleteObjects: true` — дословно
  предупреждение скилла («Non-empty S3 buckets persist after destroy»),
  применено; без этого `destroy` оставил бы бакет.
- Least privilege через `grantReadWriteData` / `grantReadWrite`
  вместо широких политик — как требует скилл.
- Express/hotswap не использовались — скилл запрещает их вне dev,
  а урок — про воспроизводимый деплой, не про скорость итерации.

Сознательные отступления (зафиксированы, не ошибки):

- **DeletionPolicy для stateful-ресурсов.** Скилл рекомендует
  `Retain` для S3/DynamoDB. У нас — `Delete`: стек учебный, его
  смысл — исчезнуть целиком одной командой; данные — один тестовый
  лид `l18-001`. Для боевого стека — Retain, как пишет скилл.
- **Имена ресурсов заданы явно** (`bucketName`, `tableName`,
  `functionName` с префиксом `lesson18-`). Скилл советует избегать
  hardcoded имён (`!Sub "${AWS::StackName}-..."`); у нас имя бакета
  содержит суффикс аккаунта для глобальной уникальности, остальные —
  фиксированные по требованию задачи (префикс `lesson18-`,
  изоляция от живых ресурсов уроков 6–8). Для переиспользуемого
  шаблона — параметризовать (см. §8).
- **`cdk diff` перед деплоем не запускался**: стек новый, diff
  против несуществующего стека пуст по определению; скилл требует
  diff перед деплоем в production — здесь не production.

Что не применялось (честно):

- `cfn-lint` / `cfn-guard` / `cloudformation validate-template`:
  локальной валидации шаблона, кроме `synth --strict`, не было —
  cfn-lint в окружении Wolfram не установлен; деплой прошёл с
  первой попытки, ошибок шаблона не было. Долг: поставить cfn-lint
  и прогнать `template.yaml` до капстоуна.
- `cdk-nag` (AwsSolutionsChecks), drift-check (`cdk drift`),
  Express mode — не нужны для одноразового учебного стека.
- CDK Blocks — не по теме урока (стек из готовых конструктов L2,
  а не Blocks-пакеты).

## 6. Математика цены

- CloudFormation (сервис) — $0 всегда, лимитов на число стеков
  для урока нет.
- Lambda `lesson18-hello`: 4 вызова (hello + POST + 2 GET) ×
  128 МБ × <1 с — ~0.0000005 ГБ-с против 400 000 ГБ-с Free Tier.
- API Gateway: 4 вызова против 1 млн/мес Free Tier.
- DynamoDB on-demand: 3 операции (PutItem + 2 GetItem) против
  25 ГБ Free Tier.
- S3: 0 объектов в учебном бакете; bootstrap-бакет: 3 объекта
  ~26 КБ за ~5 минут.
- Итог по прайсу: $0.00. Бюджет `zero-spend-alarm` (лимит $0.01,
  регион us-east-1): **ActualSpend $0.0** — подтверждено вызовом
  `budgets describe-budget` после удаления.

## 7. Заминки (честно)

1. **Heredoc съел кавычки.** Первый `synth` упал с TS1003:
   `import { Lesson18CdkStack } from ../lib/lesson18-cdk-stack`
   — одинарные кавычки внутри heredoc конфликтовали с одинарным
   квотингом внешней ssh-команды. Исправлено: файлы написаны
   локально на VM и перекинуты `scp`; повторный `synth --strict` —
   OK. Потеряно ~5 минут, на AWS ничего не создавалось.
2. **Версионированный staging-бакет.** Первый `delete-bucket`
   после удаления `CDKToolkit` упал `BucketNotEmpty`: `s3 rm
   --recursive` удаляет только текущие версии. Удалены 3 версии +
   3 delete-маркера через `list-object-versions` /
   `delete-object --version-id`, повтор — OK. Урок: bootstrap-бакет
   CDK версионирован по умолчанию — чистить надо версии, не объекты.
3. **Exit 254 у `cdk destroy`.** Сам destroy прошёл (26/26
   DELETE_COMPLETE, «destroyed»); 254 — от финального
   `describe-stacks` в той же ssh-команде, который и должен был
   упасть: стек не существует. Это подтверждение удаления,
   а не ошибка.

## 8. Идея продукта: «инфраструктура одной кнопкой»

Для клиентов и демо: CDK-шаблон стенда (S3 + Lambda + API +
DynamoDB) разворачивается за ~1 минуту одной командой
(`cdk deploy`) и удаляется одной командой (`cdk destroy`),
в простое стоит $0. Один код — много стендов: имя проекта
параметром, окружения (dev/staging/prod) — контекстом CDK.
Дальше: параметризация имён (убрать hardcoded `lesson18-`),
`cdk-nag` по умолчанию, CI через CDK Pipelines, pre-deploy
`cfn-lint` + `cdk diff` в пайплайне, готовые пресеты
(лендинг + API + лиды; бот + очередь; дашборд + Athena).
Связь с капстоуном (урок 20): «Монитор лидов» — тот же стек
плюс EventBridge и SES, деплой одной командой.

В бэклог офиса (`lessons/INDEX.md`).

## 9. Файлы записи

- `README.md` — краткая запись занятия.
- `report-full.md` — этот файл.
- `template.yaml` — синтезированный CloudFormation-шаблон стека
  (конвертация JSON → YAML, roundtrip-эквивалентность проверена).
- `cdk-app/` — исходный CDK-код: `bin/lesson18-cdk.ts`,
  `lib/lesson18-cdk-stack.ts`, `lib/lambda/index.py`,
  `cdk.json`, `package.json`. `node_modules/` и `cdk.out/`
  в репо не кладутся (артефакты сборки; `cdk.out/` пересоздаётся
  командой `synth`).

## 10. Итог

Стек из уроков 6–8 описан кодом (CDK/TypeScript), синтезирован
в CloudFormation (26 ресурсов), развёрнут за 67 с, проверен
end-to-end (API 200, запись и чтение лида, 404 на отсутствующем),
удалён одной командой, следов в аккаунте не осталось
(bootstrap тоже убран). Траты $0.00. Скиллы `aws-cdk` и
`aws-cloudformation` в каталоге есть и совпали с процедурой.
