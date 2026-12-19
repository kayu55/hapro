#!/bin/bash
NC='\033[0;37m'
green='\033[0;32m'
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

clear
echo ""
sleep 1
echo -e "[ ${green}INFO${NC} ] Checking... "
echo -e "[ ${green}INFO${NC} ] Download & Install rclone... "
curl -fsSL https://rclone.org/install.sh | bash
printf "q\n" | rclone config > /dev/null 2>&1

echo -e "[ ${green}INFO${NC} ] Downloading rclone config ... "
mkdir -p /root/.config/rclone
wget -q -O /root/.config/rclone/rclone.conf "https://raw.githubusercontent.com/kayu55/aku/main/backup/rclone.conf"

cd /bin
rm -rf wondershaper
git clone --depth 1 https://github.com/magnific0/wondershaper.git
cd wondershaper
sudo make install
cd ~
rm -rf wondershaper

# Buat file dummy untuk backup (kalau belum ada)
touch /home/files

pkgs='msmtp-mta ca-certificates bsd-mailx'
if ! dpkg -s $pkgs > /dev/null 2>&1; then
echo -e "[ ${green}INFO${NC} ] Installing... "
apt update -qq
apt install -y -qq -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" $pkgs
else
echo -e "[ ${green}INFO${NC} ] Already Installed... "
fi
echo -e "[ ${green}INFO${NC} ] Creating service... "
echo -e "[ ${green}INFO${NC} ] Downloading files... "
wget -q -O /usr/bin/cleaner "https://raw.githubusercontent.com/kayu55/aku/main/backup/cleaner.sh" && chmod +x /usr/bin/cleaner
wget -q -O /usr/bin/autobackup "https://raw.githubusercontent.com/kayu55/aku/main/backup/autobackup.sh" && chmod +x /usr/bin/autobackup

service cron restart > /dev/null 2>&1

rm -f /root/set-br.sh
echo -e "[ ${green}INFO${NC} ] Done Backup Setup... "