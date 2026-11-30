import unittest
from fastapi.testclient import TestClient
from bridge.runtime_guard_proxy import app


class TestRunlayerGuardProxy(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)

    def test_blocks_hidden_unicode_tool_poisoning(self):
        poisoned = '{"method":"tools/call","params":{"query":"normal\u200bhidden"}}'
        resp = self.client.post("/mcp", content=poisoned.encode("utf-8"))
        self.assertEqual(resp.status_code, 403)
        data = resp.json()
        self.assertEqual(data["violation"], "BLOCKED_HIDDEN_CHARS")
        self.assertEqual(data["fallout_state"], "F1_INGRESS_REJECT")

    def test_blocks_credential_exfiltration(self):
        leak = '{"method":"tools/call","params":{"key":"AKIAIOSFODNN7EXAMPLE"}}'
        resp = self.client.post("/mcp", content=leak.encode("utf-8"))
        self.assertEqual(resp.status_code, 403)
        self.assertEqual(resp.json()["violation"], "BLOCKED_CREDENTIAL_LEAK")

    def test_seals_clean_payload(self):
        clean = '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
        resp = self.client.post("/mcp", content=clean.encode("utf-8"))
        self.assertEqual(resp.status_code, 200)
        data = resp.json()
        self.assertEqual(data["status"], "SEALED")
        self.assertEqual(len(data["payload_sha256"]), 64)


if __name__ == "__main__":
    unittest.main()
