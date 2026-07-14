#!/usr/bin/env python3
"""
Report Generator for Linux System Administration & Automation Lab.
Fetches data from the SQLite database and generates Markdown/HTML reports.
"""
import sqlite3
import os
import sys
import argparse
from datetime import datetime

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.environ.get('DB_PATH', os.path.join(BASE_DIR, 'configs', 'sysadmin.db'))
REPORTS_DIR = os.path.join(BASE_DIR, 'reports')

def get_connection():
    if not os.path.exists(DB_PATH):
        print(f"Error: Database file not found at {DB_PATH}")
        sys.exit(1)
    return sqlite3.connect(DB_PATH)

def generate_health_report():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT * FROM health_reports ORDER BY timestamp DESC LIMIT 20")
    records = cur.fetchall()
    conn.close()

    os.makedirs(REPORTS_DIR, exist_ok=True)
    report_path = os.path.join(REPORTS_DIR, f"health_report_{datetime.now().strftime('%Y%m%d_%H%M%S')}.md")
    
    with open(report_path, 'w') as f:
        f.write("# System Health Report\n\n")
        f.write(f"Generated at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
        f.write("| ID | Timestamp | CPU (%) | Mem (%) | Disk (%) | Load | Status |\n")
        f.write("|----|-----------|---------|---------|----------|------|--------|\n")
        for row in records:
            f.write(f"| {row[0]} | {row[1]} | {row[2]:.2f} | {row[3]:.2f} | {row[4]:.2f} | {row[5]} | {row[6]} |\n")
            
    print(f"Health report generated at {report_path}")

def generate_security_report():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT * FROM security_reports ORDER BY timestamp DESC LIMIT 20")
    records = cur.fetchall()
    conn.close()

    os.makedirs(REPORTS_DIR, exist_ok=True)
    report_path = os.path.join(REPORTS_DIR, f"security_report_{datetime.now().strftime('%Y%m%d_%H%M%S')}.md")
    
    with open(report_path, 'w') as f:
        f.write("# Security Audit Report\n\n")
        f.write(f"Generated at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
        f.write("| ID | Timestamp | Failed Logins | Unauthorized Attempts | Status | Details |\n")
        f.write("|----|-----------|---------------|-----------------------|--------|---------|\n")
        for row in records:
            f.write(f"| {row[0]} | {row[1]} | {row[2]} | {row[3]} | {row[4]} | {row[5]} |\n")
            
    print(f"Security report generated at {report_path}")

def main():
    parser = argparse.ArgumentParser(description="Report Generator Utility")
    parser.add_argument("--type", choices=['health', 'security', 'all'], default='all', help="Type of report to generate")
    args = parser.parse_args()

    if args.type in ['health', 'all']:
        generate_health_report()
    if args.type in ['security', 'all']:
        generate_security_report()

if __name__ == "__main__":
    main()
