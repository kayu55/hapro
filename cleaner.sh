#!/bin/bash
clear
for log in $(find /var/log -type f \( -name '*.log' -o -name '*.err' -o -name 'mail.*' \)); do
echo "$log clear"
truncate -s 0 "$log"
done
for log in $(find /var/log -type f \( -name '*.gz' -o -name '*.1' -o -name '*.old' \)); do
echo "$log delete"
rm -f "$log"
done
for log in /var/log/syslog /var/log/auth.log /var/log/messages /var/log/debug /var/log/btmp /var/log/wtmp /var/log/lastlog; do
if [ -f "$log" ]; then
echo "$log clear"
truncate -s 0 "$log"
fi
done
echo "journal clear"
journalctl --rotate >/dev/null 2>&1
journalctl --vacuum-time=1s >/dev/null 2>&1
echo ""
echo "Successfully clean log at $(date)"
sleep 2
menu