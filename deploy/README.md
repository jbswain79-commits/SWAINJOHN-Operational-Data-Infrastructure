# Deployment baseline (not a production approval)

This branch contains starter Kubernetes and Docker Compose manifests. They are **not production-ready** until application health/readiness endpoints, guard-to-gateway forwarding, database use/migrations, TLS/mTLS ingress, network policies, external secret management, observability, backup/restore, and deployment rollback are implemented and tested.

## Docker Compose

Provide `POSTGRES_PASSWORD` and `DATABASE_URL` through a local secret manager or protected environment. Do not commit `.env` secrets. Start with `docker compose up --build -d`.

## Kubernetes

Create a namespace-scoped Secret named `swainjohn-secrets` with key `database-url`, replace the image tag in `deploy/kubernetes/base.yaml` with an immutable release tag, then apply with `kubectl apply -f deploy/kubernetes/base.yaml`.

Do not expose the services publicly without a reviewed TLS/mTLS ingress and restrictive network policy. Kubernetes Secret objects are not a substitute for a managed secret store unless encryption at rest and access controls are configured.

## Release gate

Before production: build and scan the container, test migrations and restore, implement real readiness/liveness checks, validate proxy behavior, pin images by digest, configure TLS/mTLS, establish monitoring and incident ownership, and perform a staging rollout/rollback exercise.
