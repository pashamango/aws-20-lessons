# Занятие 15 — Почтальон: письмо, которое доходит, даже если его не ждут

**Уровень 15. Цена: $0.00 по бюджету ($0.00016 по прайсу). Время: 11 минут.
Награда: живой почтальон — SES отправляет, SNS доставляет.**

**Исполнитель — прямой CLI** (Codex недоступен: модель недоступна для
ChatGPT-аккаунта; agy — см. [дисклеймер плана](../../aws-study-plan-20-lessons.md)).

## Зачем

У сервиса должен быть голос. Транзакционные письма, алерты об
ошибках, уведомления о новых лидах — всё это один канал: сервис
пишет человеку, а не ждёт, пока человек зайдёт проверить.
В этом занятии мы ставим почту: SES отправляет письма, SNS
разносит уведомления по подписчикам.

Метафора простая: SES — это почтальон с сумкой, SNS — колокол
на площади. Почтальон несёт письмо одному адресату, колокол
звенит — и слышат все, кто подписался слушать.

## Загадка

Что стоит шестнадцать стотысячных цента, а доходит до человека
быстрее, чем ты успеваешь проверить почту? Ответ — в разделе
«Проверка»: ты увидишь его своими глазами, когда письмо
придёт, а уведомление — догонит его.

## Что на руках

- Свой AWS-аккаунт, регистрация завершена. Free Tier достаточно.
- AWS CLI v2 с настроенным профилем (в прогоне — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и
  команды в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00,
  до занятия 01.
- Свой email-адрес для верификации и доступ к его почте: ссылки
  подтверждения верификации SES и подписки SNS приходят письмом.
  В песочнице SES отправка — только с верифицированных адресов
  и только на верифицированные адреса.
- Пройдены занятия 04 (бюджет) и 05 (CLI/профиль). Предыдущих
  занятий по ресурсам не требуется.
- Запомни: `aws ses get-account` в этом CLI нет — это SESv1.
  Аккаунт читается командой `sesv2 get-account`.

## Шаги

**1.** Посмотри, в каком состоянии твой SES-аккаунт:

```bash
aws sesv2 get-account --profile hack-temple --region us-east-2
```

**2.** Запроси верификацию своего адреса. В командах ниже стоит
`owner@example.com` — замени его на свой адрес везде, где встретишь:

```bash
aws ses verify-email-identity --email-address owner@example.com --profile hack-temple --region us-east-2
aws ses get-identity-verification-attributes --identities owner@example.com --profile hack-temple --region us-east-2
```

Сначала статус будет `Pending`. Письмо верификации придёт от
`no-reply-aws@amazon.com` (в прогоне — id `1a24a680875c724f`,
08:11:01 UTC, тема «Amazon Web Services – Email Address
Verification Request…»). Подтверди по ссылке из письма —
ссылка живёт 24 часа. Проверка CLI после подтверждения:
`VerificationStatus: Success`, `list-identities` —
`["owner@example.com"]`.

**3.** Отправь тестовое письмо. JSON отправки — файл
`ses15-send.json` рядом с этим README (дословно из полного
отчёта §3, кроме ID аккаунта в тексте письма: там плейсхолдер
`<YOUR_ACCOUNT_ID>`). Перед отправкой открой `ses15-send.json`
и замени `owner@example.com` (2 места — в
`Destination.ToAddresses` и в `Source`) на свой верифицированный
SES-адрес:

```bash
aws ses send-email --cli-input-json file://lessons/15-ses-sns/ses15-send.json --profile hack-temple --region us-east-2
```

**4.** Создай SNS-топик и подпиши на него свой адрес:

```bash
aws sns create-topic --name lesson15-alerts --profile hack-temple --region us-east-2
aws sns subscribe --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --protocol email --notification-endpoint owner@example.com --profile hack-temple --region us-east-2
```

ID аккаунта в ARN топика (`719388800987`) — из исходного
прогона. Перед `subscribe` / `confirm-subscription` / `publish`
замени его на свой — чужой ARN дословно не копировать, команды
с ним упадут с ошибкой доступа.

**5.** Подтверди подписку. Письмо подтверждения придёт в почту
(в прогоне — id `1a24a6c8a15b68d0`). Токен из письма нигде не
показывается и не записывается — `$TOKEN` ниже это токен
подтверждения из письма:

```bash
aws sns confirm-subscription --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --token "$TOKEN" --profile hack-temple --region us-east-2
```

**6.** Опубликуй первое уведомление в топик:

```bash
aws sns publish --topic-arn arn:aws:sns:us-east-2:719388800987:lesson15-alerts --subject "Lesson 15 SNS hello-world" --message "Hello from Amazon SNS, lesson 15 (SES + SNS). Test notification from topic lesson15-alerts, Hack Temple account 719388800987, region us-east-2." --profile hack-temple --region us-east-2
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

- `sesv2 get-account` → `ProductionAccessEnabled: false`
  (песочница), `SendingEnabled: true`, квота `Max24HourSend: 200`,
  `MaxSendRate: 1.0`, `SentLast24Hours: 0` (до занятия),
  план `ESSENTIALS`.
- `get-identity-verification-attributes` → сначала `Pending`,
  после подтверждения по ссылке из письма → `Success`;
  `list-identities` → `["owner@example.com"]`.
- `send-email` → MessageId
  `010f01a24a6acb3e-4967ac8b-f0da-40b2-87b0-957ce8029fb0-000000`;
  `SentLast24Hours: 1.0`; статистика: `DeliveryAttempts: 2`,
  `Bounces: 0`, `Complaints: 0`, `Rejects: 0`. Письмо найдено
  в Gmail (id `1a24a6acc80759fa`), тело совпало с отправленным
  дословно. Gmail положил его в **спам** — новый отправитель
  из песочницы без репутации, без DKIM/SPF, которые можно
  настроить только на своём домене.
- `list-subscriptions-by-topic` → сначала `PendingConfirmation`;
  после `confirm-subscription` → SubscriptionArn
  `arn:aws:sns:us-east-2:719388800987:lesson15-alerts:24ea15e9-b93d-4e80-a243-9c3dd0e0c242`.
- `publish` → MessageId `41a6ab37-1457-5de3-ba8c-c8b808c326aa`;
  письмо доставлено в Gmail (id `1a24a6edb27c6635`), тело
  совпало дословно, с футером отписки SNS. В отличие от письма
  SES, уведомление SNS в спам не попало.
- Бюджет: ActualSpend **$0.0** (по прайсу $0.00016: одно письмо SES).

Ответ на загадку: шестнадцать стотысячных цента — это одно
письмо SES по плану Essentials. Почтальон не берёт почти
ничего, а письмо уже у адресата.

## Награда

Живой артефакт: верифицированная идентичность SES и топик SNS
`lesson15-alerts` с подтверждённой email-подпиской. SES
отправляет, SNS доставляет — ядро будущих сервисов уже живое:
письмо-дайджест (капстоун 20), алерты об ошибках из Lambda
и Step Functions (занятия 6, 10), уведомления о новых лидах
(занятия 8, 9). Дальше: выход из песочницы (production access)
для отправки на любые адреса, свой домен с DKIM/SPF — иначе
письма падают в спам, как тестовое.

## Приз за уникальную ошибку: «Поддельный ключ»

Первая попытка подтвердить верификацию SES провалилась так:
вывод Gmail скрыл настоящую часть `X-Amz-Credential` в ссылке
как `<redacted>`, и в ссылку было вставлено поддельное значение
ключа. Результат — страница `ses/verifyfail/`: «Amazon Simple
Email Service (SES) – Verification Failed». Подпись в ссылке
считается от точного значения credential, любая подмена даёт
verifyfail. Повтор — по настоящей ссылке, извлечённой скриптом
из сохранённого письма без показа значения, через файл-редирект:
страница `ses/verifysuccess/`, статус `Success` подтверждён CLI.
Сохрани отказ дословно. Это приз: доказательство, что ты трогал
настоящую систему, а подпись нельзя подделать даже случайно.

## Side comment

Наставник на полях: подтверждение SNS-подписки кликом в браузере
тоже не сработало — страница «Subscription confirm» открылась,
а подписка осталась `PendingConfirmation`. Подтвердилось только
через CLI `confirm-subscription` по токену из письма. Квитанция —
статус подписки в AWS, а не заголовок страницы. Заголовки страниц
врут, статусы — нет.

## Что дальше

Переходи к занятию 16. Почтальон нанят, колокол повешен —
теперь научи лендинг долетать до читателя быстрее, чем он
успеет моргнуть.
