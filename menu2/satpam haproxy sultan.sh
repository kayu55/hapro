# === SATPAM CADANGAN - 1x TEMPEL LANGSUNG KERJO ===
# Backup Sultan disek ben aman
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak 2>/dev/null
cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak 2>/dev/null
echo "[1/5] Backup Sultan OK..."

# Pateni cron Sultan sing rebutan Haproxy
crontab -l 2>/dev/null | grep -v haproxy | crontab -
echo "[2/5] Cron rebutan dipateni..."

# Gawe config Nginx Darurat (turu neng /etc/nginx/)
cat > /etc/nginx/failover-stream.conf <<'EOF'
stream {
    map $ssl_preread_server_name $backend {
        default 127.0.0.1:8443;
    }
    server {
        listen 443 reuseport;
        proxy_pass $backend;
        ssl_preread on;
    }
}
EOF
echo "[3/5] Config darurat digawe..."

# Gawe script Satpam
cat > /usr/local/bin/failover.sh <<'EOF'
#!/bin/bash
GAGAL=0
while true; do
  if systemctl is-active --quiet haproxy; then
    GAGAL=0
    if [ -f /tmp/FAILOVER_AKTIF ]; then
      rm -f /etc/nginx/conf.d/failover-stream.conf
      rm -f /tmp/FAILOVER_AKTIF
      systemctl restart nginx
      systemctl restart haproxy
    fi
    sleep 10
  else
    GAGAL=$((GAGAL+1))
    if [ $GAGAL -le 2 ]; then
      systemctl restart haproxy
      sleep 5
    else
      systemctl stop haproxy
      cp /etc/nginx/failover-stream.conf /etc/nginx/conf.d/failover-stream.conf
      touch /tmp/FAILOVER_AKTIF
      systemctl restart nginx
      systemctl restart xray
      GAGAL=0
      sleep 20
    fi
  fi
done
EOF
chmod +x /usr/local/bin/failover.sh
echo "[4/5] Script satpam digawe..."

# Gawe service auto jalan
cat > /etc/systemd/system/failover.service <<'EOF'
[Unit]
Description=Satpam Cadangan Haproxy
After=network.target haproxy.service
[Service]
ExecStart=/usr/local/bin/failover.sh
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now failover
systemctl restart haproxy nginx xray
echo "[5/5] Service diuripne..."

sleep 3
echo "================ SELESAI ================"
systemctl is-active haproxy nginx xray failover
ss -tlnp | grep 443
echo "Nek metu haproxy + nginx + xray + failover = active, berarti SUKSES!"
echo "Backup neng: /etc/haproxy/haproxy.cfg.bak"