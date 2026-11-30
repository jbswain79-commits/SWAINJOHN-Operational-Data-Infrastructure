#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - BACKGROUND MOCK DATA GENERATOR DAEMON (STABLE COORDINATES)
# Location: ~/scripts/mock_pipeline_daemon.sh
# ==============================================================================

DB_NAME="swainjohn_db"
PORT=5432
PID_FILE="/tmp/swainjohn_generator.pid"

if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    kill $(cat "$PID_FILE") 2>/dev/null
fi

echo $$ > "$PID_FILE"
echo -e "\e[1;32m[*] Spawning Patched Mock Data Generator [PID: $$]...\e[0m"

while true; do
    # Fetch unique system identifiers
    TX_UUID=$(psql -d $DB_NAME -p $PORT -t -c "SELECT gen_random_uuid();" | tr -d '[:space:]')
    NODE_UUID=$(psql -d $DB_NAME -p $PORT -t -c "SELECT gen_random_uuid();" | tr -d '[:space:]')
    
    # Ingest ledger transaction node
    psql -d $DB_NAME -p $PORT -c "INSERT INTO ledger_transactions (transaction_id, status, created_at) VALUES ('$TX_UUID', 'PROCESSED', NOW());" > /dev/null 2>&1
    
    # Generate balanced decimal ranges for Southern California region
    LAT_SUFFIX=$((RANDOM % 90000 + 10000))
    LON_SUFFIX=$((RANDOM % 90000 + 10000))
    RAND_LAT="33.$LAT_SUFFIX"
    RAND_LON="-117.$LON_SUFFIX"
    RAND_APN="APN-$(shuf -i 100-999 -n 1)-$(shuf -i 1000-9999 -n 1)"
    
    # Ingest linked spatial records utilizing the correct coordinate float parameters
    psql -d $DB_NAME -p $PORT -c "INSERT INTO spatial_attribute_nodes (node_id, transaction_id, jurisdiction_code, parcel_apn, boundary_geometry) VALUES ('$NODE_UUID', '$TX_UUID', 'CA-SD', '$RAND_APN', ST_SetSRID(ST_MakePoint($RAND_LON, $RAND_LAT), 4326));" > /dev/null 2>&1

    # Frequency throttling
    sleep 2.5
done
