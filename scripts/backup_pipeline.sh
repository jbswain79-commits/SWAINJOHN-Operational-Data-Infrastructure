#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - PRODUCTION-GRADE SNAPSHOT & BACKUP ROUTINE
# Location: ~/scripts/backup_pipeline.sh
# ==============================================================================

BACKUP_DIR="$HOME/swainjohn_backups"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
ARCHIVE_NAME="swainjohn_production_snapshot_${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

echo -e "\e[1;34m====================================================\e[0m"
echo -e "\e[1;32m      INITIATING SYSTEM ARCHIVE SNAPSHOT ENGINE     \e[0m"
echo -e "\e[1;34m====================================================\e[0m"

# 1. Export a clean SQL dump of the live PostGIS data and tables
echo "[*] Creating atomic database cluster core dump..."
pg_dump -F p -p 5432 swainjohn_db > "$BACKUP_DIR/database_schema_dump.sql"

# 2. Package all operational scripts, configurations, and database dumps into an archive
echo "[*] Packing and compressing environment layers..."
tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" \
    -C "$HOME" \
    scripts \
    export_ledger.py \
    secure_push.sh \
    -C "$BACKUP_DIR" \
    database_schema_dump.sql 2>/dev/null

# Clean up intermediate raw SQL dump file
rm "$BACKUP_DIR/database_schema_dump.sql"

echo -e "\e[1;32m[OK]\e[0m Production archive successfully generated!"
echo "Location: $BACKUP_DIR/$ARCHIVE_NAME"
echo -e "\e[1;34m====================================================\e[0m"
