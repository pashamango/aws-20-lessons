# Занятие 02 — S3: объектное хранилище

- **Дата:** 05.12.2026, ~21:12–21:16 PT
- **Аккаунт:** Hack Temple, ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** Codex — недоступен; все шаги выполнены напрямую AWS CLI (отклонение, см. ниже)
- **Цена:** $0.00 (ActualSpend $0.0, бюджет `zero-spend-alarm` $0.01, HEALTHY)
- **Статус занятия: ЗАВЕРШЕНО** — бакет, версионирование, статический лендинг
  (HTTP 200), lifecycle в Glacier, две версии объекта. Бакет и лендинг
  ОСТАВЛЕНЫ (hello-world занятия, $0). Полный отчёт исполнителя:
  `lessons/02-s3/report-full.md`.

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена — подписка на S3
  (в занятии 01 S3 был недоступен с `NotSignedUp`; регистрация завершена
  05.12.2026 ~21:08, после чего `list-buckets` — пусто, без ошибки).
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — ставится в занятии 04.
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

План требовал Codex (через MCP `aws-mcp`) или agy. Codex недоступен:
модельные вызовы отклоняются (`gpt-6.2-sol` не поддерживается с ChatGPT-аккаунтом),
а по решению Павла 05.12.2026 ~21:10 никакого `codex exec` от нас —
только pull-воркер по его решению (fleetd-биржа, см. agency.git
`discussions/2026-12-05-fleetd-task-exchange-codex-DRAFT.md`). Agy занят
queue-4. **Отклонение: все шаги выполнены напрямую AWS CLI, профиль
`hack-temple`, регион us-east-2.** Честно зафиксировано, как в занятии 1.

## Шаги и квитанции

| Шаг | Статус | Квитанция |
|-----|--------|-----------|
| 1. Бакет `hack-temple-lesson2-s3-20261205` | ✅ создан | `create-bucket` (LocationConstraint us-east-2): `Location: http://hack-temple-lesson2-s3-20261205.s3.amazonaws.com/`, ARN `arn:aws:s3:::hack-temple-lesson2-s3-20261205`. `get-bucket-location` → `LocationConstraint: us-east-2`. |
| 2. Версионирование | ✅ включено и проверено | `put-bucket-versioning Status=Enabled`; `get-bucket-versioning` → `{"Status": "Enabled"}`. |
| 3. Лендинг index.html + статический хостинг | ✅ HTTP 200 | v1 загружена (`VersionId: PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3`, ETag `"01d1343da1c44250287b1f63eb69eaba"`, SSE AES256). `put-bucket-website` (IndexDocument `index.html`); проверено чтением конфигурации. Публичный доступ — только через bucket policy: `BlockPublicAcls=true, IgnorePublicAcls=true, BlockPublicPolicy=false, RestrictPublicBuckets=false`; политика `PublicReadGetObject` — `Allow`, `Principal: *`, только `s3:GetObject` на `arn:aws:s3:::hack-temple-lesson2-s3-20261205/*` (проверено `get-bucket-policy`). `curl` сайта: **HTTP 200, 303 байта**, содержимое — лендинг Hack Temple v1. |
| 4. Lifecycle: в Glacier через 30 дней | ✅ включено и проверено | Правило `to-glacier-after-30-days`, `Enabled`, `Filter: {}`, `Transitions: [{Days: 30, StorageClass: GLACIER}]`; проверено `get-bucket-lifecycle-configuration`. |
| 5. Версионирование на деле | ✅ две версии | v2 загружена (`VersionId: rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R`, ETag `"421cec20cf94f6b8b039ada506a7807f"`). `list-object-versions`: v2 `IsLatest: True` (2026-12-06T05:12:49Z), v1 `IsLatest: False` (2026-12-06T05:12:31Z). Сайт после обновления отдаёт v2 («Version 2 — updated in lesson 2.»). Первая версия не удалялась — возврат возможен. |
| 6. Бюджет | ✅ $0.00 | `zero-spend-alarm`: BudgetLimit 0.01 USD/мес, CalculatedSpend.ActualSpend **0.0 USD**. |
| 7. Сохранение результата | ✅ оставлено | Бакет и лендинг НЕ удалены — это hello-world занятия, $0. URL сайта — ниже. |

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.

```bash
aws s3api create-bucket --bucket hack-temple-lesson2-s3-20261205 --region us-east-2 --create-bucket-configuration LocationConstraint=us-east-2 --profile hack-temple
aws s3api put-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 --versioning-configuration Status=Enabled --profile hack-temple
aws s3api put-object --bucket hack-temple-lesson2-s3-20261205 --key index.html --body /tmp/lesson2-index-v1.html --content-type text/html --profile hack-temple
aws s3api put-bucket-website --bucket hack-temple-lesson2-s3-20261205 --website-configuration '{"IndexDocument":{"Suffix":"index.html"}}' --profile hack-temple
aws s3api put-bucket-lifecycle-configuration --bucket hack-temple-lesson2-s3-20261205 --lifecycle-configuration file:///tmp/lesson2-lifecycle.json --profile hack-temple
aws s3api get-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
```

Имя бакета должно быть глобально уникальным — читатель придумывает
своё (у нас — `hack-temple-lesson2-s3-20261205`). Файлы `index.html`
(v1/v2) и JSON lifecycle-правила — см. report-full.md §3–4.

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

## Идея продукта (в бэклог)

**«Архив документов семьи/офиса»** — дешёвое холодное хранение: документы
лежат в S3, через 30 дней автоматически уходят в Glacier; версионирование
защищает от случайной перезаписи/удаления; статический лендинг — витрина
архива. Занятие показало все три механики на одном бакете за $0.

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
