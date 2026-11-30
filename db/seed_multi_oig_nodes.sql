-- SWAINJOHN Operational Data Infrastructure
-- Multi-Agency Inspector General (5 U.S.C. § 401) Oversight Nodes (SRID 4326)
-- Covers Treasury OIG, FDIC OIG, and GSA OIG Fallout State F4 Escalation Endpoints

INSERT INTO public.spatial_telemetry_nodes (
    node_id,
    jurisdiction,
    corridor_name,
    geom,
    rce_verified,
    spatial_friction
)
VALUES
    ('NODE-TRESOIG-DC-001', 'TREAS-OIG-HQ', 'Treasury OIG HQ — 740 15th St NW Washington D.C.', ST_SetSRID(ST_MakePoint(-77.0335, 38.8992), 4326)::geography, TRUE, 0.1100),
    ('NODE-TRESOIG-DC-002', 'TREAS-OIG-HQ', 'Main Treasury Annex — Financial & Fiscal Audit Liaison', ST_SetSRID(ST_MakePoint(-77.0342, 38.8977), 4326)::geography, TRUE, 0.1150),
    ('NODE-TRESOIG-DC-003', 'TREAS-OIG-HQ', 'FinCEN / BSA-AML Statutory Audit Escrow Relay', ST_SetSRID(ST_MakePoint(-77.2266, 38.9182), 4326)::geography, TRUE, 0.1200),
    ('NODE-TRESOIG-SF-001', 'TREAS-OIG-WEST', 'Treasury OIG Western Field Audit Office — San Francisco', ST_SetSRID(ST_MakePoint(-122.4014, 37.7897), 4326)::geography, TRUE, 0.1350),
    ('NODE-TRESOIG-LA-001', 'TREAS-OIG-WEST', 'Treasury OIG Southern California Regional Audit Desk', ST_SetSRID(ST_MakePoint(-118.2485, 34.0537), 4326)::geography, TRUE, 0.1400),
    ('NODE-TRESOIG-SD-001', 'TREAS-OIG-WEST', 'San Diego Border & Customs Financial Compliance Node', ST_SetSRID(ST_MakePoint(-117.1628, 32.7157), 4326)::geography, TRUE, 0.1300),
    ('NODE-FDICOIG-VA-001', 'FDIC-OIG-HQ', 'FDIC OIG HQ — 3501 Fairfax Dr Arlington VA', ST_SetSRID(ST_MakePoint(-77.1011, 38.8825), 4326)::geography, TRUE, 0.1150),
    ('NODE-FDICOIG-DC-001', 'FDIC-OIG-HQ', 'FDIC 1776 F Street NW — Banking & Deposit Insurance Audit', ST_SetSRID(ST_MakePoint(-77.0412, 38.8971), 4326)::geography, TRUE, 0.1200),
    ('NODE-FDICOIG-DC-002', 'FDIC-OIG-HQ', 'FDIC OIG Office of Audits & Evaluations — Cyber Risk Gate', ST_SetSRID(ST_MakePoint(-77.0998, 38.8832), 4326)::geography, TRUE, 0.1250),
    ('NODE-FDICOIG-SF-001', 'FDIC-OIG-WEST', 'FDIC OIG San Francisco Regional Office — 25 Jessie St', ST_SetSRID(ST_MakePoint(-122.3988, 37.7905), 4326)::geography, TRUE, 0.1350),
    ('NODE-FDICOIG-LA-001', 'FDIC-OIG-WEST', 'FDIC Southern California Supervision & OIG Audit Node', ST_SetSRID(ST_MakePoint(-118.2551, 34.0505), 4326)::geography, TRUE, 0.1450),
    ('NODE-FDICOIG-SD-001', 'FDIC-OIG-WEST', 'San Diego Financial Institutions Integrity Checkpoint', ST_SetSRID(ST_MakePoint(-117.1611, 32.7174), 4326)::geography, TRUE, 0.1350),
    ('NODE-GSAOIG-DC-001', 'GSA-OIG-HQ', 'GSA OIG HQ — 1800 F Street NW Washington D.C.', ST_SetSRID(ST_MakePoint(-77.0424, 38.8968), 4326)::geography, TRUE, 0.1100),
    ('NODE-GSAOIG-DC-002', 'GSA-OIG-HQ', 'GSA FAS / MAS Acquisition Integrity & Audit Division', ST_SetSRID(ST_MakePoint(-77.0419, 38.8962), 4326)::geography, TRUE, 0.1150),
    ('NODE-GSAOIG-DC-003', 'GSA-OIG-HQ', 'GSA OIG Office of Investigations — Procurement Fraud Gate', ST_SetSRID(ST_MakePoint(-77.0431, 38.8973), 4326)::geography, TRUE, 0.1200),
    ('NODE-GSAOIG-SF-001', 'GSA-OIG-R9', 'GSA OIG Region 9 Pacific Rim Audit Office — San Francisco', ST_SetSRID(ST_MakePoint(-122.4148, 37.7812), 4326)::geography, TRUE, 0.1300),
    ('NODE-GSAOIG-LA-001', 'GSA-OIG-R9', 'GSA OIG Region 9 Los Angeles Field Investigations Office', ST_SetSRID(ST_MakePoint(-118.2468, 34.0549), 4326)::geography, TRUE, 0.1400),
    ('NODE-GSAOIG-SD-001', 'GSA-OIG-R9', 'GSA Federal Courthouse & Border Infrastructure Audit Node — SD', ST_SetSRID(ST_MakePoint(-117.1672, 32.7168), 4326)::geography, TRUE, 0.1300)
ON CONFLICT (node_id) DO UPDATE SET
    corridor_name = EXCLUDED.corridor_name,
    geom = EXCLUDED.geom,
    rce_verified = EXCLUDED.rce_verified,
    spatial_friction = EXCLUDED.spatial_friction,
    updated_at = CURRENT_TIMESTAMP;
