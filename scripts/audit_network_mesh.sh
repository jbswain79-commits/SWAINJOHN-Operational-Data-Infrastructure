#!/usr/bin/env bash
# SWAINJOHN System Architecture - Non-Root Network Socket Auditor

set -euo pipefail

echo "========================================================================"
echo "         SWAINJOHN NETLINK BYPASS NETWORK VERIFICATION MATRIX           "
echo "========================================================================"

echo "==> Checking Process Table Resource Allocations..."
if pgrep -f "uvicorn" > /dev/null; then
    echo "    [+] Ingestion Gateway Process (Uvicorn): ACTIVE (PID: $(pgrep -f "uvicorn" | head -n 1))"
else
    echo "    [-] Ingestion Gateway Process (Uvicorn): OFFLINE"
fi

if pgrep -f "postgres" > /dev/null; then
    echo "    [+] Storage Engine Process (Postgres): ACTIVE (PID: $(pgrep -f "postgres" | head -n 1))"
else
    echo "    [-] Storage Engine Process (Postgres): OFFLINE"
fi

echo -e "\n==> Probing Active Local Network Loopback Sockets..."
# Non-blocking connection test to port 8081
if curl -s -m 2 http://localhost:8081/ > /dev/null; then
    echo "    [+] Port 8081 [FastAPI Gateway] : LISTENING / REACHABLE"
else
    echo "    [-] Port 8081 [FastAPI Gateway] : UNREACHABLE"
fi

# Non-blocking validation to port 5432
if pg_isready -q; then
    echo "    [+] Port 5432 [PostGIS Cluster] : LISTENING / ACCEPTING"
else
    echo "    [-] Port 5432 [PostGIS Cluster] : UNREACHABLE"
fi
echo "========================================================================"
