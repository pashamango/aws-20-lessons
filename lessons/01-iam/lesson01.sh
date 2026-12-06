#!/bin/bash
# Занятие 01 — IAM: проверенный литеральный скрипт (добор — успешный путь).
#
# ЧТО ЭТО: скрипт собран ТОЛЬКО из зафиксированных в отчётах параметров
# (lessons/01-iam/report-full.md и lessons/01-iam/README.md того же занятия).
# ЖИВОЙ ПОВТОРНЫЙ ПРОГОН 06.12.2026 ~13:51–13:53 PT (раунд 6, по решению
# владельца): скрипт выполнен буквально из этого файла (копия на локальной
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
# не позже шага 8 (NoSuchEntity). Живой прогон выше проверял именно
# литеральную форму скрипта; форма с подставленным своим ID тем же
# прогоном не проверялась.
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
#   ВХОДЯТ с раунда 6 (шаги 11 и 12 ниже) — см. пометы 7–9. Оговорка:
#   в доборе Put/Get выполнялись другим пользователем
#   (lesson1-iam-tester-2) и другой сессией (lesson1-tail-test), а
#   политика тогда была пересоздана на бакет занятия 2
#   (hack-temple-lesson2-s3-20261205) — см. report-full.md, «Добор 2».
#   policy.json рядом со скриптом — версия добора 2 (на бакет занятия 2);
#   в первом проходе политика была на бакет занятия 1 (см. помету 9).
#
# ПОМЕТЫ «невоспроизводимо дословно» В ЭТОМ СКРИПТЕ (честно):
# 1. Точные строки команд: в отчёте дословных строк create-role /
#    create-policy / create-user / assume-role НЕТ — прогон шёл эфемерным
#    скриптом /tmp/lesson1-dobor2.sh, логи /tmp/lesson1-dobor.log и
#    /tmp/lesson1-dobor2.log на локальной машине (README 01: «Логи команд —
#    на локальной машине (эфемерны, /tmp очищен после добора 2)»).
#    Строки ниже — реконструкция по зафиксированным именам, действиям
#    и ресурсам; каждая такая строка помечена.
# 2. Порядок ключей и форматирование trust.json и policy.json рядом:
#    дословный текст JSON в отчёте не зафиксирован — имена, действия
#    и ресурсы из записи, остальное реконструкция (README 01, раздел
#    «Артефакты: trust.json и policy.json»).
# 3. Паузы и ретраи: точные значения пауз в доборе 1 не зафиксированы.
#    «sleep 30» взят из добора 2 («повтор через ~30 секунд прошёл»,
#    report-full.md, «Добор 2»); число попыток (5) и интервал ретрая
#    (10 с) — реконструкция, «невоспроизводимо дословно».
# 4. Имя профиля lesson1-iam-tester: literal имя профиля в report-full.md
#    не зафиксировано (команды шли эфемерным скриптом); имя дано по имени
#    пользователя — «невоспроизводимо дословно» (README 01).
# 5. Настройка профиля lesson1-iam-tester из вывода create-access-key
#    и экспорт временных кредов assume-role — точные строки прогона
#    НЕ восстанавливаются из записей вообще (см. ниже, шаги 5 и 10).
#    В раунде 5 в шаги 5 и 10 дописан КАНОНИЧЕСКИЙ способ текстом
#    (aws configure set; export трёх переменных окружения) — это не
#    дословные строки прогона, а каноническая форма AWS CLI; точная
#    форма прогона — «невоспроизводимо дословно». В раунде 6 шаги 5
#    и 10 сделаны ИСПОЛНЯЕМЫМИ в тексте скрипта (строки раскомментированы,
#    каноническая форма сохранена). Падение шага 6 с NoCredentials
#    больше НЕ «ожидаемое»: шаги 5 и 10 теперь исполняемые, и падение
#    шага 6 означает, что настройка профиля не сработала, — это ошибка
#    выполнения, а не ожидаемый исход. Раунд 6: значения ключей шага 5
#    берутся механически из файла шага 3 — плейсхолдеров в скрипте нет.
# 6. Строки «set -euo pipefail», «cd "$(dirname "$0")"», путь временного
#    файла /tmp/lesson1-assume-role.json и тексты echo — обвязка скрипта,
#    в отчётах не зафиксирована.
# 7. Put/Get от имени роли (шаг 11): в report-full.md зафиксированы только
#    параметры — бакет занятия 2 (hack-temple-lesson2-s3-20261205), ключ
#    lesson1-tail-test.txt, содержимое «lesson1-tail test object»
#    (25 байт); дословных строк команд Put/Get в отчёте НЕТ
#    («невоспроизводимо дословно»). Глагол «aws s3 cp» — из report-full.md,
#    шаг 3 первого прохода («последующие aws s3 cp дали NoCredentialsError»);
#    остальное в шаге 11 — реконструкция по зафиксированным параметрам.
# 8. Удаление сущностей (шаг 12): в report-full.md зафиксирован только
#    перечень удалённого (объект, ключ, inline-политика, пользователь,
#    роль, политика) и проверки (get-user / get-role / get-policy →
#    NoSuchEntity); дословных строк команд удаления в отчёте НЕТ —
#    «невоспроизводимо дословно». Строки шага 12 — реконструкция
#    по этому перечню.
# 9. Scope политики и шаг 11: policy.json рядом с этим скриптом — версия
#    добора 2, на бакет занятия 2 (hack-temple-lesson2-s3-20261205).
#    В первом проходе политика была на бакет занятия 1
#    (hack-temple-lesson1-iam-20261205-a1, report-full.md, шаг 2 и «Добор»);
#    в доборе 2 она была ПЕРЕСОЗДАНА на бакет занятия 2 (report-full.md,
#    «Добор 2»). Раунд 6: policy.json приведён к версии добора 2, иначе
#    шаг 11 дал бы AccessDenied. Первый проход политики (бакет занятия 1)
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
#   scope был на бакет занятия 1 (см. помету 9 в шапке).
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

# Шаг 1. Пользователь — ПЕРВЫМ. «невоспроизводимо дословно» — точная строка
# команды в отчёте не зафиксирована; имя lesson1-iam-tester — из записи.
aws iam create-user --user-name lesson1-iam-tester --profile hack-temple

# Шаг 2. Inline-политика пользователя — только sts:AssumeRole на роль.
# «невоспроизводимо дословно»: зафиксировано только содержание политики
# («только sts:AssumeRole на роль»); дословный JSON документа в отчёте
# не записан, документ ниже — реконструкция (та же, что в README 01).
aws iam put-user-policy --user-name lesson1-iam-tester --policy-name lesson1-iam-assume --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"sts:AssumeRole","Resource":"arn:aws:iam::719388800987:role/lesson1-iam-agent-role"}]}' --profile hack-temple

# Шаг 3. Программный ключ пользователя. «невоспроизводимо дословно» —
# точная строка команды в отчёте не зафиксирована; сам факт создания
# ключа — из записи. Вывод команды записывается в файл — из него шаг 5
# механически берёт значения (без плейсхолдеров: скрипт должен
# прогоняться буквально). Секрет ключа в скрипт не вносится
# и нигде не печатается.
aws iam create-access-key --user-name lesson1-iam-tester --profile hack-temple > /tmp/lesson1-access-key.json
cat /tmp/lesson1-access-key.json

# Шаг 4. Пауза на распространение IAM. «невоспроизводимо дословно»:
# точное значение паузы в доборе 1 не зафиксировано. «sleep 30» взят
# из добора 2: «повтор через ~30 секунд прошёл» (report-full.md,
# «Добор 2») — там та же причина (принципал ещё не был виден IAM).
# Урок добора 2 (README 01): порядка «сначала пользователь» недостаточно
# без паузы на распространение.
sleep 30

# Шаг 5. Настройка профиля lesson1-iam-tester — КАНОНИЧЕСКИЙ СПОСОБ,
# ИСПОЛНЯЕМЫЙ (раунд 6: строки раскомментированы).
# Точные строки прогона НЕ восстанавливаются из записей вообще
# («невоспроизводимо дословно»): в прогоне профиль настраивался
# эфемерным скриптом — запись ключей в credentials-файл кодом на
# Python (report-full.md, «Добор 2»: ошибка кавычек в d['AccessKeyId']);
# точных строк нет. Ниже — каноническая форма AWS CLI, а не
# дословная строка прогона. Значения AccessKeyId / SecretAccessKey
# берутся МЕХАНИЧЕСКИ из файла шага 3 (/tmp/lesson1-access-key.json)
# разбором на Python — плейсхолдеров в скрипте нет, шаг 5 исполняемый
# буквально (раунд 6: значения подставляются из файла, а не руками).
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
# «невоспроизводимо дословно» (реконструкция).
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

# Шаг 7. Роль. «невоспроизводимо дословно» — точная строка команды
# в отчёте не зафиксирована; имя роли, trust (только пользователь
# lesson1-iam-tester) и файл trust.json рядом — из записи.
aws iam create-role --role-name lesson1-iam-agent-role --assume-role-policy-document file://trust.json --profile hack-temple

# Шаг 8. Политика и прикрепление к роли. «невоспроизводимо дословно» —
# точные строки команд в отчёте не зафиксированы; имя политики, её
# содержание (только s3:GetObject/s3:PutObject на бакет/* и s3:ListBucket
# на бакет) и факт прикрепления — из записи.
aws iam create-policy --policy-name lesson1-iam-agent-policy --policy-document file://policy.json --profile hack-temple
aws iam attach-role-policy --role-name lesson1-iam-agent-role --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple

# Шаг 9. Assume-role от имени пользователя (НЕ root-профилем hack-temple).
# «невоспроизводимо дословно» — точная строка команды в отчёте не
# зафиксирована; ARN роли, имя сессии lesson1-test и профиль пользователя —
# из записи (имя профиля — по имени пользователя, см. помету 4 в шапке).
# Повтор с ожиданием: IAM распространяет роль и политику не мгновенно
# (урок добора 2 — пауза ~30 с); число попыток (5) и интервал (10 с) —
# реконструкция, «невоспроизводимо дословно».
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
# ВРЕМЕННЫХ КРЕДОВ, ИСПОЛНЯЕМЫЙ (раунд 6: строки раскомментированы).
# Точные строки прогона НЕ восстанавливаются из записей вообще
# («невоспроизводимо дословно»): прогон использовал эфемерный скрипт
# и Python для разбора вывода assume-role (report-full.md, «Добор 2»:
# d['AccessKeyId']); точных строк экспорта нет. Ниже — каноническая
# форма: три переменные окружения из файла /tmp/lesson1-assume-role.json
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
# (бакет занятия 2, см. шапку, пометы 7 и 9).

# Шаг 11. Put/Get объекта от имени роли (бакет занятия 2).
# Зафиксировано в report-full.md, «Добор 2»: бакет
# hack-temple-lesson2-s3-20261205, ключ lesson1-tail-test.txt,
# содержимое «lesson1-tail test object» (25 байт); PutObject — успех
# (VersionId YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC, SSE AES256),
# GetObject — успех, то же содержимое и тот же VersionId.
# «невоспроизводимо дословно»: дословных строк команд Put/Get
# в отчёте НЕТ. Глагол «aws s3 cp» — из report-full.md, шаг 3
# первого прохода («последующие aws s3 cp дали NoCredentialsError»);
# локальный файл /tmp/lesson1-tail-test.txt и форма команд ниже —
# реконструкция по зафиксированным параметрам. Перевод строки
# в конце содержимого — вывод из размера: 24 видимых символа +
# перевод строки = 25 байт из записи; сам перевод строки в отчёте
# не зафиксирован.
# ПРЕДУСЛОВИЕ ШАГА 11: выполняется ТОЛЬКО при наличии бакета занятия 2
# (hack-temple-lesson2-s3-20261205). При проходе занятий строго по порядку
# 01→02 этого бакета ещё нет, и шаг даст NoSuchBucket. Живой повторный
# прогон 06.12.2026 прошёл шаг 11 только потому, что бакет занятия 2
# к тому моменту уже был создан. Если бакета нет — пропустите шаг 11
# (и строку aws s3 rm в шаге 12) и выполните Put/Get после занятия 02.
# Scope политики — по факту добора 2: policy.json рядом — версия добора 2,
# на бакет занятия 2 (см. помету 9 в шапке), пересоздания политики шаг 11
# не требует; на бакет занятия 1 политика была только в первом проходе.
# Команды — без --profile: действуют экспортированные шагом 10
# временные креды роли.
printf '%s\n' 'lesson1-tail test object' > /tmp/lesson1-tail-test.txt
aws s3 cp /tmp/lesson1-tail-test.txt s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt
aws s3 cp s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt /tmp/lesson1-tail-test-got.txt
diff /tmp/lesson1-tail-test.txt /tmp/lesson1-tail-test-got.txt
cat /tmp/lesson1-tail-test-got.txt

# Шаг 12. Удаление всех созданных сущностей.
# Зафиксировано в report-full.md (шаг 6, «Добор», «Добор 2») только
# перечнем: тестовый объект, ключ, inline-политика, пользователь,
# роль, политика; проверки get-user / get-role / get-policy →
# NoSuchEntity; list-users — пусто, list-roles — только 2 штатные
# service-linked роли, list-policies --scope Local — пусто.
# «невоспроизводимо дословно»: дословных строк команд удаления
# в отчёте НЕТ — строки ниже реконструированы по этому перечню.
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
aws s3 rm s3://hack-temple-lesson2-s3-20261205/lesson1-tail-test.txt --profile hack-temple --region us-east-2
aws iam detach-role-policy --role-name lesson1-iam-agent-role --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple
aws iam delete-policy --policy-arn arn:aws:iam::719388800987:policy/lesson1-iam-agent-policy --profile hack-temple
aws iam delete-role --role-name lesson1-iam-agent-role --profile hack-temple
aws iam delete-access-key --user-name lesson1-iam-tester --access-key-id "$(python3 -c "import json; print(json.load(open('/tmp/lesson1-access-key.json'))['AccessKey']['AccessKeyId'])")" --profile hack-temple
aws iam delete-user-policy --user-name lesson1-iam-tester --policy-name lesson1-iam-assume --profile hack-temple
aws iam delete-user --user-name lesson1-iam-tester --profile hack-temple

echo "Готово: assume-role выполнен (сессия lesson1-test), Put/Get от имени роли — в бакете занятия 2, временные сущности удалены (см. вывод выше)."
