#!/bin/bash
clear
echo "Cleaning log OS 26..."

# 1. IKI KUNCINE OS 26 - Resiki Journal, dudu file .log
journalctl --vacuum-size=10M --vacuum-time=1d
journalctl --rotate
journalctl --vacuum-size=10M

# 2. Resiki file .log lawas (ben tetep resik)
find /var/log/ -type f -name '*.log' -exec truncate -s 0 {} \;
find /var/log/ -type f -name '*.err' -exec truncate -s 0 {} \;
find /var/log/ -type f -name 'mail.*' -exec truncate -s 0 {} \;

# 3. Resiki log Xray / Nginx / HAProxy nek enek
truncate -s 0 /var/log/xray/*.log 2>/dev/null
truncate -s 0 /var/log/nginx/*.log 2>/dev/null
truncate -s 0 /var/log/haproxy*.log 2>/dev/null
truncate -s 0 /var/log/syslog /var/log/btmp /var/log/messages /var/log/debug 2>/dev/null

# 4. Resiki cache apt ben longgar
apt clean 2>/dev/null

echo ""
echo "Successfully clean log at $(date)"
sleep 1
menu