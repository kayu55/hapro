#!/bin/bash
NC='\033[0;37m' 
PURPLE='\033[0;34m' 
GREEN='\033[0;32m' 
RED='\033[0;31m'
BIWhite='\033[1;97m'  
red() { echo -e "\\033[31;1m${*}\\033[0m"; }
clear
clear
# === HELPER - MUNG TROJAN TOK! Moco 3 marker ===
trojan_users() {
awk '
/^#trojan$/ {in_v=1; next}
/^#trojanws$/ {in_v=1; next}
/^#trojanup$/ {in_v=1; next}
/^#trojangrpc$/ {in_v=1; next}
/^#/ && !/^###/ {in_v=0; next}
in_v && /^### / {print $2}
' /etc/xray/config.json | sort -u
}
trojan_exp() { grep -h "^### $1 " /etc/xray/config.json | head -1 | awk '{print $3}'; }
trojan_pass() {
awk -v u="$1" '
/^#trojan$/ {in_v=1; next}
/^#trojanws$/ {in_v=1; next}
/^#trojanup$/ {in_v=1; next}
/^#trojangrpc$/ {in_v=1; next}
/^#/ && !/^###/ {in_v=0; next}
in_v && index($0, "\"email\": \"" u "\"") {
  if (match($0, /"password": *"[^"]*"/)) { s=substr($0, RSTART, RLENGTH); gsub(/"password": *"|"/, "", s); print s; exit }
}
in_v && index($0, "\"password\"") && !/email/ {
  # fallback: nek add lawas gak ono email, jupuk password seko blok ### terdekat
  if (match($0, /"password": *"[^"]*"/)) { s=substr($0, RSTART, RLENGTH); gsub(/"password": *"|"/, "", s); print s; exit }
}' /etc/xray/config.json
}
function renewws(){
clear
mapfile -t USERS < <(trojan_users)
NUMBER=${#USERS[@]}
if [[ $NUMBER == '0' ]]; then
  clear
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  echo -e "\E[42;1;37m          Perbarui Trojan          \E[0m"
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  echo ""; echo "You have no existing clients!"; echo ""
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  echo ""; read -n 1 -s -r -p "Press any key to back on menu"; menu-trojan; return
fi
clear
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "\E[42;1;37m          Perbarui Trojan          \E[0m"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo ""
echo "     No  User   Expired"
for i in "${!USERS[@]}"; do
  u="${USERS[$i]}"
  e=$(trojan_exp "$u")
  printf "%-4s %-20s %s\n" "$((i+1))) " "$u" "$e"
done
echo ""
red "tap enter to go back"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
read -rp "Input Username / Nomor : " input
if [ -z "$input" ]; then echo "Batal, balik..."; sleep 1; menu-trojan; return; fi
if [[ "$input" =~ ^[0-9]+$ ]]; then
  if [ "$input" -lt 1 ] || [ "$input" -gt "$NUMBER" ]; then echo "Nomor salah, batal..."; sleep 1; menu-trojan; return; fi
  user="${USERS[$((input-1))]}"
else
  user="$input"
fi
if [ -z "$user" ]; then menu-trojan; return; fi
if ! printf '%s\n' "${USERS[@]}" | grep -qx "$user"; then
  echo ""; echo "User $user dudu TROJAN!"; sleep 2; menu-trojan; return
fi
read -p "Expired (days): " masaaktif
if [ -z "$masaaktif" ]; then echo "Batal, balik..."; sleep 1; menu-trojan; return; fi
if ! [[ "$masaaktif" =~ ^[0-9]+$ ]]; then echo "Hari salah, batal..."; sleep 1; menu-trojan; return; fi
exp=$(trojan_exp "$user")
now=$(date +%Y-%m-%d)
d1=$(date -d "$exp" +%s)
d2=$(date -d "$now" +%s)
exp2=$(( (d1 - d2) / 86400 ))
exp3=$(($exp2 + $masaaktif))
exp4=`date -d "$exp3 days" +"%Y-%m-%d"`
cp /etc/xray/config.json /etc/xray/config.json.bak
awk -v u="$user" -v ne="$exp4" '
/^#trojan$/ {in_v=1; print; next}
/^#trojanws$/ {in_v=1; print; next}
/^#trojanup$/ {in_v=1; print; next}
/^#trojangrpc$/ {in_v=1; print; next}
/^#/ && !/^###/ {in_v=0; print; next}
in_v && $0 ~ "^### " u " " {print "### " u " " ne; next}
{print}
' /etc/xray/config.json > /tmp/cfg.tmp && mv /tmp/cfg.tmp /etc/xray/config.json
clear
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e " \033[0;33mAkun Trojan Berhasil Diperbarui"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo ""
echo " Client Name : $user"
echo " Expired On  : $exp4"
echo ""
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo ""
read -n 1 -s -r -p "Press any key to back on menu"
menu-trojan
}
function delws() {
clear
mapfile -t USERS < <(trojan_users)
NUMBER=${#USERS[@]}
if [[ $NUMBER == '0' ]]; then
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  echo -e "\E[42;1;37m      Delete Trojan  Account      \E[0m"
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  echo ""; echo "You have no existing clients!"; echo ""
  echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
  read -n 1 -s -r -p "Press any key to back on menu"; menu-trojan; return
fi
clear
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "\E[42;1;37m       Delete Trojan  Account      \E[0m"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo "     No  User   Expired  "
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
for i in "${!USERS[@]}"; do
  u="${USERS[$i]}"
  e=$(trojan_exp "$u")
  printf "%-4s %-20s %s\n" "$((i+1))) " "$u" "$e"
done
echo ""
red "tap enter to go back"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
read -rp "Input Username / Nomor : " input
if [ -z "$input" ]; then echo "Batal, balik..."; sleep 1; menu-trojan; return; fi
if [[ "$input" =~ ^[0-9]+$ ]]; then
  if [ "$input" -lt 1 ] || [ "$input" -gt "$NUMBER" ]; then echo "Nomor salah, batal..."; sleep 1; menu-trojan; return; fi
  user="${USERS[$((input-1))]}"
else
  user="$input"
fi
if [ -z "$user" ]; then menu-trojan; return; fi
if ! printf '%s\n' "${USERS[@]}" | grep -qx "$user"; then
  echo ""; echo "User $user dudu TROJAN!"; sleep 2; menu-trojan; return
fi
exp=$(trojan_exp "$user")
echo ""; echo "Arep hapus TROJAN: $user (Exp: $exp) ???"
read -rp "Ketik y kanggo HAPUS, liyane BATAL [y/n]: " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then echo "BATAL hapus, balik..."; sleep 1; menu-trojan; return; fi
cp /etc/xray/config.json /etc/xray/config.json.bak
awk -v u="$user" '
/^#trojan$/ {in_v=1; print; next}
/^#trojanws$/ {in_v=1; print; next}
/^#trojanup$/ {in_v=1; print; next}
/^#trojangrpc$/ {in_v=1; print; next}
/^#/ && !/^###/ {in_v=0; print; next}
in_v && $0 ~ "^### " u " " {next}
in_v && index($0, "\"email\": \"" u "\"") {next}
{print}
' /etc/xray/config.json > /tmp/cfg.tmp && mv /tmp/cfg.tmp /etc/xray/config.json
SISA=$(grep -c "\"email\": \"$user\"" /etc/xray/config.json)
systemctl restart xray > /dev/null 2>&1
clear
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
if [[ "$SISA" == "0" ]]; then echo -e "\033[0;33mTrojan  Account Deleted Successfully"; else echo -e " GAGAL! File dibalekno!"; cp /etc/xray/config.json.bak /etc/xray/config.json; systemctl restart xray > /dev/null 2>&1; fi
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo " Client Name : $user"
echo " Expired On  : $exp"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo ""
read -n 1 -s -r -p "Press any key to back on menu"
menu-trojan
}
function user-trojan() {
clear
mapfile -t USERS < <(trojan_users)
NUMBER=${#USERS[@]}
if [[ $NUMBER == '0' ]]; then echo "Gak ono user TROJAN!"; read -n 1 -s -r -p "Press any key"; menu-trojan; return; fi
echo "     Check Detail XRAY TROJAN"
echo "---------------------------------"
echo "     No  User   Expired"
for i in "${!USERS[@]}"; do
  u="${USERS[$i]}"
  e=$(trojan_exp "$u")
  printf "%-4s %-20s %s\n" "$((i+1))) " "$u" "$e"
done
read -rp "Select one client [1-$NUMBER]: " CLIENT_NUMBER
if [ -z "$CLIENT_NUMBER" ]; then echo "Batal, balik..."; sleep 1; menu-trojan; return; fi
if ! [[ "$CLIENT_NUMBER" =~ ^[0-9]+$ ]] || [ "$CLIENT_NUMBER" -lt 1 ] || [ "$CLIENT_NUMBER" -gt "$NUMBER" ]; then echo "Nomor salah, batal..."; sleep 1; menu-trojan; return; fi
user="${USERS[$((CLIENT_NUMBER-1))]}"
if [ -z "$user" ]; then menu-trojan; return; fi
domain=$(cat /etc/xray/domain)
exp=$(trojan_exp "$user")
uuid=$(trojan_pass "$user")
IP_AKTIF=$(ss -tn state established '( sport = :443 )' | awk '{print $5}' | cut -d: -f1 | sort -u)
echo "$IP_AKTIF" | while read IP; do
  [ -z "$IP" ] && continue
  grep "$IP" /var/log/nginx/access.log 2>/dev/null | tail -n 5 | grep -q "$user" && echo "[REAL] $IP"
done | sort -u > /tmp/ip_aktif.txt
DEVICE=$(wc -l < /tmp/ip_aktif.txt)
trojanlink="trojan://${uuid}@bug.com:443?path=%2Ftrojan-ws&security=tls&host=${domain}&type=ws&sni=${domain}#${user}"
trojanlink2="trojan://${uuid}@${domain}:80?path=%2Ftrojan-ws&security=none&host=${domain}&type=ws#${user}"
trojanlink1="trojan://${uuid}@${domain}:443?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=${domain}#${user}"
trojanlink3="trojan://${uuid}@${domain}:443?path=%2Fuptrojan&security=tls&host=${domain}&type=httpupgrade&sni=${domain}#${user} - Upgrade TLS"
trojanlink4="trojan://${uuid}@${domain}:80?path=%2Fuptrojan&security=none&host=${domain}&type=httpupgrade#${user} - Upgrade nTLS"
clear
echo -e "=========== XRAY/TROJAN ==========="
echo -e "Remarks       : ${user}"
echo -e "Expired On    : $exp"
echo -e "Domain        : ${domain}"
echo -e "password      : ${uuid}"
echo -e "Path          : /trojan-ws"
echo -e "Path Upgrade  : /uptrojan"
echo -e "Device : $DEVICE DEVICE"
cat /tmp/ip_aktif.txt
echo -e "=================================="
echo -e "Link WS TLS : ${trojanlink}"
echo -e "=================================="
echo -e "Link WS nTLS : ${trojanlink2}"
echo -e "=================================="
echo -e "Link GRPC : ${trojanlink1}"
echo -e "=================================="
echo -e "Link Upgrade TLS : ${trojanlink3}"
echo -e "=================================="
echo -e "Link Upgrade nTLS : ${trojanlink4}"
echo -e "=================================="
read -n 1 -s -r -p "Press any key to back on menu"
menu-trojan
}
clear
echo -e "$PURPLE┌─────────────────────────────────────────────────┐${NC}"
echo -e "$PURPLE│\E[42;1;37m                    TROJAN MENU                  $PURPLE│$NC"
echo -e "$PURPLE└─────────────────────────────────────────────────┘${NC}"
echo -e " $PURPLE┌───────────────────────────────────────────────┐${NC}"
echo -e "     ${GREEN}[${BIWhite}1${GREEN}] ${NC}Create Trojan Account      "
echo -e "     ${GREEN}[${BIWhite}2${GREEN}] ${NC}Trial Account Trojan     "
echo -e "     ${GREEN}[${BIWhite}3${GREEN}] ${NC}Delete Account Trojan      "
echo -e "     ${GREEN}[${BIWhite}4${GREEN}] ${NC}Renew Account Trojan      "
echo -e "     ${GREEN}[${BIWhite}5${GREEN}] ${NC}Cek Account Trojan      "
echo -e " "
echo -e "     ${GREEN}[${BIWhite}0${GREEN}] Back To Menu     "
echo -e " ${PURPLE}└──────────────────────────────────────────────┘${NC}"
echo ""
read -p " Select menu : " opt
echo -e ""
case $opt in
1) clear ; create_trojan ;;
2) clear ; trialtrojan ;;
3) clear ; delws ;;
4) clear ; renewws;;
5) clear ; user-trojan ;;
0) clear ; menu ;;
x) exit ;;
*) echo -e "" ; echo "Press any key to back on menu" ; sleep 1 ; menu ;;
esac