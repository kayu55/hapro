#!/bin/bash

NC='\e[0m'
green='\033[0;32m'
clear
clear
                systemctl stop haproxy 2>/dev/null
                systemctl restart xray.service >/dev/null 2>&1
                systemctl restart ws-stunnel
                systemctl restart dropbear
                systemctl restart ssh
                systemctl restart nginx
                systemctl restart cron
                systemctl restart fail2ban
                # HAPROXY: cek config disik, nek bener baru restart, ojo langsung restart
                haproxy -c -f /etc/haproxy/haproxy.cfg && systemctl restart haproxy
                pkill -f badvpn-udpgw
                sleep 1
                screen -dmS badvpn7100 badvpn-udpgw --listen-addr 127.0.0.1:7100 --max-clients 1000
                screen -dmS badvpn7200 badvpn-udpgw --listen-addr 127.0.0.1:7200 --max-clients 1000
                screen -dmS badvpn7300 badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000
                systemctl restart rc-local.service
                echo -e ""
                echo -e "${green}======================================${NC}"
                echo -e ""
                echo -e "          Service/s Restarted         "
                echo -e ""
                echo -e "${green}======================================${NC}"
read -n 1 -s -r -p "Press any key to back on menu"
menu