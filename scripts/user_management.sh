#!/usr/bin/env bash
# user_management.sh
# Manages users, groups, passwords, and SSH keys.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
DB_MANAGER_PY="$SCRIPT_DIR/db_manager.py"

log_action() {
    local action="$1"
    local target="$2"
    local status="$3"
    local details="$4"
    local user="$USER"
    
    if [[ -x "$DB_MANAGER_PY" ]] && [[ -f "$SCRIPT_DIR/../configs/sysadmin.db" ]]; then
        python3 "$DB_MANAGER_PY" log --table user_actions --data "{\"action\": \"$action\", \"target_user\": \"$target\", \"status\": \"$status\", \"executed_by\": \"$user\", \"details\": \"$details\"}" >/dev/null 2>&1 || true
    fi
}

usage() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo "Commands:"
    echo "  create <username>          Create a new user"
    echo "  delete <username>          Delete a user"
    echo "  lock <username>            Lock a user account"
    echo "  unlock <username>          Unlock a user account"
    echo "  reset-pwd <username>       Force password reset on next login"
    echo "  add-group <user> <group>   Add user to group"
    echo "  del-group <user> <group>   Remove user from group"
    echo "  sudo-access <username>     Grant sudo access (wheel/sudo group)"
    echo "  add-ssh <user> <key>       Add SSH public key for user"
    exit 1
}

if [[ $# -lt 1 ]]; then
    usage
fi

COMMAND="$1"
shift

case "$COMMAND" in
    create)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        if id "$USERNAME" &>/dev/null; then
            echo "Error: User $USERNAME already exists."
            log_action "CREATE_USER" "$USERNAME" "FAILED" "User already exists"
            exit 1
        fi
        useradd -m -s /bin/bash "$USERNAME"
        echo "User $USERNAME created successfully."
        log_action "CREATE_USER" "$USERNAME" "SUCCESS" ""
        ;;
    delete)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        if ! id "$USERNAME" &>/dev/null; then
            echo "Error: User $USERNAME does not exist."
            log_action "DELETE_USER" "$USERNAME" "FAILED" "User not found"
            exit 1
        fi
        userdel -r "$USERNAME"
        echo "User $USERNAME deleted successfully."
        log_action "DELETE_USER" "$USERNAME" "SUCCESS" ""
        ;;
    lock)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        usermod -L "$USERNAME"
        echo "User $USERNAME locked."
        log_action "LOCK_USER" "$USERNAME" "SUCCESS" ""
        ;;
    unlock)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        usermod -U "$USERNAME"
        echo "User $USERNAME unlocked."
        log_action "UNLOCK_USER" "$USERNAME" "SUCCESS" ""
        ;;
    reset-pwd)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        passwd -e "$USERNAME"
        echo "Password expiration set for $USERNAME. User must change password on next login."
        log_action "RESET_PWD" "$USERNAME" "SUCCESS" ""
        ;;
    add-group)
        USERNAME="${1:-}"
        GROUP="${2:-}"
        [[ -z "$USERNAME" || -z "$GROUP" ]] && usage
        if ! getent group "$GROUP" >/dev/null; then
            groupadd "$GROUP"
            echo "Group $GROUP created."
        fi
        usermod -aG "$GROUP" "$USERNAME"
        echo "User $USERNAME added to group $GROUP."
        log_action "ADD_GROUP" "$USERNAME" "SUCCESS" "Group: $GROUP"
        ;;
    del-group)
        USERNAME="${1:-}"
        GROUP="${2:-}"
        [[ -z "$USERNAME" || -z "$GROUP" ]] && usage
        gpasswd -d "$USERNAME" "$GROUP"
        echo "User $USERNAME removed from group $GROUP."
        log_action "DEL_GROUP" "$USERNAME" "SUCCESS" "Group: $GROUP"
        ;;
    sudo-access)
        USERNAME="${1:-}"
        [[ -z "$USERNAME" ]] && usage
        if getent group sudo >/dev/null; then
            usermod -aG sudo "$USERNAME"
        elif getent group wheel >/dev/null; then
            usermod -aG wheel "$USERNAME"
        else
            echo "Neither 'sudo' nor 'wheel' group found."
            log_action "SUDO_ACCESS" "$USERNAME" "FAILED" "No sudo/wheel group"
            exit 1
        fi
        echo "Sudo access granted to $USERNAME."
        log_action "SUDO_ACCESS" "$USERNAME" "SUCCESS" ""
        ;;
    add-ssh)
        USERNAME="${1:-}"
        PUB_KEY="${2:-}"
        [[ -z "$USERNAME" || -z "$PUB_KEY" ]] && usage
        USER_HOME=$(eval echo "~$USERNAME")
        if [[ ! -d "$USER_HOME" ]]; then
            echo "Error: Home directory for $USERNAME not found."
            exit 1
        fi
        mkdir -p "$USER_HOME/.ssh"
        echo "$PUB_KEY" >> "$USER_HOME/.ssh/authorized_keys"
        chmod 700 "$USER_HOME/.ssh"
        chmod 600 "$USER_HOME/.ssh/authorized_keys"
        chown -R "$USERNAME:$USERNAME" "$USER_HOME/.ssh"
        echo "SSH key added for $USERNAME."
        log_action "ADD_SSH_KEY" "$USERNAME" "SUCCESS" ""
        ;;
    *)
        usage
        ;;
esac
