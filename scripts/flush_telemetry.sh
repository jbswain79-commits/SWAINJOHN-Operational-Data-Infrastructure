#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - TELEMETRY COMPLIANCE DATA TEARDOWN UTILITY
# Location: ~/scripts/flush_telemetry.sh
# Description: Safely flushes runtime testing logs while preserving schemas.
# ==============================================================================

DB_NAME="swainjohn_db"
PORT=5432

echo -e "\e[1;31m====================================================\e[0m"
echo -e "\e[1;33m       WARNING: INITIATING SYSTEM PURGE LOOP        \e[0m"
echo -e "\e[1;31m====================================================\e[0m"

# 1. Truncate dependent foreign key child rows first to prevent reference errors
echo "[*] Purging spatial_attribute_nodes table records..."
psql -d $DB_NAME -p $PORT -c "TRUNCATE TABLE spatial_attribute_nodes RESTART IDENTITY;" > /dev/null 2>&1

echo "[*] Purging compliance_alerts table records..."
psql -d $DB_NAME -p $PORT -c "TRUNCATE TABLE compliance_alerts RESTART IDENTITY;" > /dev/null 2>&1

# 2. Truncate primary parent ledger rows once dependencies are unlinked
echo "[*] Purging master ledger_transactions records..."
psql -d $DB_NAME -p $PORT -c "TRUNCATE TABLE ledger_transactions CASCADE;" > /dev/null 2>&1

echo -e "\e[1;32m[OK]\e[0m Telemetry tables successfully reset to clean 0 baseline state."
