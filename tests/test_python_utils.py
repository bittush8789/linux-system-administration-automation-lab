import os
import sqlite3
import pytest
import sys
import tempfile
import json

# Add scripts directory to path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'scripts')))

import db_manager

@pytest.fixture
def temp_db():
    # Setup
    fd, path = tempfile.mkstemp()
    os.environ['DB_PATH'] = path
    
    yield path
    
    # Teardown
    os.close(fd)
    os.remove(path)

def test_init_db(temp_db):
    db_manager.init_db()
    assert os.path.exists(temp_db)
    
    conn = sqlite3.connect(temp_db)
    cur = conn.cursor()
    cur.execute("SELECT name FROM sqlite_master WHERE type='table';")
    tables = [t[0] for t in cur.fetchall()]
    conn.close()
    
    assert 'user_actions' in tables
    assert 'health_reports' in tables
    assert 'security_reports' in tables
    assert 'backup_records' in tables
    assert 'alert_history' in tables

def test_log_action(temp_db):
    db_manager.init_db()
    
    db_manager.log_action(
        table="user_actions",
        action="TEST_ACTION",
        target_user="testuser",
        status="SUCCESS",
        executed_by="admin",
        details="test"
    )
    
    conn = sqlite3.connect(temp_db)
    cur = conn.cursor()
    cur.execute("SELECT * FROM user_actions WHERE target_user='testuser'")
    row = cur.fetchone()
    conn.close()
    
    assert row is not None
    assert row[2] == "TEST_ACTION"
    assert row[3] == "testuser"
    assert row[4] == "SUCCESS"
