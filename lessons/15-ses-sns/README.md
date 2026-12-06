# Занятие 15. SES + SNS: почта и уведомления

Дата: 06.12.2026 00:10–00:21 PT (06.12.2026 08:10–08:21 UTC).
Аккаунт: 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`, верифицированный
адрес) — пример пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Свой email-адрес для верификации (верифицированный адрес из занятия — пример) и
  доступ к его почте: ссылки подтверждения верификации SES и подписки
  SNS приходят письмом; в песочнице SES отправка — только
  с верифицированных адресов и только на верифицированные адреса.
- Предыдущих занятий по ресурсам не требуется; пройдены занятия 04
  (бюджет) и 05 (CLI/профиль).

## Что изучали

Отправка писем (SES), топики и подписки (SNS), песочница SES.
Каждый сервис должен уметь писать пользователю: транзакционные
письма и алерты — базовый канал связи сервиса с людьми.

## Что сделано

1. **SES-аккаунт — песочница, по факту.** `sesv2 get-account`:
   `ProductionAccessEnabled: false`, `SendingEnabled: true`,
   квота `Max24HourSend: 200`, `MaxSendRate: 1.0`,
   `SentLast24Hours: 0` (до занятия), план `ESSENTIALS`.
   Заминка: `aws ses get-account` в этом CLI нет (это SESv1) —
   использован `sesv2 get-account`. Идентичностей до занятия
   не было (`list-identities` — пусто), топиков SNS — ноль.
2. **Верификация своего адреса — Success.** Команда
   `ses verify-email-identity` → статус `Pending`; письмо
   верификации пришло в Gmail (id `1a24a680875c724f`,
   08:11:01 UTC, от `no-reply-aws@amazon.com`).
   Подтверждение — кликом по ссылке в браузере (подробности и честная заминка — ниже и в полном
   отчёте §2). Проверка CLI: `VerificationStatus: Success`,
   `list-identities` — `["owner@example.com"]`.
3. **Тестовое письмо SES — отправлено и доставлено.**
   `send-email` (от своего верифицированного адреса — себе же, песочница
   разрешает только верифицированные адреса), тема
   «Lesson 15 SES hello-world», MessageId
   `010f01a24a6acb3e-4967ac8b-f0da-40b2-87b0-957ce8029fb0-000000`.
   Квота после отправки: `SentLast24Hours: 1.0`; статистика:
   `DeliveryAttempts: 2`, `Bounces: 0`, `Complaints: 0`,
   `Rejects: 0`. Письмо найдено в Gmail (id `1a24a6acc80759fa`),
   тело совпало с отправленным дословно. Важно: Gmail положил
   его в **спам** — новый отправитель из песочницы без репутации.
4. **SNS — топик + подтверждённая подписка + доставка.**
   Топик `lesson15-alerts`
   (`arn:aws:sns:us-east-2:719388800987:lesson15-alerts`),
   email-подписка на свой адрес — сначала
   `PendingConfirmation` (письмо id `1a24a6c8a15b68d0`).
   Клик по ссылке подтверждения в Chrome страницу
   «Subscription confirm» открыл, но подписка осталась
   `PendingConfirmation` — подтверждена через CLI
   `confirm-subscription` по токену из письма (см. §2):
   SubscriptionArn
   `arn:aws:sns:us-east-2:719388800987:lesson15-alerts:24ea15e9-b93d-4e80-a243-9c3dd0e0c242`.
   Публикация `publish` (тема «Lesson 15 SNS hello-world»),
   MessageId `41a6ab37-1457-5de3-ba8c-c8b808c326aa` —
   доставлена письмом в Gmail (id `1a24a6edb27c6635`),
   тело совпало дословно, с футером отписки SNS.
5. **Цена проверена по Pricing API** (endpoint только
   us-east-1, запросы — с `--region us-east-1`): SES по плану
   Essentials — $0.00016/письмо (`USE2-Essentials-Message`,
   тир 0–10M); SNS email-доставка — первые 1000/мес $0,
   дальше $2.00/100 000 ($0.00002); SNS publish — в пределах
   бесплатного тира 1 млн/мес. Математика занятия: 1 × $0.00016
   + 0 + 0 = **$0.00016 по прайсу**. Бюджет `zero-spend-alarm`
   ($0.01): ActualSpend **$0.0**.
6. **Скиллы: сервисных скиллов SES/SNS в каталоге нет.**
   Во втором каталоге скиллов — 28 записей, ни
   `amazon-ses`, ни `amazon-sns`; в каталоге скиллов агента — 10
   записей, их тоже нет. Есть только маршрутизатор
   `aws-messaging-and-streaming` (139 строк): таблица ведёт
   Email → SES (`amazon-ses` — которого нет) и описывает SNS
   как fan-out; процедур verify / send-email / subscribe /
   confirm / publish в скиллах нет. Работа шла напрямую CLI.
   Сравнение — в полном отчёте §4.

## Скилл

Сервисных скиллов `amazon-ses` / `amazon-sns` нет — как в
занятиях 8–11 и 13 (там скиллов не было вообще). Маршрутизатор
`aws-messaging-and-streaming` есть, но это только таблица
маршрутизации без процедур: email → SES, SNS — fan-out на
SQS/Lambda/HTTP, email/SMS-подписки — для операционных
алертов. Его правила про DLQ и confused-deputy к занятию
не применимы (email-подписка, DLQ нет). Пробел каталога
по SES/SNS зафиксирован как долг.

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.
Верифицированный адрес — пример; читатель подставляет свой.
То же — ID аккаунта в ARN топика
(`arn:aws:sns:us-east-2:719388800987:lesson15-alerts`): это наш ID;
перед `subscribe` / `confirm-subscription` / `publish` замените
его на свой — чужой ARN дословно не копировать, команды с ним
упадут с ошибкой доступа.
`$TOKEN` — токен подтверждения из письма (значение нигде
не показывается и не записывается). JSON для `send-email`
(поля `Source`/`Destination`/`Message`) — в report-full.md §3.

Файл-артефакт: [ses15-send.json](ses15-send.json) — JSON отправки тестового письма дословно из report-full.md §3, кроме ID аккаунта в тексте письма: там плейсхолдер `<YOUR_ACCOUNT_ID>` (при редактуре; в исходном прогоне — наш ID).

**Перед отправкой:** откройте `ses15-send.json` и замените `owner@example.com` (2 места — в `Destination.ToAddresses` и в `Source`) на свой верифицированный SES-адрес. Тот же адрес подставьте вместо `owner@example.com` в команды `verify-email-identity`, `get-identity-verification-attributes` и `subscribe` ниже.

```bash
aws sesv2 get-account --profile hack-temple --region us-east-2
aws ses verify-email-identity --email-address owner@example.com --profile hack-temple --region us-east-2
aws ses get-identity-verification-attributes --identities owner@example.com --profile hack-temple --region us-east-2
aws ses send-email --cli-input-json file://lessons/15-ses-sns/ses15-send.json --profile hack-temple --region us-east-2
aws sns create-topic --name lesson15-alerts --profile hack-temple --region us-east-2
aws sns subscribe --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --protocol email --notification-endpoint owner@example.com --profile hack-temple --region us-east-2
aws sns confirm-subscription --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --token "$TOKEN" --profile hack-temple --region us-east-2
aws sns publish --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --subject "Lesson 15 SNS hello-world" --message "Hello from Amazon SNS, lesson 15 (SES + SNS). Test notification from topic lesson15-alerts, Hack Temple account 719388800987, region us-east-2." --profile hack-temple --region us-east-2
```

Заминка CLI: `aws ses get-account` не существует (это SESv1) —
используется `sesv2 get-account`. Полный протокол команд и выводов —
в [report-full.md](report-full.md).

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `sesv2 get-account` → `ProductionAccessEnabled: false` (песочница),
  `SendingEnabled: true`, квота `Max24HourSend: 200`, `MaxSendRate: 1.0`,
  `SentLast24Hours: 0` (до занятия), план `ESSENTIALS`.
- `get-identity-verification-attributes` → сначала `Pending`, после
  подтверждения по ссылке из письма → `Success`; `list-identities` →
  `["owner@example.com"]`.
- `send-email` → MessageId
  `010f01a24a6acb3e-4967ac8b-f0da-40b2-87b0-957ce8029fb0-000000`;
  `SentLast24Hours: 1.0`; статистика: `DeliveryAttempts: 2`,
  `Bounces: 0`, `Complaints: 0`, `Rejects: 0`. Письмо найдено в Gmail,
  тело совпало с отправленным дословно. Оговорка: Gmail положил его
  в **спам** (новый отправитель из песочницы без репутации).
- `list-subscriptions-by-topic` → сначала `PendingConfirmation`; после
  `confirm-subscription` → SubscriptionArn
  `arn:aws:sns:us-east-2:719388800987:lesson15-alerts:24ea15e9-b93d-4e80-a243-9c3dd0e0c242`.
- `publish` → MessageId `41a6ab37-1457-5de3-ba8c-c8b808c326aa`;
  письмо доставлено в Gmail, тело совпало дословно, с футером отписки SNS.
- Бюджет: ActualSpend **$0.0** (по прайсу $0.00016: одно письмо SES).

## Цена

**$0.00 по бюджету** (ActualSpend $0.0, лимит $0.01).
По прайсу, без учёта бесплатных лимитов, занятие стоило бы
$0.00016 (одно письмо SES по Essentials; SNS publish и
email-доставка — внутри бесплатных лимитов).

## Что осталось

- ОСТАВЛЕНО: верифицированная идентичность SES;
  топик SNS `lesson15-alerts` с подтверждённой email-подпиской.
  Живые hello-world занятий 2, 6, 7, 8, 9, 10, 11, 12, 13, 14
  на месте и не тронуты (проверено списком ресурсов,
  см. полный отчёт §5).
- Идея продукта в бэклог: **«Транзакционные письма и алерты
  для сервисов курса»** — письмо-дайджест (капстоун 20),
  алерты об ошибках и событиях из Lambda/Step Functions
  (занятия 6, 10), уведомления о новых лидах (занятия 8, 9).
  Ядро уже живое: SES отправляет, SNS доставляет.
  Дальше: выход из песочницы (production access) для
  отправки на любые адреса, свой домен с DKIM/SPF —
  иначе письма падают в спам, как тестовое.
- Долги: тест SES попал в спам Gmail (репутация песочницы);
  подтверждение SNS-подписки кликом в браузере не сработало
  — подтвердилось только через CLI (см. §2); запрос
  production access для SES не подавался — это решение,
  не действие агента.

## Отклонения от плана

- Исполнитель — прямой CLI, а не Codex (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).
- Подтверждение SES-верификации: первая попытка клика
  провалилась из-за ошибки: в ссылку было вставлено
  поддельное значение ключа, потому что вывод Gmail скрыл
  настоящую часть `X-Amz-Credential` как `<redacted>`
  (страница `ses/verifyfail/`). Повтор — по настоящей ссылке,
  извлечённой скриптом из сохранённого письма без показа
  значения, через файл-редирект в браузере: страница
  `ses/verifysuccess/`, статус `Success` подтверждён CLI.
  Файлы-редиректы и токены удалены с обеих сторон сразу
  после использования.
- Подтверждение SNS-подписки кликом не сработало: страница
  «Subscription confirm» открылась, но статус остался
  `PendingConfirmation`; подтверждено CLI
  `confirm-subscription` по токену из письма. Зафиксировано
  честно, доставка не подделывалась: квитанция — статус
  подписки в AWS, а не заголовок страницы.
- Письмо SES доставлено в папку «Спам» Gmail, а не во
  «Входящие» — доставка подтверждена чтением полного тела,
  факт спама зафиксирован, а не скрыт.
