# Занятие 16 — Зеркала: поставь лендинг в каждый город мира

**Уровень 16. Цена: $0.00. Время: 4 минуты на создание, ~3 минуты на деплой.
Награда: живой CDN — лендинг раздаётся с кэша в 2.9 раза быстрее origin.**

**Исполнитель — прямой CLI** (Codex недоступен: модель недоступна для
ChatGPT-аккаунта; agy — см. [дисклеймер плана](../../aws-study-plan-20-lessons.md)).

## Зачем

Лендинг лежит в одном бакете в одном регионе. Читатель из другого
города идёт за ним через полмира — и ждёт. CloudFront ставит
зеркала по миру: первый запрос приносит файл с origin и кладёт
его в кэш на edge, второй — отдаёт из кэша рядом с читателем.
Плюс HTTPS из коробки и защита origin через OAC.

Метафора простая: origin — это типография, edge-локации — киоски
на каждом углу. Первый покупатель ждёт, пока газету привезут
из типографии. Второй берёт её из киоска за углом — она уже там.

## Загадка

Что становится быстрее, чем дольше ты его не трогаешь? Ответ —
в разделе «Проверка»: ты увидишь его своими глазами, когда
второй запрос вернётся быстрее первого.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и
  команды в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205`
  и лендинг `index.html` — origin для distribution), 04 (бюджет)
  и 05 (CLI/профиль).
- Сервисного скилла `amazon-cloudfront` в каталоге нет — только
  маршрутизатор `aws-networking`, который сам пишет, что
  «не имплементирует». Работа идёт напрямую CLI.

## Шаги

**1.** Создай Origin Access Control — современный путь доступа
CloudFront к S3 (legacy OAI не используется):

```bash
aws cloudfront create-origin-access-control --origin-access-control-config Name=lesson16-oac,SigningBehavior=always,SigningProtocol=sigv4,OriginAccessControlOriginType=s3 --profile hack-temple
```

В прогоне Id OAC — `E3MR02ZHK08VIM`.

**2.** Создай distribution из живого конфига `cf-dist.json` рядом
с этим README (конфиг distribution `ECTGZWAXOFSA8`, прочитанный
из AWS 06.12.2026; обёртка `ETag` из вывода чтения снята, чтобы
файл можно было подать напрямую в `create-distribution`):

```bash
aws cloudfront create-distribution --distribution-config file://lessons/16-cloudfront/cf-dist.json --profile hack-temple
```

Конфиг: origin — REST-эндпоинт бакета занятия 2
(`hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`),
`DefaultRootObject: index.html`, `ViewerProtocolPolicy:
redirect-to-https`, `PriceClass: PriceClass_100` (только
США/Канада/Европа — дешевле), `Compress: true`,
`DefaultTTL: 86400`.

**3.** Дополни bucket policy бакета: добавь statement
`AllowCloudFrontOAC` — `s3:GetObject` только для
`cloudfront.amazonaws.com` с условием `AWS:SourceArn` = ARN
distribution. Публичный statement `PublicReadGetObject`
СОХРАНЁН сознательно: закрытие публичного доступа убило бы
S3-website URL занятия 2, а цель занятия — добавить CDN,
а не переделывать занятие 2. Проверка после правки политики:
S3-website URL — HTTP 200.

**4.** Дождись `Deployed` опросом `get-distribution`. В прогоне:
`InProgress` → `Deployed` за ~3 мин 17 с (создан 14:39:27 UTC,
Deployed зафиксирован опросом 14:42:44 UTC — быстрее оценки
10–15 мин).

## ОБЯЗАТЕЛЬНЫЕ замены перед запуском

Файл `cf-dist.json` — живой конфиг distribution `ECTGZWAXOFSA8`.
Как есть он НЕ создаёт distribution: в нём значения исходного
прогона. Перед запуском `create-distribution` замени все три
значения на свои:

- **Новый уникальный `CallerReference`.** Любая новая уникальная
  строка, например исходная `lesson16-landing-20261206` с
  суффиксом даты/номера попытки — правится прямо в `cf-dist.json`.
  Исходное значение уже привязано к живому distribution
  `ECTGZWAXOFSA8`, повтор с ним падает с `DistributionAlreadyExists`.
- **Свой бакет в `DomainName`.** Подставь REST-эндпоинт своего
  бакета `<свой-бакет>.s3.us-east-2.amazonaws.com` вместо
  `hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`,
  а имя старого бакета замени и в поле `Comment` файла.
- **Свой OAC в `OriginAccessControlId`.** Создай свой OAC той же
  командой, что в «Шагах» выше, и подставь возвращённый `Id`
  вместо `E3MR02ZHK08VIM`.

Риск пустого `"OriginAccessIdentity": ""` при заданном
`OriginAccessControlId` — ПРОВЕРЕН живым прогоном 06.12.2026
(см. ниже): запрос с пустым полем принят, distribution создан
и отвечает. Удалять пустое поле не требуется.

## Проверка

- Distribution `ECTGZWAXOFSA8` (`dmi05oyu9ntuc.cloudfront.net`) —
  статус `Deployed` (~3 мин после создания).
- Первый запрос: HTTP 200, `x-cache: Miss from cloudfront`, 0.284 с;
  второй запрос: HTTP 200, `x-cache: Hit from cloudfront`, 0.075 с.
- Тело обоих ответов — побайтово тот же `index.html`, что в S3:
  sha256 `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653`
  (327 байт, версия от 2026-12-06T05:12:49Z).
- HTTP → HTTPS: 301 на `https://dmi05oyu9ntuc.cloudfront.net/`.
- S3-website URL занятия 2 после дополнения bucket policy — HTTP 200.
- Скорость (средние из 5 замеров): S3-website до занятия 0.219 с,
  после занятия 0.203 с, CloudFront с кэшем (Hit) 0.070 с —
  ускорение 2.9× (3.1× против базового замера до занятия).
- Бюджет: ActualSpend $0.0.

Ответ на загадку: кэш. Чем дольше файл лежит в зеркале нетронутым,
тем вернее второй читатель получит его из киоска за углом, а не
из типографии через полмира.

## Награда

Живой артефакт: distribution `ECTGZWAXOFSA8`
(`dmi05oyu9ntuc.cloudfront.net`, Deployed) и OAC `E3MR02ZHK08VIM`
ОСТАВЛЕНЫ жить — живой hello-world за $0. Трафик занятия —
единицы запросов и килобайты: в пределах Always Free (1 ТБ/мес +
10 млн запросов/мес + 2 млн вызовов CloudFront Functions,
без срока окончания). Идея продукта в бэклог: «Быстрый лендинг
для любого вашего проекта» — S3 + CloudFront как стандартный
шаблон: лендинг за минуты, HTTPS из коробки, кэш ×3 быстрее
origin, цена $0 в пределах Always Free.

## Приз за уникальную ошибку: «CallerReference уже занят»

Повторный прогон 06.12.2026 ~11:32 PT: создание из `cf-dist.json`
упало — дословно:
`An error occurred (DistributionAlreadyExists) when calling the
CreateDistribution operation: The caller reference that you are
using to create a distribution is associated with another
distribution. Already exists: ECTGZWAXOFSA8` (exit 254).
Причина: `CallerReference` файла (`lesson16-landing-20261206`)
уже привязан к живому distribution занятия. Ничего не создано
и не удалено, исходный distribution не тронут (проверено
`list-distributions` после попытки: только `ECTGZWAXOFSA8`,
`Deployed`). Сохрани отказ дословно. Это приз: CloudFront помнит
каждое имя, которое ты ему давал, и не даёт назвать два зеркала
одним именем.

Живой повтор 06.12.2026 ~13:50–14:00 PT: создание из `cf-dist.json`
с исправленными значениями — новый уникальный `CallerReference`
`lesson16-verify-20261206-r6`, тот же бакет занятия 2 в `DomainName`,
тот же OAC `E3MR02ZHK08VIM`; пустое `"OriginAccessIdentity": ""`
оставлено как есть (именно этот риск и проверялся). Создание
УСПЕШНО: distribution `E1JT786MVIY7IB`, домен
`dd0r18vfz7dxz.cloudfront.net`, статус `InProgress` → `Deployed`
за ~1 мин. Проверка: `curl` домена — HTTP 200, 0.334 с,
`x-cache: Miss from cloudfront`, тело побайтово = `index.html`
из S3 (тот же sha256). Риск пустого `"OriginAccessIdentity": ""`
СНЯТ: запрос принят, distribution создан и отвечает. Затем
distribution сразу отключён (`Enabled=false`, дождались `Deployed`)
и удалён (`delete-distribution`, exit 0); проверка
`list-distributions` после удаления: только живой `ECTGZWAXOFSA8`,
`Deployed`; `get-distribution` по `E1JT786MVIY7IB` →
`NoSuchDistribution`. Живой distribution занятия не тронут.
Цена прогона — $0 (Always Free).

## Что ты сознательно НЕ делаешь

Маршрутизатор `aws-networking` велит при маршрутизации к CloudFront
также маршрутизировать к WAF и Shield Advanced и ставить security
response headers. Ты этого не делаешь — и вот почему, честно:

- WAF rate-based правила — для hello-world-лендинга overkill и
  платный сервис (WAF — $5/мес за web ACL + $1/правило); долг для
  боевого лендинга.
- Shield Advanced — платный сервис ($3000/мес), заведомо вне scope;
  базовая DDoS-защита Shield Standard включена в CloudFront
  по умолчанию и отдельно не настраивалась.
- Security response headers (`SecurityHeadersPolicy`) — managed-политика
  не подключалась; долг для боевого лендинга.
- Signed URL / signed cookies — не настраивались: для публичного
  лендинга закрытый доступ не нужен, ключи не создавались,
  URL не подписывался. Механизм — закрытый контент через
  distribution с `Restrict Viewer Access`, ключи CloudFront
  (key group + public key), подпись URL с expiry — поверх того же
  OAC-доступа к origin.
- Логи CloudFront — не включались: нет трафика; долг при появлении
  трафика.
- Custom domain + ACM-сертификат — при появлении своего домена;
  пока хватает дефолтного `*.cloudfront.net`.

## Side comment

Наставник на полях: первый запрос (Miss, 0.284 с) медленнее
прямого S3 — поход к origin плюс установка TLS. Не пугайся:
зеркало платит за первый визит один раз, а потом отдаёт
из киоска. И честная оговорка: замеры — из одной точки
(локально, США, тот же регион, что origin us-east-2); выигрыш
от географии для дальних зрителей не измерялся и будет больше.

## Что дальше

Переходи к занятию 17. Зеркала расставлены — теперь поставь
швейцара, который узнает каждого читателя в лицо.
