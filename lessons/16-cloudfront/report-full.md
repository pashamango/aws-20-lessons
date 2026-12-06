# Занятие 16 — CloudFront: полный отчёт исполнителя

- **Дата:** 06.12.2026, 06:39–06:43 PT (14:39–14:43 UTC; время Wolfram UTC)
- **Аккаунт:** Hack Temple, ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** напрямую AWS CLI с Wolfram (отклонение от плана зафиксировано честно)
- **Цена:** $0.00 (ActualSpend $0.0, бюджет `zero-spend-alarm` $0.01)

## 0. Отклонение от плана

План (`aws-study-plan-20-lessons.md`, раздел 16) назначает
исполнителем Codex. По решению Павла 05.12.2026 ~21:10 никакого
`codex exec` от нас — бинарь `codex` не запускался ни в каком
виде (как в занятиях 2–15). Все шаги выполнены напрямую AWS CLI
2.43.3, профиль `hack-temple`, с Wolfram через SSH-туннель.
Сессия AWS свежая (re-auth 06.12 ~06:37); identity проверена:
`arn:aws:iam::719388800987:root`.

## 1. Исходное состояние

До занятия distribution в аккаунте не было:

```
aws cloudfront list-distributions --profile hack-temple
→ DistributionList.Quantity: null (пусто)
```

Бакет занятия 2 `hack-temple-lesson2-s3-20261205`:

- website: `{"IndexDocument": {"Suffix": "index.html"}}`;
- политика — только `PublicReadGetObject` (`Allow`, `Principal: *`,
  `s3:GetObject` на `arn:aws:s3:::hack-temple-lesson2-s3-20261205/*`);
- PublicAccessBlock: `BlockPublicAcls=true, IgnorePublicAcls=true,
  BlockPublicPolicy=false, RestrictPublicBuckets=false`
  (публичная политика разрешена — так было в занятии 2);
- текущий `index.html`: 327 байт, ETag
  `"421cec20cf94f6b8b039ada506a7807f"`,
  LastModified `2026-12-06T05:12:49+00:00` — это версия v2
  занятия 2 (в README занятия 2 цитируется v1, 303 байта);
  sha256 тела `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653`
  (сверено `s3 cp` + `shasum -a 256` и повторным curl
  S3-website URL — тот же хэш).

Базовый замер S3-website URL с Wolfram (5× curl, time_total):

```
run1 http=200 t_total=0.256210s t_connect=0.135341s size=327
run2 http=200 t_total=0.207208s t_connect=0.090150s size=327
run3 http=200 t_total=0.202592s t_connect=0.088014s size=327
run4 http=200 t_total=0.219182s t_connect=0.091114s size=327
run5 http=200 t_total=0.211735s t_connect=0.087172s size=327
```

Среднее: (0.256210+0.207208+0.202592+0.219182+0.211735)/5
= 1.096927/5 = **0.219385 с ≈ 0.219 с**.

## 2. OAC (Origin Access Control)

Современный путь доступа CloudFront к S3; legacy OAI
(Origin Access Identity) не создавался и не использовался.

```
aws cloudfront create-origin-access-control \
  --origin-access-control-config \
  Name=lesson16-oac,SigningBehavior=always,SigningProtocol=sigv4,OriginAccessControlOriginType=s3 \
  --profile hack-temple
→ OriginAccessControl.Id: E3MR02ZHK08VIM
```

## 3. Distribution

Конфигурация (`/tmp/cf-dist.json` на Wolfram, CallerReference
`lesson16-landing-20261206`):

- Origin `lesson2-s3-origin`: REST-эндпоинт
  `hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com`
  (не website-эндпоинт: OAC работает только с REST-эндпоинтом;
  website-эндпоинт принимает только публичный доступ),
  `OriginAccessControlId: E3MR02ZHK08VIM`;
- `DefaultRootObject: index.html`;
- `ViewerProtocolPolicy: redirect-to-https` (HTTP → 301 на HTTPS);
- `AllowedMethods: GET, HEAD` (только чтение статики);
- `ForwardedValues: QueryString=false, Cookies Forward=none`
  (кэш не дробится по query/cookies);
- `MinTTL 0, DefaultTTL 86400, MaxTTL 31536000`;
- `Compress: true` (gzip/brotli на лету);
- `PriceClass: PriceClass_100` — только США, Канада, Европа:
  дешевле, чем `PriceClass_All`, для hello-world достаточно;
- `ViewerCertificate: CloudFrontDefaultCertificate=true`
  (дефолтный сертификат `*.cloudfront.net`, свой домен и ACM
  не нужны).

```
aws cloudfront create-distribution --distribution-config file:///tmp/cf-dist.json --profile hack-temple
→ {
    "Id": "ECTGZWAXOFSA8",
    "DomainName": "dmi05oyu9ntuc.cloudfront.net",
    "ARN": "arn:aws:cloudfront::719388800987:distribution/ECTGZWAXOFSA8",
    "Status": "InProgress"
  }
```

Ожидание Deployed — опросом `get-distribution` раз в 60 с,
без подделки готовности:

```
14:39:41 poll 1 status=InProgress
14:40:42 poll 2 status=InProgress
14:41:43 poll 3 status=InProgress
14:42:44 poll 4 status=Deployed
```

Итого ~3 мин 17 с от создания (LastModifiedTime
`2026-12-06T14:39:27.845000+00:00`) — быстрее оценки 10–15 мин
из плана. Финальная сверка конфига `get-distribution-config`:

```
DefaultRootObject: index.html, PriceClass: PriceClass_100, Enabled: true
Origins: lesson2-s3-origin → hack-temple-lesson2-s3-20261205.s3.us-east-2.amazonaws.com, OAC E3MR02ZHK08VIM
ViewerPolicy: redirect-to-https, Compress: true
```

## 4. Bucket policy: OAC + сохранение публичного доступа

Решение: публичный statement `PublicReadGetObject` СОХРАНЁН.
Причина: закрытие публичного доступа (BlockPublicPolicy /
удаление statement) убило бы S3-website URL — живой hello-world
занятия 2, который по заданию должен продолжать отвечать 200.
OAC добавлен вторым statement — доступ именно этого
distribution, с условием против confused-deputy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::hack-temple-lesson2-s3-20261205/*"
    },
    {
      "Sid": "AllowCloudFrontOAC",
      "Effect": "Allow",
      "Principal": { "Service": "cloudfront.amazonaws.com" },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::hack-temple-lesson2-s3-20261205/*",
      "Condition": { "StringEquals": { "AWS:SourceArn": "arn:aws:cloudfront::719388800987:distribution/ECTGZWAXOFSA8" } }
    }
  ]
}
```

Проверка после `put-bucket-policy` (`get-bucket-policy` —
политика дословно как выше) и сразу curl S3-website URL:

```
S3-website after policy: http=200
```

Лендинг занятия 2 не сломан. Честная оговорка: при сохранённом
публичном доступе OAC здесь — не единственная дверь к бакету,
а дополнительный, подписанный путь через CDN. Если понадобится
закрыть прямой доступ к S3 (только через CloudFront) — это
отдельный шаг: удалить `PublicReadGetObject` и проверить, что
S3-website URL перестанет отвечать, а CloudFront продолжит.
В этом занятии не делался сознательно, чтобы не ломать занятие 2.

## 5. Проверки CloudFront

Все curl — с Wolfram, 06.12.2026 ~14:42–14:43 UTC.

Первый запрос (холодный кэш):

```
https://dmi05oyu9ntuc.cloudfront.net/
http=200 t_total=0.283664s size=327
HTTP/2 200
x-cache: Miss from cloudfront
sha256: b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653
```

Второй запрос (тёплый кэш):

```
http=200 t_total=0.074683s size=327
HTTP/2 200
x-cache: Hit from cloudfront
sha256: b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653
```

Тело в обоих случаях побайтово совпадает с `index.html` из S3
(тот же sha256, 327 байт). HTTP → HTTPS:

```
http://dmi05oyu9ntuc.cloudfront.net/ → http=301 redirect=https://dmi05oyu9ntuc.cloudfront.net/
```

Замеры скорости, 5× каждый источник:

CloudFront (кэш):

```
run1 http=200 t_total=0.071904s t_connect=0.020873s
run2 http=200 t_total=0.071075s t_connect=0.025344s
run3 http=200 t_total=0.076466s t_connect=0.024297s
run4 http=200 t_total=0.056956s t_connect=0.018616s
run5 http=200 t_total=0.072924s t_connect=0.017432s
```

Среднее: 0.349325/5 = **0.069865 с ≈ 0.070 с**.

S3-website, повтор после занятия:

```
run1 http=200 t_total=0.184255s
run2 http=200 t_total=0.196423s
run3 http=200 t_total=0.213466s
run4 http=200 t_total=0.204762s
run5 http=200 t_total=0.215277s
```

Среднее: 1.014183/5 = **0.202837 с ≈ 0.203 с**.
Плюс повторная сверка тела: HTTP 200, 327 байт, sha256
`b2a9868a…` — тот же.

Итог: кэшированный CloudFront **0.070 с против 0.203 с**
прямого S3 — ускорение **2.9×** (против базового замера
до занятия 0.219 с — 3.1×). Первый запрос (Miss, 0.284 с)
медленнее прямого S3: поход к origin + установка TLS.
Оговорка: замеры из одной точки — Wolfram, США, тот же
регион, что origin (us-east-2). Измерен выигрыш кэша,
а не географии: для зрителя в Европе/Азии разница
с прямым S3 в us-east-2 была бы заметно больше.
Повторных замеров из других регионов не делалось.

## 6. Сравнение процедуры с маршрутизатором aws-networking

Каталог: сервисного скилла `amazon-cloudfront` нет.
28 скиллов в `skills/` репо — среди них только маршрутизатор
`aws-networking` (111 строк, v2) и упоминания CloudFront
вскользь: `aws-serverless` (CloudFront впереди Lambda Web
Functions), `aws-amplify` (URL документации среди прочих),
`launch-with-aws` (фронтенд — S3 + CloudFront + Lambda,
проверить CloudFront URL после деплоя CDK). Тот же пробел
каталога, что в занятиях 8–11, 13, 15. Шли напрямую CLI.

Что маршрутизатор даёт и что совпало:

- Таблица маршрутизации: `cloudfront` — «кэширование,
  TLS-терминация на edge, защита origin (OAC), custom domains,
  cache policies/behaviors, signed URLs, CloudFront Functions,
  viewer mTLS, VPC origins, multi-tenant distributions» —
  OAC и TLS-терминация применены по факту.
- Security Considerations: confused-deputy в cross-service
  политиках — включать `aws:SourceArn` / `aws:SourceAccount`
  в S3 bucket policies для CloudFront OAC. Применено:
  `AllowCloudFrontOAC` содержит `StringEquals` на
  `AWS:SourceArn` = ARN distribution.
- Логирование: CloudFront — Standard logs (S3) / real-time
  logs (Kinesis). Не включалось (нет трафика; долг).
- Пример 1 (интернет-сайт: CloudFront + WAF + Shield Advanced):
  маршрутизатор велит при маршрутизации к `cloudfront` также
  маршрутизировать к `shieldadvanced` (DDoS L3/L4) и к `waf`
  (L7-фильтрация), относиться к WAF rate-based правилам как
  к дефолтной мере, а целевому скиллу — адресовать security
  response headers через Response Headers Policy (managed
  `SecurityHeadersPolicy`); ACM-сертификат — часть реализации
  при custom domain.

Чего в маршрутизаторе нет (и почему его недостаточно):

- Ни одной команды CLI, ни одного параметра distribution:
  нет PriceClass, TTL, Compress, DefaultRootObject,
  ViewerProtocolPolicy, структуры Origins/DefaultCacheBehavior.
- Нет порядка действий: OAC → distribution → bucket policy →
  ожидание Deployed → проверка `x-cache`.
- Нет hello-world: сам скилл пишет, что явного hello-world
  нет, он — «маршрутизатор-триаж, он не имплементирует
  конфигурацию сервисов», а целевой скилл `cloudfront`
  в каталоге отсутствует — маршрут ведёт в никуда.
- Нет упоминания REST- vs website-эндпоинта S3 (OAC
  работает только с REST-эндпоинтом) и legacy OAI vs OAC.

Чего сознательно НЕ сделано из его требований:

- WAF web ACL + rate-based правила: для hello-world-лендинга
  overkill; WAF платный ($5/мес за web ACL + $1/правило
  сверх бесплатных — вне $0-цели занятия). Долг для боевого
  лендинга.
- Shield Advanced: платный сервис ($3000/мес) — заведомо
  вне scope; базовая DDoS-защита Shield Standard включена
  в CloudFront по умолчанию и отдельно не настраивалась.
- Security response headers (`SecurityHeadersPolicy`):
  managed-политика не подключалась — долг для боевого лендинга.
- Custom domain + ACM-сертификат: своего домена у лендинга
  нет; дефолтный `*.cloudfront.net` достаточен.

Signed URL (пункт плана «что: … signed URL»):

- Механизм изучен на уровне концепции: закрытый контент —
  distribution с `Restrict Viewer Access`, ключи CloudFront
  (key group + public key), подпись URL с expiry; работает
  поверх того же OAC-доступа к origin.
- Не настраивался: для публичного лендинга закрытый доступ
  не нужен, ключи не создавались, URL не подписывался.
  Зафиксировано как осознанное «не делали», а не пропуск.

## 7. Цена

- Бюджет `zero-spend-alarm` (регион us-east-1):
  `BudgetLimit $0.01`, `CalculatedSpend.ActualSpend $0.0`
  — проверено в конце занятия.
- Трафик занятия: ~20 HTTP-запросов, килобайты — в пределах
  бесплатных лимитов с запасом в миллионы раз.
- Поправка к плану: план говорит «1 ТБ исходящего трафика
  первый год в Free Tier». Актуальная страница цен AWS
  (проверено поиском 06.12.2026): CloudFront Free Tier —
  **Always Free**, каждый месяц, без срока окончания:
  1 ТБ data transfer out + 10 000 000 HTTP/HTTPS запросов
  + 2 000 000 вызовов CloudFront Functions. План устарел
  в этой детали — в лучшую сторону.
- Pricing API (endpoint только us-east-1): точную цену
  сверх тира подобрать не удалось — два запроса с фильтрами
  по `usagetype` (`USE1-DataTransfer-Out-Bytes`,
  `USE1-Requests-HTTP-Proxy`) вернули пустой PriceList
  (таких значений usagetype в каталоге нет); нефильтрованный
  запрос вернул цену CloudFront-to-Origin для Южной Африки
  $0.06/ГБ — не наш случай. Честно зафиксировано: для
  занятия не нужно (расход $0 подтверждён бюджетом).
  Ориентир вне тира из публичных источников — $0.085/ГБ
  в США/Европе за первые 10 ТБ, HTTPS-запросы $0.01/10 000.

## 8. Чистота аккаунта и что оставлено

- `list-distributions`: ровно одна — `ECTGZWAXOFSA8`.
- `s3 ls`: ровно один бакет — `hack-temple-lesson2-s3-20261205`
  (бакет занятия 2, не менялся, кроме добавленного statement
  в политике).
- Лишнего в аккаунте не появилось: новых бакетов, инстансов,
  функций, очередей занятие не создавало.
- ОСТАВЛЕНЫ: distribution `ECTGZWAXOFSA8`
  (`dmi05oyu9ntuc.cloudfront.net`, Deployed, Enabled),
  OAC `E3MR02ZHK08VIM`, дополненная bucket policy.
  Живой hello-world, цена $0.

## 9. Заминки и честные оговорки

- Pricing API: фильтры `usagetype` не подошли (см. §7) —
  цена сверх тира не сверена по API, только по публичным
  источникам; расход $0 подтверждён бюджетом по факту.
- Деплой занял ~3 мин вместо ожидаемых 10–15 — не проблема,
  зафиксировано по факту опросов.
- Замеры скорости — из одной точки (Wolfram, США); выигрыш
  от географии не измерялся.
- Публичный доступ к бакету сохранён сознательно (см. §4):
  OAC здесь — дополнительный путь, а не единственная дверь.
- WAF / Shield Advanced / SecurityHeadersPolicy / signed URL /
  логи — не делались; причины — в §6.
- `list-distributions` отдаёт `Quantity: null` при одной
  distribution (поле пусто, Ids при этом перечислены) —
  особенность вывода CLI, не ошибка.

## 10. Идея продукта (бэклог)

**«Быстрый лендинг для любого проекта флота»** — S3 +
CloudFront как стандартный шаблон: лендинг проекта за минуты,
HTTPS из коробки, кэш ~×3 быстрее origin, цена $0 в пределах
Always Free (1 ТБ + 10M запросов/мес). Дальше — шаблон
деплой-скрипта (бакет + OAC + distribution + политика),
custom domain через ACM, SecurityHeadersPolicy и WAF
по умолчанию, инвалидация кэша при обновлении контента.
