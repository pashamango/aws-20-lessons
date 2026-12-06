# Занятие 04 — CloudWatch и Budgets: полный протокол

**Дата:** 05.12.2026 ~21:56–22:12 PT. **Аккаунт:** 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой AWS CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована). **Цена: $0.00.**

Прогон выполнялся одним скриптом `lesson4-run.sh` на локальной машине
(фон, pid 99467), лог — `lesson4-run.log`. Ниже — существенные
команды и их выводы.

## 0. Исходное состояние (проверено до занятия)

Инстанс занятия 3 (`i-09e96ae58fcc372e0`) — terminated. Дашборд по нему
показал бы пустые метрики, поэтому поднят новый временный инстанс.

Бюджет `zero-spend-alarm` (`describe-budget`):

```json
{
  "BudgetLimit": { "Amount": "0.01", "Unit": "USD" },
  "BudgetType": "COST",
  "TimeUnit": "MONTHLY",
  "CalculatedSpend": { "ActualSpend": { "Amount": "0.0", "Unit": "USD" } },
  "HealthStatus": { "Status": "HEALTHY" }
}
```

Уведомления (`describe-notifications-for-budget`):

```json
[
  { "NotificationType": "ACTUAL", "Threshold": 100.0, "NotificationState": "OK", "InAlarmCount": 0 },
  { "NotificationType": "FORECASTED", "Threshold": 100.0, "NotificationState": "OK", "InAlarmCount": 0 }
]
```

Cost Anomaly Detection (`ce get-anomaly-monitors`,
`ce get-anomaly-subscriptions`) — включён самой AWS 05.12 ~19:56 PT:

```json
{
  "MonitorArn": "arn:aws:ce::719388800987:anomalymonitor/4449f76e-2a90-44df-bea1-6c0498bbf4f6",
  "MonitorName": "Default-Services-Monitor",
  "CreationDate": "2026-12-06T03:56:10.612403563Z",
  "MonitorType": "DIMENSIONAL",
  "MonitorDimension": "SERVICE"
}
```

```json
{
  "SubscriptionName": "Default-Services-Subscription",
  "Frequency": "DAILY",
  "Subscribers": [{ "Address": "contact@example.com", "Type": "EMAIL", "Status": "CONFIRMED" }],
  "ThresholdExpression": { "And": [
    { "Dimensions": { "Key": "ANOMALY_TOTAL_IMPACT_ABSOLUTE", "Values": ["100.0"], "MatchOptions": ["GREATER_THAN_OR_EQUAL"] } },
    { "Dimensions": { "Key": "ANOMALY_TOTAL_IMPACT_PERCENTAGE", "Values": ["40.0"], "MatchOptions": ["GREATER_THAN_OR_EQUAL"] } }
  ]}
}
```

## 1. Security Group и инстанс

```bash
aws ec2 create-security-group --group-name lesson4-cw-sg \
  --description "Lesson 4: HTTP 80 only" --profile hack-temple
  -> SG=sg-04f1044c7c398f597

aws ec2 authorize-security-group-ingress --group-id sg-04f1044c7c398f597 \
  --protocol tcp --port 80 --cidr 0.0.0.0/0 --profile hack-temple
  -> Return: true, правило sgr-094e6cf4095ea3923 (tcp 80, 0.0.0.0/0)

aws ec2 run-instances --image-id ami-081aabab07ca5f9f3 --instance-type t3.micro \
  --security-group-ids sg-04f1044c7c398f597 \
  --user-data file://lessons/04-cloudwatch/lesson4-userdata.sh \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lesson4-cloudwatch}]' \
  --profile hack-temple
  -> INSTANCE=i-0a68895aba04e02a5

aws ec2 wait instance-running --instance-ids i-0a68895aba04e02a5
  -> PUBLIC_IP=3.145.178.192
aws ec2 wait instance-status-ok --instance-ids i-0a68895aba04e02a5
  -> STATUS_OK at 2026-12-06T05:59:28Z (~3 мин после запуска)
```

Key pair не создавался намеренно: SSH закрыт, управление — user-data + CLI.

## 2. User-data (`lesson4-userdata.sh`, локально)

```bash
#!/bin/bash
dnf install -y nginx
systemctl enable nginx
systemctl start nginx
cat > /usr/share/nginx/html/index.html <<'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Hack Temple — Lesson 4 (CloudWatch)</title></head>
<body>
<h1>Hack Temple — AWS Lesson 4: CloudWatch</h1>
<p>Hello from nginx on Amazon Linux 2023, t3.micro, us-east-2.</p>
<p>Temporary instance for the CloudWatch lesson; terminated after the lesson.</p>
</body>
</html>
HTMLEOF
cat > /tmp/burn.py <<'PYEOF'
import time, multiprocessing
def burn():
    end = time.time() + 600
    x = 0
    while time.time() < end:
        x += 1
        x = x % 1000000
if __name__ == "__main__":
    time.sleep(90)
    procs = [multiprocessing.Process(target=burn) for _ in range(2)]
    [p.start() for p in procs]
    [p.join() for p in procs]
PYEOF
cat > /etc/systemd/system/lesson4-burn.service <<'SVCEOF'
[Unit]
Description=Lesson 4 CPU burn
After=network.target
[Service]
Type=simple
ExecStart=/usr/bin/python3 /tmp/burn.py
[Install]
WantedBy=multi-user.target
SVCEOF
systemctl daemon-reload
systemctl enable --now lesson4-burn.service
```

Нагрузка — чистый Python (multiprocessing, 2 процесса на 2 vCPU,
600 с), без внешних пакетов: `stress` в репозиториях AL2023 не
гарантирован, а systemd-сервис переживает завершение user-data.

## 3. Проверка HTTP

```bash
curl http://3.145.178.192/   # первая попытка
  -> HTTP 200, страница «Hack Temple — Lesson 4 (CloudWatch)»
```

## 4. Дашборд

```bash
aws cloudwatch put-dashboard --dashboard-name lesson4-cloudwatch \
  --dashboard-body file://lessons/04-cloudwatch/lesson4-dashboard.json --profile hack-temple
  -> { "DashboardValidationMessages": [] }

aws cloudwatch get-dashboard --dashboard-name lesson4-cloudwatch \
  --query DashboardName --output text --profile hack-temple
  -> lesson4-cloudwatch
```

Примечание к путям: в исходном прогоне JSON дашборда лежал во
временном файле `/tmp/lesson4-dashboard.json`; команда выше приведена
к файлу в репо (`lessons/04-cloudwatch/lesson4-dashboard.json`,
содержимое — дословно JSON ниже). Путь user-data тоже приведён к
форме от корня репо (`file://lessons/04-cloudwatch/lesson4-userdata.sh`
вместо `file://./lesson4-userdata.sh` в исходном прогоне) — файл тот
же, `lesson4-userdata.sh` рядом с отчётом.

Примечание к InstanceId: инстанс `i-0a68895aba04e02a5` terminated
при очистке (§7) — ID в протоколе ниже исторический, из исходного
прогона. Читатель повторяет занятие со своим живым инстансом: в
файле `lesson4-dashboard.json` ID заменён плейсхолдером
`YOUR_INSTANCE_ID`; в README команда `put-metric-alarm` (§5) и
`get-metric-statistics` (§6) даны с тем же плейсхолдером. Здесь,
в протоколе, исходный ID сохранён как есть.

JSON дашборда:

```json
{
  "widgets": [
    {
      "type": "metric",
      "x": 0, "y": 0, "width": 24, "height": 6,
      "properties": {
        "metrics": [["AWS/EC2", "CPUUtilization", "InstanceId", "i-0a68895aba04e02a5"]],
        "period": 300,
        "stat": "Average",
        "region": "us-east-2",
        "title": "Lesson 4 - CPUUtilization"
      }
    }
  ]
}
```

## 5. Алерт

```bash
aws cloudwatch put-metric-alarm --alarm-name lesson4-cpu-high \
  --metric-name CPUUtilization --namespace AWS/EC2 --statistic Average \
  --period 300 --evaluation-periods 1 --threshold 80 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=InstanceId,Value=i-0a68895aba04e02a5 \
  --alarm-description "Lesson 4: CPU > 80% for 5 min" --profile hack-temple

describe-alarms (сразу после создания) -> INSUFFICIENT_DATA
describe-alarms (первый опрос после 12-минутного ожидания, 22:11:34 PT) -> ALARM
```

Примечание: InstanceId `i-0a68895aba04e02a5` — из исходного прогона,
инстанс terminated; читатель подставляет ID своего живого инстанса
(в README команда дана с плейсхолдером `YOUR_INSTANCE_ID`).

Действий у алерта нет (без SNS) — только состояние. Период 300 с
выбран сознательно: при базовом мониторинге метрики приходят раз в
5 минут; детализированный мониторинг (1 мин) — платный, не включали.

## 6. Реальные данные метрик

```bash
aws cloudwatch get-metric-statistics --namespace AWS/EC2 \
  --metric-name CPUUtilization --dimensions Name=InstanceId,Value=i-0a68895aba04e02a5 \
  --start-time 2026-12-06T05:31:34Z --end-time 2026-12-06T06:11:34Z \
  --period 300 --statistics Average Maximum --profile hack-temple
```

| Время (PT) | Avg | Max | Что было |
|---|---|---|---|
| 21:51 | 16.98 | 27.40 | загрузка, установка nginx |
| 21:56 | 99.72 | 100.0 | нагрузка (burn) |
| 22:01 | 94.54 | 100.0 | нагрузка (burn) |
| 22:06 | 0.29 | 0.29 | нагрузка кончилась, idle |

## 7. Очистка и проверка чистоты

```bash
aws ec2 terminate-instances --instance-ids i-0a68895aba04e02a5 --profile hack-temple
aws ec2 wait instance-terminated --instance-ids i-0a68895aba04e02a5
aws ec2 delete-security-group --group-id sg-04f1044c7c398f597  -> Return: true
aws cloudwatch delete-alarms --alarm-names lesson4-cpu-high
aws cloudwatch delete-dashboards --dashboard-names lesson4-cloudwatch

VERIFY CLEAN:
  describe-instances -> i-0a68895aba04e02a5 terminated, i-09e96ae58fcc372e0 terminated
  describe-security-groups -> default
  list-dashboards -> (пусто)
  describe-alarms -> (пусто)
  BUDGET_LIMIT: 0.01
  ACTUAL_SPEND: 0.0
  DONE at 2026-12-06T06:12:18Z
```

## 8. Итог

- Дашборд создан и проверен; алерт перешёл INSUFFICIENT_DATA → ALARM
  на реальных данных (CPU 94–99% две пятиминутки подряд).
- Бюджет $0.01 и Anomaly Detection ($100 и 40%) — две бесплатные
  страховки, обе проверены по факту.
- Аккаунт чист, траты $0.00.
