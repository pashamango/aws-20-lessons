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
