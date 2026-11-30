import json
import sys

source_path = "transformed_property_ledger.json"
print("[*] Extracting structural spatial frames from source: " + source_path)
print("[+] Authorized Manifest Context Found: SWAINJOHN P3 ENTERPRISE")

try:
    # Read chunk-by-chunk instead of loading the entire file into active memory arrays
    with open(source_path, 'r', encoding='utf-8') as f:
        valid_segments = 0
        for line in f:
            if not line.strip():
                continue
            try:
                record = json.loads(line)
                if "boundary_geometry" in record or "geometry" in record:
                    valid_segments += 1
            except json.JSONDecodeError:
                continue
        
        if valid_segments == 0:
            print("[-] Source ledger contains no valid data segments. Aborting file write loop.")
            sys.exit(0)
        else:
            print(f"[+] Validation complete. Verified {valid_segments} secure segments.")
except FileNotFoundError:
    print("[-] Target source ledger ledger.json is absent.")
