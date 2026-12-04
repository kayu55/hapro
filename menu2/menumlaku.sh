rm -f /tmp/.isp_cache
cat > /usr/bin/menu << 'EOF'
#!/bin/bash
read VMESS_C VLESS_C TROJAN_C <<< $(python3 << 'PYEOF'
import re
txt=open('/etc/xray/config.json', errors='ignore').read().splitlines()
cur=''; vm=set(); vl=set(); tr=set()
for line in txt:
    m=re.search(r'"protocol"\s*:\s*"(vmess|vless|trojan)"', line)
    if m: cur=m.group(1)
    s=line.strip()
    if s.startswith('###') and len(s.split())>1:
        u=s.split()[1]
        if cur=='vmess': vm.add(u)
        elif cur=='vless': vl.add(u)
        elif cur=='trojan': tr.add(u)
print(len(vm),len(vl),len(tr))
PYEOF
)
ssh1="$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)"
NC='\033[0;37m'
BICyan='\033[0;34m'
ICyan='\033[0;36m'
RED='\033[0;31m'
GREEN='\033[0;32m'
green='\033[0;32m'
red='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
LIGHT='\033[0;37m'
KN='\033[1;33m'
ORANGE='\033[0;33m'
PINK='\033[0;35m'
clear
cek=$(service ssh status | grep active | cut -d ' ' -f5)
if [ "$cek" = "active" ]; then stat=-f5; else stat=-f7; fi
ssh=$(service ssh status | grep active | cut -d ' ' $stat)
if [ "$ssh" = "active" ]; then ressh="${green}ON${NC} "; else ressh="${red}OFF${NC}"; fi
sshstunel=$(service stunnel5 status | grep active | cut -d ' ' $stat)
if [ "$sshstunel" = "active" ]; then resst="${green}ON${NC} "; else resst="${red}OFF${NC}"; fi
sshws=$(service ws-stunnel status | grep active | cut -d ' ' $stat)
if [ "$sshws" = "active" ]; then ressshws="${green}ON${NC} "; else ressshws="${red}OFF${NC}"; fi
ngx=$(service nginx status | grep active | cut -d ' ' $stat)
if [ "$ngx" = "active" ]; then resngx="${green}ON${NC} "; else resngx="${red}OFF${NC}"; fi
dbr=$(service dropbear status | grep active | cut -d ' ' $stat)
if [ "$dbr" = "active" ]; then resdbr="${green}ON${NC} "; else resdbr="${red}OFF${NC}"; fi
v2r=$(service xray status | grep active | cut -d ' ' $stat)
if [ "$v2r" = "active" ]; then resv2r="${green}ON${NC} "; else resv2r="${red}OFF${NC}"; fi
hpx=$(service haproxy status | grep active | cut -d ' ' $stat)
if [ "$hpx" = "active" ]; then reshpx="${green}ON${NC} "; else reshpx="${red}OFF${NC}"; fi
GOOD_COUNT=0
for v in "$ressh" "$resngx" "$resv2r" "$resst" "$resdbr" "$reshpx" "$ressshws" "$resv2r"; do
  case "$v" in *ON*) GOOD_COUNT=$((GOOD_COUNT+1)) ;; esac
done
if [ "$GOOD_COUNT" -eq 8 ]; then GOOD="${green}ON${NC} "; else GOOD="${red}OFF${NC}"; fi
ISP_CACHE="/tmp/.isp_cache"
ISP=""
if [[ -s "$ISP_CACHE" ]] && [[ "$(cat $ISP_CACHE)" != "-" ]] && [[ $(($(date +%s) - $(stat -c %Y "$ISP_CACHE" 2>/dev/null || echo 0))) -lt 86400 ]]; then
    ISP=$(cat "$ISP_CACHE")
else
    ISP=$(curl -4 -s --max-time 5 "http://ip-api.com/json/?fields=isp" | grep -o '"isp":"[^"]*"' | cut -d'"' -f4)
    if [[ -z "$ISP" || "$ISP" == *"429"* ]]; then ISP=$(curl -4 -s --max-time 5 https://ipwho.is/ | grep -o '"isp":"[^"]*"' | cut -d'"' -f4); fi
    if [[ -z "$ISP" ]]; then ISP=$(curl -4 -s --max-time 5 ipinfo.io/org 2>/dev/null | cut -d " " -f 2-10); if [[ "$ISP" == *"429"* ]] || [[ "$ISP" == *"Rate"* ]] || [[ "$ISP" == *"{"* ]]; then ISP=""; fi; fi
    if [[ -z "$ISP" ]]; then ISP="-"; else echo "$ISP" > "$ISP_CACHE" 2>/dev/null; fi
fi
tram=$( free -m | awk 'NR==2 {print $2}' )
uram=$( free -m | awk 'NR==2 {print $3}' )
IPVPS=$(curl -s ipv4.icanhazip.com)
MEMOFREE=$(printf '%-1s' "$(free -m | awk 'NR==2{printf "%.2f%%", $3*100/$2 }')")
LOADCPU=$(printf '%-0.00001s' "$(top -bn1 | awk '/Cpu/ { cpu = "" 100 - $8 "%" }; END { print cpu }')")
MODEL=$(cat /etc/os-release | grep -w PRETTY_NAME | head -n1 | sed 's/=//g' | sed 's/"//g' | sed 's/PRETTY_NAME//g')
CORE=$(printf '%-1s' "$(grep -c cpu[0-9] /proc/stat)")
clear

# ===== TULISAN MLAKU - VERSI AMAN HP, PUTIH, ISO DI-SKIP =====
# GAK PAKE tput cup, GAK PAKE &, GAK PAKE BARIS_INPUT - DIJAMIN GAK NUMPUK
TEXT_JALAN="   *** WELLCOME GROUP TO VPN PREMIUM HAPROXY SULTAN GRETONGAN SEDERHANA PENUH CINTA ***   "
echo -e "\e[1;97m   [ Pencet tombol opo ae gawe SKIP ]\e[0m"
for (( j=0; j<35; j++ )); do
  POTONG="${TEXT_JALAN:0:53}"
  echo -e ""
  echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
  echo -e "${BICyan} │${NC}\e[1;97m${POTONG}\e[0m${BICyan}│${NC}"
  echo -e "${BICyan} └─────────────────────────────────────────────────────┘${NC}"
  if read -t 0.12 -n 1 -s; then break; fi
  TEXT_JALAN="${TEXT_JALAN:1}${TEXT_JALAN:0:1}"
  clear
  echo -e "\e[1;97m   [ Pencet tombol opo ae gawe SKIP ]\e[0m"
done
clear
# ===== END TULISAN MLAKU =====

echo -e ""
echo -e "\E[44;1;39m ꧁࿇ SCRIPT SEDERHANA PENUH CINTA ࿇꧂ \E[0m"
echo -e ""
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${BICyan} │$NC\033[42m                   SYSTEM INFORMATION                ${BICyan}│${NC} "
echo -e "${BICyan} │ "
echo -e " ${BICyan}│  ${ORANGE} Hostname     ${ICyan}: ${NC}$HOSTNAME "
echo -e " ${BICyan}│  ${ORANGE} Public IP    ${ICyan}: ${NC}$IPVPS ${NC} "
echo -e " ${BICyan}│  ${ORANGE} Domain       ${ICyan}: ${NC}$(cat /etc/xray/domain) "
echo -e " ${BICyan}│  ${ORANGE} ISP          ${ICyan}: ${NC}$ISP "
echo -e " ${BICyan}│  ${ORANGE} Total RAM    ${ICyan}: ${NC}$uram / $tram MB ${NC}"
echo -e " ${BICyan}│  ${ORANGE} Usage Memory ${ICyan}:${NC} $MEMOFREE "
echo -e " ${BICyan}│  ${ORANGE} LoadCPU      ${ICyan}: ${NC}$LOADCPU% "
echo -e " ${BICyan}│  ${ORANGE} Core System  ${ICyan}: ${NC}$CORE "
echo -e " ${BICyan}│  ${ORANGE} System OS    ${ICyan}: ${NC}$MODEL "
echo -e " ${BICyan}└─────────────────────────────────────────────────────┘${NC}"
echo -e " ${BICyan}╭═════════════════════════════════════════════════════╮${NC}"
echo -e "${BICyan} │                    ${NC}SSH     ${ICyan}: ${ORANGE}$ssh1 ${NC} "
echo -e "${BICyan} │                    ${NC}VMESS   ${ICyan}: ${ORANGE}$VMESS_C ${NC} "
echo -e "${BICyan} │                    ${NC}VLESS   ${ICyan}: ${ORANGE}$VLESS_C ${NC} "
echo -e "${BICyan} │                    ${NC}TROJAN  ${ICyan}: ${ORANGE}$TROJAN_C ${NC} "
echo -e " ${BICyan}╰═════════════════════════════════════════════════════╯${NC}"
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${BICyan} │                   ${NC}📢 SERVICE STATUS ${BICyan}                 │${NC}"
echo -e "${BICyan} │                                                     │${NC}"
echo -e "${BICyan} │ ${NC} SSH       ${ORANGE}: $ressh ${NC} NGINX     ${ORANGE}: $resngx ${NC} XRAY      ${ORANGE}: $resv2r ${NC}"
echo -e "${BICyan} │ ${NC} STUNNEL5  ${ORANGE}: $resst ${NC} DROPBEAR  ${ORANGE}: $resdbr ${NC} HAPROXY   ${ORANGE}: $reshpx ${NC}"
echo -e "${BICyan} │ ${NC} WS-STUNEL ${ORANGE}: $ressshws ${NC} TROJAN    ${ORANGE}: $resv2r ${NC} GOOD      ${ORANGE}: $GOOD ${NC}"
echo -e " ${BICyan}└─────────────────────────────────────────────────────┘${NC}"
echo -e "$BICyan   ┌─────────────────────────────────────────────────┐${NC}"
echo -e "$BICyan   │$NC\033[42m                    INFO MENU                    $BICyan│$NC"
echo -e "$BICyan   └─────────────────────────────────────────────────┘${NC}"
echo -e " ${BICyan}╭═════════════════════════════════════════════════════╮${NC}"
echo -e "${BICyan} │    ${ICyan}[${ORANGE}01${ICyan}]${NC} • SSH/WS     "   "${BICyan}│    ${ICyan}[${ORANGE}08${ICyan}]${NC} • INFO PORT         ${BICyan}│${NC}   "
echo -e "${BICyan} │    ${ICyan}[${ORANGE}02${ICyan}]${NC} • VMESS      "  "${BICyan}│    ${ICyan}[${ORANGE}09${ICyan}]${NC} • GOTOP X RAM       ${BICyan}│${NC}"
echo -e "${BICyan} │    ${ICyan}[${ORANGE}03${ICyan}]${NC} • VLESS      "   "${BICyan}│    ${ICyan}[${ORANGE}10${ICyan}]${NC} • INFO RUN          ${BICyan}│  ${NC} "
echo -e "${BICyan} │    ${ICyan}[${ORANGE}04${ICyan}]${NC} • TROJAN     "  "${BICyan}│    ${ICyan}[${ORANGE}11${ICyan}] ${NC}• UPDATE MENU       ${BICyan}│ ${NC}      "
echo -e "${BICyan} │    ${ICyan}[${ORANGE}05${ICyan}]${NC} • DOMAIN     "     "${BICyan}│    ${ICyan}[${ORANGE}12${ICyan}]${NC} • CEK LOG XRAY      ${BICyan}│${NC}"
echo -e "${BICyan} │    ${ICyan}[${ORANGE}06${ICyan}]${NC} • BACKUP   "  "  ${BICyan}│    ${ICyan}[${ORANGE}13${ICyan}]${NC} • MENU SYSTEM       ${BICyan}│${NC}"
echo -e "${BICyan} │    ${ICyan}[${ORANGE}07${ICyan}]${NC} • SPEEDTEST  "  "${BICyan}│    ${ICyan}[${ORANGE}14${ICyan}]${NC} • CEK GRAFIK        ${BICyan}│${NC}"
echo -e " ${BICyan}╰═════════════════════════════════════════════════════╯${NC}"
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${GREEN}  ${RED}▁ ${CYAN}▂ ${GREEN}▄ ${ORANGE}▅${PINK} ▆${GREEN} ▇ ${RED}█${BLUE}𒆜${CYAN} ༻${NC}  SCRIPT ARYA BLITAR ${BLUE}༺ ${RED}𒆜${GREEN}█ ${ORANGE}▇ ${CYAN}▆ ${RED}▅ ${GREEN}▄ ${ORANGE}▂ ${PINK}▁\E[0m"
echo -e "${BICyan} └─────────────────────────────────────────────────────┘${NC}"
echo -e ""
echo -e " ${BICyan}┌─────────────────────────────────────────────────────┐${NC}"
echo -e " ${BICyan}│ ${ORANGE} Version       : ${NC}PREMIUM 2026 V 8.0  ${NC}"
echo -e " ${BICyan}└─────────────────────────────────────────────────────┘${NC}"
echo
read -p " Select menu : " opt
echo -e ""
case $opt in
1) clear ; menu-ssh ;;
2) clear ; menu-vmess ;;
3) clear ; menu-vless ;;
4) clear ; menu-trojan ;;
5) clear ; addhost ;;
6) clear ; menu-backup ;;
7) clear ; speedtest ;;
8) clear ; info ;;
9) clear ; gotop ;;
10) clear ; running ;;
11) clear ; update ;;
12) clear ; babi ;;
13) clear ; menu-set ;;
14) clear ; cekvps ;;
0) clear ; menu ;;
*) echo -e "" ; echo "Press any key to back exit" ; sleep 1 ; exit ;;
esac
EOF
chmod +x /usr/bin/menu
menu