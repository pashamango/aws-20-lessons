# Занятие 16. CloudFront: CDN

Дата: 06.12.2026 06:39–06:43 PT (06.12.2026 14:39–14:43 UTC).
Аккаунт: 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205` и лендинг
  `index.html` — origin для distribution), 04 (бюджет) и 05 (CLI/профиль).

## Что изучали

Раздача контента по миру через CDN: кэш на edge-локациях, HTTPS,
защита origin через OAC, signed URL (как механизм — не настраивался,
см. § «Что не делали» в полном отчёте).

## Что сделано

1. **OAC создан.** `create-origin-access-control`
   (`lesson16-oac`, SigningBehavior=always, SigningProtocol=sigv4,
   OriginAccessControlOriginType=s3) → Id `E3MR02ZHK08VIM`.
   Современный путь; legacy OAI не использовался.
2. **Distribution создан и задеплоен.** Id `ECTGZWAXOFSA8`,
   домен **`dmi05oyu9ntuc.cloudfront.net`**,
   ARN `arn:aws:cloudfront::719388800987:distribution/ECTGZWAXOFSA8`.
   Origin — REST-эндпоинт бакета занятия 2
   (`hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`),
   DefaultRootObject `index.html`, ViewerProtocolPolicy
   `redirect-to-https`, PriceClass `PriceClass_100` (только
   США/Канада/Европа — дешевле), Compress `true`,
   DefaultTTL 86400. Статус `InProgress` → `Deployed` за
   ~3 мин 17 с (создан 14:39:27 UTC, Deployed зафиксирован
   опросом 14:42:44 UTC — быстрее оценки 10–15 мин).
3. **Bucket policy бакета дополнена, лендинг занятия 2 не сломан.**
   Добавлен statement `AllowCloudFrontOAC` — `s3:GetObject`
   только для `cloudfront.amazonaws.com` с условием
   `AWS:SourceArn` = ARN distribution. Публичный statement
   `PublicReadGetObject` СОХРАНЁН сознательно: закрытие
   публичного доступа убило бы S3-website URL занятия 2,
   а цель занятия — добавить CDN, а не переделывать занятие 2.
   Проверка после правки политики: S3-website URL — HTTP 200.
4. **Проверка CloudFront — по факту.** Первый запрос:
   HTTP 200, `x-cache: Miss from cloudfront`, 0.284 с.
   Второй запрос: HTTP 200, `x-cache: Hit from cloudfront`,
   0.075 с. Тело обоих ответов — побайтово тот же index.html,
   что в S3: sha256
   `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653`
   (327 байт, версия от 2026-12-06T05:12:49Z).
   HTTP → HTTPS: 301 на `https://dmi05oyu9ntuc.cloudfront.net/`.
5. **Скорость замерена, цифры — ниже.** CloudFront с кэшем
   ~в 3 раза быстрее прямого S3-website URL (замеры с локальной машины).
6. **Цена — $0.** Бюджет `zero-spend-alarm`: ActualSpend $0.0.
   Трафик занятия — единицы запросов и килобайты: в пределах
   Always Free (1 ТБ/мес + 10 млн запросов/мес, см. поправку
   к плану в полном отчёте §5). Distribution ОСТАВЛЕН жить.

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
Полная конфигурация distribution (origin, TTL, PriceClass и др.) —
файл `cf-dist.json` рядом с этим README: живой конфиг distribution
`ECTGZWAXOFSA8`, прочитанный из AWS 06.12.2026
(`get-distribution-config`, сессия жива, профиль `hack-temple`).
В файле — сам `DistributionConfig` (обёртка `ETag` из вывода чтения
снята, чтобы файл можно было подать напрямую в `create-distribution
--distribution-config file://cf-dist.json`).

```bash
aws cloudfront list-distributions --profile hack-temple
aws cloudfront create-origin-access-control --origin-access-control-config Name=lesson16-oac,SigningBehavior=always,SigningProtocol=sigv4,OriginAccessControlOriginType=s3 --profile hack-temple
aws cloudfront create-distribution --distribution-config file://lessons/16-cloudfront/cf-dist.json --profile hack-temple
```

Команда `create-distribution` — с путём к файлу в репо
(`lessons/16-cloudfront/cf-dist.json`, запуск из корня репо),
а не `/tmp/...`.

Повторный прогон 06.12.2026 ~11:32 PT (при редактуре): создание из `cf-dist.json` упало — дословно:
`An error occurred (DistributionAlreadyExists) when calling the
CreateDistribution operation: The caller reference that you are
using to create a distribution is associated with another
distribution. Already exists: ECTGZWAXOFSA8` (exit 254).
Причина: `CallerReference` файла (`lesson16-landing-20261206`)
уже привязан к живому distribution занятия `ECTGZWAXOFSA8`
(`dmi05oyu9ntuc.cloudfront.net`, `Deployed`). Ничего не создано
и не удалено, исходный distribution не тронут (проверено
`list-distributions` после попытки: только `ECTGZWAXOFSA8`,
`Deployed`). Это только первая из трёх причин, по которым файл
как есть не создаёт distribution: (2) в `DomainName` — бакет
исходного прогона
(`hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`),
а не бакет читателя; (3) в `OriginAccessControlId` — OAC
исходного прогона (`E3MR02ZHK08VIM`), а не OAC читателя (все
три замены — в разделе «ОБЯЗАТЕЛЬНЫЕ замены перед запуском»
ниже). Для повторного прогона в `cf-dist.json` нужен новый
уникальный `CallerReference` (например, с суффиксом даты/номера
попытки). Непроверенный риск при этом остался непроверенным:
пустая строка `"OriginAccessIdentity": ""` при заданном
`OriginAccessControlId` — запрос был отклонён по
`CallerReference` раньше, чем дошёл до проверки этого поля;
при исправлении `CallerReference` стоит также рассмотреть
удаление пустого `"OriginAccessIdentity": ""` (OAC — современный
путь, legacy OAI здесь пуст) и проверить прогоном заново.

Живой повторный прогон 06.12.2026 ~13:50–14:00 PT (после приёмочного теста): создание из `cf-dist.json`
с исправленными значениями — новый уникальный `CallerReference`
`lesson16-verify-20261206-r6`, тот же бакет занятия 2 в `DomainName`,
тот же OAC `E3MR02ZHK08VIM`; пустое `"OriginAccessIdentity": ""`
оставлено как есть (именно этот риск и проверялся). **Создание
УСПЕШНО**: distribution `E1JT786MVIY7IB`, домен
`dd0r18vfz7dxz.cloudfront.net`, статус `InProgress` → `Deployed`
за ~1 мин. Проверка: `curl` домена — HTTP 200, 0.334 с,
`x-cache: Miss from cloudfront`, тело побайтово = `index.html`
из S3 (sha256
`b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653`,
тот же, что у живого distribution занятия). **Риск пустого
`"OriginAccessIdentity": ""` при заданном `OriginAccessControlId`
СНЯТ: запрос принят, distribution создан и отвечает — пустое поле
созданию не мешает. Затем distribution сразу отключён
(`Enabled=false`, дождались `Deployed`) и удалён
(`delete-distribution`, exit 0); проверка `list-distributions`
после удаления: только живой `ECTGZWAXOFSA8`, `Deployed`;
`get-distribution` по `E1JT786MVIY7IB` → `NoSuchDistribution`.
Живой distribution занятия не тронут. Цена прогона — $0 (Always Free).

Проверки — `curl` CloudFront-домена (см. «Что сделано», п. 4) и
`get-bucket-policy` после дополнения политики. Полный протокол команд
и выводов — в [report-full.md](report-full.md).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файл `cf-dist.json` рядом с этим README — живой конфиг distribution
`ECTGZWAXOFSA8`, прочитанный из AWS 06.12.2026. Как есть он НЕ создаёт
distribution: в нём значения исходного прогона. Перед запуском
`create-distribution` замените все три значения на свои. Живой
повторный прогон с исправленными значениями ВЫПОЛНЕН 06.12.2026
(после приёмочного теста, см. запись о повторном прогоне выше): создание успешно,
пустое `"OriginAccessIdentity": ""` созданию не мешает.

- **Новый уникальный `CallerReference`.** Придумать самому: любая новая уникальная строка, например исходная `lesson16-landing-20261206` с суффиксом даты/номера попытки — команда AWS для этого не нужна, значение правится прямо в `cf-dist.json` (исходное значение уже привязано к живому distribution `ECTGZWAXOFSA8`, повтор с ним падает с `DistributionAlreadyExists` — см. запись о повторном прогоне выше).
- **Свой бакет в `DomainName`.** Создать свой бакет (занятие 02) и подставить его REST-эндпоинт `<свой-бакет>.s3.us-east-2.amazonaws.com` вместо `hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`, а имя старого бакета заменить и в поле `Comment` файла; команда создания — та же, что в занятии 02: `aws s3api create-bucket --bucket <свой-бакет> --region us-east-2 --create-bucket-configuration LocationConstraint=us-east-2 --profile <свой-профиль>`.
- **Свой OAC в `OriginAccessControlId`.** Создать свой OAC той же командой, что в «Ключевых командах» выше (`create-origin-access-control`, `Name=<своё-имя>,SigningBehavior=always,SigningProtocol=sigv4,OriginAccessControlOriginType=s3`), и подставить возвращённый `Id` вместо `E3MR02ZHK08VIM`.

Риск пустого `"OriginAccessIdentity": ""` при заданном
`OriginAccessControlId` — ПРОВЕРЕН живым прогоном 06.12.2026
(после приёмочного теста, см. выше): запрос с пустым полем принят, distribution
создан и отвечает. Удалять пустое поле не требуется.

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- Distribution `ECTGZWAXOFSA8` (`dmi05oyu9ntuc.cloudfront.net`) —
  статус `Deployed` (~3 мин после создания).
- Первый запрос: HTTP 200, `x-cache: Miss from cloudfront`, 0.284 с;
  второй запрос: HTTP 200, `x-cache: Hit from cloudfront`, 0.075 с.
- Тело обоих ответов — побайтово тот же `index.html`, что в S3: sha256
  `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653`
  (327 байт, версия от 2026-12-06T05:12:49Z).
- HTTP → HTTPS: 301 на `https://dmi05oyu9ntuc.cloudfront.net/`.
- S3-website URL занятия 2 после дополнения bucket policy — HTTP 200.
- Скорость (средние из 5 замеров): S3-website до занятия 0.219 с,
  после занятия 0.203 с, CloudFront с кэшем (Hit) 0.070 с —
  ускорение 2.9× (3.1× против базового замера до занятия).
- Бюджет: ActualSpend $0.0.

## Замеры скорости (curl с локальной машины, time_total)

| Источник | 5 замеров, с | Среднее, с |
|---|---|---|
| S3-website, до занятия | 0.256 / 0.207 / 0.203 / 0.219 / 0.212 | **0.219** |
| S3-website, после занятия | 0.184 / 0.196 / 0.213 / 0.205 / 0.215 | **0.203** |
| CloudFront, кэш (Hit) | 0.072 / 0.071 / 0.076 / 0.057 / 0.073 | **0.070** |

Ускорение на кэшированных ответах: 0.203 / 0.070 ≈ **2.9×**
(против базового замера до занятия — 3.1×). Первый запрос
(Miss, поход к origin + TLS) — 0.284 с, медленнее прямого S3.
Честная оговорка: замеры — из одной точки (локально, США,
тот же регион, что origin us-east-2); выигрыш от географии
для дальних зрителей не измерялся и будет больше.

## Сравнение с маршрутизатором aws-networking

Сервисного скилла `amazon-cloudfront` в каталоге нет
(28 скиллов; тот же пробел, что в занятиях 8–11, 13, 15).
Маршрутизатор `aws-networking` (111 строк, v2) CloudFront
только маршрутизирует — он сам пишет, что «не имплементирует».
Что совпало с его указаниями: OAC как защита origin;
условие `AWS:SourceArn` в bucket policy против
confused-deputy (он требует этот ключ именно для OAC);
TLS-терминация на edge (у нас redirect-to-https).
Чего в нём нет: ни одной конкретной команды CLI, ни
параметров distribution (PriceClass, TTL, Compress,
DefaultRootObject), ни порядка действий (OAC → distribution →
политика → ожидание Deployed → проверка x-cache).
Чего мы сознательно НЕ сделали из его требований:
WAF rate-based правила и Shield Advanced (он велит
маршрутизировать к `waf`/`shieldadvanced` как дефолт) —
для hello-world-лендинга это overkill и платные сервисы
(WAF — $5/мес за web ACL + $1/правило); зафиксировано
как долг, а не как пропуск. Security response headers
(`SecurityHeadersPolicy`) — тоже долг: managed-политика
не подключалась. Signed URL — не настраивался (механизм
описан в полном отчёте §6, ключи не создавались).
Подробно — в полном отчёте §4 и §6.

## Цена

- Траты занятия: $0.00 (ActualSpend $0.0, бюджет
  `zero-spend-alarm` $0.01/мес).
- Поправка к плану: план говорит «1 ТБ первый год»;
  актуальная страница цен AWS — Always Free: 1 ТБ исходящего
  трафика + 10 млн HTTP/HTTPS запросов + 2 млн вызовов
  CloudFront Functions каждый месяц, без срока окончания.
  Наши единицы запросов и килобайты — в пределах тира
  с запасом в миллионы раз.
- Pricing API: точную цену сверх тира через фильтры
  `usagetype` подобрать не удалось (два запроса вернули
  пустой PriceList; нефильтрованный запрос вернул цену
  CloudFront-to-Origin для Южной Африки $0.06/ГБ — не наш
  случай). Для занятия это не нужно: расход $0 по факту
  подтверждён бюджетом. Вне тира ориентир из публичных
  источников — $0.085/ГБ в США/Европе за первые 10 ТБ.

## Что осталось

- Distribution `ECTGZWAXOFSA8` (`dmi05oyu9ntuc.cloudfront.net`)
  и OAC `E3MR02ZHK08VIM` ОСТАВЛЕНЫ (живой hello-world, $0).
- Бакет занятия 2 не менялся, кроме добавленного statement
  в политике; S3-website URL продолжает отвечать 200.
- Долги: WAF rate-based правила и SecurityHeadersPolicy
  (по указаниям маршрутизатора — для боевого лендинга);
  signed URL / signed cookies — только для закрытого
  контента; custom domain + ACM-сертификат — при появлении
  своего домена; логи CloudFront — при появлении трафика.

## Идея продукта (в бэклог)

**«Быстрый лендинг для любого вашего проекта»** — S3 +
CloudFront как стандартный шаблон: лендинг проекта за
минуты, HTTPS из коробки, кэш ×3 быстрее origin,
цена $0 в пределах Always Free. Дальше — шаблон
деплой-скрипта (бакет + OAC + distribution + политика),
custom domain через ACM, SecurityHeadersPolicy и WAF
по умолчанию, инвалидация кэша при обновлении.

Полный отчёт исполнителя: `lessons/16-cloudfront/report-full.md`.
