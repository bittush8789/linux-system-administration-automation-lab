# Low-Level Design (LLD)

## Sequence Diagram: Health Check & Alerting

```mermaid
sequenceDiagram
    participant Cron
    participant Bash as health_check.sh
    participant Python as alert_processor.py
    participant DB as SQLite
    participant Slack as Webhook
    
    Cron->>Bash: Execute (every 5m)
    Bash->>Bash: Collect CPU, RAM, Disk metrics
    
    alt CPU > 80%
        Bash->>Python: Create Alert (CPU_HIGH)
        Python->>DB: INSERT into alert_history
        Python->>Slack: Send HTTP POST Alert
    end
    
    Bash->>Python: Log Health Data
    Python->>DB: INSERT into health_reports
```

## Data Flow Diagram

```mermaid
flowchart LR
    A[OS Metrics] -->|top/free/df| B(health_check.sh)
    B -->|JSON Payload| C(db_manager.py)
    C -->|INSERT| D[(sysadmin.db)]
    
    E[User Management] -->|bash commands| F(user_management.sh)
    F -->|JSON Payload| C
    
    G(report_generator.py) -->|SELECT| D
    D -->|Data| G
    G -->|Markdown| H[Reports Directory]
```

## Database Schema (SQLite)

- **user_actions**: `id`, `timestamp`, `action`, `target_user`, `status`, `executed_by`, `details`
- **health_reports**: `id`, `timestamp`, `cpu_usage_percent`, `memory_usage_percent`, `disk_usage_percent`, `load_average`, `status`
- **security_reports**: `id`, `timestamp`, `failed_logins`, `unauthorized_attempts`, `status`, `details`
- **backup_records**: `id`, `timestamp`, `backup_type`, `source_path`, `destination_path`, `status`, `size_bytes`, `details`
- **alert_history**: `id`, `timestamp`, `alert_type`, `severity`, `message`, `notified`
