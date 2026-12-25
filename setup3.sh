#!/bin/bash

if [ "${EUID}" -ne 0 ]; then
echo -e "${EROR} Please Run This Script As Root User !"
exit 1
fi
clear
export LANG='en_US.UTF-8'
export LANGUAGE='en_US.UTF-8'
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export BLUE='\033[0;34m'
export PURPLE='\033[0;35m'
export CYAN='\033[0;36m'
export LIGHT='\033[0;37m'
export NC='\033[0m'
BIRed='\033[1;91m'
red='\e[1;31m'
bo='\e[1m'
red='\e[1;31m'
green='\e[0;32m'
yell='\e[1;33m'
tyblue='\e[1;36m'
purple() { echo -e "\\033[35;1m${*}\\033[0m"; }
tyblue() { echo -e "\\033[36;1m${*}\\033[0m"; }
yellow() { echo -e "\\033[33;1m${*}\\033[0m"; }
green() { echo -e "\\033[32;1m${*}\\033[0m"; }
red() { echo -e "\\033[31;1m${*}\\033[0m"; }
export EROR="[${RED} ERROR ${NC}]"
export INFO="[${YELLOW} INFO ${NC}]"
export OKEY="[${GREEN} OKEY ${NC}]"
export PENDING="[${YELLOW} PENDING ${NC}]"
export SEND="[${YELLOW} SEND ${NC}]"
export RECEIVE="[${YELLOW} RECEIVE ${NC}]"
export BOLD="\e[1m"
export WARNING="${RED}\e[5m"
export UNDERLINE="\e[4m"

# ============================================================
# TAMBAHAN BEN WORK ALL OS - TARUH DISINI, OJO PINDAH
# Semua 'apt / apt-get / dpkg' lawas diterjemahkan otomatis
# ============================================================
. /etc/os-release 2>/dev/null
export OS_ID="${ID:-ubuntu}"
if command -v apt-get >/dev/null 2>&1; then export PM="apt"
elif command -v dnf >/dev/null 2>&1; then export PM="dnf"
elif command -v yum >/dev/null 2>&1; then export PM="yum"
elif command -v apk >/dev/null 2>&1; then export PM="apk"
elif command -v pacman >/dev/null 2>&1; then export PM="pacman"
elif command -v zypper >/dev/null 2>&1; then export PM="zypper"
else export PM="apt"; fi
pkg_translate() {
  local p="$1"
  if [ "$PM" = "apt" ]; then echo "$p"; return; fi
  case "$p" in
    cron) if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ] || [ "$PM" = "pacman" ]; then echo "cronie"; else echo "dcron"; fi ;;
    dnsutils) if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ] || [ "$PM" = "zypper" ]; then echo "bind-utils"; else echo "bind-tools"; fi ;;
    netcat) if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then echo "nmap-ncat"; else echo "$p"; fi ;;
    iptables-persistent|netfilter-persistent) if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then echo "iptables-services"; else echo "iptables"; fi ;;
    python2) echo "python3" ;;
    libreadline-dev|zlib1g-dev|libssl-dev|libxml-parser-perl|libsqlite3-dev) echo "" ;;
    apt-transport-https|software-properties-common) if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then echo "dnf-plugins-core"; else echo ""; fi ;;
    nginx\*) echo "nginx" ;;
    haproxy\*) echo "haproxy" ;;
    dropbear\*) echo "dropbear" ;;
    stunnel4\*) echo "stunnel" ;;
    apache2\*) echo "httpd" ;;
    ufw\*) echo "" ;;
    firewalld\*) echo "firewalld" ;;
    exim4\*) echo "" ;;
    nginx-common\*|nginx-full\*) echo "" ;;
    haproxy=*) echo "haproxy" ;;
    *=*) echo "${p%%=*}" ;;
    *) echo "$p" ;;
  esac
}
apt() {
  if [ "$PM" = "apt" ]; then command apt "$@"; return; fi
  local mode="install"
  case "$1" in remove) mode="remove";; update) mode="update";; upgrade|dist-upgrade) mode="update";; autoremove|autoclean|clean) return 0;; esac
  local args=()
  for a in "$@"; do
    case "$a" in install|update|upgrade|dist-upgrade|autoremove|autoclean|clean|remove|--purge|-y|-q|--reinstall|--fix-missing|update*|--no-install-recommends) ;; *) args+=("$(pkg_translate "$a")");; esac
  done
  local clean=()
  for a in "${args[@]}"; do [ -n "$a" ] && clean+=("$a"); done
  [ ${#clean[@]} -eq 0 ] && return 0
  case "$PM" in
    dnf) if [ "$mode" = "remove" ]; then dnf remove -y "${clean[@]}"; elif [ "$mode" = "update" ]; then dnf makecache -y; else dnf install -y "${clean[@]}"; fi ;;
    yum) if [ "$mode" = "remove" ]; then yum remove -y "${clean[@]}"; elif [ "$mode" = "update" ]; then yum makecache -y; else yum install -y "${clean[@]}"; fi ;;
    apk) if [ "$mode" = "remove" ]; then apk del "${clean[@]}"; elif [ "$mode" = "update" ]; then apk update; else apk add "${clean[@]}"; fi ;;
    pacman) if [ "$mode" = "remove" ]; then pacman -R --noconfirm "${clean[@]}"; elif [ "$mode" = "update" ]; then pacman -Sy --noconfirm; else pacman -S --noconfirm --needed "${clean[@]}"; fi ;;
    zypper) if [ "$mode" = "remove" ]; then zypper remove -y "${clean[@]}"; elif [ "$mode" = "update" ]; then zypper refresh -y; else zypper install -y "${clean[@]}"; fi ;;
  esac
  return 0
}
apt-get() {
  if [ "$PM" = "apt" ]; then command apt-get "$@"; return; fi
  apt "$@"; return 0
}
dpkg() { [ "$PM" = "apt" ] && command dpkg "$@" || return 0; }
debconf-set-selections() { [ "$PM" = "apt" ] && command debconf-set-selections "$@" || return 0; }
add-apt-repository() { [ "$PM" = "apt" ] && command add-apt-repository "$@" || return 0; }
dpkg-reconfigure() { [ "$PM" = "apt" ] && command dpkg-reconfigure "$@" || return 0; }
if ! command -v systemctl >/dev/null 2>&1; then systemctl() { return 0; }; fi
command -v gem >/dev/null 2>&1 || gem() { return 0; }
if [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then
  service() {
    local svc="$2"
    [ "$svc" = "cron" ] && svc="crond"
    [ "$svc" = "ssh" ] && svc="sshd"
    command service "$1" "$svc" 2>/dev/null || systemctl "$1" "$svc" 2>/dev/null || return 0
  }
fi
# ============================================================
# SELESAI TAMBAHAN - DARI SINI KE BAWAH SCRIPT LAWAS APA ADANYA
# ============================================================

# ===== RESIK TOTAL NEK GAGAL, OS TETEP, BEN INSTALL AWAL MANEH =====
INSTALL_OK=0
cleanup_gagal() {
  [ "$INSTALL_OK" = "1" ] && return
  echo -e "${EROR} Setup gagal, ngresiki total ben iso install awal maneh..."
  systemctl disable --now xray haproxy nginx dropbear stunnel4 ws-stunnel badvpn 2>/dev/null || true
  apt-get remove --purge -y nginx* haproxy* dropbear* stunnel4* apache2* exim4* ufw* firewalld* 2>/dev/null || true
  apt autoremove -y 2>/dev/null || true
  rm -rf /etc/xray /etc/v2ray /usr/local/etc/xray /var/lib/scrz-prem /var/scrz-prem \
         /etc/nginx /etc/haproxy /etc/stunnel /etc/dropbear /etc/default/dropbear \
         /var/log/xray /var/log/nginx /var/log/haproxy /root/xray /root/domain /root/scdomain \
         /etc/cron.d/cl_otm /etc/cron.d/ba_otm /etc/cron.d/re_otm /etc/cron.d/xp_otm \
         /home/re_otm /etc/myipvps /root/log-install.txt \
         /etc/systemd/system/xray.service /etc/systemd/system/ws-stunnel.service \
         /etc/systemd/system/badvpn*.service /usr/local/bin/badvpn* \
         /root/dropbear-2019.78 /root/dropbear-2019.78.tar.bz2
  rm -f /usr/bin/menu /usr/bin/menu-* /usr/bin/trialssh /usr/bin/trialvmess \
        /usr/bin/trialvless /usr/bin/trialtrojan /usr/bin/restart /usr/bin/tendang \
        /usr/bin/running /usr/bin/speedtest /usr/bin/xp /usr/bin/addhost \
        /usr/bin/certxray /usr/bin/create_vmess /usr/bin/create_vless \
        /usr/bin/create_trojan /usr/bin/create_ssh /usr/bin/autodel \
        /usr/bin/autokill /usr/bin/backup /usr/bin/restore /usr/bin/cekvps \
        /usr/bin/babi /usr/bin/cekssh /usr/bin/cleaner \
        /usr/bin/vnstat.sh /usr/bin/ssh-vpn3.sh /usr/bin/HAPROXYOS24.sh \
        /usr/local/bin/xray /usr/bin/xray /usr/local/bin/stunnel /usr/local/bin/stunnel4
  sed -i '/^menu$/d' /root/.profile 2>/dev/null || true
  systemctl daemon-reload 2>/dev/null || true
  echo -e "${INFO} Resik total. Linux tetep $(. /etc/os-release; echo $PRETTY_NAME), install maneh ae."
}
trap 'case "$BASH_COMMAND" in *wget*|*vnstat.sh*|*ssh-vpn3.sh*|*HAPROXYOS24.sh*|*drop.sh*|*set-br.sh*) cleanup_gagal;; esac' ERR
# ===== SELESAI RESIK TOTAL =====

clear
clear
if [ "${EUID}" -ne 0 ]; then
echo "You need to run this script as root"
exit 1
fi
if [ "$(systemd-detect-virt 2>/dev/null)" == "openvz" ]; then
echo "OpenVZ is not supported"
exit 1
fi
localip=$(hostname -I | cut -d\  -f1)
hst=( `hostname` )
dart=$(cat /etc/hosts | grep -w `hostname` | awk '{print $2}')
if [[ "$hst" != "$dart" ]]; then
echo "$localip $(hostname)" >> /etc/hosts
fi
mkdir -p /etc/xray
echo -e "${green} Welcome To AutoScript......${NC} "
sleep 2
echo -e "[ ${green}INFO${NC} ] Preparing the install file"
apt install git curl -y >/dev/null 2>&1
echo -e "[ ${green}INFO${NC} ] installation file is ready"
sleep 3
if [[ -r /etc/xray/domain ]]; then
clear
echo -e "${INFO} Having Script Detected !"
echo -e "${INFO} If You Replacing Script, All Client Data On This VPS Will Be Cleanup !"
read -p "Are You Sure Wanna Replace Script ? (Y/N) " josdong
if [[ $josdong == "Y" ]]; then
clear
echo -e "${INFO} Starting Replacing Script !"
elif [[ $josdong == "y" ]]; then
clear
echo -e "${INFO} Starting Replacing Script !"
rm -rf /var/lib/scrz-prem
elif [[ $josdong == "N" ]]; then
echo -e "${INFO} Action Canceled !"
exit 1
elif [[ $josdong == "n" ]]; then
echo -e "${INFO} Action Canceled !"
exit 1
else
echo -e "${EROR} Your Input Is Wrong !"
exit 1
fi
clear
fi
echo -e "${GREEN}Starting Installation............${NC}"
cd /root/
systemctl disable --now xray haproxy nginx dropbear stunnel4 ws-stunnel badvpn 2>/dev/null || true
apt-get remove --purge nginx* -y
apt-get remove --purge haproxy* -y
apt-get remove --purge nginx-common* -y
apt-get remove --purge nginx-full* -y
apt-get remove --purge dropbear* -y
apt-get remove --purge stunnel4* -y
apt-get remove --purge apache2* -y
apt-get remove --purge ufw* -y
apt-get remove --purge firewalld* -y
apt-get remove --purge exim4* -y
rm -rf /etc/nginx /etc/haproxy /etc/stunnel /etc/dropbear /etc/default/dropbear /var/log/nginx /var/log/haproxy
apt autoremove -y
apt update -y
apt-get --reinstall --fix-missing install -y sudo dpkg psmisc socat jq ruby wondershaper python2 tmux nmap bzip2 gzip coreutils wget screen rsyslog iftop htop net-tools zip unzip wget vim net-tools curl nano sed screen gnupg gnupg1 bc apt-transport-https build-essential gcc g++ automake make autoconf perl m4 dos2unix dropbear libreadline-dev zlib1g-dev libssl-dev dirmngr libxml-parser-perl neofetch git lsof iptables iptables-persistent
apt-get --reinstall --fix-missing install -y libreadline-dev zlib1g-dev libssl-dev python2 screen curl jq bzip2 gzip coreutils rsyslog iftop htop zip unzip net-tools sed gnupg gnupg1 bc sudo apt-transport-https build-essential dirmngr libxml-parser-perl neofetch screenfetch git lsof openssl easy-rsa fail2ban tmux vnstat dropbear libsqlite3-dev socat cron bash-completion ntpdate xz-utils sudo apt-transport-https gnupg2 gnupg1 dnsutils lsb-release chrony
gem install lolcat
apt update -y
apt upgrade -y
apt dist-upgrade -y
clear
clear && clear && clear
clear;clear;clear
echo -e "${YELLOW}-----------------------------------------------------${NC}"
echo -e "Anda Ingin Menggunakan Domain Pribadi ?"
echo -e "Atau Ingin Menggunakan Domain Otomatis ?"
echo -e "Jika Ingin Menggunakan Domain Pribadi, Ketik ${GREEN}1${NC}"
echo -e "dan Jika Ingin menggunakan Domain Otomatis, Ketik ${GREEN}2${NC}"
echo -e "${YELLOW}-----------------------------------------------------${NC}"
echo ""
read -p "$( echo -e "${GREEN}Input Your Choose ? ${NC}(${YELLOW}1/2${NC})${NC} " )" choose_domain
if [[ $choose_domain == "2" ]]; then
mkdir -p /usr/bin
rm -fr /usr/local/bin/xray
rm -fr /usr/local/bin/stunnel
rm -fr /usr/local/bin/stunnel4
rm -fr /etc/nginx
rm -fr /etc/haproxy
rm -fr /var/lib/scrz-prem/
rm -fr /usr/bin/xray
rm -fr /etc/xray
rm -fr /usr/local/etc/xray
mkdir -p /etc/nginx
mkdir -p /var/lib/scrz-prem/
mkdir -p /usr/bin/xray
mkdir -p /etc/xray
mkdir -p /usr/local/etc/xray
apt install jq curl -y
rm -rf /root/xray/scdomain
mkdir -p /root/xray
clear
echo ""
read -rp "Input Domain Name. Example ( babi ): " -e sub
DOMAIN=blitar-nbc-group.biz.id
SUB_DOMAIN=${sub}.blitar-nbc-group.biz.id
CF_ID=ISI_EMAIL_CLOUDFLARE_MU_DISINI
CF_KEY=ISI_API_KEY_CLOUDFLARE_MU_DISINI
set -euo pipefail
IP=$(curl -sS ifconfig.me);
echo "Updating DNS for ${SUB_DOMAIN}..."
ZONE=$(curl -sLX GET "https://api.cloudflare.com/client/v4/zones?name=${DOMAIN}&status=active" \
-H "X-Auth-Email: ${CF_ID}" \
-H "X-Auth-Key: ${CF_KEY}" \
-H "Content-Type: application/json" | jq -r .result[0].id)
RECORD=$(curl -sLX GET "https://api.cloudflare.com/client/v4/zones/${ZONE}/dns_records?name=${SUB_DOMAIN}" \
-H "X-Auth-Email: ${CF_ID}" \
-H "X-Auth-Key: ${CF_KEY}" \
-H "Content-Type: application/json" | jq -r .result[0].id)
if [[ "${#RECORD}" -le 10 ]]; then
RECORD=$(curl -sLX POST "https://api.cloudflare.com/client/v4/zones/${ZONE}/dns_records" \
-H "X-Auth-Email: ${CF_ID}" \
-H "X-Auth-Key: ${CF_KEY}" \
-H "Content-Type: application/json" \
--data '{"type":"A","name":"'${SUB_DOMAIN}'","content":"'${IP}'","ttl":120,"proxied":false}' | jq -r .result.id)
fi
RESULT=$(curl -sLX PUT "https://api.cloudflare.com/client/v4/zones/${ZONE}/dns_records/${RECORD}" \
-H "X-Auth-Email: ${CF_ID}" \
-H "X-Auth-Key: ${CF_KEY}" \
-H "Content-Type: application/json" \
--data '{"type":"A","name":"'${SUB_DOMAIN}'","content":"'${IP}'","ttl":120,"proxied":false}')
echo "$SUB_DOMAIN" > /root/domain
echo "$SUB_DOMAIN" > /root/scdomain
echo "$SUB_DOMAIN" > /etc/xray/domain
echo "$SUB_DOMAIN" > /etc/v2ray/domain
echo "$SUB_DOMAIN" > /etc/xray/scdomain
echo "IP=$SUB_DOMAIN" > /var/scrz-prem/ipvps.conf
sleep 1
yellow "Domain added.."
sleep 3
domain=$(cat /root/domain)
cp -r /root/domain /etc/xray/domain
clear
sleep 2
elif [[ $choose_domain == "1" ]]; then
clear
clear && clear && clear
clear;clear;clear
echo -e "${GREEN}Indonesian Language${NC}"
echo -e "${YELLOW}-----------------------------------------------------${NC}"
echo -e "Silakan Pointing Domain Anda Ke IP VPS"
echo -e "Untuk Caranya Arahkan NS Domain Ke Cloudflare"
echo -e "Kemudian Tambahkan A Record Dengan IP VPS"
echo -e "${YELLOW}-----------------------------------------------------${NC}"
echo ""
echo ""
read -p "Input Your Domain : " domain
if [[ $domain == "" ]]; then
clear
echo -e "${EROR} No Input Detected !"
exit 1
fi
mkdir -p /usr/bin
rm -fr /usr/local/bin/xray
rm -fr /usr/local/bin/stunnel
rm -fr /usr/local/bin/stunnel4
rm -fr /etc/nginx
rm -fr /etc/haproxy
rm -fr /var/lib/scrz-prem/
rm -fr /usr/bin/xray
rm -fr /etc/xray
rm -fr /usr/local/etc/xray
mkdir -p /etc/nginx
mkdir -p /var/lib/scrz-prem/
mkdir -p /usr/bin/xray
mkdir -p /etc/xray
mkdir -p /usr/local/etc/xray
echo "$domain" > /etc/${Auther}/domain.txt
echo "IP=$domain" > /var/lib/scrz-prem/ipvps.conf
echo "$domain" > /root/domain
domain=$(cat /root/domain)
cp -r /root/domain /etc/xray/domain
clear
echo -e "[ ${GREEN}INFO${NC} ] Starting ... "
sleep 2
else
echo -e "${EROR} Please Choose 1 & 2 Only !"
exit 1
fi
echo -e "┌─────────────────────────────────────────┐"
echo -e " \E[42;1;37m           >>> Install Tools <<<          \E[0m$NC"
echo -e "└─────────────────────────────────────────┘"
sleep 1
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/vnstat.sh -O /usr/bin/vnstat.sh && sed -i 's/\r$//' /usr/bin/vnstat.sh && chmod +x /usr/bin/vnstat.sh && vnstat.sh
echo -e "┌─────────────────────────────────────────┐"
echo -e " \E[42;1;37m          >>> Install SSH / WS <<<        \E[0m$NC"
echo -e "└─────────────────────────────────────────┘"
sleep 1
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/ssh-vpn3.sh -O /usr/bin/ssh-vpn3.sh && sed -i 's/\r$//' /usr/bin/ssh-vpn3.sh && chmod +x /usr/bin/ssh-vpn3.sh && ssh-vpn3.sh
sleep 1
echo -e "┌─────────────────────────────────────────┐"
echo -e " \E[42;1;37m           >>> Install haproxy <<<      \E[0m$NC"
echo -e "└─────────────────────────────────────────┘"
sleep 1
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/menus/menu.sh -O /usr/bin/menu && sed -i 's/\r$//' /usr/bin/menu
wget -q -O /usr/bin/menu-vless "https://raw.githubusercontent.com/kayu55/aku/main/menu/menu-vless.sh"
wget -q -O /usr/bin/menu-vmess "https://raw.githubusercontent.com/kayu55/aku/main/menu/menu-vmess.sh"
wget -q -O /usr/bin/menu-trojan "https://raw.githubusercontent.com/kayu55/aku/main/menu/menu-trojan.sh"
wget -q -O /usr/bin/menu-ssh "https://raw.githubusercontent.com/kayu55/aku/main/menu/menu-ssh.sh"
chmod +x /usr/bin/menu
chmod +x /usr/bin/menu-vless
chmod +x /usr/bin/menu-vmess
chmod +x /usr/bin/menu-trojan
chmod +x /usr/bin/menu-ssh
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/HAPROXYOS24.sh -O /usr/bin/HAPROXYOS24.sh && sed -i 's/\r$//' /usr/bin/HAPROXYOS24.sh && chmod +x /usr/bin/HAPROXYOS24.sh && HAPROXYOS24.sh
sleep 1
wget https://raw.githubusercontent.com/kayu55/hapro/main/drop.sh && chmod +x drop.sh && ./drop.sh
sleep 1
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/set-br.sh && chmod +x set-br.sh && ./set-br.sh
sleep 1
echo -e "${GREEN}Install File ..${NC}"
echo -e "${GREEN}Download Data Menu${NC}"
wget -q -O /usr/bin/trialssh "https://raw.githubusercontent.com/kayu55/hapro/main/trialssh.sh"
wget -q -O /usr/bin/trialvmess "https://raw.githubusercontent.com/kayu55/aku/main/trialvmess.sh"
wget -q -O /usr/bin/trialvless "https://raw.githubusercontent.com/kayu55/aku/main/trialvless.sh"
wget -q -O /usr/bin/trialtrojan "https://raw.githubusercontent.com/kayu55/aku/main/trialtrojan.sh"
#wget -q -O /usr/bin/autoreboot "https://raw.githubusercontent.com/kayu55/aku/main/options/autoreboot.sh"
wget -q -O /usr/bin/restart "https://raw.githubusercontent.com/kayu55/hapro/main/restart.sh"
wget -q -O /usr/bin/tendang "https://raw.githubusercontent.com/kayu55/aku/main/options/tendang.sh"
#wget -q -O /usr/bin/clearlog "https://raw.githubusercontent.com/kayu55/aku/main/options/clearlog.sh"
wget -q -O /usr/bin/running "https://raw.githubusercontent.com/kayu55/hapro/main/running.sh"
wget -q -O /usr/bin/speedtest "https://raw.githubusercontent.com/kayu55/aku/main/tools/speedtest_cli.py"
wget -q -O /usr/bin/menu-backup "https://raw.githubusercontent.com/kayu55/hapro/main/menu-backup.sh"
wget -q -O /usr/bin/xp "https://raw.githubusercontent.com/kayu55/aku/main/xp.sh"
wget -q -O /usr/bin/addhost "https://raw.githubusercontent.com/kayu55/hapro/main/addhost.sh"
wget -q -O /usr/bin/certxray "https://raw.githubusercontent.com/kayu55/hapro/main/cf.sh"
wget -q -O /usr/bin/create_vmess "https://raw.githubusercontent.com/kayu55/aku/main/create_vmess.sh"
wget -q -O /usr/bin/create_vless "https://raw.githubusercontent.com/kayu55/aku/main/create_vless.sh"
wget -q -O /usr/bin/create_trojan "https://raw.githubusercontent.com/kayu55/aku/main/create_trojan.sh"
wget -q -O /usr/bin/create_ssh "https://raw.githubusercontent.com/kayu55/hapro/main/create_ssh.sh"
wget -q -O /usr/bin/autodel "https://raw.githubusercontent.com/kayu55/aku/main/autodel.sh"
wget -q -O /usr/bin/menu-set "https://raw.githubusercontent.com/kayu55/hapro/main/menu-set.sh"
wget -q -O /usr/bin/menu-backup "https://raw.githubusercontent.com/kayu55/hapro/main/menu-backup.sh"
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/autokill.sh -O /usr/bin/autokill && sed -i 's/\r$//' /usr/bin/autokill
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/backup.sh -O /usr/bin/backup && sed -i 's/\r$//' /usr/bin/backup
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/restore.sh -O /usr/bin/restore && sed -i 's/\r$//' /usr/bin/restore
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/cekvps.sh -O /usr/bin/cekvps && sed -i 's/\r$//' /usr/bin/cekvps
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/babi.sh -O /usr/bin/babi && sed -i 's/\r$//' /usr/bin/babi
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/cekssh.sh -O /usr/bin/cekssh && sed -i 's/\r$//' /usr/bin/cekssh
wget -q https://raw.githubusercontent.com/kayu55/hapro/main/cleaner.sh -O /usr/bin/cleaner && sed -i 's/\r$//' /usr/bin/cleaner

chmod +x /usr/bin/create_vmess
chmod +x /usr/bin/create_vless
chmod +x /usr/bin/create_trojan
chmod +x /usr/bin/create_ssh
chmod +x /usr/bin/trialssh
chmod +x /usr/bin/trialvmess
chmod +x /usr/bin/trialvless
chmod +x /usr/bin/trialtrojan
#chmod +x /usr/bin/autoreboot
chmod +x /usr/bin/restart
chmod +x /usr/bin/tendang
#chmod +x /usr/bin/clearlog
chmod +x /usr/bin/running
chmod +x /usr/bin/speedtest
chmod +x /usr/bin/menu-backup
chmod +x /usr/bin/xp
chmod +x /usr/bin/addhost
chmod +x /usr/bin/certxray
chmod +x /usr/bin/menu-set
chmod +x /usr/bin/autodel
chmod +x /usr/bin/backup
chmod +x /usr/bin/restore
chmod +x /usr/bin/cekvps
chmod +x /usr/bin/babi
chmod +x /usr/bin/autokill
chmod +x /usr/bin/cekssh
chmod +x /usr/bin/cleaner
chmod +x /usr/bin/menu-set
chmod +x /usr/bin/menu-backup

cat > /etc/cron.d/cl_otm <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 3 * * * root /bin/cleaner
END
cat > /etc/cron.d/ba_otm <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 1 * * * root /bin/backup
END
cat > /etc/cron.d/re_otm <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 5 * * * root /sbin/reboot
END
cat > /etc/cron.d/xp_otm <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 2 * * * root /usr/bin/xp
END
cat > /etc/cron.d/cl_otm <<-END
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 3 * * * root /usr/bin/clearlog
END
cat > /home/re_otm <<-END
7
END
service cron restart >/dev/null 2>&1
service cron reload >/dev/null 2>&1
clear
cat> /root/.profile << END
if [ "$BASH" ]; then
if [ -f ~/.bashrc ]; then
. ~/.bashrc
fi
fi
mesg n || true
clear
menu
END
chmod 644 /root/.profile
if [ -f "/root/log-install.txt" ]; then
rm -fr /root/log-install.txt
fi
if [ -f "/etc/afak.conf" ]; then
rm -fr /etc/afak.conf
fi
if [ ! -f "/etc/log-create-user.log" ]; then
echo "Log All Account " > /etc/log-create-user.log
fi
curl -sS ifconfig.me > /etc/myipvps
gotop_latest="$(curl -s https://api.github.com/repos/xxxserxxx/gotop/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
    gotop_link="https://github.com/xxxserxxx/gotop/releases/download/v$gotop_latest/gotop_v"$gotop_latest"_linux_amd64.deb"
    curl -sL "$gotop_link" -o /tmp/gotop.deb
    dpkg -i /tmp/gotop.deb >/dev/null 2>&1
clear
echo  ""
echo  "Sukses Sayank..!!"
echo  "------------------------------------------------------------"
echo ""
echo "===============-[ Script By Arya Blitar ]-==============="
echo ""
echo  "   >>> Service & Port"  | tee -a log-install.txt
echo  "   - OpenSSH                 : 22, 2253"  | tee -a log-install.txt
echo  "   - SSH Websocket           : 80" | tee -a log-install.txt
echo  "   - SSH SSL Websocket       : 443" | tee -a log-install.txt
echo  "   - Stunnel4                : 443, 444, 445, 447, 777" | tee -a log-install.txt
echo  "   - Dropbear                : 109, 143" | tee -a log-install.txt
echo  "   - Badvpn                  : 7100-7300" | tee -a log-install.txt
echo  "   - Nginx                   : 81" | tee -a log-install.txt
echo  "   - XRAY  Vmess TLS         : 443" | tee -a log-install.txt
echo  "   - XRAY  Vmess None TLS    : 80" | tee -a log-install.txt
echo  "   - XRAY  Vless TLS         : 443" | tee -a log-install.txt
echo  "   - XRAY  Vless None TLS    : 80" | tee -a log-install.txt
echo  "   - Trojan GRPC             : 443" | tee -a log-install.txt
echo  "   - Trojan WS               : 443" | tee -a log-install.txt
echo ""  | tee -a log-install.txt
echo  "   >>> Server Information & Other Features"  | tee -a log-install.txt
echo  "   - Timezone                : Asia/Jakarta (GMT +7)"  | tee -a log-install.txt
echo  "   - Fail2Ban                : [ON]"  | tee -a log-install.txt
echo  "   - Dflate                  : [ON]"  | tee -a log-install.txt
echo  "   - IPtables                : [ON]"  | tee -a log-install.txt
echo  "   - Auto-Reboot             : [ON]"  | tee -a log-install.txt
echo  "   - Autoreboot              : 05.00 GMT +7" | tee -a log-install.txt
echo  "   - AutoKill Multi Login User" | tee -a log-install.txt
echo  "   - Auto Delete Expired Account" | tee -a log-install.txt
echo  "   - Fully automatic script" | tee -a log-install.txt
echo  "   - VPS settings" | tee -a log-install.txt
echo  "   - Restore Data" | tee -a log-install.txt
echo  "   - Full Orders For Various Services" | tee -a log-install.txt
echo ""
echo "===============-[ Script By Arya Blitar ]-==============="
echo ""
echo  "------------------------------------------------------------"
echo -e "Wa Me +6281450330727"
echo  ""
echo  "" | tee -a log-install.txt
rm -fr /root/vnstat.sh
cd  /usr/bin
rm -fr ssh-vpn3.sh
cd  /usr/bin
rm -fr HAPROXYOS24.sh
cd
rm -fr /root/setup3.sh
rm -fr /root/set-br.sh
rm -fr /root/domain
rm -fr /root/drop.sh
rm -rf /root/dropbear-2019.78 /root/dropbear-2019.78.tar.bz2
df -h
history -c
INSTALL_OK=1
echo -ne "[ ${GREEN}INFO${NC} ] Apakah Anda Ingin Reboot Sekarang ? (y/n)? "
read answer
if [ "$answer" == "${answer#[Yy]}" ] ;then
exit 0
else
reboot
fi