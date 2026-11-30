#!/usr/bin/env bash
DB_NAME="soggy_observatory"
LOG_FILE="$HOME/gateway_runtime.log"

clear
echo "========================================================================"
echo "         SWAINJOHN ALGORITHMIC OBSERVATORY TELEMETRY SYSTEM CORE        "
echo "========================================================================"
echo "TIMESTAMP : $(date)"
echo "NODE STATE: RUNNING (TERMUX_NODE_ALPHA)"
echo "------------------------------------------------------------------------"
if pg_isready -d "$DB_NAME" > /dev/null 2>&1; then
    echo "    [+] PostgreSQL Engine: ONLINE"
else
    echo "    [-] PostgreSQL Engine: OFFLINE"
fi
if ss -tulpn 2>/dev/null | grep -q ":8080 "; then
    echo "    [+] FastAPI Gateway  : ONLINE (Listening on 8080)"
else
    echo "    [-] FastAPI Gateway  : OFFLINE"
fi
echo -e "\n==> Shared Memory Buffer Cache Efficiency Tracker:"
psql -d "$DB_NAME" -t -A -c "SELECT '    -> Cache Hit Ratio: ' || ROUND((blks_hit::numeric / (blks_hit + blks_read + 0.0001)) * 100, 2) || '%' FROM pg_stat_database WHERE datname = '$DB_NAME';"
echo "========================================================================"
