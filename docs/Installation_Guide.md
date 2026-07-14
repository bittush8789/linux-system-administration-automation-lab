# Installation Guide

## Prerequisites
- A Linux VM (Ubuntu 22.04/24.04, RHEL 9, Rocky Linux, or Amazon Linux).
- `git` installed.
- `python3` and `python3-pip` installed.
- `docker` and `docker-compose` installed (for the monitoring stack).

## Step 1: Clone the Repository
Clone the repository to your Linux environment, typically in `/opt/`.
```bash
git clone https://github.com/yourusername/linux-system-administration-automation-lab.git /opt/sysadmin-lab
cd /opt/sysadmin-lab
```

## Step 2: Make Scripts Executable
```bash
chmod +x scripts/*.sh backup/*.sh security/*.sh network/*.sh
chmod +x scripts/*.py
```

## Step 3: Initialize the Database
Run the Python database manager to set up the SQLite database.
```bash
python3 scripts/db_manager.py init
```
*Verify that `configs/sysadmin.db` was created.*

## Step 4: Setup Crontabs
To automate health checks and log analysis, add them to root's crontab:
```bash
sudo crontab -e
```
Add the following lines:
```cron
*/5 * * * * /opt/sysadmin-lab/scripts/health_check.sh >> /var/log/health_check.log 2>&1
0 2 * * * /opt/sysadmin-lab/backup/backup_manager.sh dir /etc >> /var/log/backup.log 2>&1
0 3 * * * /opt/sysadmin-lab/security/security_audit.sh >> /var/log/security_audit.log 2>&1
```

## Step 5: Start the Monitoring Stack
Navigate to the monitoring directory and start Docker Compose.
```bash
cd /opt/sysadmin-lab/monitoring
sudo docker-compose up -d
```
Access Grafana at `http://<your-vm-ip>:3000` (User: admin / Pass: admin).
