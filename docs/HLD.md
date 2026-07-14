# High-Level Design (HLD)

## Overview
The Linux System Administration & Automation Lab is a complete solution for managing, monitoring, securing, and maintaining Linux servers.

## Architecture

```mermaid
graph TD
    subgraph "Core Components"
        B_Script[Bash Scripts]
        P_Utils[Python Utilities]
        SQLite[(SQLite DB)]
        Cron(Cron Jobs)
    end
    
    subgraph "Observability Stack"
        Prometheus[Prometheus]
        NodeExp[Node Exporter]
        AlertMan[Alertmanager]
        Grafana[Grafana]
    end
    
    subgraph "External"
        Admin[System Administrator]
        Slack[Slack/Email]
    end

    Admin -->|Executes| B_Script
    Cron -->|Triggers| B_Script
    
    B_Script -->|Logs Data| P_Utils
    P_Utils -->|Writes/Reads| SQLite
    P_Utils -->|Sends Alerts| Slack
    
    NodeExp -->|Scraped by| Prometheus
    Prometheus -->|Triggers Alerts| AlertMan
    AlertMan -->|Sends Notifications| Slack
    Prometheus -->|Queried by| Grafana
    Admin -->|Views Dashboards| Grafana
```

## Component Description
1. **Bash Scripts**: Handles OS-level interactions (users, services, backups, network, logs).
2. **Python Utilities**: Abstracts database operations and external alerting integrations.
3. **SQLite Database**: Stores history, reports, and backup records locally.
4. **Prometheus & Node Exporter**: Scrapes server metrics like CPU, RAM, Disk, and Network.
5. **Grafana**: Provides visual dashboards of the metrics scraped by Prometheus.
6. **Alertmanager**: Routes alerts triggered by Prometheus rules.
