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
