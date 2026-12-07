# Занятие 01 — IAM: паспортный стол облака

**Уровень 1. Цена: $0.00. Время: ~10 минут основного прохода
(20:44–20:52 PT 05.12.2026) плюс доборы — ещё ~10 минут.
Награда: проверенный скрипт `lesson01.sh` и чистый аккаунт.**

Дата: 05.12.2026, ~20:44–20:52 PT. Аккаунт: ID `719388800987`,
регион `us-east-2`, CLI-профиль `hack-temple`. Исполнитель: Codex —
не запустился; все шаги выполнены напрямую AWS CLI (отклонение,
см. ниже). Статус: завершено с зафиксированным отступлением
(добор 2 — Put/Get, 05.12.2026 ~21:14 PT) — assume-role от
IAM-пользователя выполнен, дословный AccessDenied получен,
Put/Get объекта от имени роли выполнены после завершения
регистрации S3. Бакет занятия 01 не создан (шаг 1, `NotSignedUp`) —
отступление зафиксировано. Полный отчёт исполнителя:
[report-full.md](report-full.md). Логи команд — на локальной машине
(эфемерны, `/tmp` очищен после добора 2).

## Зачем

В AWS у каждого — свой паспорт: root, пользователь, роль.
Root всемогущ, но одинок: он не может притвориться никем другим,
а значит, не может проверить, что умеет его же собственная роль.
Это занятие — паспортный стол: заводим временного пользователя,
выдаём ему одно-единственное право — попросить роль, — смотрим,
как роль живёт, как ей отказывают, а потом стираем все следы.

Метафора простая: роль — это костюм с карманами только под
два ключа. Надеть его может лишь тот, кому ты сам выдал
приглашение. А root в костюм не влезает по определению.

## Загадка

Кто в AWS всемогущ, но не может стать никем другим?
Ответ — в разделе «Проверка»: ты увидишь его своими глазами,
когда root попробует принять роль.

## Что на руках

- Свой AWS-аккаунт (Free Tier) с **завершённой регистрацией** —
  подписка на S3 и EC2. В нашем проходе регистрация не была
  завершена, и шаги 1, 3–4 упирались в `NotSignedUp` (S3)
  и `OptInRequired` (EC2), пока регистрация не завершилась
  (см. «Добор 2» и занятие 02, «Предыстория»); читателю стоит
  завершить регистрацию до начала.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01; в нашем проходе он уже существовал до занятия 01.
- Предыдущих занятий не требуется — это первое занятие курса.

## Что изучали

IAM по нашему индексу (`skills/aws-iam.md`, `skills/aws-security.md`
в этом репо): root, IAM-пользователи, роли, политики, least privilege,
MFA, trust policy, confused deputy protection (`aws:SourceAccount` /
`aws:SourceArn`), STS-лимиты (role chaining — максимум 1 час),
`iam:PassRole` с `Resource: "*"` — privilege escalation. Директива
скилла aws-security — дословно: «STOP — Do not answer from general
knowledge», только read-only API.

## Честно: масштаб реконструкций в занятии

Это занятие почти целиком состоит из реконструкций — читай
сводку до начала, чтобы знать, чему здесь можно верить дословно,
а чему — нет.

- **Всего 25 додумок модели: 19 — в `lesson01.sh` (шапка и шаги 1, 3–5,
  7–12), 6 — в этом README** (trust.json/policy.json,
  inline-политика, создание роли/политики и assume-role, имя
  профиля). Помета `[додумка модели: ...]` означает: дословная строка
  не сохранилась в записях прогона — место восстановлено по описаниям
  и параметрам. Полный перечень додумок — в шапке самого `lesson01.sh`.
- **Что именно — реконструкция:** дословные строки команд
  (исходный прогон 05.12 шёл эфемерными скриптами `/tmp`, в отчёте
  дословных строк нет); порядок ключей и форматирование
  `trust.json` / `policy.json`; число попыток и интервал ретрая
  (5 × 10 с); имя профиля `lesson1-iam-tester` (дано по имени
  пользователя); каноническая форма шагов 5 (настройка профиля)
  и 10 (экспорт временных кредов) — не дословные строки прогона;
  строки шагов 11 (Put/Get) и 12 (удаление); JSON inline-политики
  `lesson1-iam-assume` (зафиксировано только её содержание);
  строка `assume-role`.
- **Что при этом проверено живо:** скрипт `lesson01.sh` в
  нынешнем виде выполнен буквально в живом повторном прогоне
  06.12.2026 ~13:51–13:53 PT (после приёмочного теста, `SCRIPT_EXIT=0`) —
  додумки выше касаются соответствия строк исходному прогону 05.12,
  а не исполнимости скрипта сегодня. В скрипт сознательно не
  вошло только создание бакета шага 1 (бакет не создан —
  `NotSignedUp`).

## Путь выполнения (отклонение от плана)

План требовал Codex через MCP `aws-mcp`. В занятии 01 был запуск
`codex exec` с ошибкой — Codex CLI 0.153.4 умер до вызова инструментов:

```
ERROR: {"type":"error","status":400,"error":{"type":"invalid_request_error","message":"The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account.","code":"model_not_found","subreason":"model_not_in_accessible_catalog"}}
```

`aws-mcp` в `codex mcp list` показан как `enabled`, но проверить его не удалось.
Перезапуск не пробовался: причина — недоступность модели для ChatGPT-аккаунта,
а не зависший MCP. Про agy — см.
[дисклеймер плана](../../aws-study-plan-20-lessons.md).
**Отклонение: все 7 шагов выполнены напрямую AWS CLI,
профиль `hack-temple`, регион us-east-2.** Это та же ошибка модели, из-за которой запуски Codex
завершались ошибкой и раньше; исправляется доступом к ChatGPT / API-ключом (платное
решение) — см. «Требующие решения».

## Шаги и квитанции

| Шаг | Статус | Квитанция |
|-----|--------|-----------|
| 1. Бакет `hack-temple-lesson1-iam-20261205-a1` | ❌ НЕ СОЗДАН | `An error occurred (NotSignedUp) when calling the CreateBucket operation: Your account is not signed up for the S3 service. You must sign up before you can use S3.` Подтверждено и от root: `aws s3 ls` → тот же `NotSignedUp` на `ListBuckets`. |
| 2. Роль + least-privilege политика | ✅ созданы, затем удалены | Роль `lesson1-iam-agent-role`, ARN `arn:aws:iam::719388800987:role/lesson1-iam-agent-role`, RoleId `AROA2O7XJ67NQMQV7UD5E`, создана 2026-12-06T04:47:28Z. Политика `lesson1-iam-agent-policy`, ARN `arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy`, PolicyId `ANPA2O7XJ67NQIBBCTYTY`. Trust: `sts:AssumeRole` для root. Права только: `s3:GetObject`, `s3:PutObject` на `arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1/*`, `s3:ListBucket` на сам бакет. |
| 3. Assume-role + Put/Get от имени роли | ✅ assume-role ВЫПОЛНЕН (добор); Put/Get ВЫПОЛНЕНЫ (добор 2, см. ниже) | `Roles may not be assumed by root accounts` (первый проход); в доборе — assumed-role `arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test` подтверждён `get-caller-identity`. В доборе 2 — assumed-role `arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-tail-test`, PutObject и GetObject в бакет занятия 2 успешны (VersionId `YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC`). |
| 4. Негативный тест (AccessDenied) | ✅ ПОЛУЧЕН (добор) | Дословно: `User: arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::719388800987:user/ because no identity-based policy allows the iam:ListUsers action.` |
| 5. MFA (только чтение) | ✅ проверен | `AccountMFAEnabled: 0`, `MFADevices: 0`, `MFADevicesInUse: 0`. **Root без MFA.** Root не трогался. |
| 6. Удаление тестовых сущностей | ✅ удалено, проверено | `get-role` → `NoSuchEntity: The role with name lesson1-iam-agent-role cannot be found.`; `head-bucket` → `404 Not Found`; `get-policy` → `NoSuchEntity`. Финальная сверка: только 2 штатные service-linked роли (`AWSServiceRoleForSupport`, `AWSServiceRoleForTrustedAdvisor`), 0 локальных политик, 0 пользователей. |
| 7. Бюджет | ✅ $0.00 | `zero-spend-alarm`: BudgetLimit 0.01 USD/мес, CalculatedSpend.ActualSpend **0.0 USD**, HealthStatus HEALTHY. |

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия. Команды
создания роли/политики, assume-role и Put/Get от имени роли в отчёте
даны только описательно (они выполнялись скриптами на локальной машине,
эфемерными `/tmp`) — дословных строк для них в report-full.md нет,
поэтому здесь только те команды, что приведены в отчёте буквально.

```bash
aws sts get-caller-identity --profile hack-temple --region us-east-2
aws iam get-account-summary --profile hack-temple
aws s3 ls --profile hack-temple
aws budgets describe-budget --profile hack-temple --account-id 719388800987 --budget-name zero-spend-alarm --region us-east-1
```

### Артефакты: trust.json и policy.json (реконструкция по описанию)

Файлы `trust.json` и `policy.json` рядом с этим README восстановлены
по описаниям политик в `report-full.md` (добор: trust — только
`sts:AssumeRole` для временного пользователя `lesson1-iam-tester`;
политика — только `s3:GetObject`/`s3:PutObject` на
`arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1/*` и `s3:ListBucket`
на сам бакет — это scope первого прохода). **Файл `policy.json` на
диске — версия добора 2, на бакет занятия 2
(`hack-temple-lesson2-s3-20261205`);** в доборе 2 политика была
пересоздана на этот бакет (см. раздел «Добор 2» ниже и шапку
`lesson01.sh`, додумка 9). **Дословный текст JSON в отчёте не зафиксирован**
[додумка модели: порядок ключей и форматирование восстановлены; дословный оригинал не сохранился]:
имена, действия и ресурсы — из записи, а порядок ключей и форматирование —
восстановлены по ним.

Содержимое файлов на диске:

`trust.json` — trust только для пользователя `lesson1-iam-tester`:

```json
{
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::719388800987:user/lesson1-iam-tester"
      }
    }
  ],
  "Version": "2012-10-17"
}
```

`policy.json` — версия добора 2, scope — бакет занятия 2:

```json
{
  "Statement": [
    {
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Effect": "Allow",
      "Resource": "arn:aws:s3:::hack-temple-lesson2-s3-20261205/*"
    },
    {
      "Action": "s3:ListBucket",
      "Effect": "Allow",
      "Resource": "arn:aws:s3:::hack-temple-lesson2-s3-20261205"
    }
  ],
  "Version": "2012-10-17"
}
```

### Создание роли, политики и assume-role (реконструкция по описанию)

Имена роли (`lesson1-iam-agent-role`), политики
(`lesson1-iam-agent-policy`) и пользователя (`lesson1-iam-tester`) —
из `report-full.md`; порядок «сначала пользователь, потом роль» —
из добора (роль, созданная до пользователя, отклоняется с
`MalformedPolicyDocument`). Дословные строки команд в отчёте не
зафиксированы (выполнялись эфемерным скриптом) — [додумка модели: строки
восстановлены по зафиксированным именам, действиям и ресурсам; дословный оригинал не сохранился]:

```bash
aws iam create-user --user-name lesson1-iam-tester --profile hack-temple
aws iam put-user-policy --user-name lesson1-iam-tester --policy-name lesson1-iam-assume --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"sts:AssumeRole","Resource":"arn:aws:iam::719388800987:role/lesson1-iam-agent-role"}]}' --profile hack-temple
aws iam create-access-key --user-name lesson1-iam-tester --profile hack-temple
aws iam create-role --role-name lesson1-iam-agent-role --assume-role-policy-document file://trust.json --profile hack-temple
aws iam create-policy --policy-name lesson1-iam-agent-policy --policy-document file://policy.json --profile hack-temple
aws iam attach-role-policy --role-name lesson1-iam-agent-role --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple
aws sts assume-role --role-arn arn:aws:iam::719388800987:role/lesson1-iam-agent-role --role-session-name lesson1-test --profile lesson1-iam-tester
```

Помета к inline-политике пользователя (`lesson1-iam-assume`): в
отчёте зафиксировано только её содержание — «только `sts:AssumeRole`
на роль»; дословный JSON не записан, поэтому документ выше —
[додумка модели: документ восстановлен по зафиксированному содержанию; дословный JSON не записан]. Помета к
`assume-role`: команда выполняется с профилем пользователя
(`--profile lesson1-iam-tester`, его программный ключ создан предыдущей
командой), а не с `hack-temple`: профиль `hack-temple` — это root, а
root принимать роли не может — с ним команда падает с
`Roles may not be assumed by root accounts` (см. шаг 3, первый проход).
Literal имя профиля в report-full.md не зафиксировано (команды шли
эфемерным скриптом) — здесь имя профиля дано по имени пользователя
[додумка модели: имя профиля дано по имени пользователя; literal имя в отчёте не зафиксировано]. Вариант добора 2 (пользователь
`lesson1-iam-tester-2`, scope — бакет занятия 2
`hack-temple-lesson2-s3-20261205`) — тот же набор команд с другими
именами; см. `report-full.md`, «Добор 2». Смена scope в доборе 2:
политика пересоздана на бакет занятия 2 — `s3:GetObject` /
`s3:PutObject` / `s3:ListBucket` на
`arn:aws:s3:::hack-temple-lesson2-s3-20261205` и
`arn:aws:s3:::hack-temple-lesson2-s3-20261205/*`
(report-full.md, «Добор 2»).

### Проверенный литеральный скрипт: lesson01.sh

Команды выше собраны в файл [lesson01.sh](lesson01.sh) рядом с этим
README — проверенный литеральный скрипт добора (успешного пути):
сначала пользователь `lesson1-iam-tester`, затем роль
`lesson1-iam-agent-role` (`trust.json`), политика
`lesson1-iam-agent-policy` (`policy.json`) + `attach-role-policy`,
затем `assume-role` (сессия `lesson1-test`) с профилем пользователя,
НЕ root-профилем `hack-temple`.

### ОБЯЗАТЕЛЬНЫЕ замены перед прогоном `lesson01.sh`

⚠️ **Account ID исходного прогона — `719388800987` — имя бакета
занятия 2 — `hack-temple-lesson2-s3-20261205` — и имя CLI-профиля
`hack-temple` захардкожены не только в `trust.json` / `policy.json`,
но и в исполняемых строках самого `lesson01.sh`. Заменить нужно ВЕЗДЕ,
в своей копии, до запуска — И account ID (на свой), И имя бакета
(на свой бакет из занятия 02), И имя профиля (на своё, то, что
придумано в [docs/setup.md](../../docs/setup.md)).**
Замена только в `trust.json` недостаточна: скрипт упадёт не позже шага 8
(`attach-role-policy` — `NoSuchEntity`, политики с ARN чужого аккаунта
в вашем аккаунте нет). Замена только account ID тоже недостаточна:
шаги 11–12 и `policy.json` ссылаются на бакет
`hack-temple-lesson2-s3-20261205` — без замены имени бакета guard шага 11
сочтёт бакет отсутствующим (`head-bucket` на чужой бакет даёт ошибку)
и пропустит шаг 11, а политика разрешала бы Put/Get только в чужой бакет.
Замена только account ID и бакета тоже недостаточна: все административные
команды скрипта идут с флагом `--profile hack-temple` — без замены
профиля первая же команда даст `ProfileNotFound`.

Места замены — все до одного:

- `trust.json` — ARN пользователя-принципала
  `arn:aws:iam::719388800987:user/lesson1-iam-tester`;
- `lesson01.sh`, шаг 2 — inline-политика, `Resource`
  `arn:aws:iam::719388800987:role/lesson1-iam-agent-role`;
- `lesson01.sh`, шаг 8 — `attach-role-policy`, `--policy-arn`
  `arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy`;
- `lesson01.sh`, шаг 9 — `assume-role`, `--role-arn`
  `arn:aws:iam::719388800987:role/lesson1-iam-agent-role`;
- `lesson01.sh`, шаг 12 — `detach-role-policy` и `delete-policy`,
  `--policy-arn`
  `arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy`
  (две строки);
- `policy.json` — имя бакета `hack-temple-lesson2-s3-20261205`
  (два места: `Resource` `arn:aws:s3:::hack-temple-lesson2-s3-20261205`
  и `arn:aws:s3:::hack-temple-lesson2-s3-20261205/*`);
- `lesson01.sh`, шаги 11–12 — имя бакета `hack-temple-lesson2-s3-20261205`
  (три места: два `aws s3 cp` в шаге 11 и `aws s3 rm` в шаге 12);
- `lesson01.sh` — имя CLI-профиля `hack-temple` во всех флагах
  `--profile` (шаги 1–3, 7–8, 12 и guard шага 11); профиль
  `lesson1-iam-tester` НЕ трогать — его создаёт сам скрипт (шаг 5).

Способ замены (одной командой, в каталоге занятия; свой ID берётся
из текущего профиля, свой бакет — из занятия 02):

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET=<свой бакет из занятия 02>
PROFILE=<имя профиля из docs/setup.md>
sed -i.bak -e "s/719388800987/$ACCOUNT_ID/g" -e "s/hack-temple-lesson2-s3-20261205/$BUCKET/g" -e "s/--profile hack-temple/--profile $PROFILE/g" trust.json lesson01.sh policy.json
grep -n -e 719388800987 -e hack-temple-lesson2-s3-20261205 -e "--profile hack-temple" trust.json lesson01.sh policy.json # должно вернуть пусто
```

Тот же ID встречается в комментариях и ожидаемых выводах скрипта
(шапка, шаг 10) и в записях прогона в этом README — это примеры
пройденного пути, на исполнение они не влияют, их замена не обязательна.
То же имя бакета встречается в комментариях шапки и шага 11 и в записях
прогона — это примеры, на исполнение не влияют, их замена не обязательна.
То же имя профиля встречается в комментариях шапки и в записях прогона —
это примеры, на исполнение не влияют, их замена не обязательна.
Имя пользователя `lesson1-iam-tester` менять не нужно — оно создаётся
первой командой скрипта.

Скрипт проверен живым повторным прогоном 06.12.2026
именно в литеральной форме (`SCRIPT_EXIT=0`, см. ниже) — с ID
`719388800987` в исходном аккаунте. Форма с подставленным своим ID
прогоняется читателем в своём аккаунте первым запуском. Guard шага 11 —
защита, добавленная при упаковке, проверена `bash -n`; ветку «бакета нет» проверяет читатель
первым запуском без бакета занятия 02 (в прогоне 06.12 бакет уже был, guard
не срабатывал). Падение внутри блока шага 11 не роняет скрипт до шага 12:
каждая команда — с `|| STEP11_OK=0`, очистка выполняется всегда;
проверено `bash -n`.

Без замены `create-role` отклонит trust policy —
`MalformedPolicyDocument: Invalid principal in policy` (принципал из
чужого аккаунта в вашем аккаунте не существует; та же ошибка была
в первой попытке добора — см. раздел «Добор» ниже).

**Предусловие шага 11 — бакет занятия 2 (guard в скрипте, добавлен при упаковке).**
Если вы проходите занятия строго по порядку 01→02 и бакета занятия 2
ещё нет, скрипт не упадёт: guard перед шагом 11 (`aws s3api
head-bucket` с профилем `hack-temple`) пропустит шаг 11 и строку
`aws s3 rm` в шаге 12 автоматически, а удаление IAM-сущностей
(шаг 12) выполнит обязательно. Put/Get выполните после занятия 02,
когда бакет появится (см. также описание шага 11 ниже).

В скрипт добавлены пауза на
распространение IAM (`sleep 30` — значение из добора 2, «повтор через
~30 секунд прошёл») и повтор `assume-role` с ожиданием (цикл до 5
попыток с интервалом 10 с; до этого — повтор `get-caller-identity`
от имени пользователя с тем же ожиданием: в доборе ключ сначала дал
`InvalidClientTokenId`, успех — «после ретрая на распространение ключа»).
После приёмочного теста шаги 5 (настройка профиля) и 10 (экспорт временных кредов)
сделаны исполняемыми в тексте скрипта, а в скрипт добавлены шаги 11
(Put/Get от имени роли в бакете занятия 2) и 12 (удаление всех
созданных сущностей) — с пометами о реконструкции (см. ниже).

Додумки модели в скрипте: точные строки
команд (прогон шёл эфемерным `/tmp/lesson1-dobor2.sh`, дословных строк
в отчёте нет); порядок ключей и форматирование `trust.json` /
`policy.json`; число попыток и интервал ретрая (5 × 10 с —
восстановлены по записям); имя профиля `lesson1-iam-tester` (дано по имени
пользователя). Два шага — настройка профиля `lesson1-iam-tester` из
вывода `create-access-key` и экспорт временных кредов `assume-role` —
точными строками прогона не восстанавливаются из записей вообще
(в прогоне — эфемерный скрипт + Python, `d['AccessKeyId']`); поэтому
в скрипте (шаги 5 и 10) дан КАНОНИЧЕСКИЙ способ — [додумка модели:
каноническая форма AWS CLI; точные строки прогона не сохранились];
после приёмочного теста строки шагов 5 и 10
раскомментированы и исполняемы в тексте скрипта (значения ключей шага 5
берутся механически из файла шага 3 — плейсхолдеров в скрипте нет;
падение шага 6 с `NoCredentials` больше не «ожидаемое» — это ошибка выполнения):

```bash
# Шаг 5 — настройка профиля (значения — механически из файла шага 3):
aws configure set aws_access_key_id "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['AccessKeyId'])")" --profile lesson1-iam-tester
aws configure set aws_secret_access_key "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['SecretAccessKey'])")" --profile lesson1-iam-tester
aws configure set region us-east-2 --profile lesson1-iam-tester

# Шаг 10 — экспорт временных кредов assume-role (файл записан шагом 9 скрипта):
export AWS_ACCESS_KEY_ID=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['AccessKeyId'])")
export AWS_SECRET_ACCESS_KEY=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SecretAccessKey'])")
export AWS_SESSION_TOKEN=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SessionToken'])")
```

**Живой повторный прогон 06.12.2026 ~13:51–13:53 PT (после приёмочного теста):** скрипт выполнен буквально из этого файла — `SCRIPT_EXIT=0`. Первая попытка `assume-role` дала `AccessDenied` (распространение IAM), вторая — успех (сессия `lesson1-test`). Put/Get от имени роли в бакете занятия 2: 25 байт туда и обратно, `diff` сошёлся. Все созданные сущности удалены (шаг 12); чистота проверена: 0 пользователей, локальных политик из этого прогона не осталось, `get-user` / `get-role` → `NoSuchEntity`, `head-object` → 404. Профиль `lesson1-iam-tester` удалён из `~/.aws` после прогона; временные файлы с кредами удалены. Вывод `assume-role` целиком в скрипте не печатается (в нём временные креды) — только квитанция (кому выдана сессия и до когда живёт).

В скрипт сознательно НЕ вошло только создание бакета шага 1 (бакет не
создан — `NotSignedUp`). Put/Get от имени роли (шаг 11, бакет занятия 2)
и удаление временных сущностей (шаг 12) добавлены после приёмочного теста:
дословных строк для них в отчёте нет — только зафиксированные параметры
(Put/Get: бакет, ключ, содержимое) и перечень удалённого, поэтому строки
шагов 11 и 12 — [додумка модели: строки восстановлены по зафиксированным параметрам и перечню удалённого; дословный оригинал не сохранился].

**Предусловие шага 11 — бакет занятия 2.** Шаг 11 выполняется ТОЛЬКО
при наличии бакета занятия 2 (`hack-temple-lesson2-s3-20261205`):
при проходе занятий строго по порядку 01→02 этого бакета ещё нет,
и без guard шаг 11 дал бы `NoSuchBucket`, а `set -e` ронял бы скрипт
до шага 12 (очистки) — пользователь, роль и политика остались бы
в аккаунте читателя. Живой повторный прогон 06.12.2026 прошёл
шаг 11 только потому, что бакет занятия 2 к тому моменту уже был создан.
Если бакета занятия 2 нет — guard в `lesson01.sh` (защита, добавленная при упаковке, проверка
`head-bucket` перед шагом 11) пропускает шаг 11 (и строку `aws s3 rm`
в шаге 12) автоматически, а удаление IAM-сущностей шага 12 выполняет
обязательно; Put/Get выполните после занятия 02, когда бакет появится. **Scope политики — по факту добора 2:**
`policy.json` рядом со скриптом — версия добора 2, на бакет занятия 2
(см. шапку `lesson01.sh`, додумка 9); на бакет занятия 1 политика была
только в первом проходе. Поэтому шаг 11 пересоздания политики не требует.
Полный перечень додумок — в шапке самого `lesson01.sh`.

Проверки удаления (дословно из отчёта):

```bash
aws iam get-role --profile hack-temple --role-name lesson1-iam-agent-role
aws s3api head-bucket --profile hack-temple --region us-east-2 --bucket hack-temple-lesson1-iam-20261205-a1
aws iam get-policy --profile hack-temple --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy
```

## Добор: assume-role от IAM-пользователя (05.12.2026 ~20:55–20:58 PT)

Решение «Разбираем все четыре», вопрос №2. Исполнитель — напрямую AWS CLI,
профиль `hack-temple` (Codex/MCP по-прежнему недоступен — вопрос №4).

**Ход добора — честно, с одной ошибкой исполнителя.** Первая попытка провалилась
по ошибке исполнителя: роль создавалась ДО пользователя, и IAM отклонил trust policy —
`MalformedPolicyDocument: Invalid principal in policy: "AWS":"arn:aws:iam::719388800987:user/lesson1-iam-tester"`
(принципал должен существовать на момент создания роли). Следствие: assume-role
дважды дал AccessDenied «not authorized to perform: sts:AssumeRole», а
`get-caller-identity` от имени пользователя — `InvalidClientTokenId` (ключ ещё
не распространился). Всё временное из первой попытки удалено, аккаунт проверен
чистым, затем порядок исправлен: сначала пользователь, потом роль.

**Вторая попытка — всё получено:**

- Пользователь `lesson1-iam-tester`, ARN `arn:aws:iam::719388800987:user/lesson1-iam-tester`,
  UserId `AIDA2O7XJ67NZI2E2ATN7`, создан 2026-12-06T04:57:23Z. Программный ключ
  `AKIA...M4H4` (секрет не покидал локальную машину, удалён вместе с пользователем).
  Право пользователя — только `sts:AssumeRole` на роль (inline-политика
  `lesson1-iam-assume`).
- Роль `lesson1-iam-agent-role` пересоздана (RoleId `AROA2O7XJ67N4JA6GZGS5`,
  создана 2026-12-06T04:57:35Z), trust — только этот пользователь; политика
  `lesson1-iam-agent-policy` пересоздана (PolicyId `ANPA2O7XJ67NTKYDK6XJ6`),
  те же least-privilege права, прикреплена к роли.
- `sts assume-role` от имени пользователя — **успех**. `get-caller-identity`:
  `arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test`.
- Негативный тест 1 — `iam:ListUsers` от имени роли: **дословный AccessDenied**
  (см. таблицу шагов выше).
- Негативный тест 2 — `ec2:DescribeInstances`: `OptInRequired: You are not
  subscribed to this service` — **новое открытие: аккаунт не подписан и на EC2**
  (касается занятия 3).
- Негативные тесты 3–4 (S3 `ListBuckets`, `GetObject` из чужого бакета):
  `NotSignedUp` — S3 по-прежнему недоступен (вопрос №1).
- Позитивный контроль — `ListObjectsV2` на бакете занятия: `NoSuchBucket` —
  бакета нет, но запрос прошёл проверку прав (роль имеет `ListBucket` на этот бакет).
- Put/Get объекта от имени роли не выполнены — бакет не существует (S3 NotSignedUp).
- Удалено всё временное (пользователь, ключ, inline-политика, роль, политика);
  проверено: `get-user` / `get-role` / `get-policy` → `NoSuchEntity`;
  `list-users` — пусто, `list-roles` — только 2 штатные service-linked роли,
  `list-policies --scope Local` — пусто. Траты: ActualSpend **$0.0 USD**.

## Добор 2: Put/Get после завершения регистрации (05.12.2026 ~21:13–21:15 PT)

S3 заработал (регистрация завершена 05.12.2026 ~21:08, проверено:
`list-buckets` — пусто без ошибки; EC2 тоже ожил). Единственный незакрытый
кусок занятия 1 — Put/Get от имени роли — добран в бакете занятия 2.
Исполнитель — напрямую AWS CLI, профиль `hack-temple` (Codex недоступен,
см. занятие 2).

**Ход добора — честно, с двумя ошибками исполнителя.**

1. Первая попытка создать роль упала, хотя пользователь был создан первым:
   `MalformedPolicyDocument: Invalid principal in policy: "AWS":"arn:aws:iam::719388800987:user/lesson1-iam-tester-2"`.
   Причина — распространение IAM: принципал ещё не был виден на момент
   создания роли. Повтор через ~30 секунд прошёл. Урок: порядок «сначала
   пользователь» недостаточен без паузы на распространение.
2. Ошибка исполнителя с кавычками: одинарные кавычки внутри удалённой команды SSH
   (в Python-коде `d['AccessKeyId']`) оболочка съела, Python получил
   `d[AccessKeyId]` → `NameError`, файл с ключами не создался, и
   `assume-role` упал с `NoCredentials`. Исправлено двойными кавычками
   в Python-коде; повтор прошёл с первой попытки.

**Вторая попытка — всё получено:**

- Пользователь `lesson1-iam-tester-2`, ARN
  `arn:aws:iam::719388800987:user/lesson1-iam-tester-2`, UserId
  `AIDA2O7XJ67N6VBUOIOFO`. Программный ключ создан (ID не записывается —
  скрыт в выводе, секрет не покидал локальную машину, удалён вместе с пользователем).
  Право пользователя — только `sts:AssumeRole` на роль (inline-политика
  `lesson1-iam-tester-2-assume-only`).
- Роль `lesson1-iam-agent-role` пересоздана (RoleId `AROA2O7XJ67NRKMADZZYQ`),
  trust — только этот пользователь; политика `lesson1-iam-agent-policy`
  пересоздана (PolicyId `ANPA2O7XJ67NRUW6Z4LPG`), те же least-privilege
  права, но scope — бакет занятия 2:
  `s3:GetObject`, `s3:PutObject`, `s3:ListBucket` на
  `arn:aws:s3:::hack-temple-lesson2-s3-20261205` и `/*`; прикреплена к роли.
- `sts assume-role` от имени пользователя — **успех**. `get-caller-identity`:
  `{"UserId": "AROA2O7XJ67NRKMADZZYQ:lesson1-tail-test", "Account": "719388800987", "Arn": "arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-tail-test"}`.
- **PutObject от имени роли — успех**: ключ `lesson1-tail-test.txt`,
  содержимое `lesson1-tail test object` (25 байт), ETag
  `"4c9ff1d3e2139bac133284e47ad38ceb"`, VersionId
  `YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC`, SSE AES256.
- **GetObject от имени роли — успех**: тот же VersionId, содержимое
  возвращено дословно: `lesson1-tail test object`.
- Негативный контроль — `iam:ListUsers` от имени роли: **дословный
  AccessDenied**: `User: arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-tail-test is not authorized to perform: iam:ListUsers on resource: arn:aws:iam::719388800987:user/ because no identity-based policy allows the iam:ListUsers action.`
- Удалено всё временное: тестовый объект (delete marker
  `anVzvx61jIGRK.qXxHT3w0mJTN2pN29n`; версия осталась в истории бакета
  по семантике версионирования), ключ, inline-политика, пользователь,
  роль, политика; проверено: `get-user` / `get-role` / `get-policy` →
  `NoSuchEntity`; `list-users` — пусто, `list-roles` — только 2 штатные
  service-linked роли, `list-policies --scope Local` — пусто.
  Траты: ActualSpend **$0.0 USD**. Временные файлы на локальной машине удалены.

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `get-caller-identity` → root: `{"UserId": "719388800987", "Account":
  "719388800987", "Arn": "arn:aws:iam::719388800987:root"}`.
- `get-account-summary` → `AccountMFAEnabled: 0`, `MFADevices: 0`,
  `Users: 0` (root без MFA — главный риск, найденный занятием).
- `s3 ls` / создание бакета до завершения регистрации → `NotSignedUp`
  (`Your account is not signed up for the S3 service`); у читателя
  с завершённой регистрацией — обычный список бакетов.
- Assume-role от IAM-пользователя → `get-caller-identity` даёт
  `arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test`.
- Отрицательный контроль — `iam:ListUsers` от имени роли → дословный
  AccessDenied: `User: arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test
  is not authorized to perform: iam:ListUsers on resource:
  arn:aws:iam::719388800987:user/ because no identity-based policy allows
  the iam:ListUsers action.`
- Put/Get объекта от имени роли → успех: VersionId
  `YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC`, содержимое возвращено дословно:
  `lesson1-tail test object`.
- После удаления временных сущностей: `get-role` / `get-policy` →
  `NoSuchEntity`, `head-bucket` → `404 Not Found`; `list-users` — пусто,
  `list-roles` — только 2 штатные service-linked роли.
- Бюджет: ActualSpend **0.0 USD** при лимите 0.01, HealthStatus HEALTHY.

Ответ на загадку: root — всемогущий, но одинокий. Он может всё,
кроме одного: стать кем-то другим. `Roles may not be assumed by
root accounts` — это не баг, это граница: у root нет костюма,
он и есть весь театр. Поэтому для проверки ролей нужен
временный пользователь — паспорт, выданный на один вечер.

## Награда

Живой артефакт: проверенный литеральный скрипт [lesson01.sh](lesson01.sh)
рядом с этим README — он выполнен буквально в живом повторном прогоне
06.12.2026 (`SCRIPT_EXIT=0`) и стирает за собой все следы: после
занятия в аккаунте 0 пользователей, 0 локальных политик, только
2 штатные service-linked роли. Бакет занятия 01 так и не создан —
его место в истории занял бакет занятия 02.

## Приз за уникальную ошибку: «Root, который не может стать никем»

Первый проход занятия: `assume-role` от root — и система отвечает
отказом дословно:

```
An error occurred (AccessDenied) when calling the AssumeRole operation: Roles may not be assumed by root accounts.
```

Сохрани этот отказ. Это не твоя ошибка — это архитектура:
самый сильный принципал в аккаунте не может примерить роль.
Приз — за то, что ты упёрся в границу системы и записал её
дословно, а не обошёл молча.

## Открытия занятия

1. **Профиль работает от root.** `aws sts get-caller-identity`:
   `{"UserId": "719388800987", "Account": "719388800987", "Arn": "arn:aws:iam::719388800987:root"}`.
   В аккаунте 0 IAM-пользователей — единственный принципал это root.
2. **Аккаунт не подписан на S3.** `NotSignedUp` на CreateBucket и ListBuckets.
   Блокирует шаги 1, 3 и S3-часть шага 4 любым способом выполнения. Вероятно,
   ограничение Free plan (часть сервисов недоступна) — требует проверки/активации.
   Уточнение по итогам занятия 02: причина — незавершённая регистрация аккаунта,
   а не ограничение Free plan; см. занятие 02, «Предыстория». История прогона
   выше не переписывается: на момент занятия 01 причина ещё не была установлена.
   Это же открытие касается занятий 2 (S3), 11 (Athena по S3) и всех, где нужен S3.
3. **Root без MFA — главный риск.** Единственная учётная запись аккаунта,
   `AccountMFAEnabled: 0`, MFA-устройств 0. Включать MFA — только по вашему решению.
4. **Codex недоступен на уровне аккаунта** (модель `gpt-6.2-sol` недоступна
   для ChatGPT-аккаунта). Работа занятия шла напрямую CLI.
5. **Аккаунт не подписан и на EC2** (добор 05.12.2026): `DescribeInstances` от
   имени роли — `OptInRequired: You are not subscribed to this service`.
   Причина — та же незавершённая регистрация аккаунта: после её завершения
   05.12.2026 ~21:08 EC2 заработал вместе с S3 (см. занятие 02,
   «Предыстория»). Касается занятия 3 (EC2).

## Идея продукта (в бэклог)

**«Сейф доступов»** — выдача временных scoped-доступов подрядчикам и агентам:
роль с least-privilege политикой на конкретный ресурс, assume-role на время
задачи, автоматическое удаление после. Занятие показало механику (создание
роли и политики работает), но и границы: без IAM-пользователя assume-role
не работает, а без подписки на сервис — и сам ресурс недоступен.

## Требующие решения (для полного прохождения занятия)

1. **Подписка/активация S3** — ✅ ЗАКРЫТО 05.12.2026 ~21:08: регистрация
   завершена, S3 и EC2 работают; Put/Get добраны добором 2.
2. **IAM-пользователь для assume-role** — ✅ ЗАКРЫТО добором 05.12.2026:
   временный пользователь создан, assume-role и AccessDenied получены,
   всё удалено, аккаунт чист.
3. **MFA на root** — ✅ ЗАКРЫТО 05.12.2026 ~21:03: MFA включён агентом
   (устройство виртуальное TOTP-устройство, Virtual TOTP, `AccountMFAEnabled: 1`).
4. **Доступ Codex к модели** — путь Codex через CLI недоступен (исполнители
   Codex/agy недоступны); занятия идут напрямую CLI.

## Side comment

Наставник на полях: заметь, как честно ведёт себя IAM. Он не говорит
«попробуй ещё раз» и не прячет причину: «принципал должен существовать
на момент создания роли», «root не может принимать роли», «ключ ещё
не распространился — подожди 30 секунд». Системы, которые отказывают
внятно, — это подарок: каждый отказ здесь — точный адрес следующей
команды. Учись читать отказы дословно — это и есть половина профессии.

## Что дальше

Переходи к занятию 02. Паспорта выданы, костюмы примерены,
следы стёрты — теперь нужен склад, куда эти ключи открывают дверь.
