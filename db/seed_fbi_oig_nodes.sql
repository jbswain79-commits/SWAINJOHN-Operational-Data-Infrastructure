-- SWAINJOHN Operational Data Infrastructure
-- DOJ / FBI Office of the Inspector General (5 U.S.C. § 401) Oversight Nodes (SRID 4326)
-- Supports Out-of-Band Fallout Protocol (State F4: OIG_AUDIT) Routing

INSERT INTO public.spatial_telemetry_nodes (
    node_id,
    jurisdiction,
    corridor_name,
    geom,
    rce_verified,
    spatial_friction
)
VALUES
    ('NODE-FBIOIG-DC-001', 'DOJ-OIG-FBI-HQ', 'DOJ Office of the Inspector General HQ — 950 Pennsylvania Ave NW', ST_SetSRID(ST_MakePoint(-77.0247, 38.8935), 4326)::geography, TRUE, 0.1100),
    ('NODE-FBIOIG-DC-002', 'DOJ-OIG-FBI-HQ', 'FBI J. Edgar Hoover Building — Audit & Inspection Liaison', ST_SetSRID(ST_MakePoint(-77.0245, 38.8951), 4326)::geography, TRUE, 0.1200),
    ('NODE-FBIOIG-DC-003', 'DOJ-OIG-FBI-HQ', 'DOJ OIG Oversight & Review Division — 1425 New York Ave NW', ST_SetSRID(ST_MakePoint(-77.0326, 38.9001), 4326)::geography, TRUE, 0.1150),
    ('NODE-FBIOIG-DC-004', 'DOJ-OIG-FBI-HQ', 'DOJ OIG Investigations Division — Fallout F4 Receipt Escrows', ST_SetSRID(ST_MakePoint(-77.0298, 38.8984), 4326)::geography, TRUE, 0.1250),
    ('NODE-FBIOIG-QTC-001', 'DOJ-OIG-FBI-QTC', 'FBI Academy & CJIS Audit Relay — Quantico Marine Corps Base', ST_SetSRID(ST_MakePoint(-77.4469, 38.5236), 4326)::geography, TRUE, 0.1300),
    ('NODE-FBIOIG-QTC-002', 'DOJ-OIG-FBI-QTC', 'FBI Operational Technology Division (OTD) — RCE Key Attestation', ST_SetSRID(ST_MakePoint(-77.4521, 38.5198), 4326)::geography, TRUE, 0.1350),
    ('NODE-FBIOIG-SD-001', 'DOJ-OIG-FBI-SD', 'FBI San Diego Field Office — Sorrento Mesa Oversight Node', ST_SetSRID(ST_MakePoint(-117.1852, 32.9022), 4326)::geography, TRUE, 0.1400),
    ('NODE-FBIOIG-SD-002', 'DOJ-OIG-FBI-SD', 'DOJ OIG Southern California Fraud & Cyber Audit Field Desk', ST_SetSRID(ST_MakePoint(-117.1686, 32.7185), 4326)::geography, TRUE, 0.1450),
    ('NODE-FBIOIG-SD-003', 'DOJ-OIG-FBI-SD', 'North San Diego / Camp Pendleton Joint Counterintelligence Liaison', ST_SetSRID(ST_MakePoint(-117.3925, 33.2089), 4326)::geography, TRUE, 0.1300),
    ('NODE-FBIOIG-LA-001', 'DOJ-OIG-FBI-LA', 'FBI Los Angeles Field Office — Wilshire Federal Building Node', ST_SetSRID(ST_MakePoint(-118.4481, 34.0566), 4326)::geography, TRUE, 0.1600),
    ('NODE-FBIOIG-LA-002', 'DOJ-OIG-FBI-LA', 'DOJ OIG Los Angeles Regional Audit & Investigations Office', ST_SetSRID(ST_MakePoint(-118.2437, 34.0522), 4326)::geography, TRUE, 0.1550),
    ('NODE-FBIOIG-RIV-001', 'DOJ-OIG-FBI-IE', 'Inland Empire Resident Agency — Riverside Federal Oversight Hub', ST_SetSRID(ST_MakePoint(-117.3755, 33.9806), 4326)::geography, TRUE, 0.1500)
ON CONFLICT (node_id) DO UPDATE SET
    corridor_name = EXCLUDED.corridor_name,
    geom = EXCLUDED.geom,
    rce_verified = EXCLUDED.rce_verified,
    spatial_friction = EXCLUDED.spatial_friction,
    updated_at = CURRENT_TIMESTAMP;
