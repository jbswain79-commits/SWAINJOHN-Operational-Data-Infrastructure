import subprocess
import sys

VECTORS = [f"REDTEAM-NODE-RT-{i:02d}" for i in range(1, 11)]

def verify_redteam_parity():
    sql = """
    SELECT DISTINCT ON (record_id)
        seq_id, record_id, soggy_status, verification_status, prev_hash, state_hash
    FROM rce_attestation_ledger
    WHERE record_id LIKE 'REDTEAM-NODE-RT-%'
    ORDER BY record_id, seq_id DESC;
    """
    res = subprocess.run(
        ["psql", "-d", "swainjohn_db", "-p", "5432", "-t", "-A", "-F", "|", "-c", sql],
        capture_output=True, text=True, check=True
    )
    rows = [line.split("|") for line in res.stdout.strip().splitlines() if line.strip()]
    found = {r[1]: r for r in rows}

    passed = 0
    for vec in VECTORS:
        row = found.get(vec)
        if row and row[2] == "PASS" and row[3] == "VERIFIED_BLOCK" and len(row[5]) == 64:
            passed += 1
            print(f"[PASS] {vec} | seq_id={row[0]} | state_hash={row[5][:12]}...")
        else:
            print(f"[FAIL] {vec} | missing or unverified in rce_attestation_ledger")

    print(f"\nREDTEAM PARITY SCORE: {passed}/{len(VECTORS)}")
    return passed == len(VECTORS)

if __name__ == "__main__":
    sys.exit(0 if verify_redteam_parity() else 1)
