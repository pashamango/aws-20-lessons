# Занятие 04 — CloudWatch: пульт, который видит жар

**Уровень 4. Цена: $0.00. Время: ~16 минут (21:56–22:12 PT 05.12.2026).
Награда: две живые страховки — бюджет `zero-spend-alarm` и монитор
Cost Anomaly Detection — плюс JSON дашборда в репо.**

Дата: 05.12.2026 ~21:56–22:12 PT. Аккаунт: `719388800987`,
регион us-east-2, CLI-профиль `hack-temple`. Цена: $0.00.
Исполнитель — прямой AWS CLI (отклонение — см. ниже).
Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Зачем

Компьютер из занятия 03 жил шесть минут — и никто не видел,
как он дышал. CloudWatch — это пульт и стетоскоп в одном:
метрики показывают жар машины, дашборд собирает их на одном
экране, а алерт кричит, когда жар перешёл порог. А рядом —
вторая пара глаз: бюджет-сторож из занятия 00 и детектор
аномалий, который AWS включила сама.

Метафора простая: дашборд — это приборная панель, алерт —
это красная лампочка, а бюджет — это топливный бак с датчиком.
Машина может гореть, а может просто стоять — пульт различает
одно от другого по цифрам, а не по догадкам.

## Загадка

Как узнать, что машина горела, если её уже выключили?
Ответ — в разделе «Проверка»: метрики остаются после
инстанса, и таблица средних покажет жар по пятиминуткам.

## Что на руках

- Свой AWS-аккаунт (Free Tier), регистрация завершена — подписка на EC2
  (поднимается временный инстанс).
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до
  занятия 01; в этом занятии он только проверяется
  (см. [занятие 00](../00-budget-alarm/README.md)).
- Пройдены занятия 01–03 (IAM-база, S3, EC2: запуск инстанса
  с user-data и Security Group).

## Что изучали

Метрики, логи, алермы, дашборды, бюджеты. Плюс проверенный по факту
монитор Cost Anomaly Detection, который AWS сама включила на аккаунте.

## Отклонение исполнителя (честно)

По плану исполнитель — Codex, но исполнители Codex/agy недоступны:
у Codex модель недоступна для ChatGPT-аккаунта; про agy — см.
[дисклеймер плана](../../aws-study-plan-20-lessons.md). Занятие выполнено
напрямую AWS CLI — как занятия 1–3.

## Шаги

Дословно из [report-full.md](report-full.md) того же занятия, за одним
исключением — см. ниже. ID (`sg-…`, `i-…`) — из нашего прогона;
у читателя будут свои. JSON дашборда — в report-full.md §4;
user-data (nginx + CPU-нагрузка) — в report-full.md §2.

⚠️ **Мёртвый InstanceId — заменить на свой.** Инстанс нашего прогона
`i-0a68895aba04e02a5` terminated при очистке (шаг 8 ниже) — дашборд и
алерт по нему показывали бы пустые метрики. Читатель подставляет ID
своего живого инстанса (его возвращает `run-instances`) везде, где
ниже стоит плейсхолдер `YOUR_INSTANCE_ID`: в
[lesson4-dashboard.json](lesson4-dashboard.json) (там плейсхолдер
стоит вместо мёртвого ID исходного прогона; в report-full.md §4
сохранён исторический JSON с исходным ID), в `put-metric-alarm`
и в `get-metric-statistics`.

Файлы-артефакты: [lesson4-userdata.sh](lesson4-userdata.sh) — user-data дословно из report-full.md §2; [lesson4-dashboard.json](lesson4-dashboard.json) — JSON дашборда из report-full.md §4 с единственной заменой: мёртвый InstanceId исходного прогона заменён плейсхолдером `YOUR_INSTANCE_ID`.

**1. Временный инстанс `i-0a68895aba04e02a5`.** Инстанс занятия 3 уже
terminated, дашборд по нему показал бы пустые метрики. t3.micro,
Amazon Linux 2023 (`ami-081aabab07ca5f9f3`), Security Group
`lesson4-cw-sg` (`sg-04f1044c7c398f597`) — inbound только TCP 80,
никакого SSH. Nginx через user-data, страница «Hack Temple —
Lesson 4 (CloudWatch)». Running + status checks (~3 мин).
Публичный IP: **3.145.178.192** (мёртв после terminate — история).
Curl с первой попытки — **HTTP 200**. GroupId и InstanceId
захватываются в переменные `$SG` и `$IID` — они используются
в `run-instances` и в очистке (шаг 8).

```bash
SG=$(aws ec2 create-security-group --group-name lesson4-cw-sg --description "Lesson 4: HTTP 80 only" --query 'GroupId' --output text --profile hack-temple --region us-east-2)
IID=$(aws ec2 run-instances --image-id ami-081aabab07ca5f9f3 --instance-type t3.micro --security-group-ids $SG --user-data file://lessons/04-cloudwatch/lesson4-userdata.sh --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lesson4-cloudwatch}]' --query 'Instances[0].InstanceId' --output text --profile hack-temple --region us-east-2)
```

[додумка модели: строки `SG=$(...)` и `IID=$(...)` — реконструкция: в report-full.md §1 зафиксированы только команды `create-security-group` и `run-instances` без `--query`/`--output`; `--query 'GroupId'` и `--query 'Instances[0].InstanceId'` с `--output text` собраны по образцу занятия 03.]

**2. Нагрузка на CPU.** В user-data поставлен systemd-сервис
`lesson4-burn.service` — через 90 с после загрузки два процесса
Python жгут оба vCPU 600 секунд. Это не `stress` из пакета, а
чистый Python (multiprocessing) — без внешних зависимостей.
Отдельной команды нет: нагрузка ставится вместе с инстансом (шаг 1).

**3. Дашборд `lesson4-cloudwatch`.** Виджет CPUUtilization (Average,
период 300 с) по инстансу. Создан, проверен чтением
(`get-dashboard` вернул имя, `DashboardValidationMessages` пусто).

```bash
aws cloudwatch put-dashboard --dashboard-name lesson4-cloudwatch --dashboard-body file://lessons/04-cloudwatch/lesson4-dashboard.json --profile hack-temple
```

**4. Алерт `lesson4-cpu-high`.** CPUUtilization, Average, период 300 с,
1 оценочный период, порог 80%, GreaterThanThreshold. Без действий
(без SNS — только состояние). Начальное состояние
INSUFFICIENT_DATA → **ALARM** (первый опрос после прогона нагрузки,
22:11:34 PT).

```bash
aws cloudwatch put-metric-alarm --alarm-name lesson4-cpu-high --metric-name CPUUtilization --namespace AWS/EC2 --statistic Average --period 300 --evaluation-periods 1 --threshold 80 --comparison-operator GreaterThanThreshold --dimensions Name=InstanceId,Value=YOUR_INSTANCE_ID --alarm-description "Lesson 4: CPU > 80% for 5 min" --profile hack-temple
```

**5. Реальные данные метрик** (`get-metric-statistics`, период 300 с):
- 21:51 PT — Avg 16.98, Max 27.40 (загрузка, установка nginx);
- 21:56 PT — Avg 99.72, Max 100.0 (нагрузка);
- 22:01 PT — Avg 94.54, Max 100.0 (нагрузка);
- 22:06 PT — Avg 0.29, Max 0.29 (нагрузка кончилась, инстанс idle).

```bash
aws cloudwatch get-metric-statistics --namespace AWS/EC2 --metric-name CPUUtilization --dimensions Name=InstanceId,Value=YOUR_INSTANCE_ID --start-time 2026-12-06T05:31:34Z --end-time 2026-12-06T06:11:34Z --period 300 --statistics Average Maximum --profile hack-temple
```

**6. Бюджет `zero-spend-alarm` — проверен.** Лимит **$0.01**/мес,
тип COST, HealthStatus HEALTHY, ActualSpend **$0.0**; уведомления
ACTUAL 100% и FORECASTED 100%, состояние OK, InAlarmCount 0.

```bash
aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm --profile hack-temple --region us-east-1
```

**7. Cost Anomaly Detection — проверен по факту** (AWS сама включила
05.12 ~19:56 PT, письмо anomalydetection@costalerts.amazonaws.com):
- монитор `Default-Services-Monitor`, DIMENSIONAL/SERVICE,
  создан 2026-12-06T03:56:10Z,
  ARN `arn:aws:ce::719388800987:anomalymonitor/4449f76e-2a90-44df-bea1-6c0498bbf4f6`;
- подписка `Default-Services-Subscription`, DAILY, подписчик
  contact@example.com (EMAIL, CONFIRMED);
- пороги по факту: ANOMALY_TOTAL_IMPACT_ABSOLUTE >= **100.0**
  И ANOMALY_TOTAL_IMPACT_PERCENTAGE >= **40.0** — совпало с письмом.
Это вторая бесплатная страховка поверх бюджета $0.01.
Отдельной команды нет: монитор включён самой AWS — см. report-full.md.

**8. Полная очистка.** Инстанс terminated (дождались состояния),
Security Group удалён, алерт и дашборд удалены. Проверка чистоты:
инстансов — только записи terminated, SG — только default,
дашбордов — 0, алертов — 0.

```bash
aws ec2 terminate-instances --instance-ids $IID --profile hack-temple --region us-east-2
aws ec2 wait instance-terminated --instance-ids $IID --profile hack-temple --region us-east-2
aws ec2 delete-security-group --group-id $SG --profile hack-temple --region us-east-2
aws cloudwatch delete-alarms --alarm-names lesson4-cpu-high --profile hack-temple --region us-east-2
aws cloudwatch delete-dashboards --dashboard-names lesson4-cloudwatch --profile hack-temple --region us-east-2
```

**9. Траты: $0.00** (ActualSpend 0.0, бюджет `zero-spend-alarm`).

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `curl` временного инстанса с первой попытки → **HTTP 200**.
- `get-dashboard` → имя `lesson4-cloudwatch`,
  `DashboardValidationMessages` пусто.
- `describe-alarms` сразу после создания → INSUFFICIENT_DATA;
  первый опрос после прогона нагрузки (22:11:34 PT) → **ALARM**.
- `get-metric-statistics` (период 300 с): 21:51 PT — Avg 16.98,
  Max 27.40; 21:56 PT — Avg 99.72, Max 100.0; 22:01 PT — Avg 94.54,
  Max 100.0; 22:06 PT — Avg 0.29, Max 0.29.
- `describe-budget` → BudgetLimit 0.01 USD/мес, ActualSpend **0.0**,
  HealthStatus HEALTHY; уведомления ACTUAL и FORECASTED 100%,
  состояние OK, InAlarmCount 0.
- После очистки: дашбордов — 0, алертов — 0, Security Groups —
  только default, инстансов — только записи terminated.

Ответ на загадку: машина выключена, а её жар остался в метриках.
Пятиминутка 21:56 — Avg 99.72, Max 100.0; пятиминутка 22:06 —
Avg 0.29. Пульт не гадает: он показывает, когда горело,
когда остыло — и алерт подтверждает это состоянием ALARM.

## Награда

Живой артефакт: две страховки, которые остались жить, —
бюджет `zero-spend-alarm` (лимит $0.01, ActualSpend $0.0,
HEALTHY) и монитор Cost Anomaly Detection
(`Default-Services-Monitor`, пороги $100 и 40%).
Дашборд и алерт созданы, проверены и удалены: они ссылались
на временный инстанс, после terminate показывали бы пустые
метрики. Их след — JSON дашборда [lesson4-dashboard.json](lesson4-dashboard.json)
в репо и запись в этом занятии.

## Приз за уникальную ошибку: «Аларм, который сначала ничего не знает»

Сразу после создания алерт не говорит ни «да», ни «нет» —
он говорит `INSUFFICIENT_DATA`: данных ещё нет, судить не о чем.
И только первый опрос после 12-минутного ожидания (22:11:34 PT)
даёт **ALARM**. Попробуй сам: создай алерт и опроси его сразу —
получишь `INSUFFICIENT_DATA`, а не ошибку и не ложную тревогу.
Приз — за то, что ты увидел: честная система сначала признаётся
в незнании, а кричит только когда данные пришли.

## Честные оговорки

- Дашборд и алерт созданы, проверены и удалены: они ссылались на
  временный инстанс, после terminate показывали бы пустые метрики и
  висели бы в INSUFFICIENT_DATA. Живой артефакт занятия — эта запись
  и JSON дашборда в report-full.
- Алерт сработал на первом же опросе после 12-минутного ожидания —
  задержка метрик (5-минутные периоды при базовом мониторинге)
  учтена в сценарии заранее: период алерта 300 с, 1 оценочный период.
  Детализированный мониторинг (1 мин) не включали — он платный.
- Публичный IP после terminate освобождён; 3.145.178.192 может
  достаться другому аккаунту — в записи это только история.

## Идея продукта (в бэклог)

**Мониторинг-как-сервис для маленьких команд** — дашборд + алерты
под ключ: CPU/диск/память, бюджет $0.01 с уведомлением и Cost Anomaly
Detection как вторая страховка. Продаётся как «спокойствие за $0».

## Side comment

Наставник на полях: заметь, что нагрузка здесь — не случайность,
а инструмент. Два процесса Python жгут оба vCPU ровно 600 секунд —
не чтобы сломать машину, а чтобы у пульта было что показать.
Аларм без нагрузки — это лампочка, которую никто не проверял.
Проверенный алерт стоит дороже непроверенного спокойствия.

## Что дальше

Переходи к занятию 05. Пульт собран, сторож проверен,
страховки живы — теперь разберись, как всем этим
управлять не руками, а через CLI и Agent Toolkit.
