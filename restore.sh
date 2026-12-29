#!/bin/bash
RED='\033[0;31m'
NC='\033[0m'
GREEN='\033[0;32m'
COLOR1='\033[0;37m'
clear
echo "Fitur Ini Hanya Bisa Digunakan Sesuai Data Vps Dengan Autoscript Ini"
echo "Silakan masukkan tautan ke file cadangan data vps Anda"
echo ""
read -rp "Link File: " -e url
# === AUTO UBAH LINK DRIVE DADI DIRECT DOWNLOAD ===
id=$(echo "$url" | grep -oP '(?<=/d/)[^/]+|(?<=id=)[^&]+')
if [[ "$url" == *"drive.google.com"* && -n "$id" ]]; then
  url="https://drive.usercontent.google.com/download?id=${id}&export=download&confirm=t"
  echo "Link Drive terdeteksi, diubah dadi direct download..."
fi
wget -O backup.zip "$url"
if ! unzip -o backup.zip; then
  echo -e "${RED}Gagal unzip bos, link e salah / file dudu zip!${NC}"
  rm -f backup.zip
  read -n 1 -s -r -p "   Press any key to back on menu"
  menu
  exit 1
fi
rm -f backup.zip
sleep 1
echo "Start Restore"
cd /root/backup
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring passwd data..."
cp /root/backup/passwd /etc/ &> /dev/null
cp /root/backup/group /etc/ &> /dev/null
cp /root/backup/shadow /etc/ &> /dev/null
cp /root/backup/gshadow /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring admin data..."
cp -r /root/backup/scrz-prem/ /var/lib/ &> /dev/null
cp -r /root/backup/.acme.sh /root/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring xray data..."
cp -r /root/backup/xray /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring nginx data..."
cp -r /root/backup/nginx /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring haproxy data..."
cp -r /root/backup/haproxy /etc/ &> /dev/null
cp /root/backup/xray.service /etc/systemd/system/ &> /dev/null
cp /root/backup/haproxy.service /etc/systemd/system/ &> /dev/null
cp /root/backup/crontab /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Fix Port String..."
sed -i 's/"port": "\(.*\)"/"port": \1/g' /etc/xray/config.json
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Paksa Port Singkron Hapsimple 10001-10007..."
# Urutan inbound hapsimple: api, vless, vmess, trojanws, vlessgrpc, vmessgrpc, trojangrpc
perl -i -pe 'BEGIN{@p=(10085,10001,10002,10003,10005,10006,10007); $i=0} s/"port":\s*\d+/"port": $p[$i++]/e if $i<@p' /etc/xray/config.json
# Paksa backend HAProxy, backup lawas port random yo dadi bener
sed -i -E 's/(server vless1 127\.0\.0\.1:)[0-9]+/\110001/' /etc/haproxy/haproxy.cfg
sed -i -E 's/(server vmess1 127\.0\.0\.1:)[0-9]+/\110002/' /etc/haproxy/haproxy.cfg
sed -i -E 's/(server trojan1 127\.0\.0\.1:)[0-9]+/\110003/' /etc/haproxy/haproxy.cfg
sed -i -E 's/(server vless-grpc1 127\.0\.0\.1:)[0-9]+/\110005/' /etc/haproxy/haproxy.cfg
sed -i -E 's/(server vmess-grpc1 127\.0\.0\.1:)[0-9]+/\110006/' /etc/haproxy/haproxy.cfg
sed -i -E 's/(server trojan-grpc1 127\.0\.0\.1:)[0-9]+/\110007/' /etc/haproxy/haproxy.cfg
cat > /etc/xray/port.conf <<'PORT_EOF'
PUBLIC     : 443 80 8880
VLESS WS   : 10001
VMESS WS   : 10002
TROJAN WS  : 10003
VLESS GRPC : 10005
VMESS GRPC : 10006
TROJAN GRPC: 10007
SSH WS     : 10015
PORT_EOF
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Cek Port Xray..."
grep '"port":' /etc/xray/config.json
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Cek Backend HAProxy..."
grep -E 'server (vless1|vmess1|trojan1|vless-grpc1|vmess-grpc1|trojan-grpc1)' /etc/haproxy/haproxy.cfg
rm -rf /root/backup &> /dev/null
rm -f /root/backup.zip
systemctl daemon-reload &> /dev/null
systemctl restart xray haproxy nginx ws-stunnel dropbear &> /dev/null
sleep 2
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • STATUS: XRAY=$(systemctl is-active xray) HAPROXY=$(systemctl is-active haproxy) NGINX=$(systemctl is-active nginx)"
ss -tlnp | grep -E '10001|10002|10003|10005|10006|10007|10015'
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Done... Successfully"
echo "Done - Port Xray + HAProxy wis SINGKRON 10001-10007, user langsung konek!"
echo ""
read -n 1 -s -r -p "   Press any key to back on menu"
menu