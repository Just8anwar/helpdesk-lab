# shellcheck shell=bash
# LabGuard for Linux: the safety check that every shell script in this repo runs first.
#
# A script may only continue when ALL of these are true:
#   1. It runs as root on Ubuntu.
#   2. The computer is a virtual machine.
#   3. The computer name is exactly lm-srv01.
#   4. A marker file exists that was made for this exact virtual machine.
#
# If one check fails, or cannot be answered, the script stops before it changes anything.
# There is no switch to turn this off.

LAB_HOSTNAME='lm-srv01'
LAB_MARKER='/etc/helpdesk-lab/lab-machine'

# Prints one line per problem. No lines means every check passed.
# Usage: lab_problems STAGE USER_ID OS_ID VIRT HOSTNAME MACHINE_ID MARKER_ID
lab_problems() {
    local stage=$1 user_id=$2 os_id=$3 virt=$4 name=$5 machine_id=$6 marker_id=$7

    [ "$user_id" = '0' ] || echo 'The script is not running with sudo.'
    [ "$os_id" = 'ubuntu' ] || echo "This is not Ubuntu (found: ${os_id:-unknown})."
    case $virt in
        oracle | vmware | microsoft | kvm | qemu) ;;
        *) echo "This is not a virtual machine (found: ${virt:-unknown})." ;;
    esac
    [ "$name" = "$LAB_HOSTNAME" ] || echo "The computer name is '$name', but this script only runs on '$LAB_HOSTNAME'."
    if [ "$stage" != 'register' ]; then
        if [ -z "$marker_id" ]; then
            echo 'The lab marker file is missing. Run scripts/setup/register-lab-machine.sh in the virtual machine first.'
        elif [ -z "$machine_id" ] || [ "$marker_id" != "$machine_id" ]; then
            echo 'The lab marker file was made for a different computer.'
        fi
    fi
    return 0
}

# Stops the calling script unless this is the lab server.
assert_lab_machine() {
    local stage=${1:-full} os_id='' virt='' machine_id='' marker_id='' problems

    [ -r /etc/os-release ] && os_id=$(sed -n 's/^ID=//p' /etc/os-release | tr -d '"')
    virt=$(systemd-detect-virt --vm 2>/dev/null) || true
    [ -r /etc/machine-id ] && machine_id=$(cat /etc/machine-id)
    [ -r "$LAB_MARKER" ] && marker_id=$(cat "$LAB_MARKER")

    problems=$(lab_problems "$stage" "$(id -u)" "$os_id" "$virt" "$(uname -n)" "$machine_id" "$marker_id")
    if [ -n "$problems" ]; then
        {
            echo
            echo 'STOPPED. Nothing was changed on this computer.'
            echo 'This script only runs on lm-srv01, the Linux server of the practice lab.'
            while IFS= read -r line; do echo "  - $line"; done <<<"$problems"
            echo
        } >&2
        exit 1
    fi
}
