#!/usr/bin/env bash
# Breaks the lab for ticket 07.
# SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
# Runs on lm-srv01:  sudo bash tickets/07-intranet-is-gone/break.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../../scripts/guard/lab-guard.sh
. "$here/../../scripts/guard/lab-guard.sh"
assert_lab_machine

site='/etc/nginx/sites-available/larkmoor-intranet'
if [ ! -f "$site" ]; then
    echo 'The intranet is not installed. Run scripts/linux/setup-server.sh first.' >&2
    exit 1
fi

sed -i 's|^\( *index index.html\);$|\1|' "$site"
grep -q '^# Noah' "$site" || sed -i '1i # Noah: tidied this file up on Friday afternoon, looks nicer now' "$site"
if nginx -t 2>/dev/null; then
    echo 'The ticket could not be prepared.' >&2
    exit 1
fi
systemctl restart nginx 2>/dev/null || true

echo 'Ticket 07 is ready. Now work on it like a real one: tickets/07-intranet-is-gone/ticket.md'
