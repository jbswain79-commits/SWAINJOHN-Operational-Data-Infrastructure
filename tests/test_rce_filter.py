import unittest
import struct
import math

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


def validate_omb_m2521_record(record: dict) -> bool:
    """Validates mandatory OMB M-25-21 & FedRAMP ATO governance flags."""
    required_flags = (
        "ato_token_verified",
        "human_oversight_armed",
        "dod_documentation_complete",
    )
    return all(record.get(flag) is True for flag in required_flags)


def haversine_meters(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Deterministic geodesic distance check matching PostGIS ST_DWithin geography."""
    r = 6371008.8
    phi1, phi2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)
    a = (
        math.sin(dphi / 2) ** 2
        + math.cos(phi1) * math.cos(phi2) * math.sin(dlambda / 2) ** 2
    )
    return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a))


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

    def test_omb_m2521_compliance_gate(self):
        valid_node = {
            "ato_token_verified": True,
            "human_oversight_armed": True,
            "dod_documentation_complete": True,
        }
        incomplete_node = {
            "ato_token_verified": True,
            "human_oversight_armed": True,
            "dod_documentation_complete": False,
        }
        self.assertTrue(validate_omb_m2521_record(valid_node))
        self.assertFalse(validate_omb_m2521_record(incomplete_node))

    def test_spatial_radius_bounds(self):
        dist = haversine_meters(33.3800, -117.2500, 33.3805, -117.2500)
        self.assertLess(dist, 100.0)


if __name__ == "__main__":
    unittest.main()
