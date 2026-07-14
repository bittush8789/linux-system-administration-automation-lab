#!/usr/bin/env python3
"""
Alert Processor for Linux System Administration & Automation Lab.
Checks thresholds in the database and sends alerts via simulated channels.
"""
import sqlite3
import os
import sys
import argparse
import json
import urllib.request
from datetime import datetime

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.environ.get('DB_PATH', os.path.join(BASE_DIR, 'configs', 'sysadmin.db'))
SLACK_WEBHOOK_URL = os.environ.get('SLACK_WEBHOOK_URL', '')

def get_connection():
    if not os.path.exists(DB_PATH):
        print(f"Error: Database file not found at {DB_PATH}")
        sys.exit(1)
    return sqlite3.connect(DB_PATH)

def send_slack_alert(message):
    if not SLACK_WEBHOOK_URL:
        print(f"[MOCK SLACK] Alert: {message}")
        return True
        
    data = json.dumps({"text": message}).encode("utf-8")
    req = urllib.request.Request(SLACK_WEBHOOK_URL, data=data, headers={'Content-Type': 'application/json'})
    try:
        urllib.request.urlopen(req)
        print("Slack alert sent successfully.")
        return True
    except Exception as e:
        print(f"Failed to send Slack alert: {e}")
        return False

def check_unnotified_alerts():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, timestamp, alert_type, severity, message FROM alert_history WHERE notified = 0")
    alerts = cur.fetchall()
    
    for alert in alerts:
        alert_id, timestamp, alert_type, severity, message = alert
        full_message = f"[{severity.upper()}] {alert_type} at {timestamp}: {message}"
        
        if send_slack_alert(full_message):
            cur.execute("UPDATE alert_history SET notified = 1 WHERE id = ?", (alert_id,))
            conn.commit()
            
    conn.close()

def create_alert(alert_type, severity, message):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(
        "INSERT INTO alert_history (alert_type, severity, message, notified) VALUES (?, ?, ?, 0)",
        (alert_type, severity, message)
    )
    conn.commit()
    conn.close()
    print(f"Alert created: {alert_type} - {severity}")
    check_unnotified_alerts()

def main():
    parser = argparse.ArgumentParser(description="Alert Processor Utility")
    subparsers = parser.add_subparsers(dest="command")
    
    check_parser = subparsers.add_parser("process", help="Process unnotified alerts")
    
    create_parser = subparsers.add_parser("create", help="Create a new alert")
    create_parser.add_argument("--type", required=True, help="Alert type (e.g., CPU_HIGH)")
    create_parser.add_argument("--severity", required=True, choices=['INFO', 'WARNING', 'CRITICAL'])
    create_parser.add_argument("--message", required=True, help="Alert message description")
    
    args = parser.parse_args()
    
    if args.command == "process":
        check_unnotified_alerts()
    elif args.command == "create":
        create_alert(args.type, args.severity, args.message)
    else:
        parser.print_help()

if __name__ == "__main__":
    main()
