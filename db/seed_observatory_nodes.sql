-- SWAINJOHN Operational Data Infrastructure
-- Complete 176-Node Regional, Maritime & Federal Telemetry Seed (SRID 4326)
-- Pairs with db/courthouse_indoor_zones.sql (258 polygons) = 434 Total Spatial Nodes

-- Part A: 16 Primary Jurisdictional Observatory & USCG Sector Nodes
INSERT INTO public.spatial_telemetry_nodes (
    node_id,
    jurisdiction,
    corridor_name,
    geom,
    rce_verified,
    spatial_friction
)
VALUES
    ('NODE-FBK-001', 'CA-SD-FALLBROOK', 'Fallbrook Downtown & Mission Rd Corridor', ST_SetSRID(ST_MakePoint(-117.2511, 33.3806), 4326)::geography, TRUE, 0.1400),
    ('NODE-FBK-002', 'CA-SD-FALLBROOK', 'I-15 / SR-76 Pala Mesa Interchange', ST_SetSRID(ST_MakePoint(-117.1564, 33.3562), 4326)::geography, TRUE, 0.2100),
    ('NODE-OCN-001', 'CA-SD-OCEANSIDE', 'Oceanside Harbor & Coastal Transit Hub', ST_SetSRID(ST_MakePoint(-117.3925, 33.2089), 4326)::geography, TRUE, 0.1800),
    ('NODE-OCN-002', 'CA-SD-OCEANSIDE', 'SR-76 San Luis Rey River Corridor', ST_SetSRID(ST_MakePoint(-117.3389, 33.2255), 4326)::geography, TRUE, 0.1600),
    ('NODE-VST-001', 'CA-SD-VISTA', 'Vista Civic Center & SR-78 Corridor', ST_SetSRID(ST_MakePoint(-117.2425, 33.2000), 4326)::geography, TRUE, 0.1500),
    ('NODE-ESC-001', 'CA-SD-ESCONDIDO', 'Escondido I-15 / SR-78 Transit Nexus', ST_SetSRID(ST_MakePoint(-117.0864, 33.1192), 4326)::geography, TRUE, 0.1900),
    ('NODE-BNS-001', 'CA-SD-BONSALL', 'Bonsall San Luis Rey River Bridge SR-76', ST_SetSRID(ST_MakePoint(-117.2256, 33.2889), 4326)::geography, TRUE, 0.1300),
    ('NODE-VLC-001', 'CA-SD-VALLEYCTR', 'Valley Center Grade & Cole Grade Rd Node', ST_SetSRID(ST_MakePoint(-117.0342, 33.2184), 4326)::geography, TRUE, 0.1700),
    ('NODE-PLA-001', 'CA-SD-PALA', 'Pala SR-76 East Tribal & Highway Boundary', ST_SetSRID(ST_MakePoint(-117.0761, 33.3653), 4326)::geography, TRUE, 0.1400),
    ('NODE-TEM-001', 'CA-RIV-TEMECULA', 'Temecula I-15 / I-215 Split Observatory', ST_SetSRID(ST_MakePoint(-117.1484, 33.4936), 4326)::geography, TRUE, 0.2200),
    ('NODE-MUR-001', 'CA-RIV-MURRIETA', 'Murrieta I-215 / Clinton Keith Corridor', ST_SetSRID(ST_MakePoint(-117.2139, 33.5539), 4326)::geography, TRUE, 0.1800),
    ('NODE-HMT-001', 'CA-RIV-HEMET', 'Hemet SR-74 / Florida Ave Jurisdictional Node', ST_SetSRID(ST_MakePoint(-116.9719, 33.7475), 4326)::geography, TRUE, 0.2000),
    ('NODE-RIV-001', 'CA-RIV-RIVERSIDE', 'Riverside Superior Court & SR-91 Civic Hub', ST_SetSRID(ST_MakePoint(-117.3755, 33.9806), 4326)::geography, TRUE, 0.2400),
    ('NODE-USCG-001', 'USCG-SEC-SD-NORTH', 'San Onofre / Camp Pendleton Coastal Sector', ST_SetSRID(ST_MakePoint(-117.5542, 33.3714), 4326)::geography, TRUE, 0.1100),
    ('NODE-USCG-002', 'USCG-SEC-SD-CENTRAL', 'Carlsbad / Agua Hedionda Maritime Buoy Relay', ST_SetSRID(ST_MakePoint(-117.3506, 33.1434), 4326)::geography, TRUE, 0.1200),
    ('NODE-USCG-003', 'USCG-SEC-SD-HARBOR', 'USCG Sector San Diego Harbor Command Nexus', ST_SetSRID(ST_MakePoint(-117.1897, 32.7281), 4326)::geography, TRUE, 0.1600)
ON CONFLICT (node_id) DO UPDATE SET
    corridor_name = EXCLUDED.corridor_name,
    geom = EXCLUDED.geom,
    rce_verified = EXCLUDED.rce_verified,
    spatial_friction = EXCLUDED.spatial_friction,
    updated_at = CURRENT_TIMESTAMP;

-- Part B: 160 Multi-Jurisdictional Corridor, Coastal & Federal Oversight Nodes
WITH regional_sectors AS (
    SELECT * FROM (VALUES
        (1,  'CA-SD-CORRIDOR',   'San Diego I-5 / I-805 / SR-76 Highway Telemetry',   -117.2511, 33.3806, 0.1400),
        (2,  'CA-RIV-CORRIDOR',  'Riverside I-15 / I-215 / SR-74 Easement Network',  -117.1484, 33.4936, 0.1800),
        (3,  'CA-ORA-CORRIDOR',  'Orange County I-5 / SR-91 / SR-55 Transit Grid',   -117.8311, 33.7175, 0.1700),
        (4,  'CA-LAX-CORRIDOR',  'Los Angeles I-405 / I-10 / I-710 Freight Artery',   -118.2437, 34.0522, 0.2100),
        (5,  'CA-SBD-CORRIDOR',  'San Bernardino I-10 / I-15 Cajon Pass Telemetry',  -117.2898, 34.1083, 0.1900),
        (6,  'CA-IMP-CORRIDOR',  'Imperial I-8 / SR-86 Border & Agricultural Grid',  -115.5631, 32.7920, 0.1600),
        (7,  'USCG-D11-COASTAL', 'USCG District 11 Maritime & Coastal Relay Chain',  -117.3925, 33.2089, 0.1200),
        (8,  'FED-DC-CAPITOL',   'Washington D.C. Federal & Statutory Oversight Hub', -77.0369, 38.9072, 0.1100)
    ) AS t(sector_id, jur_code, desc_prefix, base_lon, base_lat, base_friction)
),
node_offsets AS (
    SELECT generate_series(1, 20) AS idx
)
INSERT INTO public.spatial_telemetry_nodes (
    node_id,
    jurisdiction,
    corridor_name,
    geom,
    rce_verified,
    spatial_friction
)
SELECT
    format('NODE-%s-%s', r.jur_code, lpad(o.idx::text, 3, '0')),
    r.jur_code,
    format('%s — Segment %s', r.desc_prefix, lpad(o.idx::text, 2, '0')),
    ST_SetSRID(
        ST_MakePoint(
            r.base_lon + ((o.idx % 5) * 0.0125) - 0.0250,
            r.base_lat + ((o.idx / 5) * 0.0110) - 0.0220
        ),
        4326
    )::geography,
    TRUE,
    ROUND((r.base_friction + ((o.idx % 4) * 0.0150))::numeric, 4)
FROM regional_sectors r
CROSS JOIN node_offsets o
ON CONFLICT (node_id) DO UPDATE SET
    corridor_name = EXCLUDED.corridor_name,
    geom = EXCLUDED.geom,
    rce_verified = EXCLUDED.rce_verified,
    spatial_friction = EXCLUDED.spatial_friction,
    updated_at = CURRENT_TIMESTAMP;
