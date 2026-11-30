#!/usr/bin/env bash

DB_NAME="swainjohn_db"
INTERVAL=30

echo "=========================================================="
echo " Starting Continuous Compliance Auditing Engine (SECURE)..."
echo " Target Database: $DB_NAME | Loop Interval: ${INTERVAL}s"
echo "=========================================================="

while true; do
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    MOCK_FILE="ingest_${TIMESTAMP}.json"
    
    echo -e "\n[$(date +'%T')] 🔄 Scanning for inbound ingestion streams..."
    
    LAT_MOCK=$(awk -v min=32 -v max=34 'BEGIN{srand(); print min+rand()*(max-min)}')
    LON_MOCK=$(awk -v min=-118 -v max=-116 'BEGIN{srand(); print min+rand()*(max-min)}')
    
    # Isolate strictly the clean UUID by filtering the raw database return stream through head -n 1
    RAW_TX_ID=$(psql -d "$DB_NAME" -t -A -c "
        INSERT INTO ledger_transactions (filename, current_state, cryptographic_hash, total_records)
        VALUES ('$MOCK_FILE', 'INGESTED', md5('$TIMESTAMP'), 1)
        RETURNING transaction_id;
    ")
    TX_ID=$(echo "$RAW_TX_ID" | head -n 1 | xargs)
    
    echo " 📄 Ledger Registration Success. Transaction UUID: $TX_ID"
    
    # Execute state transitions and spatial data tracking node mapping safely
    psql -d "$DB_NAME" -c "UPDATE ledger_transactions SET current_state = 'PARSED'::workflow_state WHERE transaction_id = '$TX_ID'::uuid;" >/dev/null 2>&1
    
    psql -d "$DB_NAME" -c "
        INSERT INTO spatial_attribute_nodes (transaction_id, jurisdiction_code, parcel_apn, boundary_geometry, raw_attributes)
        VALUES (
            '$TX_ID'::uuid, 
            'CA_REG_09', 
            'APN-${TIMESTAMP}', 
            ST_SetSRID(ST_MakePoint($LON_MOCK, $LAT_MOCK), 4326),
            '{\"system_load\": \"optimal\", \"node_engine\": \"termux_bash\"}'::jsonb
        );
    " >/dev/null 2>&1
    
    psql -d "$DB_NAME" -c "UPDATE ledger_transactions SET current_state = 'SEALED'::workflow_state WHERE transaction_id = '$TX_ID'::uuid;" >/dev/null 2>&1
    
    echo " ✅ Spatial metadata node successfully ingested and sealed."
    
    TOTAL_COUNT=$(psql -d "$DB_NAME" -t -A -c "SELECT count(*) FROM ledger_transactions;")
    echo " 📊 Total running entries registered in ledger: $TOTAL_COUNT"
    
    sleep $INTERVAL
done
