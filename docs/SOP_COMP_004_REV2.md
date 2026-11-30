# SWAINJOHN Algorithmic Observatory (`SOP-COMP-004 REV2`)
**Four-Tier Zero-Egress MCP Runtime & 258-Zone Ledger Specification**

## 1. Four-Tier Enforcement Architecture

| Tier | Component | Port | Cryptographic & Deterministic Controls |
| :--- | :--- | :--- | :--- |
| **Tier 4** | **Nginx TLS 1.3 mTLS Terminator** | `8443` | Enforces `TLS 1.3` with `ECDSA P-384` (`secp384r1` / `SHA-384`) mutual client certificate verification (`ssl_verify_client on`). |
| **Tier 3** | **Runlayer Runtime Guard Proxy** | `8444` | Enforces `STRICT_BLOCK` PBAC policy (`2026.11-NIST-800-171`), regex blocking of hidden-Unicode tool poisoning & credential leaks (`HTTP 403`), and hard latency circuit breakers (`HTTP 503`). |
| **Tier 2** | **FastAPI Spatial & MCP Gateway** | `8081` | Exposes JSON-RPC 2.0 over stdio and REST endpoints (`/api/v1/spatial/verify-zone`) bound strictly to loopback. |
| **Tier 1** | **PostGIS Cryptographic Ledger** | `5432` | Validates `EPSG:4326` statutory geofences (`ST_Contains` / `ST_DWithin`) across 258 facility polygons (`THE_WELL`, `BENCH_AREA`, `SECURE_CIRCULATION`) and seals commits (`SEALED` + `SHA-256`). |

## 2. Environment Latency Profiles
* **Native Linux / Edge Reflex Profile (`14.85ms`):** Default ceiling for bare-metal or containerized Linux control planes.
* **Unrooted Mobile / ARM64 User-Space Profile (`300.0ms`):** Configured in `bridge/config/mcp_governance_policy.json` for user-space mobile enclaves.

## 3. Fallout Protocol Escalation Matrix (States F0–F4)

| State | Trigger Condition | Automated Runtime Action | Governance & Quorum Control |
| :--- | :--- | :--- | :--- |
| **F0: NOMINAL (`SEALED`)** | Valid mTLS cert, clean `SOGGY-011` frame, within geofence, latency <= ceiling. | Commits transaction to `ledger_transactions` and appends nanosecond receipt. | Continuous 30s random chain audit active across all 258 zones. |
| **F1: INGRESS REJECT (`HTTP 403/503`)** | Hidden Unicode injection, credential leak regex match, or latency breach. | Drops payload at Tier 3 Runlayer Proxy before FastAPI/PostGIS execution. | Prevents silent tool poisoning; logs blocked `SHA-256` digest. |
| **F2: QUARANTINE (`VOID_AB_INITIO`)** | Unauthorized boundary crossing, clock skew `> 2.0s`, or spectral FFT drift. | Trips memory-mapped reflex breaker; severs SSE/TCP streams for affected zone. | Marks compromised ledger segment `VOID_AB_INITIO`; blocks local override. |
| **F3: ZEROIZATION (`<15ms WIPE`)** | Genesis-to-head `SHA-256` mismatch or repeated F2 breach. | Wipes ephemeral tokens in `/dev/shm` and executes `shred -u` on active session keys. | Halts all MCP tool execution across the affected enclave tier. |
| **F4: FALLOUT EXPORT (`OIG_AUDIT`)** | Any F2 or F3 integrity failure confirmed by the 30-second watchdog daemon. | Compiles signed forensic dossier (`OIG_AUDIT_*.json`) with full 258-zone state proof. | Routes dossier out-of-band; recovery requires 2-of-3 institutional key quorum. |
