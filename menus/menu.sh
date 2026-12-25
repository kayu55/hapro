#!/bin/bash
CFG=/etc/xray/config.json
read VMESS_C VLESS_C TROJAN_C <<< $(awk '
  /"protocol"[[:space:]]*:[[:space:]]*"(vmess|vless|trojan)"/{if($0~/vmess/)c="vm"; else if($0~/vless/)c="vl"; else c="tr"}
  /^ *### /{
    user=$2
    key=c SUBSEP user
    if(!(key in seen)){
      seen[key]=1
      if(c=="vm")vm++; else if(c=="vl")vl++; else if(c=="tr")tr++
    }
  }
  END{print vm+0, vl+0, tr+0}' "$CFG" 2>/dev/null)
ssh1="$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)"
NC='\033[0;37m'; BICyan='\033[0;34m'; ICyan='\033[0;36m'; RED='\033[0;31m'; GREEN='\033[0;32m'; green='\033[0;32m'; red='\033[0;31m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; LIGHT='\033[0;37m'; KN='\033[1;33m'; ORANGE='\033[0;33m'; PINK='\033[0;35m'
clear
bar() { p=${1%.*}; [ -z "$p" ] && p=0; total=18; fill=$((p*total/100)); b=""; for ((i=0;i<fill;i++)); do b+="━"; done; b+="\033[1;33m●\033[0m"; for ((i=fill+1;i<total;i++)); do b+="━"; done; echo -e "$b"; }
mapfile -t SVCS < <(systemctl is-active ssh stunnel4 ws-stunnel nginx dropbear xray haproxy 2>/dev/null)
mk() { if [ "$1" = "active" ]; then echo -e "${green}ON${NC} "; else echo -e "${red}OFF${NC}"; fi; }
ressh=$(mk "${SVCS[0]}"); resst=$(mk "${SVCS[1]}"); ressshws=$(mk "${SVCS[2]}")
resngx=$(mk "${SVCS[3]}"); resdbr=$(mk "${SVCS[4]}"); resv2r=$(mk "${SVCS[5]}"); reshpx=$(mk "${SVCS[6]}")
UDGPW_COUNT=$(ps aux | grep -c "[b]advpn-udpgw")
if [ "$UDGPW_COUNT" -ge 3 ]; then resudpgw="${green}ON${NC} "; else resudpgw="${red}OFF${NC}"; fi
GOOD_COUNT=0
for v in "$ressh" "$resngx" "$resv2r" "$resst" "$resdbr" "$reshpx" "$ressshws" "$resudpgw"; do case "$v" in *ON*) GOOD_COUNT=$((GOOD_COUNT+1)) ;; esac; done
if [ "$GOOD_COUNT" -eq 8 ]; then GOOD="${green}ON${NC} "; else GOOD="${red}OFF${NC}"; fi
ISP_CACHE="/tmp/.isp_cache"; ISP=""
if [[ -s "$ISP_CACHE" ]] && [[ "$(cat $ISP_CACHE)" != "-" ]] && [[ $(($(date +%s) - $(stat -c %Y "$ISP_CACHE" 2>/dev/null || echo 0))) -lt 86400 ]]; then ISP=$(cat "$ISP_CACHE"); else ISP=$(curl -4 -s --max-time 2 "http://ip-api.com/json/?fields=isp" | grep -o '"isp":"[^"]*"' | cut -d'"' -f4); if [[ -n "$ISP" ]]; then echo "$ISP" > "$ISP_CACHE" 2>/dev/null; else ISP="-"; fi; fi
read tram uram RAM_PERSEN <<< $(free -m | awk 'NR==2{printf "%s %s %.0f", $2, $3, $3*100/$2}')
CORE=$(grep -c '^processor' /proc/cpuinfo)
read _ u1 n1 s1 i1 w1 q1 t1 st1 _ < /proc/stat; sleep 0.5
read _ u2 n2 s2 i2 w2 q2 t2 st2 _ < /proc/stat
CPU_PERSEN=$(awk -v a="$((u1+n1+s1+i1+w1+q1+t1+st1))" -v b="$((u2+n2+s2+i2+w2+q2+t2+st2))" -v ia="$((i1+w1))" -v ib="$((i2+w2))" 'BEGIN{d=b-a; if(d<=0)print 0; else printf "%.0f", (d-(ib-ia))*100/d}')
MODEL=$(grep -w PRETTY_NAME /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')
read DISK_PERSEN DISK_USED DISK_TOTAL <<< $(df -h / | awk 'NR==2{gsub("%","",$5); print $5, $3, $2}')
if [[ -s /root/ip ]]; then IPVPS=$(cat /root/ip); else IPVPS=$(hostname -I | awk '{print $1}'); fi
IFACE=$(ip route | grep default | awk '{print $5}' | head -1); [ -z "$IFACE" ] && IFACE="eth0"
VJSON=$(vnstat --json -i "$IFACE" 2>/dev/null)
read BW_M_RX BW_M_TX BW_M_TOT BW_D_RX BW_D_TX BW_D_TOT <<< $(echo "$VJSON" | python3 -c "
import sys,json
try:
 d=json.load(sys.stdin); it=d['interfaces'][0]['traffic']; m=it['month'][-1]; dy=it['day'][-1]
 f=lambda b: f'{b/1073741824:.2f}'
 print(f(m['rx']), f(m['tx']), f(m['rx']+m['tx']), f(dy['rx']), f(dy['tx']), f(dy['rx']+dy['tx']))
except: print('0 0 0 0 0 0')
" 2>/dev/null)
get_bytes(){ awk -v i="$IFACE:" '$1==i{print $2+$10}' /proc/net/dev; }
B1=$(get_bytes); sleep 0.5; B2=$(get_bytes)
BW_TRAFF=$(awk -v d=$((B2-B1)) 'BEGIN{printf "%.2f Mbit/s", d*8/0.5/1000000}')
[ -z "$BW_M_TOT" ] && BW_M_TOT="0"; [ -z "$BW_D_TOT" ] && BW_D_TOT="0"; [ -z "$BW_TRAFF" ] && BW_TRAFF="0 Mbit/s"
TOTAL_USER=$((ssh1 + VMESS_C + VLESS_C + TROJAN_C))
# ===== ONLINE = CEKSSH + BABI DIGABUNG =====
count_online(){
  local tmp=$(mktemp)
  # Sesi ku dewe (root lagi buka menu) ojo diitung, ben pas nganggur 0
  MY_PRIV=""
  PP=$$
  for i in 1 2 3 4 5 6; do
    PP=$(ps -o ppid= -p $PP 2>/dev/null | tr -d ' ')
    [ -z "$PP" ] && break
    if ps -o args= -p $PP 2>/dev/null | grep -q "\[priv\]"; then MY_PRIV=$PP; break; fi
  done
  # --- 1. CEKSSH PLEK ASLI: LOG gabungan journal + auth.log ---
  journalctl -u dropbear -u ssh --no-pager --since "today" 2>/dev/null > /tmp/cek-journal.txt
  if [ -e "/var/log/auth.log" ]; then cat /var/log/auth.log >> /tmp/cek-journal.txt; fi
  LOG="/tmp/cek-journal.txt"
  # --- 1a. DROPBEAR PLEK CEKSSH ---
  MAIN_PID=$(pgrep -o dropbear 2>/dev/null)
  grep -i dropbear "$LOG" 2>/dev/null | grep -i "Password auth succeeded" > /tmp/login-db.txt
  DB_FOUND=0
  for PID in $(ps aux 2>/dev/null | grep -i dropbear | grep -v grep | awk '{print $2}' | grep -v "^${MAIN_PID}$"); do
    U=$(grep "dropbear\[$PID\]" /tmp/login-db.txt 2>/dev/null | awk -F"for " '{print $2}' | awk '{print $1}' | tr -d "'")
    [ -z "$U" ] && continue
    echo "$U" >> "$tmp"; DB_FOUND=1
  done
  # --- 1b. DROPBEAR WS FALLBACK: Dropbear VPS iki mung 1 PID, log nempel neng MAIN_PID ---
  if [ "$DB_FOUND" -eq 0 ]; then
    CNT109=$(ss -tn state established 2>/dev/null | grep -c "127.0.0.1:109")
    N_WS=$(( (CNT109 + 1) / 2 ))
    if [ "$N_WS" -gt 0 ]; then
      journalctl -u dropbear --no-pager --since "today" 2>/dev/null | grep -i "Password auth succeeded" | sed -E "s/.*for '([^']+)'.*/\1/" | tail -n "$N_WS" >> "$tmp"
    fi
  fi
  # --- 1c. SSH PLEK CEKSSH ---
  grep -i sshd "$LOG" 2>/dev/null | grep -i "Accepted password for" > /tmp/login-ssh.txt
  for PID in $(ps aux 2>/dev/null | grep "\[priv\]" | grep -v grep | sort -k 72 | awk '{print $2}'); do
    [ "$PID" = "$MY_PRIV" ] && continue
    U=$(grep "sshd\[$PID\]" /tmp/login-ssh.txt 2>/dev/null | awk -F"for " '{print $2}' | awk '{print $1}')
    [ -z "$U" ] && continue
    [ "$U" = "root" ] && continue
    echo "$U" >> "$tmp"
  done
  # --- 1d. OPENVPN PLEK CEKSSH ---
  for f in /etc/openvpn/server/openvpn-tcp.log /etc/openvpn/server/openvpn-udp.log; do
    [ -f "$f" ] && grep -w "^CLIENT_LIST" "$f" 2>/dev/null | cut -d ',' -f 2 >> "$tmp"
  done
  # --- 2. BABI PLEK ASLI: VRAY, jendela 120 detik ---
  XLOG="/var/log/xray/access.log"
  if [ -f "$XLOG" ]; then
    NOW=$(date +%s)
    GAWK_BIN=$(command -v gawk || echo awk)
    AGG=/tmp/babi_agg_menu
    tail -n 30000 "$XLOG" 2>/dev/null | $GAWK_BIN -v now=$NOW '
    {
      for(i=1;i<=NF;i++) if($i=="email:") akun=$(i+1)
      if(akun=="") next
      split($1,a,"/"); split($2,b,":"); split(b[3],c,".")
      ep=mktime(sprintf("%s %s %s %s %s %s",a[1],a[2],a[3],b[1],b[2],c[1]))
      if(ep > last[akun]) { last[akun]=ep; laststr[akun]=$1" "$2 }
      if(now-ep<=120 && now-ep>=-5) cnt[akun]++
    }
    END{ for(k in last) print k" "last[k]" "laststr[k]" "(cnt[k]+0) }
    ' > $AGG
    for akun in $(grep '###' /etc/xray/config.json | awk '{print $2}' | sort -u); do
      LINE=$(grep -w "^$akun" "$AGG")
      [ -z "$LINE" ] && continue
      LAST_EPOCH=$(echo "$LINE" | awk '{print $2}')
      DIFF=$(( NOW - LAST_EPOCH ))
      if [[ $DIFF -le 120 && $DIFF -ge -5 ]]; then
        echo "$akun" >> "$tmp"
      fi
    done
    rm -f $AGG
  fi
  # --- GABUNG: cekssh + babi, buang duplikat ---
  grep -v "^$" "$tmp" 2>/dev/null | grep -v "^root$" | sort -u | wc -l
  rm -f "$tmp" /tmp/login-db.txt /tmp/login-ssh.txt /tmp/cek-journal.txt
}
ONLINE_N=$(count_online)
[ -z "$ONLINE_N" ] && ONLINE_N=0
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
echo -e "${BICyan} │─────────────────────────────────────────────────────${NC}"
echo -e "${BICyan} │                    ${NC}TOTAL USER  ${ICyan}: ${GREEN}$TOTAL_USER ${NC} "
echo -e "${BICyan} │                    ${NC}USER ONLINE ${ICyan}: ${GREEN}$ONLINE_N ${NC} "
echo -e " ${BICyan}╰═════════════════════════════════════════════════════╯${NC}"
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${BICyan} │                   ${NC}📢 SERVICE STATUS ${BICyan}                 │${NC}"
echo -e "${BICyan} │                                                     │${NC}"
echo -e "${BICyan} │ ${NC} SSH       ${ORANGE}: $ressh ${NC} NGINX     ${ORANGE}: $resngx ${NC} XRAY      ${ORANGE}: $resv2r ${NC}"
echo -e "${BICyan} │ ${NC} STUNNEL4  ${ORANGE}: $resst ${NC} DROPBEAR  ${ORANGE}: $resdbr ${NC} HAPROXY   ${ORANGE}: $reshpx ${NC}"
echo -e "${BICyan} │ ${NC} WS-STUNEL ${ORANGE}: $ressshws ${NC} UDGPW     ${ORANGE}: $resudpgw ${NC} GOOD      ${ORANGE}: $GOOD ${NC}"
echo -e " ${BICyan}└─────────────────────────────────────────────────────┘${NC}"
echo -e "${BICyan} ┌─────────────────────────────────────────────────────┐${NC}"
echo -e "${BICyan} │  ${NC}📊 BANDWIDTH REAL - VNSTAT ${BICyan}                         │${NC}"
echo -e "${BICyan} │                                                     │${NC}"
printf "${BICyan} │ ${NC} MONTH   : ${ORANGE}%-8s GiB ${NC} RX: ${GREEN}%-8s GiB ${NC} TX: ${GREEN}%s GiB${NC}\n" "$BW_M_TOT" "$BW_M_RX" "$BW_M_TX"
printf "${BICyan} │ ${NC} DAY     : ${ORANGE}%-8s GiB ${NC} RX: ${GREEN}%-8s GiB ${NC} TX: ${GREEN}%s GiB${NC}\n" "$BW_D_TOT" "$BW_D_RX" "$BW_D_TX"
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