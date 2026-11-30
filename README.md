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
