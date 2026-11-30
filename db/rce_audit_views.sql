-- SWAINJOHN Operational Data Infrastructure - PostGIS Telemetry & RCE Audit Schema

CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS public.spatial_telemetry_nodes (
    node_id VARCHAR(32) PRIMARY KEY,
    jurisdiction VARCHAR(64) NOT NULL,
    corridor_name VARCHAR(100) NOT NULL,
    geom GEOGRAPHY(Point, 4326) NOT NULL,
    rce_verified BOOLEAN NOT NULL DEFAULT TRUE,
    spatial_friction NUMERIC(5, 4) NOT NULL DEFAULT 0.1200 CHECK (spatial_friction <= 0.8500),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_spatial_nodes_geom
    ON public.spatial_telemetry_nodes USING GIST (geom);

CREATE TABLE IF NOT EXISTS public.compliance_alerts (
    alert_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    node_identifier VARCHAR(64) NOT NULL,
    violation_type VARCHAR(64) NOT NULL,
    measured_value NUMERIC(10, 4) NOT NULL,
    threshold_limit NUMERIC(10, 4) NOT NULL,
    circuit_breaker_tripped BOOLEAN NOT NULL DEFAULT TRUE,
    detected_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE VIEW public.v_rce_compliance_audit AS
SELECT
    current_database() AS database_name,
    now() AS audit_timestamp,
    (SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public') AS active_tables,
    (SELECT count(*) FROM public.spatial_telemetry_nodes WHERE rce_verified = TRUE) AS verified_spatial_nodes,
    (SELECT count(*) FROM public.compliance_alerts WHERE circuit_breaker_tripped = TRUE) AS active_breaker_trips,
    (SELECT max(detected_at) FROM public.compliance_alerts) AS last_alert_timestamp;

CREATE OR REPLACE FUNCTION public.fn_audit_spatial_corridor(
    min_lon DOUBLE PRECISION,
    min_lat DOUBLE PRECISION,
    max_lon DOUBLE PRECISION,
    max_lat DOUBLE PRECISION
)
RETURNS TABLE (
    corridor_envelope TEXT,
    active_alerts BIGINT,
    status_flag TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        ST_AsText(ST_MakeEnvelope(min_lon, min_lat, max_lon, max_lat, 4326)),
        (SELECT count(*) FROM public.compliance_alerts WHERE circuit_breaker_tripped = TRUE),
        CASE
            WHEN (SELECT count(*) FROM public.compliance_alerts WHERE circuit_breaker_tripped = TRUE) > 0
            THEN 'HOLD_HUMAN_OVERSIGHT_REQUIRED'
            ELSE 'NOMINAL_RCE_VERIFIED'
        END;
END;
$$ LANGUAGE plpgsql;
