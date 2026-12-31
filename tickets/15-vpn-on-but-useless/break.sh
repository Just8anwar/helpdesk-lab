#!/usr/bin/env bash
# Breaks the lab for ticket 15.
# SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
# Runs on lm-srv01:  sudo bash tickets/15-vpn-on-but-useless/break.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../../scripts/guard/lab-guard.sh
. "$here/../../scripts/guard/lab-guard.sh"
assert_lab_machine

config='/etc/wireguard/wg0.conf'
if [ ! -f "$config" ]; then
    echo 'The VPN is not installed. Run scripts/linux/setup-server.sh first.' >&2
    exit 1
fi

sed -i 's|^AllowedIPs = 10\.99\.0\.2/32$|AllowedIPs = 10.99.0.12/32|' "$config"
systemctl restart wg-quick@wg0

echo 'Ticket 15 is ready. Now work on it like a real one: tickets/15-vpn-on-but-useless/ticket.md'
