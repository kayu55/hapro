````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup.sh && chmod +x setup.sh && ./setup.sh
````
### install haproxy mulipath
```
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup2.sh && chmod +x setup2.sh && ./setup2.sh
````
## fix bug sni vray gak konek
````
cat > /usr/bin/fix-sni << 'EOF'
#!/bin/bash
echo "=== FIX BUG SNI / SSL - MUNG HAPROXY TOK, XRAY GAK DIGANGGU ==="
# 1. Sync sertifikat paling anyar soko XRAY neng HAPROXY
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem
chmod 640 /etc/haproxy/xray.pem
echo "[1] Cert wes di-sync: $(openssl x509 -in /etc/xray/xray.crt -noout -enddate)"

# 2. Cek config, nek salah ojo diterusno
if ! haproxy -c -f /etc/haproxy/haproxy.cfg; then
  echo "[GAGAL] Config HAPROXY salah, batal reload!"
  exit 1
fi

# 3. RELOAD TOK, DUDU RESTART - Koneksi user gak pedot
systemctl reload haproxy
sleep 1
echo "[2] HAPROXY: $(systemctl is-active haproxy) - wes di-reload"

# 4. Cek XRAY gak keganggu
echo "[3] XRAY: $(systemctl is-active xray) - tetep urip, gak di-restart"

# 5. Tes SNI
echo "[4] Tes Bug SNI..."
curl -sk -o /dev/null -w "  Bug SNI (443) : %{http_code} (400 = BENER, wes kebuka)\n" -m 3 --resolve bug.com:443:127.0.0.1 https://bug.com/vless 2>/dev/null || curl -s -o /dev/null -w "  Port 80 : %{http_code} (400 = BENER)\n" -m 3 http://127.0.0.1:80/vless
curl -s -o /dev/null -w "  XRAY-MAIN 8443 : %{http_code}\n" -m 3 https://127.0.0.1:8443/ 2>/dev/null || echo "  XRAY-MAIN: cek manual"
echo "=== BERES, SNI WES WARAS, USER LAIN GAK KEPEDOT ==="
EOF
chmod +x /usr/bin/fix-sni

# Benerke ssl_renew.sh mu ben gak restart XRAY maneh
cat > /usr/local/bin/ssl_renew.sh << 'RENEW_EOF'
#!/bin/bash
"/root/.acme.sh"/acme.sh --cron --home "/root/.acme.sh" &> /root/renew_ssl.log
chown www-data:www-data /etc/xray/xray.crt /etc/xray/xray.key
chmod 640 /etc/xray/xray.key; chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem
chmod 640 /etc/haproxy/xray.pem
systemctl reload haproxy
# XRAY OJO DI-RESTART, mergo XRAY woco cert anyar otomatis nek ono koneksi anyar
RENEW_EOF
chmod +x /usr/local/bin/ssl_renew.sh
echo "WES DADI, gari ketik fix-sni"
````
## fix auto 2mnit
````

cat > /usr/bin/cek-sni << 'EOF'
#!/bin/bash
# Cek 2x ben gak salah tembak mergo lag sedetik
CODE1=$(curl -s -o /dev/null -w "%{http_code}" -m 3 http://127.0.0.1:80/vless 2>/dev/null)
sleep 2
CODE2=$(curl -s -o /dev/null -w "%{http_code}" -m 3 http://127.0.0.1:80/vless 2>/dev/null)

# Nek salah siji 400, berarti SEHAT, ojo ngapa-ngapain
if [ "$CODE1" = "400" ] || [ "$CODE2" = "400" ]; then
  exit 0
fi

# Nek 2x gagal kabeh, baru fix
echo "$(date) - SNI MACET ($CODE1/$CODE2), auto fix-sni" >> /root/log-sni.txt
/usr/bin/fix-sni >> /root/log-sni.txt 2>&1
EOF
chmod +x /usr/bin/cek-sni

# Ganti cron soko 1 menit dadi 2 menit
echo "*/2 * * * * root /usr/bin/cek-sni" > /etc/cron.d/cek-sni
service cron restart
cat /etc/cron.d/cek-sni
echo "WES AMAN, cek tiap 2 menit, fix mung nek gagal 2x"
````
## pasang 1x auto
````
cat > /usr/bin/cek-sni << 'EOF'
#!/bin/bash
CODE1=$(curl -s -o /dev/null -w "%{http_code}" -m 3 http://127.0.0.1:80/vless 2>/dev/null)
sleep 2
CODE2=$(curl -s -o /dev/null -w "%{http_code}" -m 3 http://127.0.0.1:80/vless 2>/dev/null)
if [ "$CODE1" = "400" ] || [ "$CODE2" = "400" ]; then
  exit 0
fi
echo "$(date) - SNI MACET ($CODE1/$CODE2), auto fix" >> /root/log-sni.txt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem
chmod 640 /etc/haproxy/xray.pem
if haproxy -c -f /etc/haproxy/haproxy.cfg; then
  systemctl reload haproxy
  echo "$(date) - HAPROXY wes di-reload, XRAY gak diganggu" >> /root/log-sni.txt
fi
EOF
chmod +x /usr/bin/cek-sni
echo "*/2 * * * * root /usr/bin/cek-sni" > /etc/cron.d/cek-sni
service cron restart
````
## auto restart simple
````
(crontab -l 2>/dev/null | grep -v 'stunnel4'; echo "5 5 * * * /etc/init.d/stunnel4 restart") | crontab -
````
## resik2 sampah
````
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/00-limit.conf <<'EOF'
[Journal]
SystemMaxUse=100M
SystemKeepFree=500M
MaxRetentionSec=2day
EOF
systemctl restart systemd-journald

(crontab -l 2>/dev/null; echo "0 3 * * * journalctl --vacuum-size=100M >/dev/null 2>&1; truncate -s 0 /var/log/xray/*.log 2>/dev/null") | crontab -
````
### login rot
````
passwd root; sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/g; s/#PermitRootLogin.*/PermitRootLogin yes/; s/PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/60-cloudimg-settings.conf; echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config.d/60-cloudimg-settings.conf; echo "PermitRootLogin yes" >> /etc/ssh/sshd_config.d/60-cloudimg-settings.conf; systemctl restart ssh; sshd -T | grep -i -E "permitroot|passwordauth"
````
### fix python3
````
systemctl reset-failed ws-stunnel
cat > /usr/local/bin/ws-stunnel <<'PYEOF'
#!/usr/bin/env python3
import socket, threading, select
LISTEN = ('127.0.0.1', 700)
TARGET = ('127.0.0.1', 109)
def forward(a, b, first=b""):
    try:
        if first:
            b.sendall(first)
        while True:
            r, _, _ = select.select([a, b], [], [], 60)
            if not r: break
            for s in r:
                try: d = s.recv(16384)
                except: d = b""
                if not d: return
                if s is a: b.sendall(d)
                else: a.sendall(d)
    except: pass
    finally:
        try: a.close()
        except: pass
        try: b.close()
        except: pass
def handle(client):
    try:
        client.settimeout(5)
        data = b""
        while b"\r\n\r\n" not in data:
            chunk = client.recv(4096)
            if not chunk: client.close(); return
            data += chunk
            if len(data) > 8192: break
            if data.startswith(b"SSH-"): break
        if data.startswith(b"SSH-"):
            target = socket.create_connection(TARGET, timeout=5)
            client.settimeout(None); target.settimeout(None)
            forward(client, target, first=data)
            return
        idx = data.find(b"\r\n\r\n")
        leftover = b""
        if idx != -1:
            leftover = data[idx+4:]
        client.sendall(b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n")
        target = socket.create_connection(TARGET, timeout=5)
        client.settimeout(None); target.settimeout(None)
        forward(client, target, first=leftover)
    except:
        try: client.close()
        except: pass
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(LISTEN); s.listen(100)
print("ws-stunnel FIX leftover 700 -> 109", flush=True)
while True:
    c, _ = s.accept()
    threading.Thread(target=handle, args=(c,), daemon=True).start()
PYEOF
chmod +x /usr/local/bin/ws-stunnel
head -n 1 /usr/local/bin/ws-stunnel
systemctl daemon-reload
systemctl restart ws-stunnel
systemctl status ws-stunnel --no-pager | head -n 5
````
