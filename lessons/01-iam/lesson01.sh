#!/bin/bash
# Занятие 01 — IAM: проверенный литеральный скрипт (добор — успешный путь).
#
# ЧТО ЭТО: скрипт собран ТОЛЬКО из зафиксированных в отчётах параметров
# (lessons/01-iam/report-full.md и lessons/01-iam/README.md того же занятия).
# ЖИВОЙ ПОВТОРНЫЙ ПРОГОН 06.12.2026 ~13:51–13:53 PT (после приёмочного теста): скрипт выполнен буквально из этого файла (копия на локальной
# машине, профиль hack-temple) — SCRIPT_EXIT=0. Первая попытка assume-role
# дала AccessDenied (распространение IAM), вторая — успех (сессия
# lesson1-test). Put/Get от имени роли в бакете занятия 2: 25 байт туда
# и обратно, diff сошёлся. Все созданные сущности удалены (шаг 12);
# чистота проверена: 0 пользователей, локальных политик из этого прогона
# не осталось (в аккаунте — только штатные lesson7/lesson8), get-user /
# get-role → NoSuchEntity, head-object → 404. Профиль lesson1-iam-tester
# удалён из ~/.aws после прогона; временные файлы с кредами удалены.
#
# ПЕРЕД ПРОГОНОМ В СВОЁМ АККАУНТЕ: account ID 719388800987 заменить
# ВЕЗДЕ — trust.json и шаги 2, 8, 9, 12 этого скрипта (см. README 01,
# раздел «ОБЯЗАТЕЛЬНЫЕ замены»); замена только в trust.json даст падение
# не позже шага 8 (NoSuchEntity). Имя бакета занятия 2
# hack-temple-lesson2-s3-20261205 заменить на свой бакет из занятия 02 —
# шаги 11–12 этого скрипта и policy.json (там же). Имя CLI-профиля
# hack-temple заменить на своё (то, что придумано в docs/setup.md) —
# во всех флагах --profile этого скрипта, кроме профиля
# lesson1-iam-tester: его создаёт сам скрипт (шаг 5), трогать не нужно.
# Живой прогон выше проверял именно литеральную форму скрипта; форма с
# подставленным своим ID прогоняется читателем в своём аккаунте первым запуском.
#
# КАКОЙ ПУТЬ ВОСПРОИЗВОДИТСЯ: добор 05.12.2026 ~20:55–20:58 PT (вторая,
# успешная попытка): пользователь lesson1-iam-tester создан ПЕРВЫМ, затем
# роль lesson1-iam-agent-role, политика lesson1-iam-agent-policy,
# assume-role от имени пользователя (сессия lesson1-test). Первый проход
# занятия здесь НЕ воспроизводится: в нём trust policy была на root, а
# assume-role падал с «Roles may not be assumed by root accounts»
# (report-full.md, шаг 3).
#
# ЧТО В СКРИПТ СОЗНАТЕЛЬНО НЕ ВОШЛО:
# - Создание бакета hack-temple-lesson1-iam-20261205-a1 (шаг 1): бакет
#   НЕ СОЗДАН — «NotSignedUp» (report-full.md, шаг 1; README 01, таблица
#   шагов). В скрипте нет команды create-bucket.
# - Put/Get объекта от имени роли и удаление временных сущностей в скрипт
#   ВХОДЯТ после приёмочного теста (шаги 11 и 12 ниже) — см. додумки 7–9 ниже.
#   в доборе Put/Get выполнялись другим пользователем
#   (lesson1-iam-tester-2) и другой сессией (lesson1-tail-test), а
#   политика тогда была пересоздана на бакет занятия 2
#   (hack-temple-lesson2-s3-20261205) — см. report-full.md, «Добор 2».
#   policy.json рядом со скриптом — версия добора 2 (на бакет занятия 2);
#   в первом проходе политика была на бакет занятия 1 (см. додумку 9).
#
# ДОДУМКИ МОДЕЛИ В ЭТОМ СКРИПТЕ (помечены на месте использования):
# 1. Точные строки команд create-role / create-policy / create-user /
#    assume-role: [додумка модели: строки восстановлены по зафиксированным
#    именам, действиям и ресурсам; дословный оригинал не сохранился —
#    прогон шёл эфемерным скриптом /tmp/lesson1-dobor2.sh, логи
#    /tmp/lesson1-dobor.log и /tmp/lesson1-dobor2.log очищены после
#    добора 2 (README 01: «Логи команд — на локальной машине»)].
# 2. Порядок ключей и форматирование trust.json и policy.json рядом:
#    [додумка модели: порядок ключей и форматирование восстановлены;
#    имена, действия и ресурсы — из записи (README 01, раздел
#    «Артефакты: trust.json и policy.json»)].
# 3. Паузы и ретраи: «sleep 30» — из добора 2 («повтор через ~30 секунд
#    прошёл», report-full.md, «Добор 2»); число попыток (5) и интервал
#    ретрая (10 с) — [додумка модели: число попыток и интервал восстановлены;
#    дословный оригинал не сохранился].
# 4. Имя профиля lesson1-iam-tester: [додумка модели: имя профиля дано по
#    имени пользователя; literal имя в report-full.md не зафиксировано].
# 5. Настройка профиля lesson1-iam-tester из вывода create-access-key
#    и экспорт временных кредов assume-role (шаги 5 и 10):
#    [додумка модели: каноническая форма AWS CLI (aws configure set;
#    export трёх переменных окружения); точные строки прогона
#    не сохранились]. После приёмочного теста шаги 5 и 10 сделаны
#    ИСПОЛНЯЕМЫМИ в тексте скрипта (строки раскомментированы,
#    каноническая форма сохранена). Падение шага 6 с NoCredentials
#    — ошибка выполнения, а не ожидаемый исход: шаги 5 и 10 теперь
#    исполняемые, и падение шага 6 означает, что настройка профиля
#    не сработала. Значения ключей шага 5 берутся механически
#    из файла шага 3 — плейсхолдеров в скрипте нет.
# 6. Строки «set -euo pipefail», «cd "$(dirname "$0")"», путь временного
#    файла /tmp/lesson1-assume-role.json и тексты echo — обвязка скрипта,
#    добавленная при редактуре; в отчётах не зафиксирована.
# 7. Put/Get от имени роли (шаг 11): в report-full.md зафиксированы
#    параметры — бакет занятия 2 (hack-temple-lesson2-s3-20261205), ключ
#    lesson1-tail-test.txt, содержимое «lesson1-tail test object»
#    (25 байт). [додумка модели: строки Put/Get восстановлены по
#    зафиксированным параметрам; дословный оригинал не сохранился].
#    Глагол «aws s3 cp» — из report-full.md, шаг 3 первого прохода
#    («последующие aws s3 cp дали NoCredentialsError»).
# 8. Удаление сущностей (шаг 12): в report-full.md зафиксированы перечень
#    удалённого (объект, ключ, inline-политика, пользователь, роль,
#    политика) и проверки (get-user / get-role / get-policy →
#    NoSuchEntity). [додумка модели: строки удаления восстановлены по
#    этому перечню; дословный оригинал не сохранился].
# 9. Scope политики и шаг 11: policy.json рядом с этим скриптом — версия
#    добора 2, на бакет занятия 2 (hack-temple-lesson2-s3-20261205).
#    В первом проходе политика была на бакет занятия 1
#    (hack-temple-lesson1-iam-20261205-a1, report-full.md, шаг 2 и «Добор»);
#    в доборе 2 она была ПЕРЕСОЗДАНА на бакет занятия 2 (report-full.md,
#    «Добор 2»). policy.json приведён к версии добора 2, иначе шаг 11
#    дал бы AccessDenied. Первый проход политики (бакет занятия 1)
#    задокументирован в report-full.md и README 01, раздел «Артефакты».
#
# ИСТОЧНИК КАЖДОГО ШАГА (сверка):
# - create-user lesson1-iam-tester: report-full.md, «Добор», вторая попытка
#   («Пользователь lesson1-iam-tester создан ПЕРВЫМ: UserId
#   AIDA2O7XJ67NZI2E2ATN7, ARN arn:aws:iam::719388800987:user/lesson1-iam-tester,
#   2026-12-06T04:57:23Z»).
# - put-user-policy lesson1-iam-assume: report-full.md, «Добор»
#   («Inline-политика lesson1-iam-assume: только sts:AssumeRole на роль»).
# - create-access-key: report-full.md, «Добор» («Программный ключ создан» —
#   значение ключа в скрипт НЕ вносится, команда только создаёт ключ).
# - create-role lesson1-iam-agent-role (trust.json): report-full.md, «Добор»
#   («Роль lesson1-iam-agent-role (RoleId AROA2O7XJ67N4JA6GZGS5,
#   2026-12-06T04:57:35Z), trust — только этот пользователь»);
#   порядок «сначала пользователь, потом роль» — из ошибки первой попытки:
#   «MalformedPolicyDocument: Invalid principal in policy:
#   "AWS":"arn:aws:iam::719388800987:user/lesson1-iam-tester"».
# - create-policy lesson1-iam-agent-policy (policy.json) + attach-role-policy:
#   report-full.md, шаг 2 и «Добор» (политика «те же least-privilege права»:
#   s3:GetObject, s3:PutObject на бакет/*, s3:ListBucket на сам бакет;
#   «прикреплена к роли»; первый проход: «attach-role-policy, exit 0»).
#   policy.json рядом — версия добора 2 (бакет занятия 2); в первом проходе
#   scope был на бакет занятия 1 (см. додумку 9 в шапке).
# - assume-role (сессия lesson1-test, профиль lesson1-iam-tester):
#   report-full.md, «Добор» («assume-role — успех. get-caller-identity от
#   имени роли: {... "Arn":
#   "arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test"}»);
#   профиль — НЕ root-профиль hack-temple: с hack-temple (root) команда падает
#   с «Roles may not be assumed by root accounts» (report-full.md, шаг 3).
# - get-caller-identity от имени пользователя с ретраем: report-full.md,
#   «Добор» («get-caller-identity от имени пользователя (после ретрая на
#   распространение ключа)»; первая попытка: InvalidClientTokenId —
#   «ключ только что создан, не распространился»).
# - Административные команды — с профилем hack-temple, аккаунт 719388800987,
#   регион us-east-2 (README 01, шапка).
# - Put/Get от имени роли (шаг 11): report-full.md, «Добор 2» (бакет
#   занятия 2 hack-temple-lesson2-s3-20261205, ключ lesson1-tail-test.txt,
#   содержимое «lesson1-tail test object», 25 байт, VersionId
#   YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC, SSE AES256; GetObject вернул то же
#   содержимое и тот же VersionId). Дословных строк команд в отчёте нет.
# - Удаление сущностей (шаг 12): report-full.md, шаг 6 и «Добор 2»
#   (перечень: объект, ключ, inline-политика, пользователь, роль,
#   политика; проверки get-user / get-role / get-policy → NoSuchEntity).
#   Дословных строк команд удаления в отчёте нет.

set -euo pipefail
cd "$(dirname "$0")"

# Шаг 1. Пользователь — ПЕРВЫМ. [додумка модели: точная строка команды
# восстановлена по имени из записи; дословный оригинал не сохранился].
aws iam create-user --user-name lesson1-iam-tester --profile hack-temple

# Шаг 2. Inline-политика пользователя — только sts:AssumeRole на роль.
# [додумка модели: документ восстановлен по зафиксированному содержанию
# («только sts:AssumeRole на роль»); дословный JSON в отчёте не записан].
aws iam put-user-policy --user-name lesson1-iam-tester --policy-name lesson1-iam-assume --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"sts:AssumeRole","Resource":"arn:aws:iam::719388800987:role/lesson1-iam-agent-role"}]}' --profile hack-temple

# Шаг 3. Программный ключ пользователя. [додумка модели: точная строка
# команды восстановлена; дословный оригинал не сохранился]; сам факт
# создания ключа — из записи. Вывод команды записывается в файл — из него шаг 5
# механически берёт значения (без плейсхолдеров: скрипт должен
# прогоняться буквально). Секрет ключа в скрипт не вносится
# и нигде не печатается.
aws iam create-access-key --user-name lesson1-iam-tester --profile hack-temple > /tmp/lesson1-access-key.json
python3 -c "import json; d=json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']; print('Access key created:', d['UserName'], d['AccessKeyId'], d['Status'])"

# Шаг 4. Пауза на распространение IAM. «sleep 30» взят
# из добора 2: «повтор через ~30 секунд прошёл» (report-full.md,
# «Добор 2») — там та же причина (принципал ещё не был виден IAM).
# Урок добора 2 (README 01): порядка «сначала пользователь» недостаточно
# без паузы на распространение.
sleep 30

# Шаг 5. Настройка профиля lesson1-iam-tester — КАНОНИЧЕСКИЙ СПОСОБ,
# ИСПОЛНЯЕМЫЙ (после приёмочного теста: строки раскомментированы).
# [додумка модели: каноническая форма AWS CLI; точные строки прогона
# не сохранились — в прогоне профиль настраивался эфемерным скриптом,
# запись ключей в credentials-файл кодом на Python (report-full.md,
# «Добор 2»: ошибка кавычек в d['AccessKeyId'])]. Ниже — каноническая
# форма AWS CLI, а не дословная строка прогона. Значения AccessKeyId / SecretAccessKey
# берутся МЕХАНИЧЕСКИ из файла шага 3 (/tmp/lesson1-access-key.json)
# разбором на Python — плейсхолдеров в скрипте нет, шаг 5 исполняемый
# буквально (после приёмочного теста: значения подставляются из файла, а не руками).
# Дальнейшие команды с --profile lesson1-iam-tester требуют, чтобы
# в AWS CLI был настроен профиль с этим именем.
aws configure set aws_access_key_id "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['AccessKeyId'])")" --profile lesson1-iam-tester
aws configure set aws_secret_access_key "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['SecretAccessKey'])")" --profile lesson1-iam-tester
aws configure set region us-east-2 --profile lesson1-iam-tester
# Проверка настройки профиля — шаг 6 ниже. Если профиль не настроен
# или плейсхолдеры не подставлены, проверка шага 6 упадёт
# с NoCredentials или InvalidClientTokenId — это ОШИБКА выполнения,
# а не ожидаемый исход (шаг 5 теперь исполняемый). Описание — в
# README 01, раздел «Создание роли, политики и assume-role».

# Шаг 6. Проверка распространения ключа от имени пользователя.
# Зафиксировано в отчёте: get-caller-identity от имени пользователя —
# успех «после ретрая на распространение ключа» (первая попытка дала
# InvalidClientTokenId). Число попыток (5) и интервал (10 с) —
# [додумка модели: число попыток и интервал восстановлены; дословный оригинал не сохранился].
ASSUMED_USER=0
for i in 1 2 3 4 5; do
  if aws sts get-caller-identity --profile lesson1-iam-tester; then
    ASSUMED_USER=1
    break
  fi
  echo "get-caller-identity: попытка $i не удалась, жду 10 с (распространение ключа)..." >&2
  sleep 10
done
if [ "$ASSUMED_USER" != "1" ]; then
  echo "ОШИБКА: get-caller-identity от имени lesson1-iam-tester не удался за 5 попыток — проверьте профиль (см. шаг 5 выше)." >&2
  exit 1
fi

# Шаг 7. Роль. [додумка модели: точная строка команды восстановлена;
# дословный оригинал не сохранился]; имя роли, trust (только пользователь
# lesson1-iam-tester) и файл trust.json рядом — из записи.
aws iam create-role --role-name lesson1-iam-agent-role --assume-role-policy-document file://trust.json --profile hack-temple

# Шаг 8. Политика и прикрепление к роли. [додумка модели: точные строки
# команд восстановлены; дословный оригинал не сохранился]; имя политики, её
# содержание (только s3:GetObject/s3:PutObject на бакет/* и s3:ListBucket
# на бакет) и факт прикрепления — из записи.
aws iam create-policy --policy-name lesson1-iam-agent-policy --policy-document file://policy.json --profile hack-temple
aws iam attach-role-policy --role-name lesson1-iam-agent-role --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple

# Шаг 9. Assume-role от имени пользователя (НЕ root-профилем hack-temple).
# [додумка модели: точная строка команды восстановлена; дословный оригинал
# не сохранился]; ARN роли, имя сессии lesson1-test и профиль пользователя —
# из записи (имя профиля — по имени пользователя, см. додумку 4 в шапке).
# Повтор с ожиданием: IAM распространяет роль и политику не мгновенно
# (урок добора 2 — пауза ~30 с); число попыток (5) и интервал (10 с) —
# [додумка модели: число попыток и интервал восстановлены; дословный оригинал не сохранился].
ASSUMED_ROLE=0
for i in 1 2 3 4 5; do
  if aws sts assume-role --role-arn arn:aws:iam::719388800987:role/lesson1-iam-agent-role --role-session-name lesson1-test --profile lesson1-iam-tester > /tmp/lesson1-assume-role.json; then
    ASSUMED_ROLE=1
    break
  fi
  echo "assume-role: попытка $i не удалась, жду 10 с (распространение IAM)..." >&2
  sleep 10
done
if [ "$ASSUMED_ROLE" != "1" ]; then
  echo "ОШИБКА: assume-role не удался за 5 попыток." >&2
  exit 1
fi
# Вывод assume-role целиком НЕ печатаем: в нём временные креды сессии.
# Печатаем только квитанцию — кому выдана сессия и до когда она живёт:
python3 -c "import json; d=json.load(open('/tmp/lesson1-assume-role.json')); print('AssumedRole:', d['AssumedRoleUser']['Arn']); print('Expires:', d['Credentials']['Expiration'])"

# Шаг 10. Проверки от имени роли — КАНОНИЧЕСКИЙ СПОСОБ ЭКСПОРТА
# ВРЕМЕННЫХ КРЕДОВ, ИСПОЛНЯЕМЫЙ (после приёмочного теста: строки раскомментированы).
# [додумка модели: каноническая форма AWS CLI; точные строки прогона не сохранились —
# прогон использовал эфемерный скрипт и Python для разбора вывода assume-role
# (report-full.md, «Добор 2»: d['AccessKeyId'])]. Ниже — каноническая форма: три
# переменные окружения из файла /tmp/lesson1-assume-role.json
# (записан шагом 9). В прогоне разбор шёл кодом на Python — поэтому
# и здесь Python, а не jq.
export AWS_ACCESS_KEY_ID=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['AccessKeyId'])")
export AWS_SECRET_ACCESS_KEY=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SecretAccessKey'])")
export AWS_SESSION_TOKEN=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SessionToken'])")
# После экспорта проверки от имени роли — без --profile:
aws sts get-caller-identity
#   aws iam list-users   # ожидаемо AccessDenied, см. README 01, раздел «Проверка»;
#   строка оставлена закомментированной намеренно: AccessDenied даёт
#   ненулевой exit, а скрипт идёт с set -e. Дословный текст AccessDenied —
#   в README 01, раздел «Проверка».
# Ожидаемо get-caller-identity даёт
# arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test,
# а iam:ListUsers от имени роли — дословный AccessDenied
# («...is not authorized to perform: iam:ListUsers on resource:
# arn:aws:iam::719388800987:user/ because no identity-based policy allows
# the iam:ListUsers action.»). Put/Get от имени роли — шаг 11 ниже
# (бакет занятия 2, см. шапку, додумки 7 и 9).

# Шаг 11. Put/Get объекта от имени роли (бакет занятия 2).
# Зафиксировано в report-full.md, «Добор 2»: бакет
# hack-temple-lesson2-s3-20261205, ключ lesson1-tail-test.txt,
# содержимое «lesson1-tail test object» (25 байт); PutObject — успех
# (VersionId YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC, SSE AES256),
# GetObject — успех, то же содержимое и тот же VersionId.
# [додумка модели: строки Put/Get восстановлены по зафиксированным параметрам;
# дословный оригинал не сохранился]. Глагол «aws s3 cp» — из report-full.md, шаг 3
# первого прохода («последующие aws s3 cp дали NoCredentialsError»);
# локальный файл /tmp/lesson1-tail-test.txt и форма команд ниже —
# восстановлены по зафиксированным параметрам. Перевод строки
# в конце содержимого — вывод из размера: 24 видимых символа +
# перевод строки = 25 байт из записи; сам перевод строки в отчёте
# не зафиксирован.
# ПРЕДУСЛОВИЕ ШАГА 11: выполняется ТОЛЬКО при наличии бакета занятия 2
# (hack-temple-lesson2-s3-20261205). При проходе занятий строго по порядку
# 01→02 этого бакета ещё нет, и без guard шаг дал бы NoSuchBucket, а
# set -e ронял бы скрипт до шага 12 (очистки) — пользователь, роль
# и политика остались бы в аккаунте читателя. Живой повторный
# прогон 06.12.2026 прошёл шаг 11 только потому, что бакет занятия 2
# к тому моменту уже был создан. Если бакета нет — шаг 11 пропускается
# (и строка aws s3 rm в шаге 12), а Put/Get выполняются после занятия 02.
# Guard ниже делает пропуск автоматически: проверка head-bucket с профилем
# hack-temple перед шагом 11; если бакета нет — шаг 11 и aws s3 rm в шаге 12
# пропускаются, а удаление IAM-сущностей шага 12 выполняется ОБЯЗАТЕЛЬНО.
# Guard — защита от падения при отсутствии бакета, проверен bash -n; ветку «бакета нет» проверяет
# читатель первым запуском без бакета занятия 02 (в живом прогоне 06.12
# бакет уже был, guard не срабатывал).
# Scope политики — по факту добора 2: policy.json рядом — версия добора 2,
# на бакет занятия 2 (см. додумку 9 в шапке), пересоздания политики шаг 11
# не требует; на бакет занятия 1 политика была только в первом проходе.
# Команды — без --profile: действуют экспортированные шагом 10
# временные креды роли.
# Guard (добавлен при редактуре): проверка в if безопасна при set -e. head-bucket —
# с профилем hack-temple: проверка идёт от имени администратора, а не
# роли (у роли нет прав вне своего бакета); 2>/dev/null — чтобы
# отсутствие бакета не печатало ошибку AWS CLI в вывод.
# Падение внутри блока шага 11 — не фатально: каждая команда с
# || STEP11_OK=0, очистка (шаг 12) выполняется всегда.
if aws s3api head-bucket --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple --region us-east-2 2>/dev/null; then
  SKIP_STEP11=0
else
  SKIP_STEP11=1
  echo "ПРЕДУПРЕЖДЕНИЕ: бакета занятия 2 (hack-temple-lesson2-s3-20261205) нет — шаг 11 пропускается; выполните Put/Get после занятия 02. Очистка (шаг 12) выполняется обязательно." >&2
fi
STEP11_OK=1
if [ "$SKIP_STEP11" = "0" ]; then
# Падение внутри этого блока НЕ роняет скрипт до шага 12 (очистки):
# каждая команда — с || STEP11_OK=0, иначе set -e выйдет до удаления сущностей.
printf '%s\n' 'lesson1-tail test object' > /tmp/lesson1-tail-test.txt || STEP11_OK=0
aws s3 cp /tmp/lesson1-tail-test.txt s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt || STEP11_OK=0
aws s3 cp s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt /tmp/lesson1-tail-test-got.txt || STEP11_OK=0
diff /tmp/lesson1-tail-test.txt /tmp/lesson1-tail-test-got.txt || STEP11_OK=0
cat /tmp/lesson1-tail-test-got.txt || STEP11_OK=0
if [ "$STEP11_OK" = "0" ]; then
  echo "ОШИБКА: шаг 11 выполнен частично (см. вывод выше); очистка (шаг 12) выполняется обязательно." >&2
fi
fi

# Шаг 12. Удаление всех созданных сущностей.
# Зафиксировано в report-full.md (шаг 6, «Добор», «Добор 2») только
# перечнем: тестовый объект, ключ, inline-политика, пользователь,
# роль, политика; проверки get-user / get-role / get-policy →
# NoSuchEntity; list-users — пусто, list-roles — только 2 штатные
# service-linked роли, list-policies --scope Local — пусто.
# [додумка модели: строки удаления восстановлены по этому перечню; дословный оригинал не сохранился].
# Порядок важен: сначала сброс временных кредов роли (переменные
# окружения иначе перебьют --profile hack-temple), затем объект
# (профилем hack-temple: у роли нет s3:DeleteObject), затем detach
# политики от роли, удаление политики и роли, затем ключ,
# inline-политика и пользователь (delete-user требует отсутствия
# ключей и политик пользователя). AccessKeyId берётся механически
# из файла шага 3 (как в шаге 5) — плейсхолдеров в скрипте нет.
# Удаление объекта создаёт delete marker; версия объекта остаётся
# в истории бакета по семантике версионирования (report-full.md,
# «Добор 2»: delete marker anVzvx61jIGRK.qXxHT3w0mJTN2pN29n).
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
# Объект удаляется только если шаг 11 выполнялся (бакет был). Если шаг 11
# пропущен guard (бакета нет) — команда rm не выполняется, но удаление
# IAM-сущностей ниже идёт ВСЕГДА, независимо от SKIP_STEP11.
# Падение внутри этого блока НЕ роняет скрипт до конца очистки:
# каждая команда — с || STEP12_OK=0, иначе set -e выйдет до удаления остальных сущностей.
# STEP12_FAILED накапливает имена того, что не удалилось, — для явного сообщения ниже.
STEP12_OK=1
STEP12_FAILED=""
if [ "$SKIP_STEP11" = "0" ]; then
  aws s3 rm s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt --profile hack-temple --region us-east-2 || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}тестовый объект s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt; "; }
fi
aws iam detach-role-policy --role-name lesson1-iam-agent-role --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}detach политики lesson1-iam-agent-policy от роли lesson1-iam-agent-role; "; }
aws iam delete-policy --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}политика lesson1-iam-agent-policy; "; }
aws iam delete-role --role-name lesson1-iam-agent-role --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}роль lesson1-iam-agent-role; "; }
aws iam delete-access-key --user-name lesson1-iam-tester --access-key-id "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['AccessKeyId'])")" --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}ключ доступа пользователя lesson1-iam-tester; "; }
aws iam delete-user-policy --user-name lesson1-iam-tester --policy-name lesson1-iam-assume --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}inline-политика lesson1-iam-assume пользователя lesson1-iam-tester; "; }
aws iam delete-user --user-name lesson1-iam-tester --profile hack-temple || { STEP12_OK=0; STEP12_FAILED="${STEP12_FAILED}пользователь lesson1-iam-tester; "; }
if [ "$STEP12_OK" = "0" ]; then
  echo "ОШИБКА: шаг 12 выполнен частично — не удалилось: ${STEP12_FAILED}Проверьте и удалите вручную (профиль hack-temple): тестовый объект — aws s3 rm s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt; политику и роль — detach-role-policy / delete-policy / delete-role; ключ, inline-политику и пользователя — delete-access-key / delete-user-policy / delete-user." >&2
fi

# Итог честен и при частичном сбое шага 12: «временные сущности удалены»
# печатается только при STEP12_OK=1; иначе — «Готово частично» и ссылка на ОШИБКУ выше.
# При полном успехе вывод побайтово тот же, что до правки.
if [ "$STEP11_OK" = "0" ] || [ "$STEP12_OK" = "0" ]; then
  FINAL_STATUS="Готово частично"
else
  FINAL_STATUS="Готово"
fi
if [ "$STEP12_OK" = "1" ]; then
  CLEANUP_MSG="временные сущности удалены (см. вывод выше)."
else
  CLEANUP_MSG="очистка (шаг 12) выполнена частично — не всё удалено (см. ОШИБКА выше); удалите перечисленное вручную."
fi
if [ "$SKIP_STEP11" = "0" ] && [ "$STEP11_OK" = "1" ]; then
  echo "$FINAL_STATUS: assume-role выполнен (сессия lesson1-test), Put/Get от имени роли — в бакете занятия 2, $CLEANUP_MSG"
elif [ "$SKIP_STEP11" = "0" ]; then
  echo "$FINAL_STATUS: assume-role выполнен (сессия lesson1-test), шаг 11 выполнен с ошибкой (см. выше), $CLEANUP_MSG"
else
  echo "$FINAL_STATUS: assume-role выполнен (сессия lesson1-test), шаг 11 пропущен (бакета занятия 2 нет — выполните Put/Get после занятия 02), $CLEANUP_MSG"
fi
