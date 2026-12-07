#!/bin/bash
# [додумка модели: файл восстановлен по report-full.md §2 — дословный текст user-data из отчёта (установка nginx, порт 80, страница hello-world); в исходном прогоне файл был удалён после занятия (rm -f lesson3-userdata.sh), оригинал как файл не сохранился]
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
