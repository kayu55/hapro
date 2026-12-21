#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
NC='\033[0;37m'
green='\033[0;32m'

clear
echo ""
apt install zip -y
sleep 1
echo -e "[ ${green}INFO${NC} ] Checking... "
#sleep 2
#sleep 1
echo -e "[ ${green}INFO${NC} ] Download & Install rclone... "
curl -fsSL https://rclone.org/install.sh | bash > /dev/null 2>&1
printf "q\n" | rclone config > /dev/null 2>&1
#sleep 1
echo -e "[ ${green}INFO${NC} ] Downloading rclone config ... "
wget -q -O /root/.config/rclone/rclone.conf "https://raw.githubusercontent.com/kayu55/aku/main/backup/rclone.conf"
cd /bin
git clone https://github.com/magnific0/wondershaper.git
cd wondershaper
sudo make install
cd ~
rm -rf wondershaper

# Buat file dummy untuk backup (kalau belum ada)
echo > /home/files

pkgs='msmtp-mta ca-certificates bsd-mailx zip'
if ! dpkg -s $pkgs > /dev/null 2>&1; then
echo -e "[ ${green}INFO${NC} ] Installing... "
apt install -y $pkgs > /dev/null 2>&1
else
echo -e "[ ${green}INFO${NC} ] Already Installed... "
fi
echo -e "[ ${green}INFO${NC} ] Creating service... "
echo -e "[ ${green}INFO${NC} ] Downloading files... "
service cron restart > /dev/null 2>&1

rm -f /root/set-br.sh