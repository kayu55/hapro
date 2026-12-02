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
wget -O backup.zip "$url"
unzip -o backup.zip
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
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring xray data (config + .BAIK)..."
cp -r /root/backup/xray /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring nginx data..."
cp -r /root/backup/nginx /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Restoring haproxy data (PENTING!)..."
cp -r /root/backup/haproxy /etc/ &> /dev/null
cp /root/backup/xray.service /etc/systemd/system/ &> /dev/null
cp /root/backup/haproxy.service /etc/systemd/system/ &> /dev/null
cp /root/backup/crontab /etc/ &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Fix Port String (\"20567\" -> 20567)..."
sed -i 's/"port": "\(.*\)"/"port": \1/g' /etc/xray/config.json
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Auto Sync Fallback Xray Main <-> Port Asli..."
# Ambil port asli soko urutan inbound: [0]=10085 [1]=8443 [2]=VlessWS [3]=VmessWS [4]=TrojanWS [5]=VlessGRPC [6]=VmessGRPC [7]=TrojanGRPC
PORTS=($(grep '"port":' /etc/xray/config.json | grep -o '[0-9]*'))
VLESS_WS=${PORTS[2]}
VMESS_WS=${PORTS[3]}
TROJAN_WS=${PORTS[4]}
VLESS_GRPC=${PORTS[5]}
VMESS_GRPC=${PORTS[6]}
TROJAN_GRPC=${PORTS[7]}
sed -i -E "s|\"path\": \"/vless\", \"dest\": [0-9]+|\"path\": \"/vless\", \"dest\": $VLESS_WS|" /etc/xray/config.json
sed -i -E "s|\"path\": \"/vmess\", \"dest\": [0-9]+|\"path\": \"/vmess\", \"dest\": $VMESS_WS|" /etc/xray/config.json
sed -i -E "s|\"path\": \"/trojan-ws\", \"dest\": [0-9]+|\"path\": \"/trojan-ws\", \"dest\": $TROJAN_WS|" /etc/xray/config.json
sed -i -E "s|\"path\": \"/vless-grpc\", \"dest\": [0-9]+|\"path\": \"/vless-grpc\", \"dest\": $VLESS_GRPC|" /etc/xray/config.json
sed -i -E "s|\"path\": \"/vmess-grpc\", \"dest\": [0-9]+|\"path\": \"/vmess-grpc\", \"dest\": $VMESS_GRPC|" /etc/xray/config.json
sed -i -E "s|\"path\": \"/trojan-grpc\", \"dest\": [0-9]+|\"path\": \"/trojan-grpc\", \"dest\": $TROJAN_GRPC|" /etc/xray/config.json
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Fallback Sync: Vless=$VLESS_WS Vmess=$VMESS_WS Trojan=$TROJAN_WS VlessGRPC=$VLESS_GRPC VmessGRPC=$VMESS_GRPC TrojanGRPC=$TROJAN_GRPC"
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Cek Fallback..."
cat /etc/xray/config.json | grep -A 10 "fallbacks"
rm -rf /root/backup &> /dev/null
rm -f /root/backup.zip
systemctl daemon-reload &> /dev/null
systemctl restart xray &> /dev/null
systemctl restart haproxy &> /dev/null
systemctl restart nginx &> /dev/null
echo -e "$COLOR1│${NC}  [ ${GREEN}INFO${NC} ] • Done... Successfully"
echo "Done - Port Xray + Haproxy + Nginx sudah SINGKRON, user langsung konek!"
echo ""
read -n 1 -s -r -p "   Press any key to back on menu"
menu