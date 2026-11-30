#!/usr/bin/env bash

OUT_FILE="${SWAINJOHN_EXPORT_DIR:-./spatial_exports}/north_sd_corridor_nodes.geojson"

SQL="
SELECT json_build_object(
    'type', 'FeatureCollection',
    'name', 'SWAINJOHN_North_San_Diego_Observatory_Nodes',
    'generated_at', now(),
    'features', COALESCE(json_agg(
        json_build_object(
            'type', 'Feature',
            'id', node_id,
            'geometry', ST_AsGeoJSON(geom::geometry)::json,
            'properties', json_build_object(
                'jurisdiction', jurisdiction,
                'corridor_name', corridor_name,
                'rce_verified', rce_verified,
                'spatial_friction', spatial_friction,
                'updated_at', updated_at
            )
        )
    ), '[]'::json)
)
FROM public.spatial_telemetry_nodes;
"

psql -t -A -d "${DB_NAME:-swainjohn_db}" -c "$SQL" | python3 -m json.tool > "$OUT_FILE"
echo "[OK] GeoJSON FeatureCollection exported to $OUT_FILE"
