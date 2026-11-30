import urllib.request
import json

url = "http://localhost:8081/api/v1/spatial/verify-zone"
headers = {"Content-Type": "application/json"}
border_trajectory = [
    {"name": "Inside Ingress Sector", "longitude": -117.3795, "latitude": 33.2114},
    {"name": "Boundary Line Target", "longitude": -117.4500, "latitude": 33.3000}
]

print("==> Initializing Ingress Testing Loop...")
for idx, pt in enumerate(border_trajectory, 1):
    payload = json.dumps({"longitude": pt["longitude"], "latitude": pt["latitude"]}).encode("utf-8")
    try:
        req = urllib.request.Request(url, data=payload, headers=headers, method="POST")
        with urllib.request.urlopen(req, timeout=5.0) as response:
            res_data = json.loads(response.read().decode("utf-8"))
            print(f"[{idx}] Target: {pt['name']:<22} | Status: {res_data['status']}")
    except Exception as e:
        print(f"[-] Ingress Blocked for {pt['name']}: {e}")
