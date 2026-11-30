#!/usr/bin/env python3
import sys
import json
import hashlib
import subprocess
from datetime import datetime, timezone

ACRONYM = "SWAINJOHN"
CANONICAL_DEFINITION = (
    "SPATIAL WORKFLOWS ATTRIBUTE INGESTION NODE "
    "JURISDICTIONAL OBSERVATORY HIGHWAYS NEXUS"
)


def tool_verify_rce_frame(hex_payload: str) -> dict:
    """Validates a 92-byte Form SOGGY-011 hex frame and computes its RCE SHA-256 digest."""
    try:
        raw = bytes.fromhex(hex_payload.strip())
    except ValueError:
        return {"valid": False, "error": "Invalid hexadecimal payload"}

    if len(raw) != 92:
        return {
            "valid": False,
            "byte_length": len(raw),
            "expected_length": 92,
            "action": "DROP_FRAME_FORM_SOGGY011_MISMATCH",
        }

    header = raw[:12].decode("ascii", errors="replace")
    jurisdiction = raw[12:28].decode("ascii", errors="replace").strip("\x00")
    attestation_digest = hashlib.sha256(raw[:60]).hexdigest()

    return {
        "valid": header.startswith("SWAIN-REV13"),
        "header": header,
        "jurisdiction_tag": jurisdiction,
        "computed_rce_sha256": attestation_digest,
        "verified_at": datetime.now(timezone.utc).isoformat(),
    }


def tool_query_compliance_audit() -> dict:
    """Queries live PostgreSQL v_rce_compliance_audit view safely without shell injection."""
    sql = "SELECT row_to_json(t) FROM (SELECT * FROM public.v_rce_compliance_audit) t;"
    proc = subprocess.run(
        ["psql", "-t", "-A", "-d", "swainjohn_db", "-c", sql],
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0 or not proc.stdout.strip():
        return {"status": "ERROR", "detail": proc.stderr.strip()}
    return {"status": "OK", "audit": json.loads(proc.stdout.strip())}


def tool_check_omb_m2521_gate(
    ato_verified: bool,
    human_oversight_armed: bool,
    dod_docs_complete: bool,
    variance: float,
    friction: float,
) -> dict:
    """Evaluates deterministic OMB M-25-21 and <14.85ms circuit-breaker gating."""
    breaker_tripped = abs(variance) > 0.015 or friction > 0.85
    compliant = ato_verified and human_oversight_armed and dod_docs_complete and not breaker_tripped
    return {
        "compliant": compliant,
        "circuit_breaker_tripped": breaker_tripped,
        "variance_measured": variance,
        "friction_measured": friction,
        "governance_action": (
            "PROCEED_DETERMINISTIC" if compliant else "SEVER_STREAM_AND_ESCALATE_HUMAN"
        ),
    }


def tool_query_spatial_nodes(lat: float, lon: float, radius_meters: float = 15000.0) -> dict:
    """Queries PostGIS spatial_telemetry_nodes within radius_meters using ST_DWithin."""
    lat_f = float(lat)
    lon_f = float(lon)
    rad_f = float(radius_meters)
    sql = (
        "SELECT coalesce(json_agg(t), '[]'::json) FROM ("
        "SELECT node_id, jurisdiction, corridor_name, rce_verified, spatial_friction, "
        f"ROUND(ST_Distance(geom, ST_SetSRID(ST_MakePoint({lon_f}, {lat_f}), 4326)::geography)::numeric, 1) AS distance_meters "
        "FROM public.spatial_telemetry_nodes "
        f"WHERE ST_DWithin(geom, ST_SetSRID(ST_MakePoint({lon_f}, {lat_f}), 4326)::geography, {rad_f}) "
        "ORDER BY distance_meters ASC"
        ") t;"
    )
    proc = subprocess.run(
        ["psql", "-t", "-A", "-d", "swainjohn_db", "-c", sql],
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0 or not proc.stdout.strip():
        return {"status": "ERROR", "detail": proc.stderr.strip()}
    nodes = json.loads(proc.stdout.strip())
    return {
        "status": "OK",
        "query_center": {"lat": lat_f, "lon": lon_f, "radius_meters": rad_f},
        "matched_count": len(nodes),
        "nodes": nodes,
    }



def tool_run_field_proximity_audit(lat: float = 33.7839, lon: float = -116.9586, limit: int = 5) -> dict:
    """Computes nearest PostGIS observatory nodes via KNN (<->) from given or San Jacinto coordinates."""
    lat_f = float(lat)
    lon_f = float(lon)
    lim = max(1, min(int(limit), 25))
    sql = (
        "SELECT coalesce(json_agg(t), '[]'::json) FROM ("
        "SELECT node_id, jurisdiction, corridor_name, spatial_friction, rce_verified, "
        f"ROUND(ST_Distance(geom, ST_SetSRID(ST_MakePoint({lon_f}, {lat_f}), 4326)::geography)::numeric, 1) AS distance_meters "
        "FROM public.spatial_telemetry_nodes "
        f"ORDER BY geom <-> ST_SetSRID(ST_MakePoint({lon_f}, {lat_f}), 4326)::geography LIMIT {lim}"
        ") t;"
    )
    proc = subprocess.run(
        ["psql", "-t", "-A", "-d", "swainjohn_db", "-c", sql],
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0 or not proc.stdout.strip():
        return {"status": "ERROR", "detail": proc.stderr.strip()}
    nearest = json.loads(proc.stdout.strip())
    return {
        "status": "OK",
        "reference_point": {"lat": lat_f, "lon": lon_f, "baseline": "San Jacinto / Custom WGS84"},
        "returned_count": len(nearest),
        "nearest_nodes": nearest,
    }


def handle_mcp_stdio():
    """Unbuffered JSON-RPC 2.0 stdio loop exposing RCE, compliance & spatial tools."""
    tools_manifest = [
        {
            "name": "tool_verify_rce_frame",
            "description": "Validates 92-byte Form SOGGY-011 hex frame and computes RCE SHA-256 digest.",
            "inputSchema": {
                "type": "object",
                "properties": {"hex_payload": {"type": "string"}},
                "required": ["hex_payload"],
            },
        },
        {
            "name": "tool_query_compliance_audit",
            "description": "Queries live PostgreSQL v_rce_compliance_audit view.",
            "inputSchema": {"type": "object", "properties": {}},
        },
        {
            "name": "tool_check_omb_m2521_gate",
            "description": "Evaluates deterministic OMB M-25-21 and <14.85ms circuit-breaker gating.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "ato_verified": {"type": "boolean"},
                    "human_oversight_armed": {"type": "boolean"},
                    "dod_docs_complete": {"type": "boolean"},
                    "variance": {"type": "number"},
                    "friction": {"type": "number"},
                },
                "required": [
                    "ato_verified",
                    "human_oversight_armed",
                    "dod_docs_complete",
                    "variance",
                    "friction",
                ],
            },
        },
        {
            "name": "tool_query_spatial_nodes",
            "description": "Queries PostGIS spatial_telemetry_nodes within radius_meters via ST_DWithin.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "lat": {"type": "number"},
                    "lon": {"type": "number"},
                    "radius_meters": {"type": "number"},
                },
                "required": ["lat", "lon"],
            },
        },
    ]

    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
        except json.JSONDecodeError:
            continue

        req_id = req.get("id")
        method = req.get("method")

        if method == "initialize":
            resp = {
                "jsonrpc": "2.0",
                "id": req_id,
                "result": {
                    "protocolVersion": "2024-11-05",
                    "capabilities": {"tools": {}},
                    "serverInfo": {
                        "name": "swainjohn-rce-compliance-auditor",
                        "version": "1.0.0-rev13",
                    },
                },
            }
        elif method == "tools/list":
            resp = {"jsonrpc": "2.0", "id": req_id, "result": {"tools": tools_manifest}}
        elif method == "tools/call":
            params = req.get("params", {})
            t_name = params.get("name")
            args = params.get("arguments", {})
            if t_name == "tool_verify_rce_frame":
                out = tool_verify_rce_frame(args.get("hex_payload", ""))
            elif t_name == "tool_query_compliance_audit":
                out = tool_query_compliance_audit()
            elif t_name == "tool_check_omb_m2521_gate":
                out = tool_check_omb_m2521_gate(
                    bool(args.get("ato_verified")),
                    bool(args.get("human_oversight_armed")),
                    bool(args.get("dod_docs_complete")),
                    float(args.get("variance", 0.0)),
                    float(args.get("friction", 0.0)),
                )
            elif t_name == "tool_query_spatial_nodes":
                out = tool_query_spatial_nodes(
                    float(args.get("lat", 33.3806)),
                    float(args.get("lon", -117.2511)),
                    float(args.get("radius_meters", 15000.0)),
                )
            else:
                out = {"error": f"Unknown tool: {t_name}"}
            resp = {
                "jsonrpc": "2.0",
                "id": req_id,
                "result": {"content": [{"type": "text", "text": json.dumps(out)}]},
            }
        else:
            resp = {"jsonrpc": "2.0", "id": req_id, "result": {}}

        sys.stdout.write(json.dumps(resp) + "\n")
        sys.stdout.flush()


if __name__ == "__main__":
    if "--stdio" in sys.argv:
        handle_mcp_stdio()
    else:
        print(json.dumps(tool_query_spatial_nodes(33.3806, -117.2511, 15000.0), indent=2))
