# Занятие 02 — S3: склад, который помнит всё

**Уровень 2. Цена: $0.00. Время: ~5 минут (21:12–21:16 PT 05.12.2026).
Награда: живой лендинг на S3 — страница, которую видит весь интернет.**

Дата: 05.12.2026, ~21:12–21:16 PT. Аккаунт: ID `719388800987`,
регион `us-east-2`, CLI-профиль `hack-temple`. Исполнитель: Codex —
недоступен; все шаги выполнены напрямую AWS CLI (отклонение,
см. ниже). Статус: ЗАВЕРШЕНО — бакет, версионирование, статический
лендинг (HTTP 200), lifecycle в Glacier, две версии объекта. Бакет
и лендинг ОСТАВЛЕНЫ (hello-world занятия, $0). Полный отчёт
исполнителя: [report-full.md](report-full.md).

## Зачем

После паспортного стола нужен склад. S3 — это склад без полок:
ты кладёшь объект под ключ, а дальше склад сам помнит каждую
версию, сам перекладывает старое в холодный Glacier и сам отдаёт
страницу любому, кому ты разрешил. Одно ведро — и лендинг,
и архив, и машина времени в одном флаконе.

Метафора простая: бакет — это чердак. Версионирование — это
правило «ничего не выбрасывать, а складывать рядом»: перезаписал
страницу — старая лежит тут же, под тем же ключом, только
с другой меткой времени.

## Загадка

Что хранит две версии одной страницы и отдаёт обе — каждую
по её собственной метке?
Ответ — в разделе «Проверка»: ты увидишь обе версии своими
глазами в списке версий объекта.

## Что на руках

- Свой AWS-аккаунт (Free Tier), регистрация завершена — подписка на S3
  (в занятии 01 S3 был недоступен с `NotSignedUp`; регистрация завершена
  05.12.2026 ~21:08, после чего `list-buckets` — пусто, без ошибки).
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдено занятие 01 (IAM: роли, политики, least privilege).

## Что изучали

S3 по нашему индексу (`skills/aws-storage.md` в этом репо): бакеты и объекты,
версионирование, lifecycle-правила (переходы между классами хранения),
статический хостинг, bucket policy и Block Public Access, шифрование на
стороне сервера (SSE-S3, AES256 — по умолчанию).

## Предыстория: S3 заработал

В занятии 1 S3 был недоступен (`NotSignedUp` — регистрация аккаунта не была
завершена). 05.12.2026 ~21:08 регистрация завершена через консоль
(«Complete your AWS registration»), после чего проверено CLI:
`list-buckets` — пусто, без ошибки; `describe-instances` EC2 — тоже ожил
(пустой список вместо `OptInRequired`). Занятие 2 стало возможным.

## Путь выполнения (отклонение от плана)

План требовал Codex (через MCP `aws-mcp`) или agy. Исполнители недоступны:
модель Codex недоступна для ChatGPT-аккаунта (`gpt-6.2-sol` не поддерживается
с ChatGPT-аккаунтом), а про agy — см.
[дисклеймер плана](../../aws-study-plan-20-lessons.md).
**Отклонение: все шаги выполнены напрямую AWS CLI, профиль
`hack-temple`, регион us-east-2.** Честно зафиксировано, как в занятии 1.

## Шаги и квитанции

| Шаг | Статус | Квитанция |
|-----|--------|-----------|
| 1. Бакет `hack-temple-lesson2-s3-20261205` | ✅ создан | `create-bucket` (LocationConstraint us-east-2): `Location: http://hack-temple-lesson2-s3-20261205.s3.amazonaws.com/`, ARN `arn:aws:s3:::hack-temple-lesson2-s3-20261205`. `get-bucket-location` → `LocationConstraint: us-east-2`. |
| 2. Версионирование | ✅ включено и проверено | `put-bucket-versioning Status=Enabled`; `get-bucket-versioning` → `{"Status": "Enabled"}`. |
| 3. Лендинг index.html + статический хостинг | ✅ HTTP 200 | v1 загружена (`VersionId: PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3`, ETag `"01d1343da1c44250287b1f63eb69eaba"`, SSE AES256). `put-bucket-website` (IndexDocument `index.html`); проверено чтением конфигурации. Публичный доступ — только через bucket policy: `BlockPublicAcls=true, IgnorePublicAcls=true, BlockPublicPolicy=false, RestrictPublicBuckets=false`; политика `PublicReadGetObject` — `Allow`, `Principal: *`, только `s3:GetObject` на `arn:aws:s3:::hack-temple-lesson2-s3-20261205/*` (проверено `get-bucket-policy`). `curl` сайта: **HTTP 200, 303 байта**, содержимое — лендинг v1. |
| 4. Lifecycle: в Glacier через 30 дней | ✅ включено и проверено | Правило `to-glacier-after-30-days`, `Enabled`, `Filter: {}`, `Transitions: [{Days: 30, StorageClass: GLACIER}]`; проверено `get-bucket-lifecycle-configuration`. |
| 5. Версионирование на деле | ✅ две версии | v2 загружена (`VersionId: rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R`, ETag `"421cec20cf94f6b8b039ada506a7807f"`). `list-object-versions`: v2 `IsLatest: True` (2026-12-06T05:12:49Z), v1 `IsLatest: False` (2026-12-06T05:12:31Z). Сайт после обновления отдаёт v2 («Version 2 — updated in lesson 2.»). Первая версия не удалялась — возврат возможен. |
| 6. Бюджет | ✅ $0.00 | `zero-spend-alarm`: BudgetLimit 0.01 USD/мес, CalculatedSpend.ActualSpend **0.0 USD**. |
| 7. Сохранение результата | ✅ оставлено | Бакет и лендинг НЕ удалены — это hello-world занятия, $0. URL сайта — ниже. |

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.

```bash
aws s3api create-bucket --bucket hack-temple-lesson2-s3-20261205 --region us-east-2 --create-bucket-configuration LocationConstraint=us-east-2 --profile hack-temple
aws s3api put-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 --versioning-configuration Status=Enabled --profile hack-temple
aws s3api put-object --bucket hack-temple-lesson2-s3-20261205 --key index.html --body lessons/02-s3/index-v1.html --content-type text/html --profile hack-temple
aws s3api put-bucket-website --bucket hack-temple-lesson2-s3-20261205 --website-configuration '{"IndexDocument":{"Suffix":"index.html"}}' --profile hack-temple
aws s3api put-public-access-block --bucket hack-temple-lesson2-s3-20261205 --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=false,RestrictPublicBuckets=false --profile hack-temple
aws s3api put-bucket-policy --bucket <имя-вашего-бакета> --policy '{"Version":"2012-10-17","Statement":[{"Sid":"PublicReadGetObject","Effect":"Allow","Principal":"*","Action":"s3:GetObject","Resource":"arn:aws:s3:::<имя-вашего-бакета>/*"}]}' --profile hack-temple
# Без этой команды публичный лендинг не работает (политика
# PublicReadGetObject — только s3:GetObject, Principal *).
# Помета: дословная строка команды исходного прогона в отчётах не
# зафиксирована [додумка модели: строка восстановлена по смыслу, дословный оригинал не сохранился]:
# в report-full.md §3 зафиксированы только JSON политики (значения выше — дословно
# оттуда, имя бакета заменено плейсхолдером) и проверка
# get-bucket-policy. После выполнения проверьте чтением:
# get-bucket-policy должен вернуть ту же политику.
aws s3api put-bucket-lifecycle-configuration --bucket hack-temple-lesson2-s3-20261205 --lifecycle-configuration file://lessons/02-s3/lifecycle.json --profile hack-temple
aws s3api get-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
```

В исходном прогоне те же файлы лежали во временном каталоге
(`/tmp/lesson2-index-v1.html`, `/tmp/lesson2-index-v2.html`,
`/tmp/lesson2-lifecycle.json`) — его больше нет; и здесь, и в
report-full.md (§3–§5) команды приведены к файлам в репо
(`lessons/02-s3/index-v1.html`, `index-v2.html`, `lifecycle.json`;
пути от корня репо; `--body` принимает обычный путь к файлу,
поэтому без префикса `file://`).

Имя бакета должно быть глобально уникальным — читатель придумывает
своё (у нас — `hack-temple-lesson2-s3-20261205`). Артефакты занятия —
рядом с этим README, восстановлены чтением из живого бакета
06.12.2026 (сессия AWS жива, профиль `hack-temple`):

- `index-v1.html` — версия v1 лендинга (VersionId
  `PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3`, 303 байта, ETag
  `"01d1343da1c44250287b1f63eb69eaba"`), скачана из бакета по
  version-id; содержимое дословно совпадает с текстом в
  report-full.md §3.
- `index-v2.html` — версия v2 (VersionId
  `rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R`, 327 байт, sha256
  `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653` —
  тот же хэш, что в отчётах занятий 2 и 16).
- `lifecycle.json` — живой lifecycle-конфиг бакета
  (`get-bucket-lifecycle-configuration`): правило
  `to-glacier-after-30-days`, переход в GLACIER через 30 дней.
  В выводе чтения есть служебное поле
  `TransitionDefaultMinimumObjectSize` (`all_storage_classes_128K`) —
  его добавил сам S3 при чтении; в исходном файле, которым правило
  ставилось (report-full.md §4), этого поля не было. Файл в репо
  приведён к put-входу: служебное поле убрано, правило
  `to-glacier-after-30-days` (GLACIER через 30 дней) не менялось.

## Живой результат

- **Сайт:** http://hack-temple-lesson2-s3-20261205.s3-website.us-east-2.amazonaws.com/
- **Бакет:** `hack-temple-lesson2-s3-20261205` (us-east-2, версионирование Enabled,
  lifecycle в Glacier через 30 дней, публичное чтение только `GetObject` по политике)

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `get-bucket-location` → `{"LocationConstraint": "us-east-2"}`.
- `get-bucket-versioning` → `{"Status": "Enabled"}`.
- `curl` сайта → **HTTP 200, 303 байта** (v1); после загрузки v2 сайт
  отдаёт «Version 2 — updated in lesson 2.».
- `get-bucket-website` → `{"IndexDocument": {"Suffix": "index.html"}}`;
  `get-bucket-policy` → политика `PublicReadGetObject` дословно
  (только `s3:GetObject`, `Principal: *`).
- `get-bucket-lifecycle-configuration` → правило
  `to-glacier-after-30-days`, `Enabled`, `Transitions: [{Days: 30,
  StorageClass: GLACIER}]`.
- `list-object-versions` → две версии `index.html`: v2 `IsLatest: True`,
  v1 `IsLatest: False`.
- Бюджет: `describe-budget` → `0.01  0.0` (лимит $0.01, траты $0.0).

Ответ на загадку: обе версии живут под одним ключом `index.html`,
а различаются только меткой `VersionId`. Сайт отдаёт ту, у которой
`IsLatest: True`, — а старая никуда не делась: возврат к ней —
одна команда (`get-object --version-id PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3`).

## Награда

Живой артефакт: бакет `hack-temple-lesson2-s3-20261205` и лендинг
на нём — страница отдаёт HTTP 200 любому, у кого есть ссылка.
Бакет оставлен жить: это hello-world занятия за $0, а заодно —
дверь, которую в занятии 01 открывала роль. Финальное состояние
бакета: живой контент — только `index.html` v1+v2 (плюс версия
тестового объекта добора занятия 1, удалённого delete marker,
— см. «Приз» ниже).

## Приз за уникальную ошибку: «Удалённый объект, который не исчез»

В доборе занятия 1 тестовый объект `lesson1-tail-test.txt`
удалили — и он остался. В версионированном бакете удаление
ставит delete marker, а версия живёт дальше в истории:

```
lesson1-tail-test.txt  YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC  False
```

Delete marker — `anVzvx61jIGRK.qXxHT3w0mJTN2pN29n`. Попробуй сам:
загрузи объект в этот бакет, удали его — и найди его же
в `list-object-versions`. Приз — за то, что ты увидел: в S3
«удалить» значит «спрятать за маркер», а не «стереть».

## Открытия занятия

1. **Регистрация аккаунта — настоящая причина NotSignedUp.** После её
   завершения S3 и EC2 заработали одновременно, без апгрейда на Paid.
2. **Block Public Access по умолчанию блокирует публичную политику.**
   Для статического сайта нужно явно разрешить политики
   (`BlockPublicPolicy=false, RestrictPublicBuckets=false`), оставив
   блокировку публичных ACL.
3. **Удалённый объект в версионированном бакете не исчезает.** Delete
   ставит delete marker; старая версия остаётся в истории (проверено
   в доборе занятия 1: тестовый объект удалён, его версия — в списке
   версий с `IsLatest: False`).

## Идея продукта (в бэклог)

**«Архив документов»** — дешёвое холодное хранение: документы
лежат в S3, через 30 дней автоматически уходят в Glacier; версионирование
защищает от случайной перезаписи/удаления; статический лендинг — витрина
архива. Занятие показало все три механики на одном бакете за $0.

## Side comment

Наставник на полях: заметь порядок шагов — сначала ведро,
потом версионирование, и только потом первая загрузка.
Версионирование, включённое после загрузки, первую версию
не вернёт: порядок здесь — не бюрократия, а физика.
Склад помнит только то, что положили после того,
как он начал помнить.

## Что дальше

Переходи к занятию 03. Склад построен, страница живёт —
теперь нужен компьютер, который эту страницу отдаёт сам.
