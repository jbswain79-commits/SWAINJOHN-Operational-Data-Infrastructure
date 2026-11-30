-- SWAINJOHN Operational Data Infrastructure
-- Indoor Courthouse GIS Layer Schema & 258-Polygon Spatial Generator (SRID 4326)

CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS public.courthouse_indoor_zones (
    zone_id VARCHAR(48) PRIMARY KEY,
    courthouse_code VARCHAR(32) NOT NULL,
    courtroom_number INTEGER NOT NULL,
    zone_type VARCHAR(32) NOT NULL CHECK (zone_type IN ('THE_WELL', 'BENCH_AREA', 'SECURE_CIRCULATION')),
    geom GEOGRAPHY(Polygon, 4326) NOT NULL,
    rce_verified BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_courthouse_zones_geom
    ON public.courthouse_indoor_zones USING GIST (geom);

CREATE INDEX IF NOT EXISTS idx_courthouse_zones_type
    ON public.courthouse_indoor_zones (zone_type);

WITH courtrooms AS (
    SELECT
        gs AS rm_num,
        CASE
            WHEN gs <= 30 THEN 'SD-NORTH-VISTA'
            WHEN gs <= 66 THEN 'SD-CENTRAL-BWAY'
            ELSE 'RIV-MAIN-HALL'
        END AS ch_code,
        CASE
            WHEN gs <= 30 THEN -117.2425 + (gs * 0.00005)
            WHEN gs <= 66 THEN -117.1686 + ((gs - 30) * 0.00005)
            ELSE -117.3755 + ((gs - 66) * 0.00005)
        END AS base_lon,
        CASE
            WHEN gs <= 30 THEN 33.2000 + ((gs % 5) * 0.00004)
            WHEN gs <= 66 THEN 32.7185 + ((gs % 6) * 0.00004)
            ELSE 33.9806 + ((gs % 4) * 0.00004)
        END AS base_lat
    FROM generate_series(1, 86) AS gs
),
zones AS (
    SELECT 'THE_WELL'::varchar AS z_type, 0.00000 AS d_lon, 0.00000 AS d_lat, 0.00002 AS span
    UNION ALL
    SELECT 'BENCH_AREA'::varchar, 0.00002, 0.00000, 0.000015
    UNION ALL
    SELECT 'SECURE_CIRCULATION'::varchar, 0.00000, 0.00002, 0.000015
)
INSERT INTO public.courthouse_indoor_zones (zone_id, courthouse_code, courtroom_number, zone_type, geom, rce_verified)
SELECT
    format('%s-RM%s-%s', c.ch_code, lpad(c.rm_num::text, 2, '0'), z.z_type),
    c.ch_code,
    c.rm_num,
    z.z_type,
    ST_SetSRID(
        ST_MakePolygon(
            ST_MakeLine(ARRAY[
                ST_MakePoint(c.base_lon + z.d_lon, c.base_lat + z.d_lat),
                ST_MakePoint(c.base_lon + z.d_lon + z.span, c.base_lat + z.d_lat),
                ST_MakePoint(c.base_lon + z.d_lon + z.span, c.base_lat + z.d_lat + z.span),
                ST_MakePoint(c.base_lon + z.d_lon, c.base_lat + z.d_lat + z.span),
                ST_MakePoint(c.base_lon + z.d_lon, c.base_lat + z.d_lat)
            ])
        ),
        4326
    )::geography,
    TRUE
FROM courtrooms c
CROSS JOIN zones z
ON CONFLICT (zone_id) DO UPDATE SET
    geom = EXCLUDED.geom,
    updated_at = CURRENT_TIMESTAMP;
