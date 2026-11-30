#!/usr/bin/env python3
import hashlib
import json
import os
import re
import time
from fastapi import FastAPI, Request, Response

app = FastAPI(title="SWAINJOHN Runlayer Runtime Guard Proxy (SOP-COMP-004 REV2)")

MAX_LATENCY_MS = float(os.environ.get("MAX_PROCESSING_LATENCY_MS", "14.85"))
HIDDEN_UNICODE_RE = re.compile(r"[\u200b-\u200f\u202a-\u202e\u2060-\u206f\ufeff]")
CREDENTIAL_LEAK_RE = re.compile(r"(AKIA[0-9A-Z]{16}|-----BEGIN.*PRIVATE KEY-----|password\s*=)", re.I)


@app.post("/{path:path}")
async def guard_ingress(path: str, request: Request):
    start_ns = time.perf_counter_ns()
    raw_bytes = await request.body()
    body_text = raw_bytes.decode("utf-8", errors="replace")
    payload_sha256 = hashlib.sha256(raw_bytes).hexdigest()

    if HIDDEN_UNICODE_RE.search(body_text):
        return Response(
            content=json.dumps({
                "status": "STRICT_BLOCK",
                "violation": "BLOCKED_HIDDEN_CHARS",
                "fallout_state": "F1_INGRESS_REJECT",
                "payload_sha256": payload_sha256,
            }),
            status_code=403,
            media_type="application/json",
        )

    if CREDENTIAL_LEAK_RE.search(body_text):
        return Response(
            content=json.dumps({
                "status": "STRICT_BLOCK",
                "violation": "BLOCKED_CREDENTIAL_LEAK",
                "fallout_state": "F1_INGRESS_REJECT",
                "payload_sha256": payload_sha256,
            }),
            status_code=403,
            media_type="application/json",
        )

    elapsed_ms = (time.perf_counter_ns() - start_ns) / 1_000_000.0
    if elapsed_ms > MAX_LATENCY_MS:
        return Response(
            content=json.dumps({
                "status": "CIRCUIT_BREAKER",
                "violation": "LATENCY_CIRCUIT_TRIP",
                "elapsed_ms": round(elapsed_ms, 3),
                "ceiling_ms": MAX_LATENCY_MS,
            }),
            status_code=503,
            media_type="application/json",
        )

    return Response(
        content=json.dumps({
            "status": "SEALED",
            "fallout_state": "F0_NOMINAL",
            "timestamp_ns": time.time_ns(),
            "elapsed_ms": round(elapsed_ms, 3),
            "payload_sha256": payload_sha256,
        }),
        status_code=200,
        media_type="application/json",
    )
