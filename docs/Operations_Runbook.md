# Operations Runbook

## User Management
**Create a user:**
```bash
./scripts/user_management.sh create john.doe
```
**Grant Sudo Access:**
```bash
./scripts/user_management.sh sudo-access john.doe
```
**Add SSH Key:**
```bash
./scripts/user_management.sh add-ssh john.doe "ssh-rsa AAAA..."
```

## Service Management
**Restart a failed service (e.g., nginx):**
```bash
./scripts/service_manager.sh restart nginx
```
**Enable Auto-Restart for a critical service:**
*Add to crontab:* `* * * * * /opt/sysadmin-lab/scripts/service_manager.sh auto-restart nginx`

## Backups
**Manual Directory Backup:**
```bash
./backup/backup_manager.sh dir /var/www/html
```
*Backups are rotated automatically (keeps the last 5).*

## Reporting
**Generate Health Report:**
```bash
python3 scripts/report_generator.py --type health
```
*Reports are saved in the `reports/` directory as markdown files.*
