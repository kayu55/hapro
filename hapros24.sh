#!/bin/bash
NC='\033[0;37m'
green='\033[0;32m'
GREEN='\033[0;32m'
yell='\033[1;33m'
clear
source /var/lib/scrz-prem/ipvps.conf
if [[ "$IP" = "" ]]; then
  domain=$(cat /etc/xray/domain)
else
  domain=$IP
fi
VLESS_PATHS="/vless /vless-bebas /bebas-vless"
TROJAN_PATHS="/trojan-ws /trojan /trojan-bebas"
apt update -y 2>/dev/null
apt install -y nginx haproxy python3 2>/dev/null
systemctl unmask haproxy
systemctl unmask haproxy.service
rm -f /etc/systemd/system/haproxy.service
systemctl daemon-reload
rm -f /etc/nginx/sites-enabled/default
rm -f /etc/nginx/sites-available/default
rm -f /etc/nginx/conf.d/xray.conf
rm -f /etc/nginx/conf.d/grpc-tls.conf
rm -f /etc/nginx/stream.conf
rm -f /etc/haproxy/haproxy.cfg
systemctl stop haproxy 2>/dev/null || true
systemctl stop nginx 2>/dev/null || true
cat > /etc/nginx/conf.d/xray.conf <<'NGINX_EOF'
server {
  listen 81;
  listen [::]:81;
  server_name _;
  root /var/www/html;
  index index.html index.htm;
  location / {
    try_files $uri $uri/ =404;
  }
}
NGINX_EOF
touch /etc/nginx/conf.d/grpc-tls.conf
touch /etc/nginx/stream.conf
rm -fr /etc/systemd/system/xray.service
rm -fr /etc/systemd/system/xray.service.d
echo -e "[ ${green}INFO${NC} ] Setting waktu & install paket - FIX RAM2 CORE2 MAXCONN 10000"
apt update -y
apt install -y iptables iptables-persistent chrony curl socat xz-utils wget gnupg2 dnsutils lsb-release zip pwgen openssl netcat cron bash-completion ntpdate netcat-openbsd python3 2>/dev/null || apt install -y chrony ntpdate netcat-openbsd python3
timedatectl set-timezone Asia/Jakarta
timedatectl set-ntp true 2>/dev/null
systemctl enable systemd-timesyncd 2>/dev/null; systemctl restart systemd-timesyncd 2>/dev/null || systemctl restart chrony 2>/dev/null || true
ntpdate pool.ntp.org 2>/dev/null || true
systemctl enable chrony 2>/dev/null || true
systemctl restart chrony 2>/dev/null || true
sysctl -w net.ipv4.tcp_fastopen=3 2>/dev/null || true
grep -q "tcp_fastopen" /etc/sysctl.conf || echo "net.ipv4.tcp_fastopen = 3" >> /etc/sysctl.conf
echo -e "[ ${green}INFO${NC} ] Downloading Xray core"
domainSock_dir="/run/xray"
if [ ! -d $domainSock_dir ]; then
  mkdir $domainSock_dir
fi
chown www-data:www-data $domainSock_dir
mkdir -p /var/log/xray
mkdir -p /etc/xray
mkdir -p /home/vps/public_html
chown -R www-data:www-data /var/log/xray
chown -R www-data:www-data /etc/xray
touch /var/log/xray/access.log
touch /var/log/xray/error.log
mkdir -p /root/.acme.sh
curl https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
chmod +x /root/.acme.sh/acme.sh
/root/.acme.sh/acme.sh --upgrade --auto-upgrade
/root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
systemctl stop haproxy nginx 2>/dev/null
sleep 1
rm -rf /root/.acme.sh/${domain}_ecc
/root/.acme.sh/acme.sh --issue -d $domain --standalone -k ec-384 --force
~/.acme.sh/acme.sh --install-cert -d $domain --ecc --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key
if [ ! -s /etc/xray/xray.crt ] || [ ! -s /etc/xray/xray.key ]; then
  echo "❌ CERT GAGAL! Cek domain $domain wes ngarah neng IP VPS urung"
  echo "Cek: curl -s ifconfig.me ; ping $domain"
  exit 1
fi
chown www-data:www-data /etc/xray/xray.crt
chown www-data:www-data /etc/xray/xray.key
chmod 640 /etc/xray/xray.key
chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
chown haproxy:haproxy /etc/haproxy/xray.pem /etc/haproxy/hap.pem
chmod 640 /etc/haproxy/xray.pem /etc/haproxy/hap.pem
cat > /usr/local/bin/ssl_renew.sh <<'RENEW_EOF'
#!/bin/bash
systemctl stop haproxy
"/root/.acme.sh"/acme.sh --cron --home "/root/.acme.sh" &> /root/renew_ssl.log
DOMAIN=$(cat /etc/xray/domain 2>/dev/null)
if [ -n "$DOMAIN" ]; then
  "/root/.acme.sh"/acme.sh --install-cert -d $DOMAIN --ecc --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key
fi
chown www-data:www-data /etc/xray/xray.crt
chown www-data:www-data /etc/xray/xray.key
chmod 640 /etc/xray/xray.key
chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
chown haproxy:haproxy /etc/haproxy/xray.pem /etc/haproxy/hap.pem
chmod 640 /etc/haproxy/xray.pem /etc/haproxy/hap.pem
systemctl start haproxy
systemctl restart xray haproxy
RENEW_EOF
chmod +x /usr/local/bin/ssl_renew.sh
if ! grep -q 'ssl_renew.sh' /var/spool/cron/crontabs/root; then
  (crontab -l; echo "0 0 */5 * * /usr/local/bin/ssl_renew.sh") | crontab
fi
echo -e "${green}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${green}║ ARYA - XRAY HAPROXY BUG SNI + MULTIPATH BEBAS - 24H  ║${NC}"
echo -e "${green}╚══════════════════════════════════════════════════════╝${NC}"
mkdir -p /usr/bin/xray
mkdir -p /etc/xray
mkdir -p /usr/local/etc/xray
vless=10001
vmess=10002
trojanws=10003
vlessgrpc=10005
vmessgrpc=10006
trojangrpc=10007
xraymain=8443
echo "VLESS WS   : $vless" > /etc/xray/port.conf
echo "VMESS WS   : $vmess" >> /etc/xray/port.conf
echo "TROJAN WS  : $trojanws" >> /etc/xray/port.conf
echo "VLESS GRPC : $vlessgrpc" >> /etc/xray/port.conf
echo "VMESS GRPC : $vmessgrpc" >> /etc/xray/port.conf
echo "TROJAN GRPC: $trojangrpc" >> /etc/xray/port.conf
echo "XRAY MAIN  : $xraymain" >> /etc/xray/port.conf
echo "SSH WS     : 700" >> /etc/xray/port.conf
echo -e "${green}╔═════════════════════════════════════════╗${NC}"
echo -e "${green}║      INSTALL CORE XRAY VERSI TERBARU    ║${NC}"
echo -e "${green}╚═════════════════════════════════════════╝${NC}"
if ! bash -c "$(curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install; then
  echo "❌ Instalasi Xray gagal."
  exit 1
fi
rm -rf /etc/systemd/system/xray.service.d
apt install -y haproxy
mkdir -p /var/lib/haproxy
mkdir -p /etc/haproxy/errors
mkdir -p /run/haproxy
chown haproxy:haproxy /var/lib/haproxy /run/haproxy
# ===== WS-STUNNEL FIX FINAL - BACA HEADER SAMPE ENTEK + TERUSNO LEFTOVER + BLOCKING =====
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
cat > /etc/systemd/system/ws-stunnel.service <<'SVC_EOF'
[Unit]
Description=WS-Stunnel FIX FINAL 4096
After=network.target
[Service]
ExecStart=/usr/bin/python3 /usr/local/bin/ws-stunnel
Restart=always
RestartSec=3
LimitNOFILE=200000
[Install]
WantedBy=multi-user.target
SVC_EOF
systemctl daemon-reload
systemctl enable ws-stunnel
# ===== HAPROXY - RAM 2 CORE 2: nbthread 2, maxconn 10000 PATEN =====
NBTHREAD=2
MAXCONN=10000
echo "SET: RAM 2GB CORE 2 -> nbthread=$NBTHREAD, maxconn=$MAXCONN"
cat > /etc/haproxy/haproxy.cfg <<HAPROXY_EOF
global
  stats socket /run/haproxy/admin.sock mode 660 level admin expose-fd listeners
  stats timeout 30s
  tune.h2.initial-window-size 65535
  tune.ssl.default-dh-param 2048
  tune.bufsize 32768
  tune.maxrewrite 2048
  pidfile /run/haproxy.pid
  user haproxy
  group haproxy
  daemon
  nbthread $NBTHREAD
  maxconn $MAXCONN
  ssl-default-bind-ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384
  ssl-default-bind-options no-sslv3 no-tlsv10 no-tlsv11
  ca-base /etc/ssl/certs
  crt-base /etc/ssl/private
defaults
  log global
  mode tcp
  option dontlognull
  option http-keep-alive
  timeout connect 5s
  timeout client 24h
  timeout server 24h
  timeout http-request 10s
  timeout http-keep-alive 60s
  timeout tunnel 24h
frontend multiport
  mode tcp
  bind *:222 tfo
  bind *:80 tfo
  bind *:55 tfo
  bind *:2082 tfo
  bind *:2086 tfo
  bind *:2095 tfo
  bind *:2052 tfo
  bind *:443 tfo
  bind *:2096 tfo
  bind *:2053 tfo
  bind *:2083 tfo
  maxconn $MAXCONN
  tcp-request inspect-delay 2s
  tcp-request content accept if HTTP
  tcp-request content accept if { req.ssl_hello_type 1 }
  acl is-vray-tcp req.hdr(Sec-WebSocket-Key) -m found
  use_backend ssh-ws-tcp if HTTP !is-vray-tcp
  use_backend recir_http if HTTP
  default_backend recir_https
frontend vless-bebas-port
  mode tcp
  bind *:8080 tfo
  maxconn $MAXCONN
  tcp-request inspect-delay 2s
  tcp-request content accept if HTTP
  acl is-vray-vless req.hdr(Sec-WebSocket-Key) -m found
  use_backend ssh-ws-tcp if HTTP !is-vray-vless
  use_backend nginx-vless-bebas if HTTP
  default_backend ssh-ws-tcp
frontend trojan-bebas-port
  mode tcp
  bind *:8880 tfo
  maxconn $MAXCONN
  tcp-request inspect-delay 2s
  tcp-request content accept if HTTP
  acl is-vray-trojan req.hdr(Sec-WebSocket-Key) -m found
  use_backend ssh-ws-tcp if HTTP !is-vray-trojan
  use_backend nginx-trojan-bebas if HTTP
  default_backend ssh-ws-tcp
frontend multiports
  mode http
  bind abns@haproxy-http accept-proxy tfo
  option http-keep-alive
  option forwardfor
  http-request set-header X-Real-IP %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
  http-request set-header X-Forwarded-For %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
  maxconn $MAXCONN
  acl is-vray hdr(Sec-WebSocket-Key) -m found
  acl is-vless path_beg /vless
  acl is-vmess path_beg /vmess
  acl is-trojan-ws path_beg /trojan-ws
  acl is-trojan path_beg /trojan
  acl is-connect method CONNECT
  use_backend nginx-bebas if is-vray
  use_backend vless-ws if is-vless
  use_backend vmess-ws if is-vmess
  use_backend trojan-ws if is-trojan-ws
  use_backend trojan-ws if is-trojan
  use_backend ssh-ws if is-connect
  default_backend ssh-ws
frontend bug-sni-terminator
  mode tcp
  bind abns@haproxy-bug-sni accept-proxy ssl crt /etc/haproxy/xray.pem alpn h2,http/1.1 tfo
  maxconn $MAXCONN
  tcp-request inspect-delay 2s
  tcp-request content accept if HTTP
  acl is-vray-bug req.hdr(Sec-WebSocket-Key) -m found
  acl is-ssh-payload payload(0,7) -m bin 5353482d322e30
  use_backend ssh-ws-tcp if is-ssh-payload
  use_backend nginx-bebas-tcp if is-vray-bug
  use_backend ssh-ws-tcp if HTTP
  default_backend ssh-ws-tcp
frontend ssl
  mode tcp
  bind abns@haproxy-https accept-proxy tfo
  maxconn $MAXCONN
  tcp-request inspect-delay 2s
  tcp-request content capture req.ssl_sni len 100
  tcp-request content accept if { req.ssl_hello_type 1 }
  acl this_payload payload(0,7) -m bin 5353482d322e30
  acl sni-utama req_ssl_sni -i $domain
  acl sni-cdn req_ssl_sni -i cdn.$domain
  acl sni-ws req_ssl_sni -i ws.$domain
  use_backend ssh-ws-tcp if this_payload
  use_backend recir_bug_sni if { req.ssl_sni -m end .zoom.us }
  use_backend recir_bug_sni if { req.ssl_sni -m end zoom.us }
  use_backend recir_bug_sni if sni-utama
  use_backend recir_bug_sni if sni-cdn
  use_backend recir_bug_sni if sni-ws
  default_backend recir_bug_sni
frontend grpc-in
  bind *:2087 ssl crt /etc/haproxy/xray.pem alpn h2,http/1.1
  mode http
  option http-keep-alive
  option forwardfor
  http-request set-header X-Real-IP %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
  http-request set-header X-Forwarded-For %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
  maxconn $MAXCONN
  acl is-vless-grpc path_beg /vless-grpc
  acl is-vmess-grpc path_beg /vmess-grpc
  acl is-trojan-grpc path_beg /trojan-grpc
  use_backend vless-grpc if is-vless-grpc
  use_backend vmess-grpc if is-vmess-grpc
  use_backend trojan-grpc if is-trojan-grpc
  default_backend ssh-ws
backend recir_http
  mode tcp
  balance leastconn
  server loopback-for-http abns@haproxy-http send-proxy-v2 maxconn $MAXCONN
backend recir_https
  mode tcp
  balance leastconn
  server loopback-for-https abns@haproxy-https send-proxy-v2 maxconn $MAXCONN
backend recir_bug_sni
  mode tcp
  balance leastconn
  server loopback-for-bug abns@haproxy-bug-sni send-proxy-v2 maxconn $MAXCONN
backend xray-main
  mode tcp
  balance leastconn
  server xray1 127.0.0.1:$xraymain send-proxy-v2 check maxconn $MAXCONN
backend nginx-bebas
  mode http
  balance leastconn
  option http-keep-alive
  server nginx1 127.0.0.1:8000 check maxconn $MAXCONN
backend nginx-vless-bebas
  mode tcp
  balance leastconn
  timeout tunnel 24h
  timeout server 24h
  server nginx-vless1 127.0.0.1:8001
backend nginx-trojan-bebas
  mode tcp
  balance leastconn
  timeout tunnel 24h
  timeout server 24h
  server nginx-trojan1 127.0.0.1:8002
backend nginx-bebas-tcp
  mode tcp
  balance leastconn
  timeout tunnel 24h
  timeout server 24h
  server nginx-tcp1 127.0.0.1:8000
backend vless-ws
  mode http
  balance leastconn
  option http-keep-alive
  server vless1 127.0.0.1:$vless check maxconn 3000
backend vmess-ws
  mode http
  balance leastconn
  option http-keep-alive
  server vmess1 127.0.0.1:$vmess check maxconn 3000
backend trojan-ws
  mode http
  balance leastconn
  option http-keep-alive
  server trojan1 127.0.0.1:$trojanws check maxconn 3000
backend vless-grpc
  mode http
  balance leastconn
  option http-keep-alive
  server vless-grpc1 127.0.0.1:$vlessgrpc proto h2 check maxconn 2000
backend vmess-grpc
  mode http
  balance leastconn
  option http-keep-alive
  server vmess-grpc1 127.0.0.1:$vmessgrpc proto h2 check maxconn 2000
backend trojan-grpc
  mode http
  balance leastconn
  option http-keep-alive
  server trojan-grpc1 127.0.0.1:$trojangrpc proto h2 check maxconn 2000
backend ssh-ws-tcp
  mode tcp
  balance leastconn
  timeout tunnel 24h
  timeout server 24h
  server ssh-tcp1 127.0.0.1:700
backend ssh-ws
  mode http
  balance leastconn
  option http-keep-alive
  option forwardfor
  timeout tunnel 24h
  timeout server 24h
  server ssh1 127.0.0.1:700 maxconn $MAXCONN
HAPROXY_EOF
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
chown haproxy:haproxy /etc/haproxy/xray.pem /etc/haproxy/hap.pem
chmod 640 /etc/haproxy/xray.pem /etc/haproxy/hap.pem
haproxy -c -f /etc/haproxy/haproxy.cfg
cat > /etc/nginx/conf.d/xray.conf <<NGINX_MAIN_EOF
server {
  listen 8000;
  listen [::]:8000;
  root /var/www/html;
  location ^~ /vless {
    rewrite ^/vless.*\$ /vless break;
    proxy_redirect off;
    proxy_pass http://127.0.0.1:$vless;
    proxy_http_version 1.1;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$http_host;
  }
  location ^~ /trojan {
    rewrite ^/trojan.*\$ /trojan-ws break;
    proxy_redirect off;
    proxy_pass http://127.0.0.1:$trojanws;
    proxy_http_version 1.1;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$http_host;
  }
  location / {
    rewrite ^ / break;
    proxy_redirect off;
    proxy_pass http://127.0.0.1:$vmess;
    proxy_http_version 1.1;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$host;
  }
}
server {
  listen 8001;
  listen [::]:8001;
  location / {
    rewrite ^.*\$ /vless break;
    proxy_redirect off;
    proxy_pass http://127.0.0.1:$vless;
    proxy_http_version 1.1;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$http_host;
  }
}
server {
  listen 8002;
  listen [::]:8002;
  location / {
    rewrite ^.*\$ /trojan-ws break;
    proxy_redirect off;
    proxy_pass http://127.0.0.1:$trojanws;
    proxy_http_version 1.1;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$http_host;
  }
}
NGINX_MAIN_EOF
rm -f /tmp/multi.conf
touch /tmp/multi.conf
python3 <<'PYMULTI'
print("NGINX BEBAS OK - 8000 VMESS, 8001 VLESS, 8002 TROJAN")
PYMULTI
rm -f /tmp/multi.conf
nginx -t
cp -f /etc/xray/config.json /etc/xray/config.json.bak.$(date +%Y%m%d_%H%M%S) 2>/dev/null || true
uuid=$(grep -o '"id": *"[^"]*"' /etc/xray/config.json 2>/dev/null | head -n 1 | cut -d'"' -f4)
if [[ "$uuid" == "" ]]; then
  uuid=$(cat /proc/sys/kernel/random/uuid)
fi
cat > /etc/xray/config.json <<XRAY_EOF
{
  "log": {
    "access": "/var/log/xray/access.log",
    "error": "/var/log/xray/error.log",
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "listen": "127.0.0.1",
      "port": 10085,
      "protocol": "dokodemo-door",
      "settings": {
        "address": "127.0.0.1"
      },
      "tag": "api"
    },
    {
      "listen": "127.0.0.1",
      "port": $xraymain,
      "protocol": "vless",
      "settings": {
        "decryption": "none",
        "clients": [
          {
            "id": "${uuid}"
          }
        ],
        "fallbacks": [
          {
            "path": "/vless",
            "dest": $vless,
            "xver": 0
          },
          {
            "path": "/vmess",
            "dest": $vmess,
            "xver": 0
          },
          {
            "path": "/trojan-ws",
            "dest": $trojanws,
            "xver": 0
          },
          {
            "path": "/trojan",
            "dest": $trojanws,
            "xver": 0
          },
          {
            "path": "/vless-grpc",
            "dest": $vlessgrpc,
            "xver": 0
          },
          {
            "path": "/vmess-grpc",
            "dest": $vmessgrpc,
            "xver": 0
          },
          {
            "path": "/trojan-grpc",
            "dest": $trojangrpc,
            "xver": 0
          },
          {
            "dest": 700
          }
        ]
      },
      "streamSettings": {
        "network": "tcp",
        "security": "tls",
        "tlsSettings": {
          "certificates": [
            {
              "certificateFile": "/etc/xray/xray.crt",
              "keyFile": "/etc/xray/xray.key"
            }
          ],
          "alpn": [
            "h2",
            "http/1.1"
          ]
        },
        "sockopt": {
          "acceptProxyProtocol": true
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$vless",
      "protocol": "vless",
      "settings": {
        "decryption": "none",
        "clients": [
          {
            "id": "${uuid}"
#vless
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/vless"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$vmess",
      "protocol": "vmess",
      "settings": {
        "clients": [
          {
            "id": "${uuid}",
            "alterId": 0
#vmess
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$trojanws",
      "protocol": "trojan",
      "settings": {
        "decryption": "none",
        "clients": [
          {
            "password": "${uuid}"
#trojanws
          }
        ],
        "udp": true
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/trojan-ws"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$vlessgrpc",
      "protocol": "vless",
      "settings": {
        "decryption": "none",
        "clients": [
          {
            "id": "${uuid}"
#vlessgrpc
          }
        ]
      },
      "streamSettings": {
        "network": "grpc",
        "grpcSettings": {
          "serviceName": "vless-grpc"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$vmessgrpc",
      "protocol": "vmess",
      "settings": {
        "clients": [
          {
            "id": "${uuid}",
            "alterId": 0
#vmessgrpc
          }
        ]
      },
      "streamSettings": {
        "network": "grpc",
        "grpcSettings": {
          "serviceName": "vmess-grpc"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    },
    {
      "listen": "127.0.0.1",
      "port": "$trojangrpc",
      "protocol": "trojan",
      "settings": {
        "decryption": "none",
        "clients": [
          {
            "password": "${uuid}"
#trojangrpc
          }
        ],
        "sockopt": {
          "acceptProxyProtocol": false
        }
      },
      "streamSettings": {
        "network": "grpc",
        "grpcSettings": {
          "serviceName": "trojan-grpc"
        },
        "sockopt": {
          "acceptProxyProtocol": false
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "settings": {},
      "tag": "direct"
    },
    {
      "protocol": "blackhole",
      "settings": {},
      "tag": "blocked"
    },
    {
      "protocol": "freedom",
      "settings": {},
      "tag": "api"
    }
  ],
  "routing": {
    "rules": [
      {
        "type": "field",
        "ip": [
          "0.0.0.0/8",
          "10.0.0.0/8",
          "100.64.0.0/10",
          "169.254.0.0/16",
          "172.16.0.0/12",
          "192.0.0.0/24",
          "192.0.2.0/24",
          "192.168.0.0/16",
          "198.18.0.0/15",
          "198.51.100.0/24",
          "203.0.113.0/24",
          "::1/128",
          "fc00::/7",
          "fe80::/10"
        ],
        "outboundTag": "blocked"
      },
      {
        "inboundTag": [
          "api"
        ],
        "outboundTag": "api",
        "type": "field"
      },
      {
        "type": "field",
        "outboundTag": "blocked",
        "protocol": [
          "bittorrent"
        ]
      }
    ]
  },
  "stats": {},
  "api": {
    "services": [
      "StatsService"
    ],
    "tag": "api"
  },
  "policy": {
    "levels": {
      "0": {
        "statsUserDownlink": true,
        "statsUserUplink": true
      }
    },
    "system": {
      "statsInboundUplink": true,
      "statsInboundDownlink": true,
      "statsOutboundUplink": true,
      "statsOutboundDownlink": true
    }
  }
}
XRAY_EOF
cp -f /etc/xray/config.json /usr/local/etc/xray/config.json
mkdir -p /var/log/xray
mkdir -p /etc/xray
touch /var/log/xray/access.log
touch /var/log/xray/error.log
chown -R www-data:www-data /var/log/xray
chown -R www-data:www-data /etc/xray
chmod 755 /var/log/xray
chmod 644 /var/log/xray/*.log
chown www-data:www-data /etc/xray/xray.crt
chown www-data:www-data /etc/xray/xray.key
chmod 640 /etc/xray/xray.key
chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
chown haproxy:haproxy /etc/haproxy/xray.pem /etc/haproxy/hap.pem
chmod 640 /etc/haproxy/xray.pem /etc/haproxy/hap.pem
touch /etc/nginx/stream.conf
touch /etc/nginx/conf.d/grpc-tls.conf
cat > /etc/systemd/system/xray.service <<SERVICE_EOF
[Unit]
Description=Xray Service
Documentation=https://github.com/XTLS/Xray-core
After=network.target nss-lookup.target
[Service]
User=www-data
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/usr/local/bin/xray run -config /etc/xray/config.json
Restart=on-failure
LimitNPROC=10000
LimitNOFILE=1000000
[Install]
WantedBy=multi-user.target
SERVICE_EOF
mkdir -p /etc/systemd/system/haproxy.service.d
cat > /etc/systemd/system/haproxy.service.d/override.conf <<OVERRIDE_EOF
[Unit]
After=network-online.target nginx.service
Wants=network-online.target
[Service]
RuntimeDirectory=haproxy
RuntimeDirectoryMode=0755
LimitNOFILE=200000
ExecStartPre=/bin/mkdir -p /run/haproxy /var/lib/haproxy
ExecStartPre=/bin/chown haproxy:haproxy /run/haproxy /var/lib/haproxy
ExecStartPre=/usr/sbin/haproxy -c -f /etc/haproxy/haproxy.cfg
Restart=always
RestartSec=3
OVERRIDE_EOF
grep -q "somaxconn" /etc/sysctl.conf || echo "net.core.somaxconn = 8192" >> /etc/sysctl.conf
grep -q "netdev_max_backlog" /etc/sysctl.conf || echo "net.core.netdev_max_backlog = 8192" >> /etc/sysctl.conf
sysctl -p 2>/dev/null || true
crontab -l 2>/dev/null | grep -v "sleep 15 && systemctl restart haproxy" | crontab -
systemctl daemon-reload
systemctl enable xray haproxy nginx ws-stunnel 2>/dev/null
systemctl restart nginx
sleep 1
systemctl restart xray haproxy ws-stunnel 2>/dev/null
sleep 2
echo -e "[ ${GREEN}ok${NC} ] STATUS:"
echo "XRAY=$(systemctl is-active xray)"
echo "HAPROXY=$(systemctl is-active haproxy)"
echo "NGINX=$(systemctl is-active nginx)"
nginx -t
curl -s -o /dev/null -w "vless port 80: %{http_code}\n" -m 3 http://127.0.0.1:80/vless
curl -s -o /dev/null -w "nginx port 81: %{http_code}\n" -m 3 http://127.0.0.1:81/
cat /etc/xray/port.conf
crontab -l 2>/dev/null | grep -v 'fix-menu.sh' | crontab -
rm -f /root/fix-menu.sh
rm -f /root/cek-haproxy.sh
rm -f /root/cek-bener.sh
echo -e "[ ${GREEN}INFO${NC} ] Limit log journal + auto-resik saben dino jam 3 isuk"
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/00-limit.conf <<'JOURNAL_EOF'
[Journal]
SystemMaxUse=100M
SystemKeepFree=500M
MaxRetentionSec=2day
JOURNAL_EOF
systemctl restart systemd-journald
(
  crontab -l 2>/dev/null | grep -v "journalctl --vacuum"
  echo "0 3 * * * journalctl --vacuum-size=100M >/dev/null 2>&1; truncate -s 0 /var/log/xray/*.log 2>/dev/null"
) | crontab -
journalctl --vacuum-size=100M >/dev/null 2>&1 || true
echo -e "[ ${GREEN}INFO${NC} ] Log wes di-limit 100M, cron jam 3 isuk wes kepasang"
echo "=== TES SSH WS ==="
printf 'GET / HTTP/1.1\r\nHost: bug.com:80\r\nUpgrade: Websocket\r\nConnection: Keep-Alive\r\n\r\n' | timeout 3 nc 127.0.0.1 80 | head -n 1
echo "=== TES VMESS BEBAS /ngawur ==="
curl -s -i -m 3 http://127.0.0.1:80/ngawur -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" -H "Sec-WebSocket-Version: 13" | head -n 1
echo "=== TES BUG SNI - TLS SNI bug.com ==="
echo | timeout 3 openssl s_client -connect 127.0.0.1:443 -servername bug.com -quiet 2>/dev/null | head -n 1
echo "WES - BUG SNI + SSH WS + VRAY MULTIPATH BEBAS - FIX RAM2 CORE2 10000"