#!/bin/bash

NC='\033[0;37m'
PURPLE='\033[0;34m'
GREEN='\033[0;32m'

clear
clear
domen=$(cat /etc/xray/domain 2>/dev/null)
[ -z "$domen" ] && domen=$(cat /var/lib/scrz-prem/ipvps.conf 2>/dev/null | cut -d'=' -f2)

opensh=$(cat /root/log-install.txt 2>/dev/null | grep -w "OpenSSH" | cut -f2 -d: | awk '{print $1}')
db=$(cat /root/log-install.txt 2>/dev/null | grep -w "Dropbear" | cut -f2 -d: | awk '{print $1,$2}')
ssl=$(cat ~/log-install.txt 2>/dev/null | grep -w "Stunnel4" | cut -d: -f2)

# Pastikan atd jalan (OS 24/26 sering mati)
apt install -y at >/dev/null 2>&1
systemctl enable --now atd 2>/dev/null

Login=trial$(</dev/urandom tr -dc X-Z0-9 | head -c4)
echo -e "\033[0;34m________________\033[0m"
echo -e "Settings Triall"
echo -e "\033[0;34m________________\033[0m"
echo -e ""
read -p " Menit : " pup
# Nek di-enter kosong, default 10 menit ben ora error
[ -z "$pup" ] && pup=10
# Nek input dudu angka, default 10
[[ ! "$pup" =~ ^[0-9]+$ ]] && pup=10
echo -e "\033[0;34m________________\033[0m"
hari="1"
Pass=1
clear

# BENER: gawe $hari, dudu $masaaktif sing kosong
useradd -e $(date -d "$hari days" +"%Y-%m-%d") -s /bin/false -M $Login
echo -e "$Pass\n$Pass\n" | passwd $Login &> /dev/null

# Hapus otomatis gawe at, + backup cron ben pasti kehapus
echo "userdel -f $Login" | at now + $pup minutes 2>/dev/null
# Backup: gawe file cron sementara
echo "userdel -f $Login; sed -i '/$Login/d' /tmp/trial-cleanup" | at now + $pup minutes 2>/dev/null

clear
echo -e "${PURPLE}═════════════\033[0;33mSSH ACCOUNTS\033[0;34m═══════════${NC}"
echo -e "${PURPLE}════════════════════════════════════${NC}"
echo -e "Username   : $Login"
echo -e "Password   : $Pass"
echo -e "Expired On : $pup menit"
echo -e "${PURPLE}════════════════════════════════════${NC}"
echo -e "Host       : $domen"
echo -e "OpenSSH    : $opensh"
echo -e "Dropbear   : $db"
echo -e "SSH-WS     : 80, 8080, 8880, 2082, 2086, 2052, 2095"
echo -e "SSH WS SSL : 443, 2096, 2053, 2083"
echo -e "SSL/TLS    : 443, 444, 447"
echo -e "SSH HTTP   : $domen:80@$Login:$Pass"
echo -e "UDPGW      : 7100-7300"
echo -e "${PURPLE}════════════════════════════════════${NC}"
echo -e "PAYLOD WS : GET / HTTP/1.1[crlf]Host: [host_port][crlf]Upgrade: Websocket[crlf]Connection: Keep-Alive[crlf][crlf]"
echo -e ""
echo -e "PAYLOD WS/TLS : GET wss://[host_port]/ HTTP/1.1[crlf]Host: [host_port][crlf]Upgrade: Websocket[crlf]Connection: Keep-Alive[crlf][crlf]"
echo -e " "
echo -e "${PURPLE}════════════════════════════════════${NC}"
echo -e "\033[0;32m Sc By Arya Blitar${NC}"
echo ""
read -n 1 -s -r -p "   Press any key to back on menu"
menu-ssh