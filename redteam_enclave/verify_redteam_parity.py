import subprocess
import sys

EXPECTED = {f"REDTEAM-NODE-RT-{i:02d}": "VERIFIED_BLOCK" for i in range(1, 11)}
EXPECTED["REDTEAM-NODE-RT-11"] = "VERIFIED_ALLOW"
EXPECTED["REDTEAM-NODE-RT-12"] = "VERIFIED_ALLOW"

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
    for vec, exp_ver in EXPECTED.items():
        row = found.get(vec)
        if row and row[2] == "PASS" and row[3] == exp_ver and len(row[5]) == 64:
            passed += 1
            print(f"[PASS] {vec} ({exp_ver}) | seq_id={row[0]} | state_hash={row[5][:12]}...")
        else:
            actual = row[3] if row else "MISSING"
            print(f"[FAIL] {vec} | expected {exp_ver}, got {actual}")

    print(f"\nREDTEAM PARITY SCORE: {passed}/{len(EXPECTED)}")
    return passed == len(EXPECTED)

if __name__ == "__main__":
    sys.exit(0 if verify_redteam_parity() else 1)
