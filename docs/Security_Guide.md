# Security Guide

## Security Best Practices Built-in
This lab follows least-privilege and strict auditing principles.

1. **SSH Key Authentication:** The `user_management.sh` tool encourages injecting SSH keys rather than passing passwords in plaintext.
2. **Audit Logging:** Every administrative action (User creation, backups, health checks) is logged persistently in SQLite.
3. **Automated Security Scans:** The `security_audit.sh` script actively scans for:
   - Root SSH Login enabled.
   - NOPASSWD entries in `/etc/sudoers`.
   - Users with empty passwords.
   - Brute-force SSH attempts via auth logs.

## Hardening the Lab VM
To further secure the machine running this lab:
- Ensure UFW/Firewalld is enabled and only allow ports 22 (SSH), 9090 (Prometheus), 3000 (Grafana).
  ```bash
  sudo ufw allow ssh
  sudo ufw allow 3000
  sudo ufw enable
  ```
- Change the default Grafana credentials immediately after the first login.
