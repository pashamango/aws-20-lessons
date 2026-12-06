# Занятие 03 — EC2: полный протокол

**Дата:** 05.12.2026 ~21:24–21:30 PT. **Аккаунт:** Hack Temple, 719388800987,
регион us-east-2, CLI-профиль `hack-temple` (Wolfram, SSO-сессия).
**Исполнитель:** прямой AWS CLI (отклонение — см. README.md).
Все команды выполнялись с Wolfram через SSH; проверки HTTP — и с Wolfram,
и с VM.

## 0. Исходное состояние (до занятия)

```
AMI (SSM /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64):
  ami-081aabab07ca5f9f3
INSTANCES: (пусто)
SGs: sg-074b09f2b0e9e7139  default
AMIs (self): (пусто)
SNAPS (self): (пусто)
SPEND (zero-spend-alarm ActualSpend): 0.0
```

## 1. Security Group

```
VPC (default): <default VPC аккаунта>
aws ec2 create-security-group --group-name lesson3-ec2-sg \
  --description "Lesson 3 EC2: HTTP port 80 only" --vpc-id $VPC
  -> sg-051333e4654b26d83

aws ec2 authorize-security-group-ingress --group-id sg-051333e4654b26d83 \
  --protocol tcp --port 80 --cidr 0.0.0.0/0
  -> INGRESS_OK

describe-security-groups --group-names lesson3-ec2-sg:
  Ingress: tcp  80  80  0.0.0.0/0
  Egress:  -1 (all)  0.0.0.0/0   (по умолчанию)
```

## 2. Запуск инстанса

user-data (`~/lesson3-userdata.sh` на Wolfram, удалён после занятия):

```bash
#!/bin/bash
dnf install -y nginx
systemctl enable nginx
cat > /usr/share/nginx/html/index.html <<'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Hack Temple — Lesson 3 (EC2)</title></head>
<body>
<h1>Hack Temple — AWS Lesson 3: EC2</h1>
<p>Hello from nginx on Amazon Linux 2023, t3.micro, us-east-2.</p>
<p>Instance launched by lesson 3 (direct CLI), security group: HTTP port 80 only.</p>
</body>
</html>
HTMLEOF
systemctl start nginx
```

```
aws ec2 run-instances --image-id ami-081aabab07ca5f9f3 --instance-type t3.micro \
  --security-group-ids sg-051333e4654b26d83 \
  --user-data file:///Users/pavelcherkashin/lesson3-userdata.sh \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=lesson3-ec2}]"
  -> INSTANCE=i-09e96ae58fcc372e0

describe-instances:
  running  18.116.63.19  ami-081aabab07ca5f9f3  t3.micro
```

Key pair не создавался намеренно: SSH закрыт, управление — user-data + CLI.

## 3. Status checks и HTTP

```
aws ec2 wait instance-status-ok --instance-ids i-09e96ae58fcc372e0
  -> STATUS_OK (ожидание заняло ~170 с вместе с curl)

curl с Wolfram: HTTP 200
curl с VM:      HTTP 200, 333 bytes
Тело дословно:
  <!DOCTYPE html>
  <html lang="en">
  <head><meta charset="utf-8"><title>Hack Temple — Lesson 3 (EC2)</title></head>
  <body>
  <h1>Hack Temple — AWS Lesson 3: EC2</h1>
  <p>Hello from nginx on Amazon Linux 2023, t3.micro, us-east-2.</p>
  <p>Instance launched by lesson 3 (direct CLI), security group: HTTP port 80 only.</p>
  </body>
  </html>
```

## 4. Снэпшот (AMI)

```
aws ec2 create-image --instance-id i-09e96ae58fcc372e0 \
  --name lesson3-ec2-snapshot-20261205 \
  --description "Lesson 3 EC2 snapshot: nginx hello-world on AL2023" --no-reboot
  -> AMI=ami-04d03f41090732af9

aws ec2 wait image-available --image-ids ami-04d03f41090732af9
  -> IMAGE_OK (~96 с)
describe-images: available  snap-048f6ebdb6d7c642f  8 GiB
```

## 5. Очистка

```
aws ec2 terminate-instances --instance-ids i-09e96ae58fcc372e0
  -> shutting-down
aws ec2 wait instance-terminated  -> TERMINATED_OK
aws ec2 deregister-image --image-id ami-04d03f41090732af9  -> AMI_DEREGISTERED
aws ec2 delete-snapshot --snapshot-id snap-048f6ebdb6d7c642f  -> SNAP_DELETED
aws ec2 delete-security-group --group-id sg-051333e4654b26d83  -> SG_DELETED
rm -f ~/lesson3-userdata.sh /tmp/lesson3-page.html  (на Wolfram)
```

Проверка чистоты:

```
instances: i-09e96ae58fcc372e0  terminated   (запись остаётся ~1 ч — норма AWS)
amis:  (пусто)
snaps: (пусто)
sgs:   sg-074b09f2b0e9e7139  default
spend: 0.0
```

## 6. Траты

ActualSpend бюджета `zero-spend-alarm`: **$0.00** (лимит $0.01/мес).
Инстанс жил ~7 минут в пределах Free Tier (750 ч/мес t3.micro);
снэпшот 8 GiB удалён до начисления платы за хранение.

## Что не делали (сознательно)

- SSH-доступ (key pair, порт 22) — закрыто по условиям занятия.
- Elastic IP — не нужен для hello-world.
- Снэпшот не оставляли: его хранение платное, $0 важнее артефакта.
  Восстановить инстанс можно повторением user-data — скрипт приведён выше.
