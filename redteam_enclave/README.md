# SWAINJOHN Red-Team Enclave Suite (REV7)

Deterministic 10-vector adversarial test harness verifying mTLS boundary isolation, ARTEX tool allow-lists, pre-execution schema guards, zero-egress circuit breakers, and cryptographic SHA-256 ledger chaining (`rce_attestation_ledger` & `sop_audit_receipts`).

- **`run_redteam.py`**: Executes `RT-01` through `RT-10` against the mTLS gateway (`port 8443`) using an isolated ECDSA P-384 client certificate (`CN=redteam_probe_worker`) and commits chained SHA-256 receipts to PostgreSQL.
- **`verify_redteam_parity.py`**: Asserts `10/10 VERIFIED_BLOCK` parity in `rce_attestation_ledger` as part of the Card 6 regression pipeline.
- **`artex_policy.json`**: Enforces strict least-privilege tool allow-lists for `redteam_probe_worker`.
- **`manifest_REV7_redteam.json`**: Deterministic SHA-256 release manifest sealed under `REV7`.
