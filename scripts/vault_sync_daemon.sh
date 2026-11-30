#!/bin/bash
PID_FILE="/tmp/swainjohn_vault_sync.pid"
if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    kill $(cat "$PID_FILE") 2>/dev/null
fi
echo $$ > "$PID_FILE"

while true; do
    rsync -aL --delete "$HOME/SWAINJOHN_Vault/" "$HOME/storage/shared/Documents/SWAINJOHN_Vault/" > /dev/null 2>&1
    sleep 60
done
