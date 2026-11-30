#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - LIVE TELEMETRY DASHBOARD MONITOR
# Location: ~/scripts/watch_live_metrics.sh
# ==============================================================================

while true; do
    clear
    ~/scripts/view_metrics.sh
    echo -e "\n\e[1;30m[Press CTRL+C to detach dashboard view and exit]\e[0m"
    sleep 2
done
