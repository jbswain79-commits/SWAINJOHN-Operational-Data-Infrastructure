# SWAINJOHN Algorithmic Observatory (`SOP-COMP-004 REV2`)
**Zero-Egress Model Context Protocol (MCP) Runtime & Cryptographic Governance Bridge**

## 4-Tier Zero-Root Architecture
1. **Tier 4 — Mutual TLS Terminator (`Port 8443`):** User-space Nginx enforcing `TLS 1.3` with `ECDSA P-384` (`secp384r1` / `SHA-384`) mutual certificate verification (`swainjohn-mcp-enclave.internal`).
2. **Tier 3 — Runlayer Runtime Guard Proxy (`Port 8444`):** Inline Python inspection proxy (`runtime_guard_proxy.py`) enforcing `STRICT_BLOCK` Policy-Based Access Control (`2026.11-NIST-800-171`).
3. **Tier 2 — Core Ingestion Gateway (`Port 8081`):** FastAPI spatial verification and ledger routing service (`gateway.py`).
4. **Tier 1 — Spatial Ledger Persistence (`Port 5432`):** PostgreSQL / PostGIS (`EPSG:4326`) storing sealed transaction states (`ledger_transactions`) and geofenced boundary polygons.

## Circuit Breaker & Latency Profiles
* **Native Linux / Edge Reflex Profile (`14.85ms`):** Default ceiling written by `deploy_governance_bridge.sh` for bare-metal or containerized x86_64/ARM64 deployments.
* **Unrooted Mobile / User-Space Gateway Profile (`300.0ms`):** Configured in `config/mcp_governance_policy.json` for user-space Android/Termux enclaves.
* **Pre-Ingress Deterministic Blocks (`HTTP 403`):** Blocks hidden Unicode tool-poisoning characters (`\u200b`–`\u200f`, `\u202a`–`\u202e`, `\u2060`–`\u206f`, `\ufeff`) and raw credential exfiltration signatures (`AKIA...`, PEM headers, inline passwords).
* **Latency Tripwire (`HTTP 503`):** Severs execution if end-to-end processing exceeds `max_processing_latency_ms`.

## Quickstart & Verification
1. **Deploy Policy & Proxy:**
   ```bash
   cd bridge && bash deploy_governance_bridge.sh
   python3 runtime_guard_proxy.py
   ```
2. **Run End-to-End MCP Client Test:**
   ```bash
   python3 bridge/test_mcp_client.py
   ```

---

## Complete Module & Artifact Index (`v2.2.0-sop-comp-004-rev2` — 464 Spatial Records)

| Path | Component Role | Key Capabilities & Standards |
| :--- | :--- | :--- |
| `bridge/runtime_guard_proxy.py` | Tier 3 Runlayer Guard Proxy | `STRICT_BLOCK` PBAC (`2026.11-NIST-800-171`), hidden-Unicode & credential leak filter (`HTTP 403`), `<14.85ms` / `300ms` latency breaker (`HTTP 503`). |
| `bridge/config/mcp_governance_policy.json` | PBAC Governance Ruleset | Defines `TLS 1.3` (`ECDSA P-384` / `SHA-384`), latency ceilings, and `F0`–`F4` Fallout states. |
| `gateway/gateway.py` | Tier 2 Spatial & Ledger Gateway | Loopback FastAPI ingestion endpoint (`/api/v1/spatial/verify-zone`) with nanosecond timestamps and `SHA-256` payload sealing. |
| `src/mcp/swainjohn_mcp_extensions.py` | Zero-Trust MCP `stdio` Server | Unbuffered JSON-RPC 2.0 tool server exposing `ST_DWithin` geodesic radius lookups, indoor courthouse GIS queries, and `OMB M-25-21` gates. |
| `db/rce_audit_views.sql` | PostGIS Audit & Alert Schema | Creates `public.v_rce_compliance_audit`, `public.compliance_alerts`, and `fn_audit_spatial_corridor()`. |
| `db/seed_observatory_nodes.sql` | 176-Node Regional & USCG Seed | Reproducible `SRID 4326` telemetry nodes across Southern California corridors, USCG sectors, and Washington, D.C. |
| `db/seed_fbi_oig_nodes.sql` | 12-Node DOJ/FBI OIG Seed | Statutory `5 U.S.C. § 401` oversight endpoints across Washington D.C. HQ, Quantico OTD, San Diego, Los Angeles, and Riverside. |
| `db/seed_multi_oig_nodes.sql` | 18-Node Multi-Agency OIG Seed | Treasury OIG, FDIC OIG, and GSA OIG (`GSAR 552.239-7001`) Fallout State `F4` escalation endpoints (`30` total OIG / `464` combined spatial records). |
| `db/courthouse_indoor_zones.sql` | 258-Polygon Indoor GIS Layer | `GIST`-indexed polygons (`THE_WELL`, `BENCH_AREA`, `SECURE_CIRCULATION`) across 86 courtrooms (`434` total spatial records). |
| `scripts/build_observatory_map.py` | Interactive Leaflet GIS Viewer | Generates a standalone dark-mode HTML/Leaflet map with layer toggles and instant sector zoom controls. |
| `scripts/sanitize_for_external_review.sh` | External Review Packager | Strips device-specific paths/keys and bundles a `SHA-256`-verified evaluation `.tar.gz`. |
| `docs/SOP_COMP_004_REV2.md` | Fallout Protocol Specification | Complete four-tier architecture and `F0`–`F4` deterministic escalation matrix. |
| `docs/ARCHITECTURE.md` | RCE & Form SOGGY-011 Spec | Binary `12/16/32/32` byte-framing specification and regulatory crosswalk. |
| `docker/Dockerfile` | Containerized Evaluation Build | Reproducible `python:3.12-slim` image bundling the Runlayer proxy, gateway, and synthetic WGS84 fixtures. |
