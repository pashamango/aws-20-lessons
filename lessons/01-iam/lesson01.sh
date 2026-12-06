#!/bin/bash
# Занятие 01 — IAM: проверенный литеральный скрипт (добор — успешный путь).
#
# ЧТО ЭТО: скрипт собран ТОЛЬКО из зафиксированных в отчётах параметров
# (lessons/01-iam/report-full.md и lessons/01-iam/README.md того же занятия).
# Повторное исполнение в AWS НЕ проводилось и НЕ требуется: скрипт — это
# запись пройденного пути, а не новый прогон.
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
# - Put/Get объекта от имени роли: в доборе бакета не существовало; Put/Get
#   добраны добором 2, но в бакете ЗАНЯТИЯ 2 (hack-temple-lesson2-s3-20261205),
#   другим пользователем (lesson1-iam-tester-2) и другой сессией
#   (lesson1-tail-test) — см. report-full.md, «Добор 2». В этот скрипт
#   они не входят.
# - Удаление временных сущностей (шаг 6): в отчёте описано перечнем
#   (detach/delete policy, delete role, delete user), дословные строки
#   команд не зафиксированы — в скрипт не входит, см. README 01.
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
#    форма прогона — «невоспроизводимо дословно».
# 6. Строки «set -euo pipefail», «cd "$(dirname "$0")"», путь временного
#    файла /tmp/lesson1-assume-role.json и тексты echo — обвязка скрипта,
#    в отчётах не зафиксирована.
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
#   s3:GetObject, s3:PutObject на
#   arn:aws:s3:::hack-temple-lesson1-iam-20261205-a1/*, s3:ListBucket на сам
#   бакет; «прикреплена к роли»; первый проход: «attach-role-policy, exit 0»).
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
# ключа — из записи. Секрет ключа в скрипт не вносится и нигде не печатается.
aws iam create-access-key --user-name lesson1-iam-tester --profile hack-temple

# Шаг 4. Пауза на распространение IAM. «невоспроизводимо дословно»:
# точное значение паузы в доборе 1 не зафиксировано. «sleep 30» взят
# из добора 2: «повтор через ~30 секунд прошёл» (report-full.md,
# «Добор 2») — там та же причина (принципал ещё не был виден IAM).
# Урок добора 2 (README 01): порядка «сначала пользователь» недостаточно
# без паузы на распространение.
sleep 30

# Шаг 5. Настройка профиля lesson1-iam-tester — КАНОНИЧЕСКИЙ СПОСОБ.
# Точные строки прогона НЕ восстанавливаются из записей вообще
# («невоспроизводимо дословно»): в прогоне профиль настраивался
# эфемерным скриптом — запись ключей в credentials-файл кодом на
# Python (report-full.md, «Добор 2»: ошибка кавычек в d['AccessKeyId']);
# точные строки не записаны. Ниже — каноническая форма AWS CLI, а не
# дословная строка прогона. Значения AccessKeyId / SecretAccessKey —
# из вывода create-access-key (шаг 3); в скрипт они НЕ вносятся.
# Дальнейшие команды с --profile lesson1-iam-tester требуют, чтобы
# в AWS CLI был настроен профиль с этим именем.
#   aws configure set aws_access_key_id <AccessKeyId из шага 3> --profile lesson1-iam-tester
#   aws configure set aws_secret_access_key <SecretAccessKey из шага 3> --profile lesson1-iam-tester
#   aws configure set region us-east-2 --profile lesson1-iam-tester
# Проверка настройки профиля — шаг 6 ниже. Если профиль не настроен,
# проверка шага 6 упадёт с NoCredentials или InvalidClientTokenId —
# это ожидаемо, а не ошибка скрипта. Описание — в README 01, раздел
# «Создание роли, политики и assume-role».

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
cat /tmp/lesson1-assume-role.json

# Шаг 10. Проверки от имени роли — КАНОНИЧЕСКИЙ СПОСОБ ЭКСПОРТА
# ВРЕМЕННЫХ КРЕДОВ. Точные строки прогона НЕ восстанавливаются из
# записей вообще («невоспроизводимо дословно»): прогон использовал
# эфемерный скрипт и Python для разбора вывода assume-role
# (report-full.md, «Добор 2»: d['AccessKeyId']); точных строк экспорта
# нет. Ниже — каноническая форма: три переменные окружения из файла
# /tmp/lesson1-assume-role.json (записан шагом 9). В прогоне разбор шёл
# кодом на Python — поэтому и здесь Python, а не jq.
#   export AWS_ACCESS_KEY_ID=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['AccessKeyId'])")
#   export AWS_SECRET_ACCESS_KEY=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SecretAccessKey'])")
#   export AWS_SESSION_TOKEN=$(python3 -c "import json; print(json.load(open('/tmp/lesson1-assume-role.json'))['Credentials']['SessionToken'])")
# После экспорта проверки от имени роли — без --profile:
#   aws sts get-caller-identity
#   aws iam list-users   # ожидаемо AccessDenied, см. README 01, раздел «Проверка»
# Ожидаемо get-caller-identity даёт
# arn:aws:sts::719388800987:assumed-role/lesson1-iam-agent-role/lesson1-test,
# а iam:ListUsers от имени роли — дословный AccessDenied
# («...is not authorized to perform: iam:ListUsers on resource:
# arn:aws:iam::719388800987:user/ because no identity-based policy allows
# the iam:ListUsers action.»). Put/Get от имени роли — только добором 2
# и только в бакете занятия 2, в этот скрипт не входят (см. шапку).

echo "Готово: assume-role выполнен, сессия lesson1-test (см. вывод выше)."
