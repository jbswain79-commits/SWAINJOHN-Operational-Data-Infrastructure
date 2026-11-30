#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - DIAGNOSTIC REPORT & METRICS VISUALIZER (SCHEMA MATCHED)
# Location: ~/scripts/view_metrics.sh
# ==============================================================================

DB_NAME="swainjohn_db"
PORT=5432

echo -e "\e[1;34m====================================================\e[0m"
echo -e "\e[1;32m      SWAINJOHN DATABASE PIPELINE DIAGNOSTICS       \e[0m"
echo -e "\e[1;34m====================================================\e[0m"
echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"

if ! pg_isready -p $PORT > /dev/null 2>&1; then
    echo -e "\e[1;31m[ERROR]\e[0m PostgreSQL server is not running on port $PORT."
    exit 1
fi

echo -e "\e[1;32m[OK]\e[0m Database server detected. Querying metrics...\n"

# 1. Total Processed Records
echo -e "\e[1;33m[1/3] Total Processed Ledger Transactions:\e[0m"
psql -d $DB_NAME -p $PORT -c "SELECT COUNT(*) AS total_transactions FROM ledger_transactions;"

# 2. Spatial Bounding Boxes & Attribute Nodes (Using boundary_geometry)
echo -e "\e[1;33m[2/3] Spatial Attribute Nodes Summary:\e[0m"
psql -d $DB_NAME -p $PORT -c "SELECT COUNT(*) AS total_nodes, COUNT(DISTINCT boundary_geometry) AS unique_geometries FROM spatial_attribute_nodes;"

# 3. Active Compliance Alerts Log (Using alert_id and error_log)
echo -e "\e[1;33m[3/3] Recent Compliance Alerts (Top 5):\e[0m"
psql -d $DB_NAME -p $PORT -c "SELECT alert_id, http_status_code, error_log, dispatched_at FROM compliance_alerts ORDER BY dispatched_at DESC LIMIT 5;"

echo -e "\e[1;34m====================================================\e[0m"
echo "Diagnostic check completed."
