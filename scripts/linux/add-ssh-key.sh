#!/usr/bin/env bash
# Lets a user sign in with an SSH key. The user sends you their PUBLIC key (the .pub file).
# Usage:  sudo bash scripts/linux/add-ssh-key.sh omar
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=SCRIPTDIR/../guard/lab-guard.sh
. "$here/../guard/lab-guard.sh"
assert_lab_machine

user=${1:-}
if [ -z "$user" ] || ! id "$user" >/dev/null 2>&1; then
    echo "Usage: sudo bash $0 USERNAME   (the user must exist)" >&2
    exit 1
fi

read -r -p "Paste the public key of $user (one line that starts with ssh-): " key
if ! ssh-keygen -l -f /dev/stdin <<<"$key"; then
    echo 'That is not a valid public key. Nothing was changed.' >&2
    exit 1
fi

home=$(getent passwd "$user" | cut -d: -f6)
install -d -o "$user" -g "$user" -m 700 "$home/.ssh"
touch "$home/.ssh/authorized_keys"
grep -qxF "$key" "$home/.ssh/authorized_keys" || echo "$key" >>"$home/.ssh/authorized_keys"
chown "$user:$user" "$home/.ssh/authorized_keys"
chmod 600 "$home/.ssh/authorized_keys"
echo "Done. $user can sign in with this key."
