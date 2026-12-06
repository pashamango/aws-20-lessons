# Занятие 19. Amplify / App Runner: деплой приложений

Дата: 06.12.2026 (~07:00–07:10 PT). Аккаунт: 719388800987,
регион us-east-2, CLI-профиль `hack-temple`.
**Статус: завершено с отступлением** — Amplify задеплоен и жив (job 1 SUCCEED, URL отвечает 200), но App Runner не запускался (см. «Проверка hello-world»).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 02 (лендинг `index.html` из бакета занятия 2 —
  артефакт деплоя), 04 (бюджет) и 05 (CLI/профиль).
- Git-репо не нужен: деплой ручной, из zip. Git-деплой Amplify
  принимает только github.com и gitlab.com (другие git-хостинги не подключаются).

⚠️ **Имя бакета:** в команде ниже `hack-temple-lesson2-s3-20261205` — бакет исходного прогона; подставляйте имя своего бакета из занятия 02 (правило — в [INDEX.md](INDEX.md)).

## Что изучали

Деплой веб-приложений из репозитория, превью-стенды. От кода до живой
ссылки без ручной возни: приложение создаётся, ветка деплоится, URL
появляется сам.

## Что сделано

**Исполнитель — прямой CLI** (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md); бинарь codex в этом занятии не запускался).

**Выбор пути — классический Amplify Hosting, ручной деплой из zip.**
Скилл `aws-amplify` v3 ведёт в Gen 3 (`aws amplifygen3 create` +
`deploy` в папке проекта с определением фреймворка), но артефакт урока —
один статический `index.html` без фреймворка, без git-репо и без сборки,
а git-подключение Amplify принимает только github.com и gitlab.com
(другие git-хостинги не подключаются). Поэтому классика `aws amplify`:
`create-app` → `create-branch` → `create-deployment` → PUT zip по
presigned-URL → `start-deployment`. Это сознательное отступление от
дефолта скилла, зафиксировано в `report-full.md` (§4).

**Приложение `lesson19-amplify`** (appId `d1f1f9tftdbhda`,
defaultDomain `d1f1f9tftdbhda.amplifyapp.com`,
создано 2026-12-06T07:02:26.081-08:00). Ветка `main`, деплой job 1:
`SUCCEED` за ~1.7 с (07:02:40.540 → 07:02:42.202 -08:00).
В zip — только `index.html` v2 из бакета урока 2 (405 байт zip).

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
`<zipUploadUrl>` — presigned URL из вывода `create-deployment`
(значение не печатается); app id `d1f1f9tftdbhda` — из нашего
прогона, у читателя будет свой.

```bash
aws s3 cp s3://hack-temple-lesson2-s3-20261205/index.html /tmp/lesson19-index.html
aws amplify list-apps --region us-east-2
aws amplify create-app --name lesson19-amplify --region us-east-2
aws amplify create-branch --app-id d1f1f9tftdbhda --branch-name main --region us-east-2
# zip-архив для ручного деплоя: в записи зафиксирован только результат —
# /tmp/lesson19-site.zip (только index.html, 327 байт в архиве 405 байт,
# sha256 05f5867882d78a92ad1f84e0938be41c449e403962d71b707e5b62190ac4b62f);
# дословная строка команды zip в отчёте не зафиксирована
# [додумка модели: строка команды zip восстановлена по зафиксированному результату;
# дословный оригинал не сохранился]. Стандартный шаг — собрать zip
# с одним index.html внутри (команда выполняется из каталога
# с index.html):
zip /tmp/lesson19-site.zip index.html
aws amplify create-deployment --app-id d1f1f9tftdbhda --branch-name main --region us-east-2
# Извлечение zipUploadUrl: URL читается из вывода create-deployment
# выше — поле zipUploadUrl (и jobId 1), см. report-full.md §3.
# Дословной команды извлечения в report-full.md нет: в прогоне URL
# читался напрямую из вывода команды [додумка модели: команда извлечения восстановлена
# по смыслу; дословный оригинал не сохранился].
# Параметры подписи URL в выводе не печатаются.
curl -X PUT -H "Content-Type: application/zip" --data-binary @/tmp/lesson19-site.zip "<zipUploadUrl>"
aws amplify start-deployment --app-id d1f1f9tftdbhda --branch-name main --job-id 1 --region us-east-2
aws amplify get-job --app-id d1f1f9tftdbhda --branch-name main --job-id 1 --region us-east-2
```

**`<zipUploadUrl>` — куда загружается архив.** Это presigned URL из
вывода `create-deployment` (поле `zipUploadUrl`, jobId `1`): в нашем
прогоне — `https://aws-amplify-prod-us-east-2-artifacts.s3.us-east-2.amazonaws.com/d1f1f9tftdbhda/main/0000000001/DEPLOY/artifacts.zip?X-Amz-Security-Token=<presigned, не печатается>`
(параметры подписи в выводе не печатаются). Архив загружается на
этот URL командой `curl -X PUT` выше (ответ — HTTP 200); после
загрузки деплой стартует командой `start-deployment --job-id 1`.
URL одноразовый: он привязан к конкретному jobId и действует
ограниченное время — для нового деплоя нужен новый
`create-deployment` и новый URL.

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка hello-world

Живой URL: **https://main.d1f1f9tftdbhda.amplifyapp.com/**

```text
curl → HTTP 200, 327 bytes, 0.202 с (повторный запрос — 0.067 с)
sha256 живого тела: b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653
sha256 index.html из S3: b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653
diff — CONTENT IDENTICAL
```

Тот же лендинг, что в уроке 2 (v2) и в уроке 16 через CloudFront:
заголовок «Hack Temple — AWS Lesson 2: S3», «Version 2 — updated
in lesson 2.».

**App Runner не запускался** — шаг 2 плана не сработал: Amplify не
заблокирован. Заодно по факту: App Runner закрыт для новых клиентов
с 30.04.2026 (AWS docs, скилл `aws-containers`), бесплатного тира у
него нет ($0.064/vCPU-hour по Pricing API) — помета «$0 (Free Tier
Amplify/App Runner)» в плане на половине App Runner неверна.
Подробности и предложение заменить App Runner на ECS Express Mode —
в `report-full.md` (§6). Замена ECS Express Mode названа, но не
проведена — это отступление, а не выполненный шаг: в этом занятии
ECS не запускался.

## Цена

$0. Amplify Hosting Free Tier: 1000 build-минут, 5 ГБ хранения,
15 ГБ отдачи в месяц первые 12 месяцев. Наш расход: 0 build-минут
(ручной zip-деплой, сборки нет), 327 байт хранения, ~654 байта отдано
в двух проверках. Вне тира было бы: хранение $0.023/ГБ,
отдача $0.15/ГБ — тоже доли цента. Бюджет `zero-spend-alarm`
(лимит $0.01, us-east-1): ActualSpend **$0.0**.

Оговорка: с 15.07.2025 новые аккаунты получают до $200 кредитов
вместо классического тира; аккаунт курса — на Free plan до 02.05.2027
по плану программы. Расход ~0 в любом прочтении, $0 — честно.

Приложение **ОСТАВЛЕНО жить** (живой hello-world урока, $0):
`lesson19-amplify`, ветка `main`.

Живые hello-world уроков 2, 6–17 на месте: distribution
`ECTGZWAXOFSA8` (Deployed), user pool `us-east-2_uN9MTfh2C`
(`lesson17-users`), бакет урока 2, 7 функций Lambda уроков 6–10,
API `lesson7-api`, таблица `lesson8-leads`, очереди урока 9,
state machine `lesson10-pipeline`. Следов стека урока 18 нет
(`describe-stacks` → Stack does not exist, живых стеков нет).

## Сравнение со скиллом

Сервисный скилл **Amplify ЕСТЬ**: `aws-amplify` v3 (125 строк
SKILL.md + 98 reference-файлов) — и в локальном каталоге
(каталог скиллов агента, 29 записей), и в репо (`skills/`).
Совпало: проверка credentials через `app list` (Gen 3: «No apps
found»), «URL брать из вывода CLI» (домен — из `create-app`).
Разошлось: скилл ведёт в Gen 3, деплой сделан классическим
Amplify Hosting — причина выше (статика без фреймворка и без git);
классика в скилле — только reference `gen2-hosting.md`.
**App Runner: сервисного скилла НЕТ** ни в каталоге, ни в репо —
только упоминание в маршрутизаторе `aws-containers` (и там же
запись о sunset 30.04.2026). Подробное сравнение —
в `report-full.md` (§5).

## Идея продукта

**«Хостинг демо и витрин ваших продуктов»** — лендинг или демо
любого вашего проекта за минуты: zip или git-push → живая HTTPS-
ссылка, превью-ветки под каждую фичу, $0 в пределах тира.
Дальше — git-деплои из GitHub-зеркала, кастомный домен через ACM,
инвалидация кэша при обновлении, связка с CloudFront (урок 16)
для тяжёлых витрин, SSR через Amplify Compute для интерактивных
демо. В бэклог идей (см. `lessons/INDEX.md`).

## Заминки (честно)

1. JMESPath-фильтр с кавычками дважды упал на экранировании кавычек (`\x27` доходит буквально) — appId взят напрямую
   из вывода `create-app`, потерь нет (приложение уже было создано).
2. Первый запуск `aws amplifygen3` печатает notice о телеметрии
   (один раз); для урока использована классика, Gen 3 не трогали
   дальше проверки `app list`.
3. `aws pricing describe-services --format json` — неверный флаг
   (правильно `--output json`); цены взяты `get-products`
   напрямую.
