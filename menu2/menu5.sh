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
bar() {
  p=${1%.*}; [ -z "$p" ] && p=0
  total=18; fill=$((p*total/100)); b=""
  for ((i=0;i<fill;i++)); do b+="━"; done
  b+="\033[1;33m●\033[0m"
  for ((i=fill+1;i<total;i++)); do b+="━"; done
  echo -e "$b"
}
cek_svc() { systemctl is-active "$1" 2>/dev/null; }
ssh=$(cek_svc ssh)
if [ "$ssh" = "active" ]; then ressh="${green}ON${NC} "; else ressh="${red}OFF${NC}"; fi
sshstunel=$(cek_svc stunnel5)
if [ "$sshstunel" = "active" ]; then resst="${green}ON${NC} "; else resst="${red}OFF${NC}"; fi
sshws=$(cek_svc ws-stunnel)
if [ "$sshws" = "active" ]; then ressshws="${green}ON${NC} "; else ressshws="${red}OFF${NC}"; fi
ngx=$(cek_svc nginx)
if [ "$ngx" = "active" ]; then resngx="${green}ON${NC} "; else resngx="${red}OFF${NC}"; fi
dbr=$(cek_svc dropbear)
if [ "$dbr" = "active" ]; then resdbr="${green}ON${NC} "; else resdbr="${red}OFF${NC}"; fi
v2r=$(cek_svc xray)
if [ "$v2r" = "active" ]; then resv2r="${green}ON${NC} "; else resv2r="${red}OFF${NC}"; fi
hpx=$(cek_svc haproxy)
if [ "$hpx" = "active" ]; then reshpx="${green}ON${NC} "; else reshpx="${red}OFF${NC}"; fi
# ===== UDGPW REAL - BADVPN VIA SCREEN 7100,7200,7300, DUDU SYSTEMCTL =====
UDGPW_COUNT=$(ps aux | grep -c "[b]advpn-udpgw")
if [ "$UDGPW_COUNT" -ge 3 ]; then resudpgw="${green}ON${NC} "; else resudpgw="${red}OFF${NC}"; fi
GOOD_COUNT=0
for v in "$ressh" "$resngx" "$resv2r" "$resst" "$resdbr" "$reshpx" "$ressshws" "$resudpgw"; do
  case "$v" in *ON*) GOOD_COUNT=$((GOOD_COUNT+1)) ;; esac
done
if [ "$GOOD_COUNT" -eq 8 ]; then GOOD="${green}ON${NC} "; else GOOD="${red}OFF${NC}"; fi
ISP_CACHE="/tmp/.isp_cache"
ISP=""
if [[ -s "$ISP_CACHE" ]] && [[ "$(cat $ISP_CACHE)" != "-" ]] && [[ $(($(date +%s) - $(stat -c %Y "$ISP_CACHE" 2>/dev/null || echo 0))) -lt 86400 ]]; then
    ISP=$(cat "$ISP_CACHE")
else
    ISP=$(curl -4 -s --max-time 5 "http://ip-api.com/json/?fields=isp" | grep -o '"isp":"[^"]*"' | cut -d'"' -f4)
    if [[ -z "$ISP" || "$ISP" == *"429"* ]]; then
        ISP=$(curl -4 -s --max-time 5 https://ipwho.is/ | grep -o '"isp":"[^"]*"' | cut -d'"' -f4)
    fi
    if [[ -z "$ISP" ]]; then
        ISP=$(curl -4 -s --max-time 5 ipinfo.io/org 2>/dev/null | cut -d " " -f 2-10)
        if [[ "$ISP" == *"429"* ]] || [[ "$ISP" == *"Rate"* ]] || [[ "$ISP" == *"{"* ]]; then ISP=""; fi
    fi
    if [[ -z "$ISP" ]]; then ISP="-"; else echo "$ISP" > "$ISP_CACHE" 2>/dev/null; fi
fi
tram=$( free -m | awk 'NR==2 {print $2}' )
uram=$( free -m | awk 'NR==2 {print $3}' )
IPVPS=$(curl -s ipv4.icanhazip.com)
RAM_PERSEN=$(free -m | awk 'NR==2{printf "%.0f", $3*100/$2 }')
LOADCPU=$(top -bn1 | awk '/Cpu/ { print int(100 - $8) }')
CPU_PERSEN=$LOADCPU
MODEL=$(cat /etc/os-release | grep -w PRETTY_NAME | head -n1 | sed 's/=//g' | sed 's/"//g' | sed 's/PRETTY_NAME//g')
CORE=$(grep -c cpu[0-9] /proc/stat)
DISK_PERSEN=$(df / | awk 'NR==2{gsub("%","",$5); print $5}')
DISK_USED=$(df -h / | awk 'NR==2{print $3}')
DISK_TOTAL=$(df -h / | awk 'NR==2{print $2}')
# ===== BANDWIDTH REAL - VNSTAT + IFACE PALING GEDE + FALLBACK =====
IFACE=$(awk '$1 ~ /:/ {gsub(":","",$1); if ($1!="lo") print ($2+$10), $1}' /proc/net/dev | sort -nr | head -1 | awk '{print $2}')
[ -z "$IFACE" ] && IFACE=$(ip route | grep default | awk '{print $5}' | head -1)
[ -z "$IFACE" ] && IFACE="eth0"
MLINE=$(vnstat -m -i $IFACE 2>/dev/null | grep -E "GiB|MiB|TiB" | tail -1)
DLINE=$(vnstat -d -i $IFACE 2>/dev/null | grep -E "GiB|MiB|TiB" | tail -1)
BW_M_RX=$(echo "$MLINE" | awk -F'|' '{print $1}' | awk '{print $(NF-1)" "$NF}')
BW_M_TX=$(echo "$MLINE" | awk -F'|' '{print $2}' | xargs)
BW_M_TOT=$(echo "$MLINE" | awk -F'|' '{print $3}' | xargs)
BW_D_RX=$(echo "$DLINE" | awk -F'|' '{print $1}' | awk '{print $(NF-1)" "$NF}')
BW_D_TX=$(echo "$DLINE" | awk -F'|' '{print $2}' | xargs)
BW_D_TOT=$(echo "$DLINE" | awk -F'|' '{print $3}' | xargs)
BW_TRAFF=$(vnstat -tr 2 -i $IFACE 2>/dev/null | grep rx | awk '{print $2" "$3"/s"}')
if [ -z "$BW_M_TOT" ]; then
  FRX=$(awk -v iface="$IFACE:" '$1==iface {printf "%.2f", $2/1073741824}' /proc/net/dev)
  FTX=$(awk -v iface="$IFACE:" '$1==iface {printf "%.2f", $10/1073741824}' /proc/net/dev)
  FTOT=$(awk -v iface="$IFACE:" '$1==iface {printf "%.2f", ($2+$10)/1073741824}' /proc/net/dev)
  [ -z "$FRX" ] && FRX="0.00"
  [ -z "$FTX" ] && FTX="0.00"
  [ -z "$FTOT" ] && FTOT="0.00"
  BW_M_RX="$FRX GiB"; BW_M_TX="$FTX GiB"; BW_M_TOT="$FTOT GiB"
  BW_D_RX="$FRX GiB"; BW_D_TX="$FTX GiB"; BW_D_TOT="$FTOT GiB"
fi
[ -z "$BW_M_TOT" ] && BW_M_TOT="-"
[ -z "$BW_D_TOT" ] && BW_D_TOT="-"
[ -z "$BW_TRAFF" ] && BW_TRAFF="0 Mbit/s"
clear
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
echo -e " ${BICyan}│  ${ORANGE} CPU          ${ICyan}: ${NC}$(bar $CPU_PERSEN) ${CPU_PERSEN}% $CORE core "
echo -e " ${BICyan}│  ${ORANGE} RAM          ${ICyan}: ${NC}$(bar $RAM_PERSEN) ${RAM_PERSEN}% $uram/$tram MB "
echo -e " ${BICyan}│  ${ORANGE} DISK         ${ICyan}: ${NC}$(bar $DISK_PERSEN) ${DISK_PERSEN}% $DISK_USED/$DISK_TOTAL "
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
echo -e "${BICyan} │ ${NC} WS-STUNEL ${ORANGE}: $ressshws ${NC} UDGPW     ${ORANGE}: $resudpgw ${NC} GOOD      ${ORANGE}: $GOOD ${NC}"
echo -e " ${BICyan}└─────────────────────────────────────────────────────┘${NC}"
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${BICyan} │  ${NC}📊 BANDWIDTH REAL - VNSTAT ${BICyan}                         │${NC}"
echo -e "${BICyan} │                                                     │${NC}"
echo -e "${BICyan} │ ${NC} MONTH   : ${ORANGE}$BW_M_TOT ${NC}"
echo -e "${BICyan} │ ${NC}   RX: ${GREEN}$BW_M_RX ${NC} TX: ${GREEN}$BW_M_TX ${NC}"
echo -e "${BICyan} │${NC}"
echo -e "${BICyan} │ ${NC} DAY     : ${ORANGE}$BW_D_TOT ${NC}"
echo -e "${BICyan} │ ${NC}   RX: ${GREEN}$BW_D_RX ${NC} TX: ${GREEN}$BW_D_TX ${NC}"
echo -e "${BICyan} │ ${NC} TRAFFIC : ${ORANGE}$BW_TRAFF ${NC}"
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