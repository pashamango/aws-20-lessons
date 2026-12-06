# Занятие 18 — Чертёж: опиши дом кодом и построй его за минуту

**Уровень 18. Цена: $0.00. Время: ~10 минут (деплой 67.13 с).
Награда: живой чертёж — стек, который собирается одной командой и исчезает одной командой.**

**Исполнитель — прямой CLI** (Codex недоступен: модель недоступна для
ChatGPT-аккаунта; agy — см. [дисклеймер плана](../../aws-study-plan-20-lessons.md);
бинарь codex в этом занятии не запускался).

## Зачем

Занятия 6–8 ты собирал руками: бакет, функция, таблица, API —
каждый клик отдельно. Руками собранный стенд нельзя повторить
точно, а повторить его через месяц — нельзя вовсе. Инфраструктура
как код решает это: ты описываешь стенд кодом, а машина строит
его по чертежу — одинаково каждый раз, за минуту, и сносит одной
командой, не оставляя следов.

Метафора простая: ручная сборка — это лепить дом из глины,
чертёж — это типография. По чертежу дом печатается заново хоть
сто раз, и каждый отпечаток совпадает с первым до винтика.

## Загадка

Что можно построить за 67 секунд, снести одной командой —
и после сноса не останется даже пыли? Ответ — в разделе
«Проверка»: ты увидишь его своими глазами, когда API ответит
200, а после удаления — 403.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и
  команды в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 06–08 (стек воспроизводит их: S3 + Lambda +
  API + DynamoDB), 04 (бюджет) и 05 (CLI/профиль).
- Node.js + npm для CDK (в прогоне — Node v25.9.0,
  `aws-cdk` 2.1149.0). CDK-приложение — в `cdk-app/` рядом,
  синтезированный шаблон — `template.yaml` рядом.

## Шаги

**1.** Выбор инструмента: CDK, а не голый CloudFormation. CDK CLI
встал чисто и быстро: `npm install -g aws-cdk` — 1 пакет за ~2 с,
версия 2.1149.0 (Node v25.9.0, `aws-cdk-lib` ^2.277.0,
`constructs` ^10.5.0). Поэтому по условию задачи — CDK
(TypeScript), а не голый YAML:

```bash
npm install -g aws-cdk
cdk init app --language typescript
```

`cdk init` — только для создания НОВОГО пустого приложения:
команда создаёт приложение в текущем (пустом) каталоге.
Готовое приложение этого занятия — в `cdk-app/` рядом,
запускать init поверх него не надо. Все команды ниже (synth,
bootstrap, deploy, destroy) выполняются изнутри каталога
`cdk-app/`.

**2.** Синтезируй шаблон и подготовь окружение:

```bash
cdk synth --strict
cdk bootstrap aws://719388800987/us-east-2
```

Синтез: `cdk synth --strict` — OK, 26 ресурсов, 15 типов.
Bootstrap: стек `CDKToolkit` CREATE_COMPLETE 06:53:21,
staging-бакет `cdk-hnb659fds-assets-719388800987-us-east-2`.
Аккаунт в `bootstrap` — наш; читатель подставляет свой.
То же — в `bin/lesson18-cdk.ts` (строка 8): там стоит плейсхолдер
`<YOUR_ACCOUNT_ID>` — подставь свой ID до `cdk deploy`, иначе
деплой упадёт (стек привязан к аккаунту, а имя бакета
`lesson18-stack-bucket-<account>` производится от него).

**3.** Разверни стек:

```bash
npx cdk deploy --require-approval never --profile hack-temple
```

Помета редактора: `--profile hack-temple` в `cdk deploy` —
уточнение редактора по образцу других занятий (профиль курса);
в исходном прогоне deploy шёл без `--profile`
(`npx cdk deploy --require-approval never`), сессия AWS была
свежей. Тот же `--profile` при необходимости добавляется
и к остальным командам `cdk`.

Деплой: 67.13 с, CREATE_COMPLETE 06:54:52. Stack ARN:
`arn:aws:cloudformation:us-east-2:719388800987:stack/lesson18-stack/d30715b0-f184-11f1-afd6-0affe74d2787`.

**4.** Снеси стек одной командой:

```bash
npx cdk destroy --force
```

`cdk destroy --force` — 26/26 DELETE_COMPLETE, стек уничтожен
~06:55:49. Проверка пустоты: `describe-stacks` →
`ValidationError: Stack with id lesson18-stack does not exist`;
бакет — 404 Not Found; функция — `ResourceNotFoundException`;
таблица — `ResourceNotFoundException`; список API пуст;
curl на старый endpoint — 403.

**5.** Убери bootstrap, чтобы аккаунт остался чистым:

```bash
aws cloudformation delete-stack --stack-name CDKToolkit
```

Стек `CDKToolkit` — `delete-stack` → DELETE_COMPLETE;
staging-бакет освобождён (3 объекта + 3 версии + 3 delete-маркера —
бакет версионированный, первый `delete-bucket` честно упал
`BucketNotEmpty`) и удалён, `head-bucket` — 404. В `list-stacks`
остались только две записи DELETE_COMPLETE (`lesson18-stack`,
`CDKToolkit`) — живых следов урока нет.

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Что в стеке

Стек `lesson18-stack` — уроки 6–8 в коде (CDK-приложение —
в `cdk-app/`: `bin/lesson18-cdk.ts`, `lib/lesson18-cdk-stack.ts`,
`lib/lambda/index.py`, `cdk.json`, `package.json`):

- S3-бакет `lesson18-stack-bucket-719388800987` (BlockPublicAccess,
  SSE-S3, `removalPolicy: DESTROY` + `autoDeleteObjects: true`);
- таблица DynamoDB `lesson18-leads` (ключ `lead_id`, on-demand,
  `removalPolicy: DESTROY`);
- функция `lesson18-hello` (Python 3.12, 128 МБ, 30 с; код — asset
  `lib/lambda/index.py`; права только через `grantReadWriteData`
  на таблицу и `grantReadWrite` на бакет — least privilege);
- REST API `lesson18-api` (stage `prod`): `GET /hello`,
  `POST /leads`, `GET /leads/{id}` — все Lambda proxy.

Синтезированный CloudFormation-шаблон приложен рядом как
`template.yaml` (18 609 байт, побайтово эквивалентен
синтезированному JSON 20 707 байт — проверено roundtrip
`json == yaml`).

⚠️ **`template.yaml` — синтезированный архив, не предназначен для прямого
`create-stack`.** Шаблон привязан к ассетам исходного аккаунта в
staging-бакете `cdk-hnb659fds-assets-719388800987-us-east-2` (код функции
`lesson18-hello` — S3Key `95116872d2ab46770f7c661a5e0aba01415c25026faab62ba7e457483100d399.zip`)
и к bootstrap-окружению (параметр `/cdk-bootstrap/hnb659fds/version`):
прямой `create-stack` с этим файлом в другом аккаунте или окружении не
сработает — ассетов там нет. Для развёртывания используй CDK
(`cdk deploy`) из каталога `cdk-app/` рядом; помета — также в шапке
самого `template.yaml`.

## Проверка hello-world

Endpoint: `https://ezytvjs4dc.execute-api.us-east-2.amazonaws.com/prod/`

```text
GET /hello            → 200 {"message": "hello from lesson 18", "lesson": 18}
POST /leads l18-001   → 200 {"lead_id": "l18-001", "stored": true}
GET /leads/l18-001    → 200 {"email": "test@example.com", "lead_id": "l18-001", "name": "Test Lead"}
GET /leads/nope       → 404 {"error": "not found"}
```

Поименно: бакет `head-bucket` OK, функция `lesson18-hello`
Active / python3.12, таблица `lesson18-leads` ACTIVE /
PAY_PER_REQUEST, API `ezytvjs4dc` (`lesson18-api`).
Все 26 ресурсов стека — CREATE_COMPLETE.

Ответ на загадку: стек. Он строится по чертежу за 67 секунд,
а сносится одной командой — и после сноса от него не остаётся
ничего, кроме двух записей DELETE_COMPLETE в истории.

## Награда

Живой артефакт: сам чертёж. Стек из уроков 6–8 описан кодом
(CDK/TypeScript), синтезирован в CloudFormation (26 ресурсов),
развёрнут за 67 с, проверен end-to-end (API 200, запись и чтение
лида, 404 на отсутствующем), удалён одной командой, следов
в аккаунте не осталось (bootstrap тоже убран). Живые hello-world
уроков 2, 6–17 на месте: distribution `ECTGZWAXOFSA8` (Deployed),
user pool `us-east-2_uN9MTfh2C` (`lesson17-users`), бакет урока 2,
функции уроков 6–10, таблица `lesson8-leads`. Идея продукта
в бэклог: «Инфраструктура одной кнопкой» — CDK-шаблон стенда
(S3 + Lambda + API + DynamoDB) разворачивается за ~1 минуту
одной командой и удаляется одной командой, в простое стоит $0.

Цена: $0. CloudFormation бесплатен; Lambda, API Gateway,
DynamoDB и S3 жили ~2 минуты — глубоко внутри Free Tier.
Bootstrap-бакет жил ~5 минут, 3 объекта ~26 КБ — $0. Бюджет
`zero-spend-alarm` (лимит $0.01, us-east-1): ActualSpend **$0.0**.

## Приз за уникальную ошибку: «Удали bootstrap — а он версионированный»

Уборка bootstrap: первый `delete-bucket` staging-бакета упал
`BucketNotEmpty`. Бакет версионированный, `s3 rm --recursive`
версии не трогает. Удалены 3 версии + 3 delete-маркера,
повтор — OK. Сохрани отказ дословно. Это приз: урок о том, что
удаление — тоже процедура, и у бакета есть прошлое, которое
не стирается одной командой.

## Side comment

Наставник на полях: в этом занятии сервисные скиллы впервые
ЕСТЬ — `aws-cdk` v2, `aws-cloudformation` v3 и `aws-cdk-blocks` v1.
Процедура совпала со скиллами (bootstrap → `synth --strict` →
deploy → destroy, `removalPolicy: DESTROY` + `autoDeleteObjects`,
secure defaults S3, least privilege через `grant*()`). А вот
сознательное отступление — `DeletionPolicy: Delete` вместо
рекомендуемого скиллом Retain для stateful-ресурсов: стек
учебный и должен исчезать целиком. Для боевого стека — Retain,
как пишет скилл. Не применялись: cfn-lint/cfn-guard, `cdk-nag`,
drift-check, Express/hotswap (dev-only, для урока не нужны).

## Что дальше

Переходи к занятию 19. Чертёж у тебя в руках — теперь отправь
лендинг в типографию, которая сама печатает и развешивает его
по сети.
