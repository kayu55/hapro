````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup.sh && chmod +x setup.sh && ./setup.sh
````
### ubuntu 22 tidak multipat Haproxy fallback
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/main.sh && chmod +x main.sh && ./main.sh
````
### install haproxy simple ubuntu 20 , 22
```
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup2.sh && chmod +x setup2.sh && ./setup2.sh
````
### instal os hapsimple ubuntu 24 fallback
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup33.sh && chmod +x setup33.sh && ./setup33.sh
````

### instal os hapsimple ubuntu 24
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup3.sh && chmod +x setup3.sh && ./setup3.sh
````
### fix os haproxy fallback ubuntu 26
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup4.sh && chmod +x setup4.sh && ./setup4.sh
````
### Haproxy simple os ubuntu 26
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup5.sh && chmod +x setup5.sh && ./setup5.sh
````
### Haproxy simple os debian13
````
apt update && apt upgrade -y && update-grub && sleep 2 && sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt upgrade && apt install -y bzip2 gzip coreutils screen curl unzip && wget -q https://raw.githubusercontent.com/kayu55/hapro/main/setup6.sh && chmod +x setup6.sh && ./setup6.sh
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
### menu httpupgrade
````
wget -q -O /usr/bin/trialssh "https://raw.githubusercontent.com/kayu55/hapro/main/trialssh.sh"
wget -q -O /usr/bin/trialvmess "https://raw.githubusercontent.com/kayu55/hapro/main/trialvmess.sh"
wget -q -O /usr/bin/trialvless "https://raw.githubusercontent.com/kayu55/hapro/main/trialvless.sh"
wget -q -O /usr/bin/trialtrojan "https://raw.githubusercontent.com/kayu55/hapro/main/trialtrojan.sh"
wget -q -O /usr/bin/create_vmess "https://raw.githubusercontent.com/kayu55/hapro/main/create_vmess.sh"
wget -q -O /usr/bin/create_vless "https://raw.githubusercontent.com/kayu55/hapro/main/create_vless.sh"
wget -q -O /usr/bin/create_trojan "https://raw.githubusercontent.com/kayu55/hapro/main/create_trojan.sh"
wget -q -O /usr/bin/create_ssh "https://raw.githubusercontent.com/kayu55/hapro/main/create_ssh.sh"

chmod +x /usr/bin/create_vmess
chmod +x /usr/bin/create_vless
chmod +x /usr/bin/create_trojan
chmod +x /usr/bin/create_ssh
chmod +x /usr/bin/trialssh
chmod +x /usr/bin/trialvmess
chmod +x /usr/bin/trialvless
chmod +x /usr/bin/trialtrojan
````

## hapus sisa drop
````
rm -rf /root/dropbear-2019.78 /root/dropbear-2019.78.tar.bz2
df -h
````
## delete snap
````
systemctl stop snapd
systemctl disable snapd
systemctl stop unattended-upgrades
systemctl disable unattended-upgrades
apt purge snapd -y
apt autoremove -y
````
### fix val
````
kill 1306
rm -f /var/lib/dpkg/lock-frontend
rm -f /var/lib/apt/lists/lock
rm -f /var/cache/apt/archives/lock
dpkg --configure -a
apt update && apt upgrade -y
````

````
kill 8992
dpkg --configure -a
apt update && apt upgrade -y
````
## fix 60 reset ping
````
# Hapus keepalive lawas
sed -i '/tcp_keepalive_time/d' /etc/sysctl.conf
sed -i '/tcp_keepalive_intvl/d' /etc/sysctl.conf
sed -i '/tcp_keepalive_probes/d' /etc/sysctl.conf
sed -i '/net.ipv4.ip_forward/d' /etc/sysctl.conf

# Pasang seng bener
echo "net.ipv4.tcp_keepalive_time = 60" >> /etc/sysctl.conf
echo "net.ipv4.tcp_keepalive_intvl = 10" >> /etc/sysctl.conf
echo "net.ipv4.tcp_keepalive_probes = 6" >> /etc/sysctl.conf
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf

sysctl -p
sysctl net.ipv4.tcp_keepalive_time
````
### drop 2019
````
wget https://raw.githubusercontent.com/kayu55/hapro/main/drop.sh && chmod +x drop.sh && ./drop.sh
````
### cek syslog 15g
````
df -h /; du -sh /var/log/syslog; ss -tulpn | grep 7100
````
````
df -h /; du -sh /var/log/syslog; systemctl is-active ssh dropbear xray badvpn
````
### cek rclocal
````
systemctl status rc-local --no-pager
systemctl status netfilter-persistent --no-pager
cat /etc/rc.local
````
### hapus snap os 26
````
# Hapus snap - aman total
systemctl stop snapd
systemctl disable snapd
apt purge snapd -y
apt autoremove -y
rm -rf /snap /var/snap /var/lib/snapd

# Matikan auto-update tok, ojo dihapus
systemctl stop unattended-upgrades
systemctl disable unattended-upgrades
````
````
rm -rf /snap /var/snap /var/lib/snapd /var/cache/snapd
apt autoremove -y
apt autoclean -y
reboot
````
### jika ssl ggal di os 26
````
apt update && apt install -y socat curl
````
````
curl -s ifconfig.me; echo
ping -c1 rjs.aryablitar.my.id
````
````
~/.acme.sh/acme.sh --issue -d rjs.aryablitar.my.id --standalone -k ec-256 --force
````
### fix ssh ws ptus2
````
# 1. Stop disek (nek ono)
systemctl stop ws-stunnel 2>/dev/null

cat > /usr/local/bin/ws-stunnel <<'PYEOF'
#!/usr/bin/env python3
import socket, threading, select, time
LISTEN = ('127.0.0.1', 700)
TARGET = ('127.0.0.1', 109)
def forward(a, b, first=b""):
    try:
        if first:
            b.sendall(first)
        a.settimeout(None); b.settimeout(None)
        while True:
            r, _, e = select.select([a, b], [], [a, b], 5)
            if e: break
            if not r: continue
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
        client.settimeout(10)
        data = b""
        while b"\r\n\r\n" not in data:
            chunk = client.recv(4096)
            if not chunk: client.close(); return
            data += chunk
            if len(data) > 16384: break
            if data.startswith(b"SSH-"): break
        if data.startswith(b"SSH-"):
            target = socket.create_connection(TARGET, timeout=5)
            forward(client, target, first=data)
            return
        # CONNECT / HTTP - baca sampe \r\n\r\n, ambil sisa data sak bare header
        idx = data.find(b"\r\n\r\n")
        leftover = b""
        if idx != -1:
            leftover = data[idx+4:]
        client.sendall(b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n")
        target = socket.create_connection(TARGET, timeout=5)
        forward(client, target, first=leftover)
    except:
        try: client.close()
        except: pass
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
s.bind(LISTEN); s.listen(4096)
print("ws-stunnel FIX FINAL 700 -> 109", flush=True)
while True:
    c, _ = s.accept()
    threading.Thread(target=handle, args=(c,), daemon=True).start()
PYEOF
chmod +x /usr/local/bin/ws-stunnel

# Patch upray pisan ben besok upray maneh ora balik rusak maneh
# Cara gampang: timpa blok ws-stunnel neng upray karo file sing wes bener iki
cp /usr/local/bin/ws-stunnel /tmp/ws-fixed.py

systemctl restart ws-stunnel
sleep 1
systemctl is-active ws-stunnel

# Tes sing bener: CONNECT + kirim SSH client version, kudune dibales KEX karo Dropbear, dudu mandek
(printf 'CONNECT rjs.aryablitar.com:443 HTTP/1.1\r\nHost: rjs.aryablitar.com\r\n\r\n'; sleep 1; printf 'SSH-2.0-TEST\r\n'; sleep 2) | timeout 6 openssl s_client -connect 127.0.0.1:443 -servername cdn-cf.zoom.us -quiet 2>/dev/null | head -n 5
````
````
# 3. IKI SING PALING PENTING, GAWE SERVICE E NENG VPS LIYO
cat > /etc/systemd/system/ws-stunnel.service <<'SVC_EOF'
[Unit]
Description=WS-Stunnel FIX V3 4096 + ping/pong
After=network.target
[Service]
ExecStart=/usr/bin/python3 /usr/local/bin/ws-stunnel
Restart=always
RestartSec=3
LimitNOFILE=100000
[Install]
WantedBy=multi-user.target
SVC_EOF

chmod +x /usr/local/bin/ws-stunnel
python3 -m py_compile /usr/local/bin/ws-stunnel && echo "BENER ✅"
systemctl daemon-reload
systemctl enable ws-stunnel
systemctl restart ws-stunnel
sleep 2
systemctl status ws-stunnel --no-pager | head -n 8
ss -tlnp | grep -w 700
````
### pkil badvpn makan ram
````
cat > /usr/local/bin/badvpn-run.sh <<'EOF'
#!/bin/bash
pkill -9 badvpn-udpgw 2>/dev/null; sleep 1
/usr/bin/badvpn-udpgw --listen-addr 127.0.0.1:7100 --max-clients 500 --max-connections-for-client 10 >/dev/null 2>&1 &
/usr/bin/badvpn-udpgw --listen-addr 127.0.0.1:7200 --max-clients 500 --max-connections-for-client 10 >/dev/null 2>&1 &
/usr/bin/badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 500 --max-connections-for-client 10 >/dev/null 2>&1 &
wait
EOF
chmod +x /usr/local/bin/badvpn-run.sh
cat /usr/local/bin/badvpn-run.sh

pkill -9 badvpn-udpgw
sleep 1
setsid bash /usr/local/bin/badvpn-run.sh < /dev/null > /dev/null 2>&1 &
sleep 1
ps aux | grep badvpn | grep -v grep
````
### cek swab
````
swapon --show; free -h
````
### hapus swab
````
swapoff /swapfile
rm -f /swapfile
sed -i '/swapfile/d' /etc/fstab
swapon --show
````
### backup user json
````
cp /etc/xray/config.json /root/config.json.BACKUP
````
### stelah upray
````
cp /root/config.json.BACKUP /etc/xray/config.json
cp -f /etc/xray/config.json /usr/local/etc/xray/config.json
systemctl restart xray
````
