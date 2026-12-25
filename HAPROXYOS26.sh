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
swapoff /swapfile 2>/dev/null || true
rm -f /swapfile
sed -i '/swapfile/d' /etc/fstab
fallocate -l 2G /swapfile 2>/dev/null || dd if=/dev/zero of=/swapfile bs=1M count=2048
chmod 600 /swapfile; mkswap /swapfile; swapon /swapfile
echo "/swapfile none swap sw 0 0" >> /etc/fstab
echo "vm.swappiness=10" > /etc/sysctl.d/99-swap.conf; sysctl -p /etc/sysctl.d/99-swap.conf
cat > /etc/sysctl.d/99-optimasi.conf <<'OPTIMASI_EOF'
fs.file-max = 1000000
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.core.netdev_max_backlog = 5000
net.core.somaxconn = 4096
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 30
net.ipv4.tcp_keepalive_time = 30
net.ipv4.tcp_keepalive_intvl = 10
net.ipv4.tcp_keepalive_probes = 10
net.ipv4.ip_local_port_range = 15000 65000
net.ipv4.tcp_max_syn_backlog = 8192
net.ipv4.tcp_max_tw_buckets = 20000
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_mtu_probing = 1
OPTIMASI_EOF
sysctl -p /etc/sysctl.d/99-optimasi.conf 2>/dev/null || true
apt update -y 2>/dev/null
apt install -y nginx haproxy python3 2>/dev/null
systemctl unmask haproxy 2>/dev/null; systemctl unmask haproxy.service 2>/dev/null
rm -f /etc/systemd/system/haproxy.service
systemctl daemon-reload
mkdir -p /var/www/html /var/log/nginx /etc/nginx/conf.d /etc/nginx/sites-enabled
rm -f /etc/nginx/modules-enabled/50-mod-http-geoip2.conf
find /etc/nginx/modules-enabled -xtype l -delete 2>/dev/null || true
cat > /etc/nginx/nginx.conf <<'NGINXMAIN_EOF'
user www-data;
worker_processes auto;
pid /run/nginx.pid;
events {
    worker_connections 4096;
    multi_accept on;
}
http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    server_tokens off;
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;
    gzip on;
    include /etc/nginx/conf.d/*.conf;
    include /etc/nginx/sites-enabled/*;
}
NGINXMAIN_EOF
rm -f /etc/nginx/sites-enabled/default /etc/nginx/sites-available/default
rm -f /etc/nginx/conf.d/xray.conf /etc/nginx/conf.d/grpc-tls.conf /etc/nginx/stream.conf
rm -f /etc/nginx/conf.d/web.conf /etc/nginx/conf.d/*.bak
rm -f /etc/haproxy/haproxy.cfg
systemctl stop haproxy 2>/dev/null || true
systemctl stop nginx 2>/dev/null || true
sed -i 's/listen 80;/listen 81;/g; s/listen \[::\]:80;/listen [::]:81;/g' /etc/nginx/conf.d/*.conf 2>/dev/null
cat > /etc/nginx/conf.d/xray.conf <<'NGINX_EOF'
server {
  listen 81 default_server;
  listen [::]:81 default_server;
  server_name _;
  root /var/www/html;
  index index.html index.htm;
  location / {
    try_files $uri $uri/ =404;
  }
}
NGINX_EOF
touch /etc/nginx/conf.d/grpc-tls.conf /etc/nginx/stream.conf
rm -fr /etc/systemd/system/xray.service
rm -fr /etc/systemd/system/xray.service.d
echo -e "[ ${green}INFO${NC} ] Setting waktu & install paket - OS26 FIX RAM2 CORE2 MAXCONN 10000"
apt update -y
apt install -y iptables iptables-persistent chrony curl socat xz-utils wget gnupg2 dnsutils lsb-release zip pwgen openssl netcat cron bash-completion ntpdate netcat-openbsd python3 dropbear 2>/dev/null || apt install -y chrony ntpdate netcat-openbsd python3 dropbear
timedatectl set-timezone Asia/Jakarta
grep -q "ClientAliveInterval" /etc/ssh/sshd_config || echo "ClientAliveInterval 30" >> /etc/ssh/sshd_config
sed -i 's/^#*ClientAliveInterval.*/ClientAliveInterval 30/' /etc/ssh/sshd_config
grep -q "ClientAliveCountMax" /etc/ssh/sshd_config || echo "ClientAliveCountMax 2880" >> /etc/ssh/sshd_config
sed -i 's/^#*ClientAliveCountMax.*/ClientAliveCountMax 2880/' /etc/ssh/sshd_config
grep -q "tcp_keepalive_time" /etc/sysctl.conf || echo "net.ipv4.tcp_keepalive_time = 30" >> /etc/sysctl.conf
grep -q "tcp_keepalive_intvl" /etc/sysctl.conf || echo "net.ipv4.tcp_keepalive_intvl = 10" >> /etc/sysctl.conf
grep -q "tcp_keepalive_probes" /etc/sysctl.conf || echo "net.ipv4.tcp_keepalive_probes = 10" >> /etc/sysctl.conf
sed -i 's/net.ipv4.tcp_keepalive_time.*/net.ipv4.tcp_keepalive_time = 30/' /etc/sysctl.conf
sed -i 's/net.ipv4.tcp_keepalive_intvl.*/net.ipv4.tcp_keepalive_intvl = 10/' /etc/sysctl.conf
sed -i 's/net.ipv4.tcp_keepalive_probes.*/net.ipv4.tcp_keepalive_probes = 10/' /etc/sysctl.conf
if [ -f /etc/default/dropbear ]; then
  sed -i 's/^NO_START=.*/NO_START=0/' /etc/default/dropbear
  grep -q "^NO_START=" /etc/default/dropbear || echo "NO_START=0" >> /etc/default/dropbear
  sed -i 's/^DROPBEAR_PORT=.*/DROPBEAR_PORT=109/' /etc/default/dropbear
  grep -q "^DROPBEAR_PORT=" /etc/default/dropbear || echo "DROPBEAR_PORT=109" >> /etc/default/dropbear
  sed -i '/^DROPBEAR_EXTRA_ARGS=/d' /etc/default/dropbear
  echo 'DROPBEAR_EXTRA_ARGS="-I 0"' >> /etc/default/dropbear
fi
sysctl -p 2>/dev/null || true
sysctl -p /etc/sysctl.d/99-optimasi.conf 2>/dev/null || true
systemctl restart ssh dropbear 2>/dev/null || true
timedatectl set-ntp true 2>/dev/null
systemctl enable systemd-timesyncd 2>/dev/null; systemctl restart systemd-timesyncd 2>/dev/null || systemctl restart chrony 2>/dev/null || true
ntpdate pool.ntp.org 2>/dev/null || true
systemctl enable chrony 2>/dev/null || true
systemctl restart chrony 2>/dev/null || true
echo -e "[ ${green}INFO${NC} ] Downloading Xray core"
domainSock_dir="/run/xray"; [ -d $domainSock_dir ] || mkdir $domainSock_dir
chown www-data:www-data $domainSock_dir
mkdir -p /var/log/xray /etc/xray /home/vps/public_html
chown -R www-data:www-data /var/log/xray /etc/xray
touch /var/log/xray/access.log /var/log/xray/error.log
mkdir -p /root/.acme.sh
curl https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
chmod +x /root/.acme.sh/acme.sh
/root/.acme.sh/acme.sh --upgrade --auto-upgrade
/root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
systemctl stop haproxy nginx 2>/dev/null; sleep 1
rm -rf /root/.acme.sh/${domain}_ecc
/root/.acme.sh/acme.sh --issue -d $domain --standalone -k ec-384 --force
~/.acme.sh/acme.sh --install-cert -d $domain --ecc --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key
if [ ! -s /etc/xray/xray.crt ] || [ ! -s /etc/xray/xray.key ]; then
  echo "❌ CERT GAGAL! Cek domain $domain wes ngarah neng IP VPS urung"
  exit 1
fi
chown www-data:www-data /etc/xray/xray.crt /etc/xray/xray.key
chmod 640 /etc/xray/xray.key; chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem; chmod 640 /etc/haproxy/xray.pem
cat > /usr/local/bin/ssl_renew.sh <<'RENEW_EOF'
#!/bin/bash
systemctl stop haproxy
"/root/.acme.sh"/acme.sh --cron --home "/root/.acme.sh" &> /root/renew_ssl.log
DOMAIN=$(cat /etc/xray/domain 2>/dev/null)
[ -n "$DOMAIN" ] && "/root/.acme.sh"/acme.sh --install-cert -d $DOMAIN --ecc --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key
chown www-data:www-data /etc/xray/xray.crt /etc/xray/xray.key
chmod 640 /etc/xray/xray.key; chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem; chmod 640 /etc/haproxy/xray.pem
systemctl start haproxy; systemctl restart xray haproxy
RENEW_EOF
chmod +x /usr/local/bin/ssl_renew.sh
if ! grep -q 'ssl_renew.sh' /var/spool/cron/crontabs/root; then (crontab -l; echo "0 0 */5 * * /usr/local/bin/ssl_renew.sh") | crontab; fi
echo -e "${green}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${green}║ ARYA - XRAY HAPROXY WS + GRPC - OS26 SWAP2G LOS 10000 ║${NC}"
echo -e "${green}╚══════════════════════════════════════════════════════╝${NC}"
mkdir -p /usr/bin/xray /etc/xray /usr/local/etc/xray
vless=10001; vmess=10002; trojanws=10003
vlessgrpc=10005; vmessgrpc=10006; trojangrpc=10007; xraymain=8443
echo "VLESS WS   : $vless" > /etc/xray/port.conf
echo "VMESS WS   : $vmess" >> /etc/xray/port.conf
echo "TROJAN WS  : $trojanws" >> /etc/xray/port.conf
echo "VLESS GRPC : $vlessgrpc" >> /etc/xray/port.conf
echo "VMESS GRPC : $vmessgrpc" >> /etc/xray/port.conf
echo "TROJAN GRPC: $trojangrpc" >> /etc/xray/port.conf
echo "XRAY MAIN  : $xraymain" >> /etc/xray/port.conf
echo "SSH WS     : 700" >> /etc/xray/port.conf
if ! bash -c "$(curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install; then echo "❌ Instalasi Xray gagal."; exit 1; fi
rm -rf /etc/systemd/system/xray.service.d
mkdir -p /var/lib/haproxy /etc/haproxy/errors /run/haproxy
chown haproxy:haproxy /var/lib/haproxy /run/haproxy
cat > /usr/local/bin/ws-stunnel <<'PYEOF'
#!/usr/bin/env python3
import socket, threading, select
LISTEN = ('127.0.0.1', 700)
TARGET = ('127.0.0.1', 109)
# Response persis Python2 lawas, iki sing gawe bug universal
RESPONSE = b'HTTP/1.1 101 <b><font color="green">Direct By Nbc-Group</font></b>\r\n\r\nContent-Length: 104857600000\r\n\r\n'
def forward(a, b, first=b""):
    try:
        if first: b.sendall(first)
        while True:
            r, _, _ = select.select([a, b], [], [])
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
def find_header(data, name):
    for line in data.split(b"\r\n"):
        if line.lower().startswith(name.lower() + b":"):
            return line.split(b":", 1)[1].strip()
    return b""
def handle(client):
    try:
        client.settimeout(5)
        client.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        data = client.recv(16384)
        if not data:
            client.close(); return
        # Direct SSH tanpa payload
        if data.startswith(b"SSH-"):
            target = socket.create_connection(TARGET, timeout=5)
            client.settimeout(None); target.settimeout(None)
            forward(client, target, first=data)
            return
        # X-Real-Host koyo Python2, tapi mung oleh localhost ben ora dadi open proxy
        hostport = find_header(data, b"X-Real-Host")
        target = TARGET
        if hostport.startswith(b"127.0.0.1:") or hostport.startswith(b"localhost:"):
            try: target = ('127.0.0.1', int(hostport.rsplit(b":", 1)[1]))
            except: target = TARGET
        # X-Split: paket kedua dibuwang, persis Python2
        if find_header(data, b"X-Split"):
            try:
                client.settimeout(2)
                client.recv(16384)
            except: pass
        # Leftover sakwise header: mung diterusno nek SSH, liyane sisa payload dibuwang
        leftover = b""
        idx = data.find(b"\r\n\r\n")
        if idx != -1 and data[idx+4:].startswith(b"SSH-"):
            leftover = data[idx+4:]
        target_sock = socket.create_connection(target, timeout=5)
        client.sendall(RESPONSE)
        client.settimeout(None); target_sock.settimeout(None)
        target_sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        forward(client, target_sock, first=leftover)
    except:
        try: client.close()
        except: pass
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(LISTEN); s.listen(512)
print("ws-stunnel PY3 rasa PY2 700 -> 109", flush=True)
while True:
    c, _ = s.accept()
    threading.Thread(target=handle, args=(c,), daemon=True).start()
PYEOF
chmod +x /usr/local/bin/ws-stunnel
cat > /etc/systemd/system/ws-stunnel.service <<'SVC_EOF'
[Unit]
Description=WS-Stunnel PY3 rasa PY2 BUG UNIVERSAL 700 -> 109
After=network.target
[Service]
ExecStart=/usr/bin/python3 /usr/local/bin/ws-stunnel
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
SVC_EOF
systemctl daemon-reload
chmod +x /usr/local/bin/ws-stunnel
NBTHREAD=2
MAXCONN=10000
cat > /etc/haproxy/haproxy.cfg <<HAPROXY_EOF
global
    stats socket /run/haproxy/admin.sock mode 660 level admin expose-fd listeners
    stats timeout 30s
    tune.h2.initial-window-size 65535
    tune.ssl.default-dh-param 2048
    tune.bufsize 16384
    tune.maxrewrite 2048
    pidfile /run/haproxy.pid
    user haproxy
    group haproxy
    daemon
    nbthread $NBTHREAD
    maxconn 10000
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
    timeout http-keep-alive 24h
    timeout tunnel 24h
frontend multiport
    mode tcp
    bind *:222 tfo
    bind *:80 tfo
    bind *:55 tfo
    bind *:8080 tfo
    bind *:8880 tfo
    bind *:2082 tfo
    bind *:2086 tfo
    bind *:2095 tfo
    bind *:2052 tfo
    bind *:443 tfo
    bind *:2096 tfo
    bind *:2053 tfo
    bind *:2083 tfo
    maxconn 10000
    tcp-request inspect-delay 2s
    tcp-request content accept if HTTP
    tcp-request content accept if { req.ssl_hello_type 1 }
    acl is-vray-tcp req.hdr(Sec-WebSocket-Key) -m found
    acl is-delete payload(0,7) -m str "DELETE "
    acl is-patch payload(0,6) -m str "PATCH "
    use_backend ssh-ws-tcp if is-delete
    use_backend ssh-ws-tcp if is-patch
    use_backend ssh-ws-tcp if HTTP !is-vray-tcp
    use_backend recir_http if HTTP
    default_backend recir_https
frontend multiports
    mode http
    bind abns@haproxy-http accept-proxy tfo
    option http-keep-alive
    option accept-unsafe-violations-in-http-request
    option forwardfor
    http-request set-header X-Real-IP %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
    http-request set-header X-Forwarded-For %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
    maxconn 10000
    acl is-vless path_beg /vless
    acl is-vmess path_beg /vmess
    acl is-trojan-ws path_beg /trojan-ws
    acl is-trojan path_beg /trojan
    acl is-connect method CONNECT
    acl is-delete-patch method DELETE PATCH
    use_backend ssh-ws if is-delete-patch
    use_backend vless-ws if is-vless
    use_backend vmess-ws if is-vmess
    use_backend trojan-ws if is-trojan-ws
    use_backend trojan-ws if is-trojan
    use_backend ssh-ws if is-connect
    default_backend ssh-ws
frontend bug-sni-terminator
    mode tcp
    bind abns@haproxy-bug-sni accept-proxy ssl crt /etc/haproxy/xray.pem alpn http/1.1 tfo
    maxconn 10000
    tcp-request inspect-delay 2s
    tcp-request content accept if HTTP
    acl is-vray-bug req.hdr(Sec-WebSocket-Key) -m found
    acl is-ssh-payload payload(0,7) -m bin 5353482d322e30
    use_backend ssh-ws-tcp if is-ssh-payload
    use_backend recir_http if is-vray-bug
    use_backend ssh-ws-tcp if HTTP
    default_backend ssh-ws-tcp
frontend ssl
    mode tcp
    bind abns@haproxy-https accept-proxy tfo
    maxconn 10000
    tcp-request inspect-delay 2s
    tcp-request content capture req.ssl_sni len 100
    tcp-request content accept if { req.ssl_hello_type 1 }
    acl this_payload payload(0,7) -m bin 5353482d322e30
    acl sni-utama req_ssl_sni -i $domain
    acl sni-cdn req_ssl_sni -i cdn.$domain
    acl sni-ws req_ssl_sni -i ws.$domain
    acl sni-zoom req_ssl_sni -i zoom.us
    acl sni-zoom-sub req_ssl_sni -m end -i .zoom.us
    use_backend ssh-ws-tcp if this_payload
    use_backend recir_bug_sni if sni-utama
    use_backend recir_bug_sni if sni-cdn
    use_backend recir_bug_sni if sni-ws
    use_backend recir_bug_sni if sni-zoom
    use_backend recir_bug_sni if sni-zoom-sub
    default_backend recir_bug_sni
frontend grpc-in
    bind *:2087 ssl crt /etc/haproxy/xray.pem alpn h2,http/1.1
    mode http
    option http-keep-alive
    option forwardfor
    http-request set-header X-Real-IP %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
    http-request set-header X-Forwarded-For %[req.hdr(CF-Connecting-IP)] if { req.hdr(CF-Connecting-IP) -m found }
    maxconn 5000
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
    server loopback-for-http abns@haproxy-http send-proxy-v2 check maxconn 5000
backend recir_https
    mode tcp
    balance leastconn
    server loopback-for-https abns@haproxy-https send-proxy-v2 check maxconn 5000
backend recir_bug_sni
    mode tcp
    balance leastconn
    server loopback-for-bug abns@haproxy-bug-sni send-proxy-v2 check maxconn 5000
backend xray-main
    mode tcp
    balance leastconn
    server xray1 127.0.0.1:$xraymain send-proxy-v2 check maxconn 5000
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
    server ssh1 127.0.0.1:700 check maxconn 5000
backend nginx-bebas-tcp
    mode tcp
    balance leastconn
    timeout tunnel 24h
    timeout server 24h
    server nginx-tcp1 127.0.0.1:81
HAPROXY_EOF
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem
chown haproxy:haproxy /etc/haproxy/xray.pem; chmod 640 /etc/haproxy/xray.pem
haproxy -c -f /etc/haproxy/haproxy.cfg
uuid=$(grep -o '"id": *"[^"]*"' /etc/xray/config.json 2>/dev/null | head -n 1 | cut -d'"' -f4)
if [[ "$uuid" == "" ]]; then uuid=$(cat /proc/sys/kernel/random/uuid); fi
cat > /etc/xray/config.json <<XRAY_EOF
{
  "log" : {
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
          { "path": "/vless", "dest": $vless, "xver": 0 },
          { "path": "/vmess", "dest": $vmess, "xver": 0 },
          { "path": "/trojan-ws", "dest": $trojanws, "xver": 0 },
          { "path": "/vless-grpc", "dest": $vlessgrpc, "xver": 0 },
          { "path": "/vmess-grpc", "dest": $vmessgrpc, "xver": 0 },
          { "path": "/trojan-grpc", "dest": $trojangrpc, "xver": 0 },
          { "dest": 700 }
        ]
      },
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
      "streamSettings": {
        "network": "ws",
        "wsSettings": {
          "path": "/vmess"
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
      "sniffing": {"enabled": true, "destOverride": ["http","tls","quic"], "routeOnly": true},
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
mkdir -p /var/log/xray /etc/xray; touch /var/log/xray/access.log /var/log/xray/error.log
chown -R www-data:www-data /var/log/xray /etc/xray; chmod 755 /var/log/xray; chmod 644 /var/log/xray/*.log
chown www-data:www-data /etc/xray/xray.crt /etc/xray/xray.key; chmod 640 /etc/xray/xray.key; chmod 644 /etc/xray/xray.crt
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem; chown haproxy:haproxy /etc/haproxy/xray.pem; chmod 640 /etc/haproxy/xray.pem
touch /etc/nginx/stream.conf /etc/nginx/conf.d/grpc-tls.conf 2>/dev/null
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
sed -i '/net.core.somaxconn/d; /net.core.netdev_max_backlog/d; /net.ipv4.tcp_fastopen/d' /etc/sysctl.conf
sysctl -p 2>/dev/null || true
sysctl -p /etc/sysctl.d/99-optimasi.conf 2>/dev/null || true
crontab -l 2>/dev/null | grep -v "sleep 15 && systemctl restart haproxy" | crontab -
systemctl daemon-reload
systemctl enable xray haproxy nginx ws-stunnel 2>/dev/null
nginx -t && systemctl restart nginx; sleep 1; systemctl restart xray haproxy ws-stunnel 2>/dev/null; sleep 2
systemctl restart dropbear 2>/dev/null; sleep 1
ss -tlnp | grep -E '109|700|81' || echo "⚠️ DROPBEAR 109 / WS 700 / NGINX 81 GAGAL!"
echo -e "[ ${GREEN}ok${NC} ] STATUS: XRAY=$(systemctl is-active xray) HAPROXY=$(systemctl is-active haproxy) NGINX=$(systemctl is-active nginx) WS-STUNNEL=$(systemctl is-active ws-stunnel) DROPBEAR_PORT=$(grep DROPBEAR_PORT /etc/default/dropbear)"
nginx -t
sysctl net.ipv4.tcp_keepalive_time fs.file-max net.core.somaxconn
grep -c set_keepalive /usr/local/bin/ws-stunnel || echo "OK: ws-stunnel tanpa keepalive Python"
DOMAIN=$(cat /etc/xray/domain 2>/dev/null)
curl -s -o /dev/null -w "VLESS 80: %{http_code} (101=bener)\n" -m 5 http://127.0.0.1:80/vless -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" -H "Sec-WebSocket-Version: 13"
curl -s -o /dev/null -w "VMESS 80: %{http_code} (101=bener)\n" -m 5 http://127.0.0.1:80/vmess -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" -H "Sec-WebSocket-Version: 13"
curl -sk -o /dev/null -w "VLESS 443: %{http_code} (101=bener)\n" -m 5 https://$DOMAIN/vless -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" -H "Sec-WebSocket-Version: 13"
curl -sk -o /dev/null -w "VMESS 443: %{http_code} (101=bener)\n" -m 5 https://$DOMAIN/vmess -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" -H "Sec-WebSocket-Version: 13"
curl -s -o /dev/null -w "NGINX 81: %{http_code} (200/404=bener)\n" -m 3 http://127.0.0.1:81/
cat /etc/xray/port.conf
crontab -l 2>/dev/null | grep -v 'fix-menu.sh' | crontab -
rm -f /root/fix-menu.sh /root/cek-haproxy.sh /root/cek-bener.sh
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/00-limit.conf <<'JOURNAL_EOF'
[Journal]
SystemMaxUse=100M
SystemKeepFree=500M
MaxRetentionSec=2day
JOURNAL_EOF
systemctl restart systemd-journald
(crontab -l 2>/dev/null | grep -v "journalctl --vacuum"; echo "0 3 * * * journalctl --vacuum-size=100M >/dev/null 2>&1; truncate -s 0 /var/log/xray/*.log 2>/dev/null") | crontab -
journalctl --vacuum-size=100M >/dev/null 2>&1 || true
echo "SNIFFING: $(grep -c '"sniffing"' /etc/xray/config.json) inbound (kudune 7) - TORRENT DIBLOKIR"
echo "WES SEMPURNA - OS26 SWAP 2GB - NO MULTIPATH - 443 http/1.1 LOS 10000 - LOS 24JAM - DROPBEAR 109 - WS LAWAS TANPA KEEPALIVE - OPTIMASI UNIVERSAL - NGINX FIX GEOIP2 - TORRENT BLOCK"