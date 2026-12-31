#!/usr/bin/env bash
# Installs Docker and starts the GLPI ticketing system on lm-srv01.
# Safe to run more than once. Usage:  sudo bash install-glpi.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../../scripts/guard/lab-guard.sh
. "$here/../../scripts/guard/lab-guard.sh"
assert_lab_machine

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y docker.io docker-compose-v2 openssl
systemctl enable --now docker

install -d -m 750 /opt/glpi
install -m 644 "$here/compose.yaml" /opt/glpi/compose.yaml
if [ ! -f /opt/glpi/.env ]; then
    # The database password is random and stays on this machine.
    umask 077
    cat >/opt/glpi/.env <<EOF
GLPI_DB_HOST=db
GLPI_DB_PORT=3306
GLPI_DB_NAME=glpi
GLPI_DB_USER=glpi
GLPI_DB_PASSWORD=$(openssl rand -hex 20)
EOF
fi

docker compose --project-directory /opt/glpi up -d
echo
echo 'GLPI is starting. The first start can take a few minutes.'
echo 'Open http://10.20.30.20:8080 from a lab machine.'
