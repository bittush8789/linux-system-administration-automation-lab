# Troubleshooting Guide

## Alerts not triggering
**Symptom:** You see high CPU but no Slack/Email alert is fired.
**Fix:**
1. Check if Alertmanager is running: `docker ps | grep alertmanager`
2. Check `sysadmin.db` for the alert history using sqlite3:
   ```bash
   sqlite3 configs/sysadmin.db "SELECT * FROM alert_history ORDER BY timestamp DESC LIMIT 5;"
   ```
3. Ensure the `SLACK_WEBHOOK_URL` is set in the environment where `alert_processor.py` runs.

## Backups Failing
**Symptom:** `backup_manager.sh` returns FAILED status.
**Fix:**
1. Ensure the user running the script has read permissions to the source directory and write permissions to `backup_data/`.
2. Check disk space: `df -h /`

## Grafana Dashboards are Empty
**Symptom:** Grafana loads but shows "No Data".
**Fix:**
1. Verify Prometheus is scraping Node Exporter: Go to `http://<ip>:9090/targets` and ensure `node_exporter` is UP.
2. Check if Docker container is resolving `node_exporter` correctly. Restart the stack:
   ```bash
   cd monitoring && docker-compose restart
   ```
