cat > /usr/bin/cekssh <<'EOF'
#!/bin/bash
# Color
y='\033[1;33m'
f="\033[1;97;41m"
y='\033[1;33m' #yellow
UK="\033[0;34m"
WHITE="\033[1;37m"
RED="\e[91;1m"
GREEN='\033[0;32m'
NC='\033[0m'
red() { echo -e "\\033[32;1m${*}\\033[0m"; }
clear
echo " "
echo " "
systemctl reload ssh 2>/dev/null || true
journalctl -u dropbear -u ssh --no-pager --since "today" 2>/dev/null > /tmp/cek-journal.txt
if [ -e "/var/log/auth.log" ]; then
  cat /var/log/auth.log >> /tmp/cek-journal.txt
fi
LOG="/tmp/cek-journal.txt"

# REAL-TIME DROPBEAR: PID induk = pgrep paling tuwo, buak kui tok
# Sisane = user seng lagi konek SAAT INI. Nek disconnect, PID e ilang, user e langsung ilang.
MAIN_PID=$(pgrep -o dropbear 2>/dev/null)
data=( `ps aux | grep -i dropbear | grep -v grep | awk '{print $2}' | grep -v "^${MAIN_PID}$"`);
echo -e "${UK}┌──────────────────────────────────────────┐${NC}"
echo -e "  ${WHITE}        Memeriksa login Dropbear ${NC}"
echo -e "${UK}└──────────────────────────────────────────┘${NC}"

cat $LOG | grep -i dropbear | grep -i "Password auth succeeded" > /tmp/login-db.txt;
FOUND=0
for PID in "${data[@]}"
do
            cat /tmp/login-db.txt | grep "dropbear\[$PID\]" > /tmp/login-db-pid.txt;
            NUM=`cat /tmp/login-db-pid.txt | wc -l`;
            USER=`cat /tmp/login-db-pid.txt | awk -F"for " '{print $2}' | awk '{print $1}' | tr -d "'"`;
            IP=`cat /tmp/login-db-pid.txt | awk -F"from " '{print $2}' | awk '{print $1}' | cut -d: -f1`;
            if [ $NUM -ge 1 ]; then
                    echo -e "${WHITE}$PID - $USER - $IP${NC}";
                    FOUND=1
                    fi
done
if [ $FOUND -eq 0 ]; then
  echo -e "${WHITE}Tidak ada user Dropbear online${NC}";
fi
echo -e "${UK}└──────────────────────────────────────────┘${NC}"
echo " "
echo -e "${UK}┌──────────────────────────────────────────┐${NC}"
echo -e "  ${WHITE}        Memeriksa login OpenSSH ${NC}"
echo -e "${UK}└──────────────────────────────────────────┘${NC}"

cat $LOG | grep -i sshd | grep -i "Accepted password for" > /tmp/login-db.txt
data=( `ps aux | grep "\[priv\]" | grep -v grep | sort -k 72 | awk '{print $2}'`);
FOUND2=0
for PID in "${data[@]}"
do
            cat /tmp/login-db.txt | grep "sshd\[$PID\]" > /tmp/login-db-pid.txt;
            NUM=`cat /tmp/login-db-pid.txt | wc -l`;
            USER=`cat /tmp/login-db-pid.txt | awk -F"for " '{print $2}' | awk '{print $1}'`;
            IP=`cat /tmp/login-db-pid.txt | awk -F"for " '{print $2}' | awk '{print $3}'`;
            if [ $NUM -ge 1 ]; then
                    echo -e "${WHITE}$PID - $USER - $IP${NC}";
                    FOUND2=1
        fi
done
if [ $FOUND2 -eq 0 ]; then
  echo -e "${WHITE}Tidak ada user OpenSSH online${NC}";
fi
echo -e "${UK}└──────────────────────────────────────────┘${NC}"

if [ -f "/etc/openvpn/server/openvpn-tcp.log" ] && grep -q "^CLIENT_LIST" /etc/openvpn/server/openvpn-tcp.log; then
echo ""
echo -e "${UK}┌──────────────────────────────────────────┐${NC}"
echo -e "  ${WHITE}  Username  |  IP Address  |  Connected ${NC}"
echo -e "${UK}└──────────────────────────────────────────┘${NC}"
            cat /etc/openvpn/server/openvpn-tcp.log | grep -w "^CLIENT_LIST" | cut -d ',' -f 2,3,8 | sed -e 's/,/      /g' > /tmp/vpn-login-tcp.txt
            cat /tmp/vpn-login-tcp.txt
echo -e "${UK}└──────────────────────────────────────────┘${NC}"
fi

if [ -f "/etc/openvpn/server/openvpn-udp.log" ] && grep -q "^CLIENT_LIST" /etc/openvpn/server/openvpn-udp.log; then
echo " "
echo -e "${UK}┌──────────────────────────────────────────┐${NC}"
echo -e "    ${WHITE}sername  |  IP Address  |  Connected ${NC}"
echo -e "${UK}└──────────────────────────────────────────┘${NC}"
            cat /etc/openvpn/server/openvpn-udp.log | grep -w "^CLIENT_LIST" | cut -d ',' -f 2,3,8 | sed -e 's/,/      /g' > /tmp/vpn-login-udp.txt
            cat /tmp/vpn-login-udp.txt
echo -e "${UK}└──────────────────────────────────────────┘${NC}"
fi
echo "";
echo -e "\033[0;33m┌──────────────────────────────────────────┐\033[0m"
echo -e "      Autoscript By Arya Blitar       "
echo -e "\033[0;33m└──────────────────────────────────────────┘\033[0m"
echo ""
read -n 1 -s -r -p "Press any key to back on menu"
menu-ssh
EOF
chmod +x /usr/bin/cekssh
bash -n /usr/bin/cekssh && echo OK