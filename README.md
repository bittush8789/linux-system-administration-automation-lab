# Linux System Administration & Automation Lab

![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=Prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)

A complete, production-grade automation platform for managing Linux users, monitoring server health, automating backups, and auditing security. Designed to solve common repetitive operational challenges for System Administrators, DevOps Engineers, and SREs.

## Business Problem & Problem Statement
System administrators spend significant amounts of time performing repetitive Linux administration tasks manually. This platform aims to solve the following common challenges:
- Manual user management and inconsistent server configurations.
- Lack of automated health checks and centralized monitoring.
- Slow troubleshooting and delayed detection of service outages.
- Manual backup processes and lack of audit reports.
- Hidden security vulnerabilities (e.g., weak passwords, overly permissive sudo rules).

## Business Improvements
By implementing this automation lab, organizations will experience:
- **Reduced Operational Overhead**: Automation of mundane tasks frees up engineering hours for high-impact projects.
- **Improved Reliability**: Proactive monitoring and auto-remediation (like auto-restarting services) drastically reduce downtime.
- **Enhanced Security & Compliance**: Automated security audits and persistent logs ensure systems remain hardened and compliant with organizational policies.
- **Disaster Readiness**: Guaranteed, automated, and rotated backups prevent data loss.

## Features
- **User Management**: Automated scripts to create, lock, grant sudo, and manage SSH keys.
- **System Monitoring**: Scripts to monitor CPU, RAM, Disk, and load with thresholds.
- **Service Management**: Auto-restart capabilities for crashed services.
- **Backup & Restore**: Configurable tar/gzip backups with rotation.
- **Security Audit**: Scans for weak passwords, failed logins, and NOPASSWD vulnerabilities.
- **Observability Stack**: Bundled Docker Compose for Prometheus, Node Exporter, Alertmanager, and Grafana.

## Project Structure
```text
linux-system-administration-automation-lab/
├── backup/       # Backup scripts and data
├── configs/      # SQLite schemas and configs
├── docs/         # Architecture, installation, and runbooks
├── monitoring/   # Prometheus and Grafana stack
├── network/      # Network diagnostics
├── reports/      # Markdown health and security reports
├── scripts/      # Core bash and python utilities
├── security/     # Audit scripts
└── tests/        # PyTest and Bash tests
```

## Quick Start
1. Clone this repository to a Linux VM.
2. Follow the [Installation Guide](docs/Installation_Guide.md) to initialize the DB and Crontabs.
3. Start the monitoring stack: `cd monitoring && docker-compose up -d`.
4. Consult the [Operations Runbook](docs/Operations_Runbook.md) for daily tasks.

## Documentation
- [High-Level Design (HLD)](docs/HLD.md)
- [Low-Level Design (LLD)](docs/LLD.md)
- [Installation Guide](docs/Installation_Guide.md)
- [Operations Runbook](docs/Operations_Runbook.md)
- [Troubleshooting Guide](docs/Troubleshooting_Guide.md)
- [Security Guide](docs/Security_Guide.md)
