#!/bin/bash
# =========================================
# Quick Setup | Script Setup Manager
# Edition : Stable Edition - FINAL FIX BadVPN + Torrent SSH WS Dropbear 109
# (C) Copyright 2027
# FIX OS 24: Dropbear sed gagal -> cat > timpa total
# FIX OS 24: Key DSS ilang -> gawe manual
# FIX OS 24: Port 22 rebutan sshd -> Dropbear 143/109/69 tok
# FIX OS 24: init.d -> systemctl
# FIX FINAL BadVPN: ; ngeblok mung 7100 tok -> & + badvpn-run.sh + Type=simple
# FIX BADVPN FINAL 24-Des-2026: siji service + badvpn-run.sh -> telung service pisah badvpn7100/7200/7300, max-clients 500, max-connections-for-client 10. Sing mati urip dewe, ora ngenteni pkill.
# FIX BANNER: /etc/default/dropbear ORA diwoco systemd -> gawe override -b /etc/issue.net
# FIX BANNER: issue.net didownload neng ngarep, ojo di-rm neng ngisor
# FIX BANNER FINAL: Link GitHub ditulis dewe neng BANNER_URL, auto lari GitHub, cat /etc/issue.net kanggo cek
# FIX SYSLOG 15G/38G: BadVPN error mlebu syslog -> >/dev/null + rsyslog filter + logrotate 100M
# FIX OS 26: rc-local FAILED -> netfilter-persistent ora enek, systemd galak, SysVStartPriority dibuang
# FIX OS 26 FINAL 20-Des-2026: rc.local OJO restart service! restart netfilter-persistent/badvpn/stunnel neng rc.local = boot nyantol, SSH ora kebuka bar reboot jam 5. Saiki rc.local mung iptables + disable ipv6 tok, nganggo -C ben ora numpuk. Service urip lewat systemd tok.
# FIX OS 26 BBR 20-Des-2026: BBR OFF terus mergo nulis neng /etc/sysctl.conf kalah karo /etc/sysctl.d/* fq_codel. Saiki BBR neng /etc/sysctl.d/99-bbr.conf + /etc/modules-load.d/bbr.conf + sysctl --system. Instal langsung ON.
# FIX TORRENT SSH WS: FORWARD tok ora kenek SSH WS Dropbear 109. Saiki OUTPUT + FORWARD string match BitTorrent protocol + info_hash + DHT.
# =========================================

clear
BIBlack='\033[1;90m'
BIRed='\033[1;91m'
BIGreen='\033[1;92m'
BIYellow='\033[1;93m'
BIBlue='\033[1;94m'
BIPurple='\033[1;95m'
BICyan='\033[1;96m'
BIWhite='\033[1;97m'
UWhite='\033[4;37m'
On_IPurple='\033[0;105m'
On_IRed='\033[0;101m'
IBlack='\033[0;90m'
IRed='\033[0;91m'
IGreen='\033[0;92m'
IYellow='\033[0;93m'
IBlue='\033[0;94m'
IPurple='\033[0;95m'
ICyan='\033[0;96m'
IWhite='\033[0;97m'
NC='\e[0m'

export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export BLUE='\033[0;34m'
export PURPLE='\033[0;35m'
export CYAN='\033[0;36m'
export LIGHT='\033[0;37m'
export NC='\033[0m'

export EROR="[${RED} EROR ${NC}]"
export INFO="[${YELLOW} INFO ${NC}]"
export OKEY="[${GREEN} OKEY ${NC}]"
export PENDING="[${YELLOW} PENDING ${NC}]"
export SEND="[${YELLOW} SEND ${NC}]"
export RECEIVE="[${YELLOW} RECEIVE ${NC}]"

export BOLD="\e[1m"
export WARNING="${RED}\e[5m"
export UNDERLINE="\e[4m"

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
MYIP=$(curl -sS ifconfig.me);
MYIP2="s/xxxxxxxxx/$MYIP/g";
NET=$(ip -o $ANU -4 route show to default | awk '{print $5}');
source /etc/os-release
ver=$VERSION_ID

BANNER_URL="https://raw.githubusercontent.com/kayu55/hapro/main/issue.net"

country=ID
state=Indonesia
locality=Indonesia
organization=JawaTimur
organizationalunit=Udanawu
commonname=AryaBlitar081931615811
email=setyaaries9@gmail.com

wget -q -O /etc/pam.d/common-password "https://raw.githubusercontent.com/kayu55/aku/main/tools/password"
chmod +x /etc/pam.d/common-password
cd
clear
systemctl stop ws-stunnel 2>/dev/null || true
rm -f /usr/local/bin/ws-stunnel /etc/systemd/system/ws-stunnel.service
systemctl daemon-reload >/dev/null 2>&1
clear
cd

# =========================================
# FIX OS 26: RC-LOCAL - WAJIB NENG NDUWUR
# =========================================
echo -e "[ ${GREEN}INFO${NC} ] Fix rc-local for OS 26..."
apt update -qq
DEBIAN_FRONTEND=noninteractive apt install -y -qq -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" iptables-persistent netfilter-persistent

cat > /etc/systemd/system/rc-local.service <<-END
[Unit]
Description=/etc/rc.local Compatibility
ConditionPathExists=/etc/rc.local
After=network.target
[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
[Install]
WantedBy=multi-user.target
END

cat > /etc/rc.local <<-END
#!/bin/sh -e
# rc.local
# By default this script does nothing.
exit 0
END

chmod +x /etc/rc.local
echo -e "
"
date
echo ""
sleep 1
echo -e "[ ${green}INFO${NC} ] Checking... "
sleep 2
sleep 1
echo -e "[ ${green}INFO$NC ] Enable system rc local"
systemctl enable rc-local >/dev/null 2>&1
systemctl start rc-local.service >/dev/null 2>&1

sleep 1
echo -e "[ ${green}INFO$NC ] Disable ipv6"
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6 >/dev/null 2>&1

sleep 1
echo -e "[ ${green}INFO$NC ] Set zona local time to Asia/Jakarta GMT+7"
ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
sed -i 's/AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config

echo -e "[ ${green}INFO$NC ] Settings banner - Auto dari GitHub"
rm -f /etc/issue.net
wget --no-cache -q -O /etc/issue.net "https://raw.githubusercontent.com/kayu55/hapro/main/issue.net?v=$RANDOM"
chmod 644 /etc/issue.net
echo "--- Isi /etc/issue.net ---"
cat /etc/issue.net

# =========================================
# BADVPN - FIX FINAL TELUNG SERVICE 50/10 + FIX SYSLOG 15G
# =========================================
cd
echo -e "[ ${green}INFO$NC ] Installing badvpn for game support..."
apt install -y screen >/dev/null 2>&1
systemctl disable --now badvpn badvpn7100 badvpn7200 badvpn7300 2>/dev/null || true
pkill -9 badvpn-udpgw 2>/dev/null || true
pkill -9 SCREEN 2>/dev/null || true
screen -wipe 2>/dev/null || true
sleep 1
wget -q -O /usr/bin/badvpn-udpgw "https://raw.githubusercontent.com/kayu55/aku/main/tools/newudpgw"
chmod +x /usr/bin/badvpn-udpgw
rm -f /etc/systemd/system/badvpn.service /usr/local/bin/badvpn-run.sh
for p in 7100 7200 7300; do cat > /etc/systemd/system/badvpn${p}.service <<EOF
[Unit]
Description=BadVPN UDPGW $p
After=network.target
[Service]
Type=simple
ExecStart=/usr/bin/badvpn-udpgw --listen-addr 127.0.0.1:$p --max-clients 500 --max-connections-for-client 10
Restart=always
RestartSec=3
StandardOutput=null
StandardError=null
[Install]
WantedBy=multi-user.target
EOF
done
cat > /etc/rsyslog.d/10-badvpn.conf <<'EOF'
:msg, contains, "badvpn" stop
:msg, contains, "BConnection" stop
:msg, contains, "udpgw" stop
EOF
cat > /etc/logrotate.d/rsyslog <<'EOF'
/var/log/syslog
{
  rotate 3
  size 100M
  missingok
  notifempty
  compress
  delaycompress
}
EOF
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/00-limit.conf <<'EOF'
[Journal]
SystemMaxUse=100M
SystemKeepFree=500M
EOF
systemctl restart rsyslog 2>/dev/null || true
systemctl restart systemd-journald 2>/dev/null || true
systemctl daemon-reload >/dev/null 2>&1
systemctl enable badvpn7100 badvpn7200 badvpn7300 --now >/dev/null 2>&1
systemctl restart badvpn7100 badvpn7200 badvpn7300 >/dev/null 2>&1

# =========================================
# SSH - FIX OS 24
# =========================================
echo -e "[ ${green}INFO$NC ] Settings SSH - FIX OS 24"
sed -i '/^Port /d' /etc/ssh/sshd_config
sed -i '/^Banner/d; /^#Banner/d' /etc/ssh/sshd_config
cat >> /etc/ssh/sshd_config <<'EOF'
Port 22
Port 2253
Port 40000
X11Forwarding yes
AllowTcpForwarding yes
PermitRootLogin yes
PubkeyAuthentication yes
PasswordAuthentication yes
Banner /etc/issue.net
EOF
sshd -t
systemctl daemon-reload >/dev/null 2>&1
systemctl restart ssh >/dev/null 2>&1

sleep 1
echo -e "[ ${green}INFO$NC ] Settings Dropbear - FIX OS 24 + Banner"
DEBIAN_FRONTEND=noninteractive apt install -y dropbear
mkdir -p /etc/dropbear
[ -f /etc/dropbear/dropbear_dss_host_key ] || dropbearkey -t dss -f /etc/dropbear/dropbear_dss_host_key
[ -f /etc/dropbear/dropbear_rsa_host_key ] || dropbearkey -t rsa -f /etc/dropbear/dropbear_rsa_host_key
[ -f /etc/dropbear/dropbear_ecdsa_host_key ] || dropbearkey -t ecdsa -f /etc/dropbear/dropbear_ecdsa_host_key
cat > /etc/default/dropbear <<'EOF'
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109 -p 69 -p 143"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RSAKEY="/etc/dropbear/dropbear_rsa_host_key"
DROPBEAR_DSSKEY="/etc/dropbear/dropbear_dss_host_key"
DROPBEAR_ECDSAKEY="/etc/dropbear/dropbear_ecdsa_host_key"
DROPBEAR_RECEIVE_WINDOW=65536
EOF
mkdir -p /etc/systemd/system/dropbear.service.d
cat > /etc/systemd/system/dropbear.service.d/banner.conf <<'EOF'
[Service]
ExecStart=
ExecStart=/usr/sbin/dropbear -F -E -b /etc/issue.net -p 143 -W 65536 -p 109 -p 69 -p 143
EOF
killall -9 dropbear 2>/dev/null || true
sleep 2
systemctl reset-failed dropbear 2>/dev/null || true
systemctl daemon-reload >/dev/null 2>&1
systemctl enable dropbear >/dev/null 2>&1
systemctl restart dropbear >/dev/null 2>&1
cekker=$(cat /etc/shells | grep -w "/bin/false")
if [[ "$cekker" = "/bin/false" ]];then
echo -ne
else
echo "/bin/false" >> /etc/shells
echo "/usr/sbin/nologin" >> /etc/shells
fi

echo -e "[ ${green}INFO$NC ] Installing Stunnel4 Final..."
systemctl stop stunnel4 2>/dev/null || true
systemctl stop stunnel5 2>/dev/null || true
systemctl disable stunnel5 2>/dev/null || true
pkill -9 stunnel 2>/dev/null || true
sleep 2
rm -rf /root/stunnel /root/stunnel5.zip /etc/stunnel5 /etc/systemd/system/stunnel5.service /etc/init.d/stunnel5 /usr/local/bin/stunnel5 2>/dev/null || true
update-rc.d stunnel4 disable 2>/dev/null || true
chmod -x /etc/init.d/stunnel4 2>/dev/null || true
if command -v apt-get >/dev/null 2>&1; then
  apt update -y
  DEBIAN_FRONTEND=noninteractive apt install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" stunnel4
elif command -v dnf >/dev/null 2>&1; then
  dnf install -y stunnel
elif command -v yum >/dev/null 2>&1; then
  yum install -y stunnel
elif command -v apk >/dev/null 2>&1; then
  apk add stunnel
elif command -v pacman >/dev/null 2>&1; then
  pacman -S --noconfirm stunnel
elif command -v zypper >/dev/null 2>&1; then
  zypper install -y stunnel
fi
if [ -f /etc/default/stunnel4 ]; then
  sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4
  grep -q "ENABLED=1" /etc/default/stunnel4 || echo "ENABLED=1" >> /etc/default/stunnel4
  grep -q 'FILES=' /etc/default/stunnel4 || echo 'FILES="/etc/stunnel/stunnel.conf"' >> /etc/default/stunnel4
  sed -i 's|^FILES=.*|FILES="/etc/stunnel/stunnel.conf"|' /etc/default/stunnel4
fi
mkdir -p /etc/stunnel
openssl req -x509 -nodes -days 3650 -newkey rsa:2048 -keyout /etc/stunnel/stunnel.pem -out /etc/stunnel/stunnel.pem -subj "/CN=localhost" 2>/dev/null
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
systemctl daemon-reload >/dev/null 2>&1
systemctl enable stunnel4 >/dev/null 2>&1
pkill -9 stunnel 2>/dev/null || true
sleep 2
systemctl restart stunnel4 >/dev/null 2>&1
sleep 3
systemctl status stunnel4 --no-pager | head -n 10
ss -tlnp | grep -E '444|445|447|777' || echo "Cek port stunnel4"

sleep 1
echo -e "[ ${green}INFO$NC ] Install bbr - FIX OS 26"
Add_To_New_Line(){
	if [ "$(tail -n1 $1 | wc -l)" == "0"  ];then
		echo "" >> "$1"
	fi
	echo "$2" >> "$1"
}
Check_And_Add_Line(){
	if [ -z "$(cat "$1" | grep "$2")" ];then
		Add_To_New_Line "$1" "$2"
	fi
}
Install_BBR(){
echo "#############################################"
echo "Install TCP_BBR - FIX OS 26..."
modprobe tcp_bbr 2>/dev/null || true
echo "tcp_bbr" > /etc/modules-load.d/bbr.conf
sed -i '/tcp_congestion_control/d; /default_qdisc/d' /etc/sysctl.conf 2>/dev/null || true
sed -i '/tcp_congestion_control/d; /default_qdisc/d' /etc/sysctl.d/*.conf 2>/dev/null || true
cat > /etc/sysctl.d/99-bbr.conf <<'BBR_EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.ipv4.tcp_fastopen = 3
BBR_EOF
sysctl --system >/dev/null 2>&1 || sysctl -p >/dev/null 2>&1 || true
sysctl -w net.core.default_qdisc=fq >/dev/null 2>&1 || true
sysctl -w net.ipv4.tcp_congestion_control=bbr >/dev/null 2>&1 || true
if [ "$(sysctl -n net.ipv4.tcp_congestion_control)" = "bbr" ] && [ -n "$(lsmod | grep tcp_bbr)" ]; then
	echo "TCP_BBR Install Success - ON (bbr/fq)."
else
	echo "Gagal menginstall TCP_BBR - cek: sysctl net.ipv4.tcp_congestion_control"
fi
echo "#############################################"
}
Optimize_Parameters(){
echo "#############################################"
echo "Optimasi Parameters..."
Check_And_Add_Line "/etc/security/limits.conf" "* soft nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "* hard nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "root soft nofile 51200"
Check_And_Add_Line "/etc/security/limits.conf" "root hard nofile 51200"
cat > /etc/sysctl.d/99-optimasi.conf <<'OPT_EOF'
fs.file-max = 51200
net.core.rmem_max = 67108864
net.core.wmem_max = 67108864
net.core.netdev_max_backlog = 250000
net.core.somaxconn = 4096
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 30
net.ipv4.tcp_keepalive_time = 60
net.ipv4.ip_local_port_range = 10000 65000
net.ipv4.tcp_max_syn_backlog = 8192
net.ipv4.tcp_max_tw_buckets = 5000
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_mem = 25600 51200 102400
net.ipv4.tcp_rmem = 4096 87380 67108864
net.ipv4.tcp_wmem = 4096 65536 67108864
net.ipv4.tcp_mtu_probing = 1
OPT_EOF
sysctl --system >/dev/null 2>&1 || true
echo "Optimasi Parameters Selesai."
echo "#############################################"
}
Install_BBR
Optimize_Parameters
sleep 1
echo -e "[ ${green}INFO$NC ] Cek BBR final:"
sysctl net.ipv4.tcp_congestion_control
sysctl net.core.default_qdisc
lsmod | grep bbr || echo "bbr module belum ke-load"
echo -e "[ ${green}INFO$NC ] Install successfully..."

apt -y install fail2ban
systemctl enable --now fail2ban
systemctl restart fail2ban
systemctl status fail2ban --no-pager | head -n 5
rm -fr /usr/local/ddos
mkdir -p /usr/local/ddos >/dev/null 2>&1
sleep 1
echo -e "[ ${green}INFO$NC ] Install DOS-Deflate"
sleep 1
echo -e "[ ${green}INFO$NC ] Downloading source files..."
wget -q -O /usr/local/ddos/ddos.conf http://www.inetbase.com/scripts/ddos/ddos.conf
wget -q -O /usr/local/ddos/LICENSE http://www.inetbase.com/scripts/ddos/LICENSE
wget -q -O /usr/local/ddos/ignore.ip.list http://www.inetbase.com/scripts/ddos/ignore.ip.list
wget -q -O /usr/local/ddos/ddos.sh http://www.inetbase.com/scripts/ddos/ddos.sh
chmod 0755 /usr/local/ddos/ddos.sh
cp -s /usr/local/ddos/ddos.sh /usr/local/sbin/ddos  >/dev/null 2>&1
sleep 1
echo -e "[ ${green}INFO$NC ] Create cron script every minute...."
/usr/local/ddos/ddos.sh --cron > /dev/null 2>&1
sleep 1
echo -e "[ ${green}INFO$NC ] Install successfully..."
sleep 1
echo -e "[ ${green}INFO$NC ] Config file at /usr/local/ddos/ddos.conf"

sleep 1
echo -e "[ ${green}INFO$NC ] Settings banner - cek ulang GitHub"
wget --no-cache -q -O /etc/issue.net "${BANNER_URL}?v=$RANDOM"
chmod 644 /etc/issue.net
sed -i '/^Banner/d; /^#Banner/d' /etc/ssh/sshd_config
echo "Banner /etc/issue.net" >> /etc/ssh/sshd_config
echo "--- Cek akhir banner cat /etc/issue.net ---"
cat /etc/issue.net

echo -e "[ ${green}INFO$NC ] Set iptables - Anti Torrent SSH WS Dropbear 109 + Xray + OpenVPN"
sleep 1
# OUTPUT = SSH WS Dropbear 109/143/69, OpenSSH, Xray, BadVPN (proses lokal sing gawe koneksi metu)
# FORWARD = OpenVPN/WireGuard (VPS dadi router)
# Sing dicekel isi paket e, dudu port e, soale port torrent saiki acak
for CHAIN in OUTPUT FORWARD; do
  iptables -C $CHAIN -p tcp -m string --hex-string "|13|BitTorrent protocol" --algo bm -m comment --comment "ANTI-TORRENT-PEER" -j DROP 2>/dev/null || iptables -I $CHAIN -p tcp -m string --hex-string "|13|BitTorrent protocol" --algo bm -m comment --comment "ANTI-TORRENT-PEER" -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p tcp -m string --string "info_hash" --algo bm -m comment --comment "ANTI-TORRENT-TRACKER" -j DROP 2>/dev/null || iptables -I $CHAIN -p tcp -m string --string "info_hash" --algo bm -m comment --comment "ANTI-TORRENT-TRACKER" -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p udp -m string --string "get_peers" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || iptables -I $CHAIN -p udp -m string --string "get_peers" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p udp -m string --string "announce_peer" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || iptables -I $CHAIN -p udp -m string --string "announce_peer" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p udp -m string --string "find_node" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || iptables -I $CHAIN -p udp -m string --string "find_node" --algo bm -m comment --comment "ANTI-TORRENT-DHT" -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p tcp --dport 6881:6889 -j DROP 2>/dev/null || iptables -A $CHAIN -p tcp --dport 6881:6889 -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p udp --dport 6881:6889 -j DROP 2>/dev/null || iptables -A $CHAIN -p udp --dport 6881:6889 -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p tcp --dport 6969 -j DROP 2>/dev/null || iptables -A $CHAIN -p tcp --dport 6969 -j DROP 2>/dev/null || true
  iptables -C $CHAIN -p udp --dport 6969 -j DROP 2>/dev/null || iptables -A $CHAIN -p udp --dport 6969 -j DROP 2>/dev/null || true
done
netfilter-persistent save >/dev/null 2>&1 || true
echo "--- Cek Anti Torrent OUTPUT (SSH WS Dropbear 109) ---"
iptables -L OUTPUT -n -v --line-numbers | grep ANTI-TORRENT || echo "⚠️ Anti torrent OUTPUT GAGAL kepasang"

grep -qx "/bin/false" /etc/shells || echo "/bin/false" >> /etc/shells
grep -qx "/usr/sbin/nologin" /etc/shells || echo "/usr/sbin/nologin" >> /etc/shells

# =========================================
# RC.LOCAL FINAL - FIX OS 26 - VERSI AMAN - INI SENG KEPANGGO
# OJO restart service neng kene! Service urip lewat systemd tok.
# iptables nganggo -C (cek disik) ben ora numpuk tiap reboot.
# =========================================
cat >/etc/rc.local <<'EOF'
#!/bin/sh -e
# rc.local - FIX OS 26 - AMAN
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6 || true
iptables -C INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || iptables -I INPUT -p udp --dport 5300 -j ACCEPT || true
iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 || true
exit 0
EOF
chmod +x /etc/rc.local
systemctl daemon-reload
systemctl enable rc-local
systemctl enable netfilter-persistent || true
systemctl enable --now badvpn7100 badvpn7200 badvpn7300 stunnel4 dropbear ssh fail2ban >/dev/null 2>&1 || true

sleep 1
echo -e "[ ${green}INFO$NC ] Clearing trash"
apt autoclean -y >/dev/null 2>&1
if dpkg -s unscd >/dev/null 2>&1; then
apt -y remove --purge unscd >/dev/null 2>&1
fi

cd
echo -e "[ ${green}ok${NC} ] Restarting Cron"
systemctl restart cron >/dev/null 2>&1 || systemctl restart cron.service >/dev/null 2>&1 || /etc/init.d/cron restart >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting Ssh"
systemctl restart ssh >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting Dropbear"
systemctl restart dropbear >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting Fail2ban"
systemctl restart fail2ban >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting Stunnel4"
systemctl restart stunnel4 >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting Vnstat"
systemctl restart vnstat >/dev/null 2>&1 || /etc/init.d/vnstat restart >/dev/null 2>&1
sleep 1
echo -e "[ ${green}ok${NC} ] Restarting BadVPN"
systemctl restart badvpn7100 badvpn7200 badvpn7300 >/dev/null 2>&1
sleep 2
ss -tuln | grep -E "7100|7200|7300"
echo -e "[ ${green}ok${NC} ] Cek final SSH & Dropbear & BadVPN:"
systemctl is-active ssh dropbear stunnel4 badvpn7100 badvpn7200 badvpn7300
echo "--- Banner Dropbear ---"
systemctl cat dropbear | grep -i banner || echo "banner.conf durung ke-load"
ls -l /etc/issue.net
cat /etc/issue.net
echo "--- Cek final Anti Torrent SSH WS ---"
iptables -L OUTPUT -n -v --line-numbers | grep ANTI-TORRENT || echo "⚠️ Anti torrent OUTPUT ora ono"
history -c
echo "unset HISTFILE" >> /etc/profile
cd
yellow() { echo -e "\\033[33;1m${*}\\033[0m"; }
sleep 1
yellow "SSH & OVPN install successfully"
sleep 5
clear
rm -fr /root/key.pem >/dev/null 2>&1
rm -fr /root/cert.pem >/dev/null 2>&1
rm -fr /root/ssh-vpn.sh >/dev/null 2>&1