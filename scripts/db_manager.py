#!/usr/bin/env python3
"""
Database Manager for Linux System Administration & Automation Lab.
Handles SQLite database initialization and provides functions for logging metrics and actions.
"""
import sqlite3
import os
import sys
import argparse
import json

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.environ.get('DB_PATH', os.path.join(BASE_DIR, 'configs', 'sysadmin.db'))
SCHEMA_PATH = os.path.join(BASE_DIR, 'configs', 'schema.sql')

def get_connection():
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    return sqlite3.connect(DB_PATH)

def init_db():
    if not os.path.exists(SCHEMA_PATH):
        print(f"Error: Schema file not found at {SCHEMA_PATH}")
        sys.exit(1)
        
    conn = get_connection()
    try:
        with open(SCHEMA_PATH, 'r') as f:
            conn.executescript(f.read())
        conn.commit()
        print(f"Database successfully initialized at {DB_PATH}")
    except Exception as e:
        print(f"Error initializing database: {e}")
        sys.exit(1)
    finally:
        conn.close()

def log_action(table, **kwargs):
    """Generic logger for db tables."""
    conn = get_connection()
    try:
        columns = ', '.join(kwargs.keys())
        placeholders = ', '.join(['?' for _ in kwargs])
        sql = f"INSERT INTO {table} ({columns}) VALUES ({placeholders})"
        conn.execute(sql, tuple(kwargs.values()))
        conn.commit()
        print(f"Successfully logged to {table}.")
    except Exception as e:
        print(f"Error logging to {table}: {e}")
    finally:
        conn.close()

def main():
    parser = argparse.ArgumentParser(description="Database Manager Utility")
    subparsers = parser.add_subparsers(dest="command", help="Available commands")

    # Init DB command
    subparsers.add_parser("init", help="Initialize the SQLite database")

    # Log command
    log_parser = subparsers.add_parser("log", help="Log an entry to the database")
    log_parser.add_parser("table", help="Table name to insert data into")
    log_parser.add_argument("--table", required=True, help="Target table (e.g., user_actions)")
    log_parser.add_argument("--data", required=True, help="JSON string representing column-value pairs")

    args = parser.parse_args()

    if args.command == "init":
        init_db()
    elif args.command == "log":
        try:
            data = json.loads(args.data)
            log_action(args.table, **data)
        except json.JSONDecodeError:
            print("Error: --data must be a valid JSON string.")
            sys.exit(1)
    else:
        parser.print_help()

if __name__ == "__main__":
    main()
