#!/bin/bash
# Quick Setup - FINAL FIX OS 22 (keepalive 60 + ip_forward 1 + stunnel cert domain)
# Gari pasang tok

clear
export DEBIAN_FRONTEND=noninteractive
MYIP=$(curl -sS ifconfig.me)
NET=$(ip -o -4 route show to default | awk '{print $5}')
source /etc/os-release

# --- PAM ---
wget -q -O /etc/pam.d/common-password "https://raw.githubusercontent.com/kayu55/aku/main/tools/password"
chmod +x /etc/pam.d/common-password
cd

# --- Hapus ws-stunnel dobel ---
systemctl stop ws-stunnel 2>/dev/null || true
rm -f /usr/local/bin/ws-stunnel /etc/systemd/system/ws-stunnel.service
systemctl daemon-reload >/dev/null 2>&1

# --- rc-local service ---
cat > /etc/systemd/system/rc-local.service <<-END
[Unit]
Description=/etc/rc.local
ConditionPathExists=/etc/rc.local
[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
SysVStartPriority=99
[Install]
WantedBy=multi-user.target
END

# --- Time + SSH ---
ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
sed -i 's/AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6 2>/dev/null || true

# --- BadVPN ---
pkill -9 badvpn-udpgw 2>/dev/null || true
screen -XS badvpn quit 2>/dev/null || true
wget -q -O /usr/bin/badvpn-udpgw "https://raw.githubusercontent.com/kayu55/aku/main/tools/newudpgw"
chmod +x /usr/bin/badvpn-udpgw

# --- SSH Config (anti dobel) ---
grep -q "^Port 2253" /etc/ssh/sshd_config || sed -i '/^Port 22/a Port 2253' /etc/ssh/sshd_config
grep -q "^Port 40000" /etc/ssh/sshd_config || echo "Port 40000" >> /etc/ssh/sshd_config
grep -q "^X11Forwarding yes" /etc/ssh/sshd_config || echo "X11Forwarding yes" >> /etc/ssh/sshd_config
grep -q "^AllowTcpForwarding yes" /etc/ssh/sshd_config || echo "AllowTcpForwarding yes" >> /etc/ssh/sshd_config
grep -q "^PermitRootLogin yes" /etc/ssh/sshd_config || echo "PermitRootLogin yes" >> /etc/ssh/sshd_config
grep -q "^PubkeyAuthentication yes" /etc/ssh/sshd_config || echo "PubkeyAuthentication yes" >> /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/g' /etc/ssh/sshd_config
grep -q "^PasswordAuthentication yes" /etc/ssh/sshd_config || echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config
grep -q "^Banner /etc/issue.net" /etc/ssh/sshd_config || echo "Banner /etc/issue.net" >> /etc/ssh/sshd_config

# --- Dropbear ---
sed -i 's/NO_START=1/NO_START=0/g' /etc/default/dropbear
sed -i 's/DROPBEAR_PORT=22/DROPBEAR_PORT=143/g' /etc/default/dropbear
sed -i 's/DROPBEAR_EXTRA_ARGS=/DROPBEAR_EXTRA_ARGS="-p 109"/g' /etc/default/dropbear
grep -q "/bin/false" /etc/shells || echo "/bin/false" >> /etc/shells
grep -q "/usr/sbin/nologin" /etc/shells || echo "/usr/sbin/nologin" >> /etc/shells
wget -q -O /etc/issue.net "https://raw.githubusercontent.com/kayu55/aku/main/ssh/issue.net"
chmod +x /etc/issue.net
sed -i 's@DROPBEAR_BANNER=""@DROPBEAR_BANNER="/etc/issue.net"@g' /etc/default/dropbear

# --- STUNNEL4 FINAL (cert domain, ojo localhost) ---
systemctl stop stunnel4 2>/dev/null || true
pkill -9 stunnel 2>/dev/null || true
sleep 1
update-rc.d stunnel4 disable 2>/dev/null || true
chmod -x /etc/init.d/stunnel4 2>/dev/null || true
apt update -y
DEBIAN_FRONTEND=noninteractive apt install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" stunnel4

if [ -f /etc/default/stunnel4 ]; then
  sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4
  grep -q "ENABLED=1" /etc/default/stunnel4 || echo "ENABLED=1" >> /etc/default/stunnel4
  grep -q 'FILES=' /etc/default/stunnel4 || echo 'FILES="/etc/stunnel/stunnel.conf"' >> /etc/default/stunnel4
  sed -i 's|^FILES=.*|FILES="/etc/stunnel/stunnel.conf"|' /etc/default/stunnel4
fi
mkdir -p /etc/stunnel
# Pakai cert domain nek ono, nek gak ono gawe self-signed CN=domain (dudu localhost)
if [ -f /etc/xray/xray.crt ] && [ -f /etc/xray/xray.key ]; then
  cp /etc/xray/xray.crt /etc/stunnel/stunnel.pem
  cat /etc/xray/xray.key >> /etc/stunnel/stunnel.pem
else
  openssl req -x509 -nodes -days 3650 -newkey rsa:2048 -keyout /etc/stunnel/stunnel.pem -out /etc/stunnel/stunnel.pem -subj "/CN=ify2.aryablitar.my.id" 2>/dev/null
fi
chmod 600 /etc/stunnel/stunnel.pem

cat > /etc/stunnel/stunnel.conf <<-END
pid = /var/run/stunnel4.pid
cert = /etc/stunnel/stunnel.pem
key = /etc/stunnel/stunnel.pem
client = no
socket = a:SO_REUSEADDR=1
socket = l:TCP_NODELAY=1
socket = r:TCP_NODELAY=1
foreground = yes
[dropbear-447]
accept = 447
connect = 127.0.0.1:109
[dropbear-444]
accept = 444
connect = 127.0.0.1:143
[openssh-445]
accept = 445
connect = 127.0.0.1:22
[openssh-777]
accept = 777
connect = 127.0.0.1:2253
END

cat > /etc/systemd/system/stunnel4.service <<-END
[Unit]
Description=Stunnel4 TLS Tunnel
After=network-online.target haproxy.service
Wants=network-online.target
[Service]
Type=simple
ExecStartPre=/bin/sleep 5
ExecStart=/usr/bin/stunnel4 /etc/stunnel/stunnel.conf
ExecReload=/bin/kill -HUP \$MAINPID
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
END
(crontab -l 2>/dev/null | grep -v stunnel4; echo "@reboot sleep 15 && systemctl restart stunnel4") | crontab - 2>/dev/null || true
systemctl daemon-reload
systemctl enable stunnel4
systemctl restart stunnel4
sleep 2
systemctl status stunnel4 --no-pager | head -n 10
ss -tlnp | grep -E '444|445|447|777' || echo "Cek port stunnel4"

# --- BBR + SYSCTL FIX OS 22 (IKI INTINE) ---
Add_To_New_Line(){
  if [ "$(tail -n1 $1 | wc -l)" == "0" ]; then echo "" >> "$1"; fi
  echo "$2" >> "$1"
}
Check_And_Add_Line(){
  if [ -z "$(cat "$1" | grep -F "$2")" ]; then Add_To_New_Line "$1" "$2"; fi
}
# Hapus keepalive lawas 1200 ben gak balek
sed -i '/tcp_keepalive_time/d' /etc/sysctl.conf
sed -i '/tcp_keepalive_intvl/d' /etc/sysctl.conf
sed -i '/tcp_keepalive_probes/d' /etc/sysctl.conf
sed -i '/net.ipv4.ip_forward/d' /etc/sysctl.conf

modprobe tcp_bbr 2>/dev/null || true
grep -q "tcp_bbr" /etc/modules-load.d/modules.conf 2>/dev/null || echo "tcp_bbr" >> /etc/modules-load.d/modules.conf
Check_And_Add_Line "/etc/security/limits.conf" "* soft nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "* hard nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "root soft nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "root hard nofile 51200"
Check_And_Add_Line "/etc/sysctl.conf" "fs.file-max = 51200"
Check_And_Add_Line "/etc/sysctl.conf" "net.core.default_qdisc = fq"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_congestion_control = bbr"
Check_And_Add_Line "/etc/sysctl.conf" "net.core.rmem_max = 67108864"
Check_And_Add_Line "/etc/sysctl.conf" "net.core.wmem_max = 67108864"
Check_And_Add_Line "/etc/sysctl.conf" "net.core.netdev_max_backlog = 250000"
Check_And_Add_Line "/etc/sysctl.conf" "net.core.somaxconn = 4096"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_syncookies = 1"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_tw_reuse = 1"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_fin_timeout = 30"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_keepalive_time = 60"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_keepalive_intvl = 10"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_keepalive_probes = 6"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.ip_forward = 1"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.ip_local_port_range = 10000 65000"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_max_syn_backlog = 8192"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_max_tw_buckets = 5000"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_fastopen = 3"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_mem = 25600 51200 102400"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_rmem = 4096 87380 67108864"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_wmem = 4096 65536 67108864"
Check_And_Add_Line "/etc/sysctl.conf" "net.ipv4.tcp_mtu_probing = 1"
sysctl -p

# --- Swap ---
swapoff /swapfile 2>/dev/null || true
rm -f /swapfile
fallocate -l 1G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=1024
chmod 0600 /swapfile
mkswap /swapfile
swapon /swapfile
grep -q "^/swapfile" /etc/fstab || echo "/swapfile swap swap defaults 0 0" >> /etc/fstab

# --- Fail2ban + Anti Torrent ---
apt -y install fail2ban
systemctl enable --now fail2ban
iptables -A FORWARD -p tcp --dport 6881:6889 -j DROP 2>/dev/null || true
iptables -A FORWARD -p udp --dport 6881:6889 -j DROP 2>/dev/null || true
iptables -A FORWARD -p tcp --dport 6969 -j DROP 2>/dev/null || true
iptables -A FORWARD -p udp --dport 6969 -j DROP 2>/dev/null || true
iptables-save > /etc/iptables.up.rules 2>/dev/null || true
netfilter-persistent save 2>/dev/null || true

# --- rc.local FINAL (mung 1x, ojo ditimpa maneh) ---
cat > /etc/rc.local <<'EOF'
#!/bin/sh -e
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7100 --max-clients 1000
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7200 --max-clients 1000
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000
exit 0
EOF
chmod +x /etc/rc.local
systemctl enable rc-local
systemctl restart rc-local

# --- Restart service ---
/etc/init.d/cron restart 2>/dev/null || true
/etc/init.d/ssh restart 2>/dev/null || true
/etc/init.d/dropbear restart 2>/dev/null || true
/etc/init.d/fail2ban restart 2>/dev/null || true
systemctl restart stunnel4 2>/dev/null || true
pkill badvpn-udpgw 2>/dev/null || true; sleep 1
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7100 --max-clients 1000
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7200 --max-clients 1000
screen -dmS badvpn badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000
history -c
echo "unset HISTFILE" >> /etc/profile
echo "SSH & OVPN install successfully - FIX OS 22 DONE"