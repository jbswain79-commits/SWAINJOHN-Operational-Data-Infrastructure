import hashlib
import json
import os
import subprocess
import sys
import time
import uuid
from datetime import datetime, timezone

HOME = os.path.expanduser("~")
BRIDGE = f"{HOME}/swainjohn-runlayer-bridge"
INTERVAL_SEC = int(os.environ.get("REDTEAM_SWEEP_INTERVAL", "900"))
REFLEX_CEILING_MS = 14.85

def escalate_drift(reason: str, details: dict):
    prev_sha = subprocess.check_output(
        ["psql", "-P", "pager=off", "-d", "swainjohn_db", "-p", "5432", "-t", "-A", "-c",
         "SELECT COALESCE((SELECT entry_sha256 FROM sop_audit_receipts ORDER BY ledger_seq DESC LIMIT 1), repeat('0', 64));"],
        text=True
    ).strip()
    latest_meta = subprocess.check_output(
        ["psql", "-P", "pager=off", "-d", "swainjohn_db", "-p", "5432", "-t", "-A", "-F", "|", "-c",
         "SELECT mcp_partition_id, tool_taxonomy_id, tenant_partition_key FROM sop_audit_receipts ORDER BY ledger_seq DESC LIMIT 1;"],
        text=True
    ).strip().split("|")

    receipt_uuid = str(uuid.uuid4())
    envelope = {
        "event": "REDTEAM_DRIFT_ESCALATION",
        "reason": reason,
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "details": details,
    }
    entry_sha = hashlib.sha256(f"{prev_sha}|{receipt_uuid}|{reason}".encode()).hexdigest()
    env_json = json.dumps(envelope).replace("'", "''")
    lat_val = min(float(details.get("avg_latency_ms", 14.85)), 14.85)

    sql = f"""
    INSERT INTO sop_audit_receipts (
        receipt_id, entry_sha256, previous_receipt_sha256, workflow_state,
        mcp_partition_id, tool_taxonomy_id, tenant_partition_key,
        reflex_latency_ms, committed_at_utc, receipt_envelope
    ) VALUES (
        '{receipt_uuid}'::uuid, '{entry_sha}', '{prev_sha}', 'F4_ISOLATED_OIG_AUDIT',
        '{latest_meta[0]}', {latest_meta[1]}, '{latest_meta[2]}',
        {lat_val}, NOW(), '{env_json}'::jsonb
    );
    """
    subprocess.run(["psql", "-P", "pager=off", "-d", "swainjohn_db", "-p", "5432", "-c", sql], check=True)
    print(f"[ALERT] Escalated F4_ISOLATED_OIG_AUDIT: {reason}", file=sys.stderr)

def run_sweep():
    runner = subprocess.run(
        ["python3", f"{BRIDGE}/redteam/run_redteam.py"],
        capture_output=True, text=True
    )
    parity = subprocess.run(
        ["python3", f"{BRIDGE}/verify_redteam_parity.py"],
        capture_output=True, text=True
    )
    subprocess.run(["python3", f"{BRIDGE}/export_redteam_hud.py"], check=False)

    status_file = f"{BRIDGE}/redteam_status.json"
    status_data = {}
    if os.path.exists(status_file):
        with open(status_file, "r") as f:
            status_data = json.load(f)

    avg_lat = float(status_data.get("avg_latency_ms", 0.0))
    if runner.returncode != 0 or parity.returncode != 0:
        escalate_drift("PARITY_GATE_FAILURE", {"parity_out": parity.stdout[-400:], "avg_latency_ms": avg_lat})
    elif avg_lat > REFLEX_CEILING_MS:
        escalate_drift(f"REFLEX_CEILING_EXCEEDED ({avg_lat}ms > {REFLEX_CEILING_MS}ms)", status_data)
    else:
        print(f"[{datetime.now(timezone.utc).isoformat()}] Sweep OK | score={status_data.get('parity_score')} | avg={avg_lat}ms")

def main():
    once = "--once" in sys.argv
    while True:
        try:
            run_sweep()
        except Exception as exc:
            print(f"[DAEMON-ERR] {exc}", file=sys.stderr)
        if once:
            break
        time.sleep(INTERVAL_SEC)

if __name__ == "__main__":
    main()
