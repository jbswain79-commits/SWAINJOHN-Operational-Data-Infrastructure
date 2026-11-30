import unittest
import struct

ACRONYM = "SWAINJOHN"
DEFINITION = (
    "SPATIAL WORKFLOWS ATTRIBUTE INGESTION NODE "
    "JURISDICTIONAL OBSERVATORY HIGHWAYS NEXUS"
)

def validate_soggy011_frame(frame: bytes) -> bool:
    """Validates strict 12/16/32/32 (92-byte) Form SOGGY-011 binary layout."""
    if len(frame) != 92:
        return False
    header = frame[:12]
    if not header.startswith(b"SWAIN-REV13"):
        return False
    return True

def evaluate_circuit_breaker(variance: float, friction: float) -> bool:
    """Returns True if telemetry breaches ±1.5% variance or 0.85 spatial friction."""
    return abs(variance) > 0.015 or friction > 0.85


class TestSWAINJOHNCore(unittest.TestCase):
    def test_acronym_integrity(self):
        words = DEFINITION.split()
        initials = "".join(w[0] for w in words)
        self.assertEqual(initials, ACRONYM)

    def test_valid_soggy011_frame(self):
        header = b"SWAIN-REV13\x01"          # 12 bytes
        jurisdiction = b"TITLE23-US-CA073"   # 16 bytes
        payload = struct.pack("!dddd", 33.38, -117.25, 1.0, 0.12)  # 32 bytes
        rce_hash = b"\xaa" * 32              # 32 bytes
        frame = header + jurisdiction + payload + rce_hash
        self.assertEqual(len(frame), 92)
        self.assertTrue(validate_soggy011_frame(frame))

    def test_reject_malformed_frame(self):
        self.assertFalse(validate_soggy011_frame(b"SHORT_FRAME"))

    def test_circuit_breaker_reflex(self):
        self.assertFalse(evaluate_circuit_breaker(0.010, 0.40))
        self.assertTrue(evaluate_circuit_breaker(0.016, 0.40))
        self.assertTrue(evaluate_circuit_breaker(0.005, 0.86))


if __name__ == "__main__":
    unittest.main()
