#!/bin/bash
MAX=${1:-2}

journalctl -u dropbear -u ssh --no-pager --since "today" 2>/dev/null > /tmp/tendang-journal.txt
[ -e /var/log/auth.log ] && cat /var/log/auth.log >> /tmp/tendang-journal.txt
LOG=/tmp/tendang-journal.txt

declare -A jumlah pidlist

# Dropbear
MAIN_PID=$(pgrep -o dropbear 2>/dev/null)
grep -i dropbear "$LOG" | grep -i "Password auth succeeded" > /tmp/tendang-db.txt
for PID in $(ps aux | grep -i dropbear | grep -v grep | awk '{print $2}' | grep -v "^${MAIN_PID}$"); do
  line=$(grep "dropbear\[$PID\]" /tmp/tendang-db.txt | tail -n1)
  [ -z "$line" ] && continue
  USER=$(echo "$line" | awk -F"for " '{print $2}' | awk '{print $1}' | tr -d "'")
  [ -z "$USER" ] && continue
  jumlah[$USER]=$(( ${jumlah[$USER]:-0} + 1 ))
  pidlist[$USER]="${pidlist[$USER]} $PID"
done

# OpenSSH
grep -i sshd "$LOG" | grep -i "Accepted password for" > /tmp/tendang-db.txt
for PID in $(ps aux | grep "\[priv\]" | grep -v grep | awk '{print $2}'); do
  line=$(grep "sshd\[$PID\]" /tmp/tendang-db.txt | tail -n1)
  [ -z "$line" ] && continue
  USER=$(echo "$line" | awk -F"for " '{print $2}' | awk '{print $1}')
  [ -z "$USER" ] && continue
  jumlah[$USER]=$(( ${jumlah[$USER]:-0} + 1 ))
  pidlist[$USER]="${pidlist[$USER]} $PID"
done

# Tendang sing luwih teko MAX, sing pertama tetep urip
for USER in "${!jumlah[@]}"; do
  if [ "${jumlah[$USER]}" -gt "$MAX" ]; then
    date=$(date +"%Y-%m-%d %X")
    echo "$date - $USER - ${jumlah[$USER]}"
    echo "$date - $USER - ${jumlah[$USER]}" >> /root/log-limit.txt
    n=0
    for PID in ${pidlist[$USER]}; do
      n=$((n+1))
      [ "$n" -gt "$MAX" ] && kill "$PID" 2>/dev/null
    done
  fi
done

read -n 1 -s -r -p "Press any key to back on menu"
menu-ssh