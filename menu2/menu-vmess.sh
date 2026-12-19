#!/bin/bash
NC='\033[0;37m' 
PURPLE='\033[0;34m' 
GREEN='\033[0;32m' 
RED='\033[0;31m'
BIWhite='\033[1;97m'  
red() { echo -e "\\033[31;1m${*}\\033[0m"; }
clear
clear
function renewws(){
clear
mapfile -t USERS < <(awk '
/^#vmess$/ {in_v=1; next}
/^#vmessgrpc$/ {in_v=1; next}
/^#/ && !/^###/ {in_v=0; next}
in_v && /^### / {print $2}
' /etc/xray/config.json | sort -u)
NUMBER=${#USERS[@]}
if [[ $NUMBER == '0' ]]; then
  clear
  echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "\E[42;1;37m           Perbarui Vmess          \E[0m"
  echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo ""; echo "You have no existing clients!"; echo ""
  echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo ""; read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess; return
fi
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m           Perbarui Vmess          \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""; echo "     No  User   Expired"
for i in "${!USERS[@]}"; do
  u="${USERS[$i]}"
  e=$(grep -h "^### $u " /etc/xray/config.json | head -1 | awk '{print $3}')
  printf "%s) %s %s\n" "$((i+1))" "$u" "$e"
done
echo ""; red "tap enter to go back"; echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
read -rp "Pilih NOMER / ketik NAMA [1-$NUMBER / nama]: " INPUT
if [ -z "$INPUT" ]; then echo "Batal, balik..."; sleep 1; menu-vmess; return; fi
if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
  if [ "$INPUT" -lt 1 ] || [ "$INPUT" -gt "$NUMBER" ]; then echo "Nomor salah, batal..."; sleep 1; menu-vmess; return; fi
  user="${USERS[$((INPUT-1))]}"
else
  user="$INPUT"
  if ! printf '%s\n' "${USERS[@]}" | grep -qx "$user"; then echo "User [$user] gak ketemu!"; sleep 1; menu-vmess; return; fi
fi
echo "Kowe milih: $user"
read -p "Expired (days): " masaaktif
if [ -z "$masaaktif" ]; then echo "Batal, balik..."; sleep 1; menu-vmess; return; fi
exp=$(grep -h "^### $user " /etc/xray/config.json | head -1 | awk '{print $3}')
now=$(date +%Y-%m-%d); d1=$(date -d "$exp" +%s); d2=$(date -d "$now" +%s)
exp2=$(( (d1 - d2) / 86400 )); exp3=$(($exp2 + $masaaktif)); exp4=`date -d "$exp3 days" +"%Y-%m-%d"`
cp /etc/xray/config.json /etc/xray/config.json.bak
awk -v u="$user" -v ne="$exp4" '
/^#vmess$/ {in_v=1; print; next}
/^#vmessgrpc$/ {in_v=1; print; next}
/^#/ && !/^###/ {in_v=0; print; next}
in_v && $0 ~ "^### " u " " {print "### " u " " ne; next}
{print}
' /etc/xray/config.json > /tmp/cfg.tmp && mv /tmp/cfg.tmp /etc/xray/config.json
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo " Akun XRAY Berhasil Diperpanjang"; echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""; echo " Client Name : $user"; echo " Expired On  : $exp4 👍"; echo ""
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; echo ""
read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess
}
function delws(){
clear
LIST="/etc/xray/clients.txt"
# Nek list durung ono, gawe soko config lawas / backup
if [ ! -s "$LIST" ]; then
  grep -E "^### " /etc/xray/config.json 2>/dev/null > "$LIST" || true
  grep -E "^### " /etc/xray/config.json.bak 2>/dev/null > "$LIST" || true
fi
mapfile -t USERS < <(grep -E "^### " "$LIST" 2>/dev/null | awk '{print $2}' | sort -u)
# Fallback: nek list kosong tapi config sek ono ###, moco soko config
if [ ${#USERS[@]} -eq 0 ]; then
  mapfile -t USERS < <(grep -E "^### " /etc/xray/config.json 2>/dev/null | awk '{print $2}' | sort -u)
  grep -E "^### " /etc/xray/config.json 2>/dev/null > "$LIST" || true
fi
NUMBER=${#USERS[@]}
[[ $NUMBER == '0' ]] && echo "Ora ono user!" && sleep 1 && menu-vmess && return

echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[41;1;37m            Hapus Vmess           \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
for ((i=0; i<NUMBER; i++)); do
  USER="${USERS[$i]}"
  EXP=$(grep -w "### $USER" "$LIST" | head -1 | awk '{print $3}')
  [ -z "$EXP" ] && EXP=$(grep -w "### $USER" /etc/xray/config.json | head -1 | awk '{print $3}')
  echo " $((i+1)). $USER - Exp: $EXP"
done
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Ketik ANGKA / USERNAME, contone: 1 / aa"
read -p "Pilih : " PILIH
if [[ "$PILIH" =~ ^[0-9]+$ ]]; then CLIENT="${USERS[$((PILIH-1))]}"; else CLIENT="$PILIH"; fi
[[ -z "$CLIENT" ]] && echo "Kosong!" && sleep 1 && menu-vmess && return
grep -q -w "### $CLIENT" "$LIST" /etc/xray/config.json 2>/dev/null || { echo "User $CLIENT ora ketemu!"; sleep 1; menu-vmess; return; }

read -p "Yakin hapus $CLIENT (ws+grpc) ? [y/n] : " YAKIN
[[ "$YAKIN" != "y" && "$YAKIN" != "Y" ]] && menu-vmess && return

cp /etc/xray/config.json /etc/xray/config.json.bak
cp "$LIST" "$LIST.bak" 2>/dev/null || true

# 1. Hapus soko LIST (iki seng nyimpen ###, dudu config Xray)
grep -v -w "### $CLIENT" "$LIST" > /tmp/list.tmp 2>/dev/null && mv /tmp/list.tmp "$LIST"

# 2. Hapus soko Xray - CARA AMAN: buang KABEH baris # disik, parse JSON murni, hapus, tulis JSON MURNI TANPA # BLAS
python3 -c "
import json, sys
target = sys.argv[1]
with open('/etc/xray/config.json') as f: raw = f.read()
# Buang KABEH # (### + #vmess + #vless + #trojan) ben dadi JSON murni
clean = '\n'.join([l for l in raw.splitlines() if not l.strip().startswith('#')])
data = json.loads(clean)
hapus = 0
for inbound in data.get('inbounds', []):
    s = inbound.get('settings', {})
    if 'clients' in s:
        before = len(s['clients'])
        s['clients'] = [c for c in s['clients'] if c.get('email') != target]
        hapus += before - len(s['clients'])
print(f'Blok {target} seng kehapus: {hapus}')
# TULIS JSON MURNI, OJO DIPASANG # MANEH! Iki seng marai Xray OFF mau
with open('/etc/xray/config.json','w') as f: json.dump(data, f, indent=2)
" "$CLIENT"

# 3. Cek langsung jq, mergo file saiki wes murni tanpa #
if ! jq -e . /etc/xray/config.json >/dev/null 2>&1; then
  cp /etc/xray/config.json.bak /etc/xray/config.json
  cp "$LIST.bak" "$LIST" 2>/dev/null || true
  echo "GAGAL! File dibalekno!"
  echo ""; read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess; return
fi

systemctl restart xray
sleep 1
if [ "$(systemctl is-active xray)" != "active" ]; then
  cp /etc/xray/config.json.bak /etc/xray/config.json
  systemctl restart xray
  echo "Xray gagal start, file dibalekno!"
  echo ""; read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess; return
fi

clear
echo "BERHASIL HAPUS $CLIENT (ws + grpc kehapus kabeh)"
echo "Xray: $(systemctl is-active xray)"
cat "$LIST"
echo ""; read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess
}
function user-ws(){
clear
mapfile -t USERS < <(awk '
/^#vmess$/ {in_v=1; next}
/^#vmessgrpc$/ {in_v=1; next}
/^#/ && !/^###/ {in_v=0; next}
in_v && /^### / {print $2}
' /etc/xray/config.json | sort -u)
NUMBER=${#USERS[@]}
if [[ $NUMBER == '0' ]]; then echo "Gak ono user VMESS!"; read -n 1 -s -r -p "Press any key"; menu-vmess; return; fi
echo "     Check Detail XRAY Vmess"; echo "---------------------------------"; echo "     No  User   Expired"
for i in "${!USERS[@]}"; do
  u="${USERS[$i]}"
  e=$(grep -h "^### $u " /etc/xray/config.json | head -1 | awk '{print $3}')
  echo "$((i+1))) $u $e"
done
read -rp "Pilih NOMER / ketik NAMA [1-$NUMBER / nama]: " INPUT
if [ -z "$INPUT" ]; then echo "Batal, balik..."; sleep 1; menu-vmess; return; fi
if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
  if [ "$INPUT" -lt 1 ] || [ "$INPUT" -gt "$NUMBER" ]; then echo "Nomor salah, batal..."; sleep 1; menu-vmess; return; fi
  user="${USERS[$((INPUT-1))]}"
else
  user="$INPUT"
  if ! printf '%s\n' "${USERS[@]}" | grep -qx "$user"; then echo "User [$user] gak ketemu!"; sleep 1; menu-vmess; return; fi
fi
domain=$(cat /etc/xray/domain)
exp=$(grep -h "^### $user " /etc/xray/config.json | head -1 | awk '{print $3}')
uuid=$(awk -v u="$user" '
/^#vmess$/ {in_v=1; next}
/^#vmessgrpc$/ {in_v=1; next}
/^#/ && !/^###/ {in_v=0; next}
in_v && index($0, "\"email\": \"" u "\"") {
  if (match($0, /"id": *"[^"]*"/)) { s=substr($0, RSTART, RLENGTH); gsub(/"id": *"|"/, "", s); print s; exit }
}' /etc/xray/config.json)
asu=`cat <<EOF2
      {
      "v": "2",
      "ps": "${user}",
      "add": "bug.com",
      "port": "443",
      "id": "${uuid}",
      "aid": "0",
      "net": "ws",
      "path": "/vmess",
      "type": "none",
      "host": "${domain}",
      "tls": "tls"
}
EOF2`
ask=`cat <<EOF2
      {
      "v": "2",
      "ps": "${user}",
      "add": "bug.com",
      "port": "80",
      "id": "${uuid}",
      "aid": "0",
      "net": "ws",
      "path": "/vmess",
      "type": "none",
      "host": "${domain}",
      "tls": "none"
}
EOF2`
grpc=`cat <<EOF2
      {
      "v": "2",
      "ps": "${user}",
      "add": "${domain}",
      "port": "2087",
      "id": "${uuid}",
      "aid": "0",
      "net": "grpc",
      "path": "vmess-grpc",
      "type": "none",
      "host": "${domain}",
      "tls": "tls"
}
EOF2`
vmesslink1="vmess://$(echo $asu | base64 -w 0)"
vmesslink2="vmess://$(echo $ask | base64 -w 0)"
vmesslink3="vmess://$(echo $grpc | base64 -w 0)"
clear
echo -e "=========== XRAY/VMESS ==========="
echo -e "Remarks       : ${user}"; echo -e "Expired On    : $exp"; echo -e "Domain        : ${domain}"; echo -e "id            : ${uuid}"; echo -e "Path          : /vmess"; echo -e "ServiceName   : vmess-grpc"
echo -e "=================================="; echo -e "Link TLS : ${vmesslink1}"; echo -e "=================================="; echo -e "Link none TLS : ${vmesslink2}"; echo -e "=================================="; echo -e "Link GRPC : ${vmesslink3}"; echo -e "=================================="
read -n 1 -s -r -p "Press any key to back on menu"; menu-vmess
}
clear
echo -e "${PURPLE}┌─────────────────────────────────────────────────┐${NC}"
echo -e "${PURPLE}│\E[42;1;37m                    VMESS MENU                   ${PURPLE}│$NC"
echo -e "${PURPLE}└─────────────────────────────────────────────────┘${NC}"
echo -e "${PURPLE}┌─────────────────────────────────────────────────┐${NC}"
echo -e "     ${PURPLE}[${BIWhite}1${PURPLE}]${NC} Create Vmess Account     "
echo -e "     ${PURPLE}[${BIWhite}2${PURPLE}]${NC} Trial Vmess Account     "
echo -e "     ${PURPLE}[${BIWhite}3${PURPLE}]${NC} Delete Account Vmess     "
echo -e "     ${PURPLE}[${BIWhite}4${PURPLE}]${NC} Renew Account Vmess     "
echo -e "     ${PURPLE}[${BIWhite}5${PURPLE}]${NC} User Account Vmess     "
echo -e ""
echo -e "     ${PURPLE}[${BIWhite}0${PURPLE}]${NC} Back To Menu     "
echo -e "${PURPLE}└──────────────────────────────────────────────────┘${NC}"
echo ""
read -p " Select menu : " opt
echo -e ""
case $opt in
1) clear ; create_vmess ;;
2) clear ; trialvmess ;;
3) clear ; delws ;;
4) clear ; renewws;;
5) clear ; user-ws;;
0) clear ; menu ;;
x) exit ;;
*) echo -e "" ; echo " Klik Enter Balik Menu" ; sleep 1 ; menu ;;
esac
