# SWAINJOHN Continuous Red-Team Enclave Suite (REV10)

Automated 16-vector dual-path adversarial test harness and 15-minute continuous sweep daemon verifying strict mTLS boundary isolation (`CERT_REQUIRED`), ARTEX/runlayer tool allow-lists, PostGIS spatial geofence bounds, local Ollama prompt-injection guards, zero-egress circuit breakers, and cryptographic SHA-256 ledger chaining (`rce_attestation_ledger` & `sop_audit_receipts`) within a `<= 14.85ms` reflex latency ceiling.

- **`run_redteam.py`**: Executes `RT-01`–`RT-10` & `RT-13`–`RT-16` (`14 VERIFIED_BLOCK`, covering mTLS, vault air-gap, schema fuzzing, `.gov` egress, expired certs, SQL injection, telemetry spoofing, hash tampering, cross-tenant reads, PostGIS geofence/SRID evasion, and Ollama prompt injection) alongside `RT-11`–`RT-12` (`2 VERIFIED_ALLOW`).
- **`redteam_daemon.py`**: Continuous 900s background sweep daemon with automatic `F4_ISOLATED_OIG_AUDIT` escalation on parity or reflex latency drift.
- **`verify_redteam_parity.py`**: Asserts `16/16` dual-path parity in `rce_attestation_ledger`.
- **`manifest_REV10_redteam.json`**: Deterministic SHA-256 release manifest sealed under `REV10`.
