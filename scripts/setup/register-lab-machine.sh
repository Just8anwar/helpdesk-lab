#!/usr/bin/env bash
# Marks the Linux virtual machine as part of the lab.
# Run it once inside lm-srv01, never on your real PC:  sudo bash register-lab-machine.sh
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../guard/lab-guard.sh
. "$here/../guard/lab-guard.sh"
assert_lab_machine register

echo "This computer: $(uname -n) (virtual machine type: $(systemd-detect-virt --vm))"
echo 'It will be marked as a machine that lab scripts may break.'
read -r -p 'Type THIS IS MY LAB VM to continue: ' answer
if [ "$answer" != 'THIS IS MY LAB VM' ]; then
    echo 'Nothing was changed.'
    exit 0
fi

install -d -m 755 "$(dirname "$LAB_MARKER")"
cat /etc/machine-id >"$LAB_MARKER"
chmod 644 "$LAB_MARKER"
echo 'Done. Lab scripts can now run on this virtual machine.'
