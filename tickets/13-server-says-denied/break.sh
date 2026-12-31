#!/usr/bin/env bash
# Breaks the lab for ticket 13.
# SPOILER: this file gives the answer away. Run it, but don't read it before you solved the ticket.
# Runs on lm-srv01:  sudo bash tickets/13-server-says-denied/break.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../../scripts/guard/lab-guard.sh
. "$here/../../scripts/guard/lab-guard.sh"
assert_lab_machine

keys='/home/omar/.ssh/authorized_keys'
if [ ! -s "$keys" ]; then
    echo 'Omar has no SSH key yet. Do "Set up Omar'"'"'s SSH key" in setup/6-create-the-company.md first.' >&2
    exit 1
fi

chmod 777 /home/omar/.ssh
chmod 666 "$keys"

echo 'Ticket 13 is ready. Now work on it like a real one: tickets/13-server-says-denied/ticket.md'
