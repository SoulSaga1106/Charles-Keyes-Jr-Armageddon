#!/bin/bash
set -euo pipefail

yum update -y
yum install -y python3 python3-pip jq mysql

mkdir -p /opt/labapp
mkdir -p /var/log/labapp
chmod 755 /var/log/labapp

cat > /opt/labapp/app.py <<'PY'
import json
import os
from datetime import datetime

import boto3
import pymysql
from flask import Flask, request

REGION = os.environ.get("AWS_REGION", "us-east-1")
SECRET_ID = os.environ.get("SECRET_ID", "lab/rds/mysql")
LOG_FILE = "/var/log/labapp/app.log"

METRIC_NAMESPACE = os.environ.get("METRIC_NAMESPACE", "Lab/lochearn")
METRIC_NAME = os.environ.get("METRIC_NAME", "DBConnectionErrors")

app = Flask(__name__)

def log(msg):
    ts = datetime.utcnow().isoformat()
    with open(LOG_FILE, "a") as f:
        f.write(f"{ts}Z {msg}\n")

def get_secret():
    client = boto3.client("secretsmanager", region_name=REGION)
    resp = client.get_secret_value(SecretId=SECRET_ID)
    return json.loads(resp["SecretString"])

def put_metric():
    cw = boto3.client("cloudwatch", region_name=REGION)
    cw.put_metric_data(
        Namespace=METRIC_NAMESPACE,
        MetricData=[{"MetricName": METRIC_NAME, "Value": 1, "Unit": "Count"}],
    )

def get_conn():
    s = get_secret()
    return pymysql.connect(
        host=s["host"],
        user=s["username"],
        password=s["password"],
        database=s["dbname"],
        port=int(s["port"]),
        connect_timeout=5,
        autocommit=True,
    )

@app.get("/")
def home():
    return (
        "EC2 → RDS Integration Lab\n"
        "Try:\n"
        "  /init\n"
        "  /add?note=test\n"
        "  /list\n"
        "  /health\n"
    ), 200, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/health")
def health():
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
        log("HEALTH OK db_connect=success")
        return "OK\n", 200, {"Content-Type": "text/plain; charset=utf-8"}
    except Exception as e:
        log(f"HEALTH ERROR db_connect=fail err={e!r}")
        try:
            put_metric()
        except Exception:
            pass
        return "DB FAIL\n", 500, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/init")
def init_db():
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "CREATE TABLE IF NOT EXISTS notes ("
                    " id INT AUTO_INCREMENT PRIMARY KEY,"
                    " note VARCHAR(255) NOT NULL,"
                    " created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    ")"
                )
        log("INIT OK")
        return "OK: initialized\n", 200, {"Content-Type": "text/plain; charset=utf-8"}
    except Exception as e:
        log(f"INIT ERROR err={e!r}")
        try:
            put_metric()
        except Exception:
            pass
        return "ERROR\n", 500, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/add")
def add_note():
    note = request.args.get("note", "").strip()
    if not note:
        return "ERROR: provide ?note=...\n", 400, {"Content-Type": "text/plain; charset=utf-8"}
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("INSERT INTO notes(note) VALUES (%s)", (note,))
        log(f"ADD OK note={note!r}")
        return f"OK: inserted '{note}'\n", 200, {"Content-Type": "text/plain; charset=utf-8"}
    except Exception as e:
        log(f"ADD ERROR note={note!r} err={e!r}")
        try:
            put_metric()
        except Exception:
            pass
        return "ERROR\n", 500, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/list")
def list_notes():
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT id, note, created_at FROM notes ORDER BY id DESC LIMIT 50")
                rows = cur.fetchall()
        out = ["id\tnote\tcreated_at"]
        for r in rows:
            out.append(f"{r[0]}\t{r[1]}\t{r[2]}")
        log(f"LIST OK count={len(rows)}")
        return "\n".join(out) + "\n", 200, {"Content-Type": "text/plain; charset=utf-8"}
    except Exception as e:
        log(f"LIST ERROR err={e!r}")
        try:
            put_metric()
        except Exception:
            pass
        return "ERROR\n", 500, {"Content-Type": "text/plain; charset=utf-8"}

if __name__ == "__main__":
    log("START app_boot=1")
    app.run(host="0.0.0.0", port=80)
PY

pip3 install --no-cache-dir flask pymysql boto3 cryptography

cat > /etc/systemd/system/labapp.service <<'UNIT'
[Unit]
Description=EC2 RDS Integration Lab App (Flask)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
Environment=AWS_REGION=us-east-1
Environment=SECRET_ID=lab/rds/mysql
Environment=METRIC_NAMESPACE=Lab/lochearn
Environment=METRIC_NAME=DBConnectionErrors
ExecStart=/usr/bin/python3 /opt/labapp/app.py
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now labapp