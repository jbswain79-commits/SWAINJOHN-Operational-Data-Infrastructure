#!/bin/bash
# ==============================================================================
# SWAINJOHN PROJECT - GEOSPATIAL MAP DATA EXPORTER
# Location: ~/scripts/export_map.sh
# Description: Converts live PostGIS points into a browser-viewable GeoJSON file.
# ==============================================================================

DB_NAME="swainjohn_db"
PORT=5432
OUTPUT_FILE="$HOME/swainjohn_live_map.geojson"

echo -e "\e[1;34m====================================================\e[0m"
echo -e "\e[1;32m       GENERATING INTERACTIVE GEOJSON MAP FILE      \e[0m"
echo -e "\e[1;34m====================================================\e[0m"

# Execute PostGIS query to aggregate points directly into a standard GeoJSON FeatureCollection
psql -d $DB_NAME -p $PORT -t -A -c "
    SELECT json_build_object(
        'type', 'FeatureCollection',
        'features', json_object_agg(f.feature)
    )::text
    FROM (
        SELECT json_build_object(
            'type', 'Feature',
            'id', node_id,
            'geometry', ST_AsGeoJSON(boundary_geometry)::json,
            'properties', json_build_object(
                'parcel_apn', parcel_apn,
                'jurisdiction', jurisdiction_code,
                'tx_id', transaction_id
            )
        ) AS feature
        FROM (SELECT * FROM spatial_attribute_nodes ORDER BY node_id DESC LIMIT 50) sub
    ) f;
" > "$OUTPUT_FILE"

# Clean up raw output formatting artifacts from psql brackets if present
sed -i 's/^\[//g' "$OUTPUT_FILE"
sed -i 's/\]$//g' "$OUTPUT_FILE"

echo -e "\e[1;32m[OK]\e[0m Interactive map data file created successfully!"
echo "File Location: $OUTPUT_FILE"
echo -e "\e[1;34m====================================================\e[0m"
