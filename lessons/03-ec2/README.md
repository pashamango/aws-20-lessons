# Занятие 03 — EC2 и сети: виртуальный сервер

**Дата:** 05.12.2026 ~21:24–21:30 PT. **Аккаунт:** 719388800987,
регион us-east-2, CLI-профиль `hack-temple`. **Цена: $0.00.**

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена — подписка на EC2
  (до завершения регистрации EC2 отвечал `OptInRequired`, см. занятие 01).
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 01–02 (IAM-база, S3; регистрация аккаунта завершена
  в ходе занятия 02).

## Что изучали

Инстансы, VPC, подсети, Security Groups, t3.micro (Free Tier).

## Отклонение исполнителя (честно)

По плану исполнитель — agy, но исполнители недоступны: модель Codex
недоступна для ChatGPT-аккаунта, а про agy — см.
[дисклеймер плана](../aws-study-plan-20-lessons.md). Занятие выполнено напрямую AWS CLI — как занятия 1–2.

## Что сделано

1. **Security Group `lesson3-ec2-sg`** (`sg-051333e4654b26d83`): inbound —
   только TCP 80 из 0.0.0.0/0. Никакого SSH, никакого другого порта.
   Outbound — по умолчанию.
2. **Инстанс `i-09e96ae58fcc372e0`**: t3.micro, Amazon Linux 2023
   (`ami-081aabab07ca5f9f3`, последний AL2023 по SSM-параметру),
   без key pair. Nginx установлен через user-data при загрузке,
   страница hello-world «Hack Temple — Lesson 3 (EC2)».
   Состояние running + пройденные status checks (~3 мин).
   Публичный IP: **18.116.63.19** (мёртв после terminate — история).
3. **Проверка HTTP:** curl с двух машин — **HTTP 200**, 333 байта,
   текст страницы дословно совпал.
4. **Снэпшот:** AMI `ami-04d03f41090732af9`
   (`lesson3-ec2-snapshot-20261205`, `--no-reboot`), состояние available,
   снэпшот диска `snap-048f6ebdb6d7c642f`, 8 GiB.
5. **Полная очистка (ради $0):** инстанс terminated (дождались состояния),
   AMI дерегистрирован, снэпшот удалён, Security Group удалён.
   Проверка чистоты: своих AMI — 0, своих снэпшотов — 0,
   Security Groups — только default, инстансов — только запись
   terminated (AWS показывает terminated-записи ~1 ч — это норма).
6. **Траты: $0.00** (ActualSpend 0.0, бюджет `zero-spend-alarm`).

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия. ID
(`sg-…`, `i-…`, `ami-…`) — из нашего прогона; у читателя будут свои.
AMI `ami-081aabab07ca5f9f3` — последний AL2023 по SSM-параметру
`/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64`.
Скрипт user-data — файл `lesson3-userdata.sh` рядом с этим README:
дословно текст из report-full.md §2 (установка nginx, порт 80,
страница hello-world); в исходном прогоне файл был удалён после
занятия (`rm -f lesson3-userdata.sh`, report-full.md §5), в репо он
восстановлен по записи.

`$VPC` — ID default VPC аккаунта в регионе `us-east-2`: в исходном
прогоне использовался именно default VPC, но его literal ID в записи
не зафиксирован (report-full.md §1: «VPC (default): <default VPC
аккаунта>»). В отчёте нет и команды получения VPC — литеральная форма
ниже [додумка модели: стандартная команда получения значения; дословный оригинал
не сохранился]: это стандартный способ получить значение, а не зафиксированная
строка из прогона.
Выполняется первой, до `create-security-group`:

```bash
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query "Vpcs[0].VpcId" --output text --profile hack-temple --region us-east-2)
```

Первая команда занятия без `$VPC` не запускается — определите
переменную до `create-security-group`. Дальше в командах ниже стоят
literal ID прогона (`sg-…`, `i-…`, `ami-…`) и файл
`lesson3-userdata.sh` рядом; свои значения берутся механически
командами ниже (выполнять после соответствующего шага: `SG` — после
`create-security-group`, `IID` — после `run-instances`, `AMI` — после
`create-image`, `BASE_AMI` — до `run-instances`, вместо литерала
`ami-081aabab07ca5f9f3`):

```bash
SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=lesson3-ec2-sg --query 'SecurityGroups[0].GroupId' --output text --profile hack-temple --region us-east-2)
IID=$(aws ec2 describe-instances --filters "Name=tag:Name,Values=lesson3-ec2" --query 'Reservations[].Instances[].InstanceId' --output text --profile hack-temple --region us-east-2)
AMI=$(aws ec2 describe-images --owners self --filters Name=name,Values=lesson3-ec2-snapshot-20261205 --query 'Images[0].ImageId' --output text --profile hack-temple --region us-east-2)
BASE_AMI=$(aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 --query 'Parameter.Value' --output text --profile hack-temple --region us-east-2)
```

[додумка модели: команда восстановлена по смыслу, дословный оригинал не сохранился] — в отчёте зафиксированы только короткие формы проверок (`describe-security-groups --group-names lesson3-ec2-sg`, `describe-instances`, `describe-images`, SSM-путь AMI — report-full.md §1–§3); полные строки с `--query`/`--output` собраны из зафиксированных параметров (имя группы `lesson3-ec2-sg`, тег `lesson3-ec2`, имя AMI `lesson3-ec2-snapshot-20261205`, SSM-путь, профиль `hack-temple`, регион `us-east-2`). Подставьте значения вместо литералов `sg-051333e4654b26d83`, `i-09e96ae58fcc372e0`, `ami-081aabab07ca5f9f3` в командах ниже (или используйте `$SG`, `$IID`, `$BASE_AMI` на их месте); `AMI` — для проверки, что `create-image` вернул именно этот ID.

```bash
aws ec2 create-security-group --group-name lesson3-ec2-sg --description "Lesson 3 EC2: HTTP port 80 only" --vpc-id $VPC --profile hack-temple --region us-east-2
aws ec2 authorize-security-group-ingress --group-id sg-051333e4654b26d83 --protocol tcp --port 80 --cidr 0.0.0.0/0 --profile hack-temple --region us-east-2
aws ec2 run-instances --image-id ami-081aabab07ca5f9f3 --instance-type t3.micro --security-group-ids sg-051333e4654b26d83 --user-data file://./lesson3-userdata.sh --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=lesson3-ec2}]" --profile hack-temple --region us-east-2
aws ec2 wait instance-status-ok --instance-ids i-09e96ae58fcc372e0 --profile hack-temple --region us-east-2
aws ec2 create-image --instance-id i-09e96ae58fcc372e0 --name lesson3-ec2-snapshot-20261205 --description "Lesson 3 EC2 snapshot: nginx hello-world on AL2023" --no-reboot --profile hack-temple --region us-east-2
aws ec2 terminate-instances --instance-ids i-09e96ae58fcc372e0 --profile hack-temple --region us-east-2
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `describe-instances` → `running`, публичный IP; `wait
  instance-status-ok` → STATUS_OK (~170 с вместе с curl).
- `curl` с локальной машины и с VM → **HTTP 200**, 333 байта, текст страницы
  дословно совпал («Hack Temple — AWS Lesson 3: EC2»).
- `create-image` → AMI `ami-04d03f41090732af9`; `wait image-available`
  → IMAGE_OK (~96 с); снэпшот `snap-048f6ebdb6d7c642f`, 8 GiB.
- После очистки: своих AMI — 0, своих снэпшотов — 0, Security Groups —
  только default, инстансов — только запись terminated (AWS показывает
  terminated-записи ~1 ч — это норма).
- Бюджет: ActualSpend **$0.00** (лимит $0.01).

## Честные оговорки

- Снэпшот был создан, проверен (available) и удалён: хранение снэпшота
  8 GiB — платное (~$0.40/мес), оставлять его значило бы уйти с $0.
- SSH не было по дизайну: key pair не создавался, порт 22 закрыт —
  управление только через user-data и CLI. Для отладки «внутри» инстанса
  понадобились бы SSM Session Manager или key pair — это тема отдельного
  занятия, не этого.
- Публичный IP после terminate освобождён; 18.116.63.19 может достаться
  другому аккаунту — в записи это только история.

## Идея продукта (в бэклог)

**Личный бастион/VPN-узел и песочница для демо** — t3.micro Free Tier,
только нужные порты, снэпшот как точка отката.

Полный протокол команд и выводов — в [report-full.md](report-full.md).
