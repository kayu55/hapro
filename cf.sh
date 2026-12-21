#!/bin/bash

NC='\e[0m'
green='\033[0;32m'
red='\033[0;31m'
yellow='\033[1;33m'

clear
echo -e "[ ${green}INFO${NC} ] Gen-SSL OS 24/26 - Fix HAProxy & Port 80"

# 1. Cek Domain - 2 sumber ben ora gagal
if [ -f "/var/lib/scrz-prem/ipvps.conf" ]; then
    domain=$(cat /var/lib/scrz-prem/ipvps.conf | cut -d'=' -f2)
fi
if [ -z "$domain" ] && [ -f "/etc/xray/domain" ]; then
    domain=$(cat /etc/xray/domain)
fi
if [ -z "$domain" ]; then
    echo -e "[ ${red}ERROR${NC} ] Domain ora ketemu! Cek /etc/xray/domain"
    read -n 1 -s -r -p "Press any key to back on menu"
    menu
    exit 1
fi
echo -e "[ ${green}INFO${NC} ] Domain: $domain"

# 2. Install kebutuhan OS 24/26 nek urung enek
apt update -y >/dev/null 2>&1
apt install -y curl socat lsof cron net-tools >/dev/null 2>&1

# 3. Install acme.sh nek urung enek
if [ ! -f "/root/.acme.sh/acme.sh" ]; then
    echo -e "[ ${yellow}INFO${NC} ] Install acme.sh..."
    curl https://get.acme.sh | sh -s email=my@example.com
fi

# 4. STOP KABEH SING NYANTOL PORT 80 - IKI KUNCINE OS 26
echo -e "[ ${green}INFO${NC} ] Stopping services port 80..."
systemctl stop nginx 2>/dev/null
systemctl stop xray 2>/dev/null
systemctl stop haproxy 2>/dev/null
systemctl stop ws-stunnel 2>/dev/null

# Pateni paksa nek isih nyantol, gawe ss (lsof kadang ora enek)
Cek=$(ss -tlnp | grep ':80 ' | awk '{print $7}' | cut -d'"' -f2 | head -n1)
if [[ ! -z "$Cek" ]]; then
    echo -e "[ ${red}WARNING${NC} ] Port 80 isih digowo $Cek, dipateni paksa..."
    pkill -9 $Cek 2>/dev/null
    systemctl stop $Cek 2>/dev/null
    sleep 2
fi
# Jamin port 80 kosong tenan
fuser -k 80/tcp 2>/dev/null
sleep 2

echo -e "[ ${green}INFO${NC} ] Starting renew gen-ssl... "
sleep 1
export HOME=/root
/root/.acme.sh/acme.sh --upgrade
/root/.acme.sh/acme.sh --upgrade --auto-upgrade
/root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
/root/.acme.sh/acme.sh --issue -d $domain --standalone -k ec-256 --force

if [ $? -ne 0 ]; then
    echo -e "[ ${red}ERROR${NC} ] Issue SSL GAGAL! Cek domain wes pointing ke IP VPS po urung."
    echo -e "[ ${yellow}INFO${NC} ] Balekno service..."
    systemctl start haproxy 2>/dev/null
    systemctl start nginx 2>/dev/null
    systemctl start xray 2>/dev/null
    read -n 1 -s -r -p "Press any key to back on menu"
    menu
    exit 1
fi

/root/.acme.sh/acme.sh --installcert -d $domain --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key --ecc
# Copy gawe HAProxy / Stunnel ben ora beda cert
mkdir -p /etc/haproxy
cp /etc/xray/xray.crt /etc/haproxy/xray.crt 2>/dev/null
cp /etc/xray/xray.key /etc/haproxy/xray.key 2>/dev/null
cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/xray.pem 2>/dev/null
chmod 600 /etc/xray/xray.key /etc/haproxy/xray.key 2>/dev/null

echo $domain > /etc/xray/domain
echo -e "[ ${green}INFO${NC} ] Renew gen-ssl done... "

echo -e "[ ${green}INFO${NC} ] Starting service..."
systemctl start haproxy 2>/dev/null
systemctl start nginx 2>/dev/null
systemctl start xray 2>/dev/null
systemctl start ws-stunnel 2>/dev/null
systemctl restart haproxy 2>/dev/null

echo -e "[ ${green}INFO${NC} ] All finished... "
sleep 0.5
echo ""
read -n 1 -s -r -p "Press any key to back on menu"
menu