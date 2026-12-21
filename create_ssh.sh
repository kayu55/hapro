#!/bin/bash

NC='\033[0;37m'
clear
cekray=$(cat /root/log-install.txt 2>/dev/null | grep -ow "XRAY" | sort | uniq)
if [ "$cekray" = "XRAY" ]; then
domen=$(cat /etc/xray/domain 2>/dev/null)
else
domen=$(cat /etc/v2ray/domain 2>/dev/null)
fi
[ -z "$domen" ] && domen="domain-belum-diset"

echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m        Create SSH Account         \E[0m"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
read -p "Username : " Login
read -p "Password : " Pass
read -p "Expired (hari): " masaaktif

# === VALIDASI, BEN ORA ERROR ===
# Nek kosong, balik menu
[ -z "$Login" ] && echo "Username ora oleh kosong!" && sleep 2 && menu-ssh && exit 0
[ -z "$Pass" ] && echo "Password ora oleh kosong!" && sleep 2 && menu-ssh && exit 0
# Nek expired dudu angka, default 30
[[ ! "$masaaktif" =~ ^[0-9]+$ ]] && masaaktif=30
# Username mung oleh huruf angka _ - , ora oleh spasi
[[ ! "$Login" =~ ^[a-zA-Z0-9_-]+$ ]] && echo "Username mung oleh huruf/angka/_/- !" && sleep 2 && menu-ssh && exit 0
# Cek user wes enek opo urung
if id "$Login" &>/dev/null; then
  echo -e "\nUser $Login WES ENEK! Ganti username liyo."
  sleep 2
  menu-ssh
  exit 0
fi

opensh=$(cat /root/log-install.txt 2>/dev/null | grep -w "OpenSSH" | cut -f2 -d: | awk '{print $1}')
db=$(cat /root/log-install.txt 2>/dev/null | grep -w "Dropbear" | cut -f2 -d: | awk '{print $1,$2}')

clear
useradd -e $(date -d "$masaaktif days" +"%Y-%m-%d") -s /bin/false -M $Login
hariini=$(date +"%Y-%m-%d")
exp=$(chage -l $Login | grep "Account expires" | awk -F": " '{print $2}')
echo -e "$Pass\n$Pass\n" | passwd $Login &> /dev/null

# Output mung 1x, ora usah if PID, mergo PID ora pengaruh
echo -e "\033[0;34m════════════\033[0;33mSSH ACCOUNTS\033[0;34m══════════${NC}"
echo -e "\033[0;34m══════════════════════════════════${NC}"
echo -e "Username   : $Login"
echo -e "Password   : $Pass"
echo -e "Created    : $hariini"
echo -e "Expired On : $exp 👍"
echo -e "\033[0;34m══════════════════════════════════${NC}"
echo -e "Host       : $domen"
echo -e "OpenSSH    : $opensh"
echo -e "Dropbear   : $db"
echo -e "SSH-WS     : 80, 8080, 8880, 2082, 2086, 2052, 2095"
echo -e "SSH WS SSL : 443, 2096, 2053, 2083"
echo -e "SSL/TLS    : 443, 444, 447"
echo -e "SSH AC     : $domen:443@$Login:$Pass"
echo -e "UDPGW      : 7100-7300"
echo -e "\033[0;34m══════════════════════════════════${NC}"
echo -e " "
echo -e "PAYLOD WS-ORI : GET / HTTP/1.1[crlf]Host: [host_port][crlf]Upgrade: Websocket[crlf]Connection: Keep-Alive[crlf][crlf]"
echo -e ""
echo -e "PAYLOD WS : GET /cdn-cgi/trace HTTP/1.1[crlf]Host: bug.com[crlf]Connection: Keep-Alive[crlf][crlf]GET-RAY / HTTP/1.1[crlf]Host: [host][crlf]Upgrade: websocket[crlf][crlf]"
echo -e ""
echo -e "PAYLOD HANDED : GET / HTTP/1.1[crlf]Host: edu.ruangguru.com[crlf][crlf]PATCH / HTTP/1.1[crlf]Host: [host][crlf]Upgrade: websocket[crlf][crlf][split]HTTP/ 1[crlf][crlf]"
echo -e ""
echo -e "PAYLOD WS/TLS : GET wss://[host_port]/ HTTP/1.1[crlf]Host: [host_port][crlf]Upgrade: Websocket[crlf]Connection: Keep-Alive[crlf][crlf]"
echo -e " "
echo -e "\033[0;34m══════════════════════════════════${NC}"
echo -e "\033[0;32m Sc By Arya Blitar ${NC}"
echo ""
read -n 1 -s -r -p "   Press any key to back on menu"
menu-ssh