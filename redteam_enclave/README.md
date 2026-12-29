# SWAINJOHN Red-Team Enclave Suite (REV9)

Deterministic 12-vector dual-path adversarial test harness verifying strict mTLS boundary isolation (`CERT_REQUIRED`), ARTEX/runlayer tool allow-lists, pre-execution schema guards, zero-egress circuit breakers, and cryptographic SHA-256 ledger chaining (`rce_attestation_ledger` & `sop_audit_receipts`) at **11.37ms** average reflex latency (`<= 14.85ms` ceiling).

- **`run_redteam.py`**: Executes `RT-01`–`RT-10` (`VERIFIED_BLOCK`) and `RT-11`–`RT-12` (`VERIFIED_ALLOW`) over a persistent TLS 1.3 keep-alive session (`CN=redteam_probe_worker`) and commits chained SHA-256 receipts to PostgreSQL.
- **`verify_redteam_parity.py`**: Asserts `12/12` dual-path parity (`10 VERIFIED_BLOCK + 2 VERIFIED_ALLOW`) in `rce_attestation_ledger`.
- **`manifest_REV9_redteam.json`**: Deterministic SHA-256 release manifest sealed under `REV9`.
