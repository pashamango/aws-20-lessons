# Занятие 02 — S3: полный отчёт исполнителя

- **Дата:** 05.12.2026, ~21:12–21:16 PT (время UTC 2026-12-06T05:12Z)
- **Аккаунт:** ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** напрямую AWS CLI (модель Codex недоступна для ChatGPT-аккаунта,
  причина недоступности agy в записях не зафиксирована). Отклонение от плана зафиксировано честно.
- **Цена:** $0.00 (ActualSpend 0.0 USD, бюджет `zero-spend-alarm` $0.01)

## 1. Бакет

```
aws s3api create-bucket --bucket hack-temple-lesson2-s3-20261205 --region us-east-2 \
  --create-bucket-configuration LocationConstraint=us-east-2 --profile hack-temple
→ {"Location": "http://hack-temple-lesson2-s3-20261205.s3.amazonaws.com/",
   "BucketArn": "arn:aws:s3:::hack-temple-lesson2-s3-20261205"}

aws s3api get-bucket-location --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
→ {"LocationConstraint": "us-east-2"}
```

Имя с первой попытки свободное, суффикс не понадобился.

## 2. Версионирование

```
aws s3api put-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 \
  --versioning-configuration Status=Enabled --profile hack-temple
aws s3api get-bucket-versioning --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
→ {"Status": "Enabled"}
```

## 3. Лендинг, хостинг, публичная политика

index.html v1 (одна страница, без PII):

```html
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Hack Temple — Lesson 2 (S3)</title></head>
<body>
<h1>Hack Temple — AWS Lesson 2: S3</h1>
<p>Static landing page hosted on Amazon S3. Version 1.</p>
<p>Bucket: hack-temple-lesson2-s3-20261205, region us-east-2.</p>
</body>
</html>
```

```
aws s3api put-object --bucket hack-temple-lesson2-s3-20261205 --key index.html \
  --body lessons/02-s3/index-v1.html --content-type text/html --profile hack-temple
→ {"ETag": "\"01d1343da1c44250287b1f63eb69eaba\"", "ChecksumCRC64NVME": "8oYgjNZGq08=",
   "ChecksumType": "FULL_OBJECT", "ServerSideEncryption": "AES256",
   "VersionId": "PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3"}

aws s3api put-bucket-website --bucket hack-temple-lesson2-s3-20261205 \
  --website-configuration '{"IndexDocument":{"Suffix":"index.html"}}' --profile hack-temple

aws s3api put-public-access-block --bucket hack-temple-lesson2-s3-20261205 \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=false,RestrictPublicBuckets=false \
  --profile hack-temple
```

Bucket policy (только `GetObject`, минимум):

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
    }
  ]
}
```

Проверки чтением конфигурации:

```
aws s3api get-bucket-website → {"IndexDocument": {"Suffix": "index.html"}}
aws s3api get-bucket-policy  → та же политика дословно (см. выше)
```

Проверка доступности извне:

```
curl -s -o /tmp/lesson2-curl-body.html -w "HTTP %{http_code}, %{size_download} bytes" \
  "http://hack-temple-lesson2-s3-20261205.s3-website.us-east-2.amazonaws.com/"
→ HTTP 200, 303 bytes
→ тело: лендинг v1 (заголовок, "Version 1.", имя бакета)
```

## 4. Lifecycle: Glacier через 30 дней

```json
{
  "Rules": [
    {
      "ID": "to-glacier-after-30-days",
      "Status": "Enabled",
      "Filter": {},
      "Transitions": [{"Days": 30, "StorageClass": "GLACIER"}]
    }
  ]
}
```

```
aws s3api put-bucket-lifecycle-configuration --bucket hack-temple-lesson2-s3-20261205 \
  --lifecycle-configuration file://lessons/02-s3/lifecycle.json --profile hack-temple
aws s3api get-bucket-lifecycle-configuration --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
→ {"TransitionDefaultMinimumObjectSize": "all_storage_classes_128K",
   "Rules": [{"ID": "to-glacier-after-30-days", "Filter": {}, "Status": "Enabled",
   "Transitions": [{"Days": 30, "StorageClass": "GLACIER"}]}]}
```

## 5. Версионирование на деле

v2 — та же страница, текст «Version 2 — updated in lesson 2.»:

```
aws s3api put-object --bucket hack-temple-lesson2-s3-20261205 --key index.html \
  --body lessons/02-s3/index-v2.html --content-type text/html --profile hack-temple
→ {"ETag": "\"421cec20cf94f6b8b039ada506a7807f\"", "ChecksumCRC64NVME": "PJ0j6kR06hA=",
   "ChecksumType": "FULL_OBJECT", "ServerSideEncryption": "AES256",
   "VersionId": "rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R"}

aws s3api list-object-versions --bucket hack-temple-lesson2-s3-20261205 --prefix index.html \
  --profile hack-temple
→ index.html  rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R  True   2026-12-06T05:12:49+00:00
→ index.html  PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3  False  2026-12-06T05:12:31+00:00

curl -s "http://hack-temple-lesson2-s3-20261205.s3-website.us-east-2.amazonaws.com/" | grep -o "Version 2[^<]*"
→ Version 2 — updated in lesson 2.
```

Возврат к первой версии не выполнялся — достаточно показать две версии
(по заданию). Первая версия жива, возврат — одна команда
(`get-object --version-id PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3`).

Примечание к путям в §3–§5: в исходном прогоне файлы лежали во
временном каталоге (`/tmp/lesson2-index-v1.html`,
`/tmp/lesson2-index-v2.html`, `/tmp/lesson2-lifecycle.json`); команды
выше приведены к файлам в репо (`lessons/02-s3/index-v1.html`,
`index-v2.html`, `lifecycle.json`). Выводы команд — дословно из
исходного прогона.

## 6. Бюджет

```
aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm \
  --profile hack-temple --query "Budget.[BudgetLimit.Amount,CalculatedSpend.ActualSpend.Amount]"
→ 0.01  0.0
```

Лимит $0.01/мес, фактические траты **$0.0**.

## 7. Сохранение результата

Бакет `hack-temple-lesson2-s3-20261205` и лендинг НЕ удалены — hello-world
занятия, $0. Публичный доступ — только `GetObject` на этот бакет по политике
выше. Финальное состояние бакета (после добора занятия 1 — тестовый объект
`lesson1-tail-test.txt` удалён delete marker `anVzvx61jIGRK.qXxHT3w0mJTN2pN29n`,
его версия осталась в истории по семантике версионирования; живой контент —
только `index.html` v1+v2):

```
aws s3api list-object-versions --bucket hack-temple-lesson2-s3-20261205 --profile hack-temple
→ index.html  rfBS4m9qzPvpHKl6K.XiMGPdT4CnJA5R  True
→ index.html  PcfkAcFQ8AaxGgBvbSG_WeUYBqeYhLX3  False
→ lesson1-tail-test.txt  YSX6.uwKfuZsaWdwy1BlXCrCwbWINVpC  False
```

Сайт: http://hack-temple-lesson2-s3-20261205.s3-website.us-east-2.amazonaws.com/

## Итог по шагам — финальный

| Шаг | Статус |
|---|---|
| 1. Бакет | ✅ создан, us-east-2 |
| 2. Версионирование | ✅ Enabled, проверено чтением |
| 3. Лендинг + статический хостинг + политика GetObject | ✅ HTTP 200, 303 байта |
| 4. Lifecycle Glacier через 30 дней | ✅ Enabled, проверено чтением |
| 5. Две версии объекта | ✅ v1 + v2, сайт отдаёт v2 |
| 6. Бюджет | ✅ ActualSpend **$0.0** |
| 7. Бакет оставлен | ✅ hello-world, $0 |

Ничего не выдумано: все квитанции выше — дословный вывод команд.
