#!/usr/bin/env bash
# Adds the company services to lm-srv01:
#   - the intranet, a web page for staff (nginx)
#   - a pretend printer that saves every print job as a text file
#   - a VPN (WireGuard) with a time sheet page that only opens over the VPN
#   - an account for Omar, a developer who signs in with an SSH key
# Safe to run more than once. Usage:  sudo bash scripts/linux/setup-server.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../guard/lab-guard.sh
. "$here/../guard/lab-guard.sh"
assert_lab_machine

domain='corp.larkmoor.test'
admin=${SUDO_USER:-labadmin}
admin_home=$(getent passwd "$admin" | cut -d: -f6)

echo '== Packages'
apt-get update -q
DEBIAN_FRONTEND=noninteractive apt-get install -y -q nginx socat wireguard-tools

echo '== Intranet'
install -d /var/www/larkmoor/intranet /var/www/larkmoor/moorhop /var/www/larkmoor/timesheets
cat >/var/www/larkmoor/intranet/index.html <<'EOF'
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<title>Larkmoor Games intranet</title>
<style>body{font:18px/1.6 sans-serif;max-width:40em;margin:3em auto;padding:0 1em}</style>
<h1>Larkmoor Games intranet</h1>
<p>Lunch today: soup. Moorhop 1.4.2 is out.</p>
<p>Need help? Open a ticket at <a href="http://tickets.corp.larkmoor.test:8080">tickets</a> or call 230.</p>
</html>
EOF
cat >/var/www/larkmoor/timesheets/index.html <<'EOF'
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<title>Time sheets</title>
<h1>Time sheets</h1>
<p>You are connected to the VPN, so you can see this page.</p>
</html>
EOF
echo '1.4.2' >/var/www/larkmoor/moorhop/version.txt

cat >/etc/nginx/sites-available/larkmoor-intranet <<EOF
server {
    listen 80 default_server;
    server_name intranet.$domain play.$domain;
    root /var/www/larkmoor/intranet;
    index index.html;

    location /moorhop/ {
        root /var/www/larkmoor;
    }
}
EOF
cat >/etc/nginx/sites-available/larkmoor-timesheets <<EOF
server {
    listen 80;
    server_name timesheets.$domain;
    root /var/www/larkmoor/timesheets;
    index index.html;

    allow 10.99.0.0/24;
    deny all;
}
EOF
# Turn off the example page that comes with nginx.
if [ -L /etc/nginx/sites-enabled/default ]; then unlink /etc/nginx/sites-enabled/default; fi
ln -sf /etc/nginx/sites-available/larkmoor-intranet /etc/nginx/sites-enabled/
ln -sf /etc/nginx/sites-available/larkmoor-timesheets /etc/nginx/sites-enabled/
nginx -t
systemctl enable nginx
systemctl restart nginx

echo '== Pretend printer'
id labprinter >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin labprinter
install -d -o labprinter -g labprinter -m 755 /var/spool/larkmoor-printer
cat >/usr/local/bin/larkmoor-print-job <<'EOF'
#!/bin/sh
# Saves one print job as a text file.
cat >"/var/spool/larkmoor-printer/job-$(date +%Y%m%d-%H%M%S)-$$.txt"
EOF
chmod 755 /usr/local/bin/larkmoor-print-job
cat >/etc/systemd/system/larkmoor-printer.service <<'EOF'
[Unit]
Description=Pretend front desk printer for the helpdesk lab
After=network.target

[Service]
User=labprinter
ExecStart=/usr/bin/socat -u TCP-LISTEN:9100,reuseaddr,fork EXEC:/usr/local/bin/larkmoor-print-job
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable larkmoor-printer
systemctl restart larkmoor-printer

echo '== Account for Omar'
id omar >/dev/null 2>&1 || adduser --disabled-password --gecos 'Omar Khalil' omar
cat >/etc/ssh/sshd_config.d/50-larkmoor.conf <<'EOF'
# Omar can only sign in with his SSH key.
Match User omar
    PasswordAuthentication no
    KbdInteractiveAuthentication no
EOF
sshd -t
systemctl reload ssh || systemctl restart ssh

echo '== VPN'
client_file="$admin_home/larkmoor-vpn.conf"
if [ ! -f /etc/wireguard/wg0.conf ]; then
    (
        umask 077
        server_key=$(wg genkey)
        client_key=$(wg genkey)
        cat >/etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 10.99.0.1/24
ListenPort = 51820
PrivateKey = $server_key

# Elena Popescu, office PC
[Peer]
PublicKey = $(wg pubkey <<<"$client_key")
AllowedIPs = 10.99.0.2/32
EOF
        cat >"$client_file" <<EOF
[Interface]
Address = 10.99.0.2/32
PrivateKey = $client_key

[Peer]
PublicKey = $(wg pubkey <<<"$server_key")
Endpoint = 10.20.30.20:51820
AllowedIPs = 10.99.0.0/24
PersistentKeepalive = 25
EOF
        chown "$admin": "$client_file"
    )
    echo "The VPN file for the Windows PC is $client_file"
    echo 'It holds a secret key. Delete it here after you copied it to LM-PC01.'
fi
systemctl enable wg-quick@wg0
systemctl restart wg-quick@wg0

echo
echo 'Done. The company services are running.'
