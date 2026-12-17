#!/bin/bash

NC='\e[0m'
green='\033[0;32m'
clear
Green_font_prefix="\033[32m" && Red_font_prefix="\033[31m" && Green_background_prefix="\033[42;37m" && Red_background_prefix="\033[41;37m" && Font_color_suffix="\033[0m"
Info="${Green_font_prefix}[ON]${Font_color_suffix}"
Error="${Red_font_prefix}[OFF]${Font_color_suffix}"
cek=$(grep -c -E "^# Autokill" /etc/cron.d/tendang)
if [[ "$cek" = "1" ]]; then
sts="${Info}"
else
sts="${Error}"
fi
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m             AUTOKILL SSH          \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "Status Autokill : $sts        "
echo -e ""
echo -e "[1]  AutoKill After 1 Minutes  - 1 Akun 2 HP"
echo -e "[2]  AutoKill After 5 Minutes"
echo -e "[3]  AutoKill After 10 Minutes"
echo -e "[4]  AutoKill After 15 Minutes"
echo -e "[5]  Turn Off AutoKill/MultiLogin"
echo -e "[x]  Menu"
echo ""
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e ""
read -p "Select From Options [1-5 or x] :  " AutoKill
if [[ "$AutoKill" == "x" ]]; then
menu
return
fi
if [[ "$AutoKill" == "5" ]]; then
rm -f /etc/cron.d/tendang
service cron restart
echo -e "Autokill OFF"
sleep 2
menu
return
fi
read -p "Multilogin Maximum Number Of Allowed: " max
echo -e ""
# Tulis cron anyar
echo "# Autokill" > /etc/cron.d/tendang
case $AutoKill in
1) echo "*/1 * * * *  root /usr/bin/tendang $max" >> /etc/cron.d/tendang ;;
2) echo "*/5 * * * *  root /usr/bin/tendang $max" >> /etc/cron.d/tendang ;;
3) echo "*/10 * * * *  root /usr/bin/tendang $max" >> /etc/cron.d/tendang ;;
4) echo "*/15 * * * *  root /usr/bin/tendang $max" >> /etc/cron.d/tendang ;;
*) echo "Pilihan salah!" ; sleep 2 ; autokill ; return ;;
esac
chmod +x /etc/cron.d/tendang
read -n 1 -s -r -p "Press any key to back on menu"
menu