#!/bin/bash

NC='\e[0m'
clear
echo "Install Main..."
echo "Progress..."
sleep 2

# FIX OS 24: OJO compile vnstat-2.6 manual, neng OS 24 gagal gawe user + config
# Ganti apt vnstat 2.12 resmi Ubuntu 24.04
apt update -y
apt install -y vnstat

# NET iso kosong nek ora di-set neng script utama, dadi deteksi otomatis
if [ -z "$NET" ]; then
  NET=$(ip -o -4 route show to default | awk '{print $5}' | head -n 1)
fi
if [ -z "$NET" ]; then
  NET="eth0"
fi
echo "Interface: $NET"

# Gawe user vnstat nek durung ono (biang chown invalid user mau)
id vnstat >/dev/null 2>&1 || useradd -r -s /usr/sbin/nologin vnstat
mkdir -p /var/lib/vnstat /etc/vnstat
touch /var/lib/vnstat/vnstat.db
chown -R vnstat:vnstat /var/lib/vnstat

# Gawe database interface
vnstat -u -i $NET >/dev/null 2>&1 || true

# FIX OS 24: Config vnstat 2.12 lokasine bedo, cek 2 lokasi
if [ -f /etc/vnstat.conf ]; then
  sed -i "s/^Interface.*/Interface \"$NET\"/" /etc/vnstat.conf
  grep -q "^Interface" /etc/vnstat.conf || echo "Interface \"$NET\"" >> /etc/vnstat.conf
fi
if [ -f /etc/vnstat/vnstat.conf ]; then
  sed -i "s/^Interface.*/Interface \"$NET\"/" /etc/vnstat/vnstat.conf
  grep -q "^Interface" /etc/vnstat/vnstat.conf || echo "Interface \"$NET\"" >> /etc/vnstat/vnstat.conf
fi

systemctl enable vnstat >/dev/null 2>&1
systemctl restart vnstat >/dev/null 2>&1 || /etc/init.d/vnstat restart >/dev/null 2>&1
sleep 2
vnstat -u -i $NET >/dev/null 2>&1 || true
systemctl restart vnstat >/dev/null 2>&1 || true

# Resik file lawas compile manual ben ora numpuk
rm -f /root/vnstat-2.6.tar.gz >/dev/null 2>&1
rm -rf /root/vnstat-2.6 >/dev/null 2>&1

yellow() { echo -e "\\033[33;1m${*}\\033[0m"; }
yellow "Main successfully installed..."
echo "Vnstat: $(vnstat -v 2>&1 | head -n 1)"
echo "Interface: $NET - Status: $(systemctl is-active vnstat)"
sleep 3
clear