FROM python:3.12-slim
WORKDIR /opt/swainjohn-runlayer-bridge
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx openssl postgresql-client jq curl && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir fastapi uvicorn pydantic psycopg2-binary
COPY bridge/ ./
COPY gateway/ ./gateway/
COPY spatial_exports/ ./spatial_exports/
EXPOSE 8443 8444 8081
CMD ["python3", "runtime_guard_proxy.py"]
