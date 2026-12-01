# Go App Skeleton

The `app/` directory contains a minimal Go service skeleton intended to be deployed on the ECS baseline.

## Structure

```text
app/
├── cmd/api/main.go          # HTTP server, graceful shutdown
├── internal/config/         # Environment config loading
├── internal/handler/        # Health/readiness handlers
├── internal/messaging/      # Kafka wiring placeholder
├── internal/store/          # PostgreSQL wiring placeholder
├── Dockerfile
├── .env.example
└── go.mod
```

## Runtime behavior

```mermaid
flowchart LR
    ENV[Env vars] --> CFG[config.Load]
    CFG --> MAIN[cmd/api]
    MAIN --> H1[/healthz/]
    MAIN --> H2[/readyz/]
    MAIN --> SRV[HTTP server :8080]
    SRV --> SIG[SIGINT/SIGTERM]
    SIG --> SHUT[Graceful shutdown 10s]
```

## Endpoints

| Method | Path | Description |
|---|---|---|
| GET | `/healthz` | Liveness probe; returns `{"status":"ok"}` |
| GET | `/readyz` | Basic config readiness; checks DB/Kafka env presence |

## Configuration

See `app/.env.example`:

```bash
APP_ENV=dev
PORT=8080
DB_HOST=postgres.internal:5432
DB_NAME=fintech
REDIS_ADDR=redis.internal:6379
KAFKA_BROKERS=kafka.internal:9092
OSS_BUCKET=fintech-app-data
```

## Extending for production

- Add real PostgreSQL/Redis/Kafka clients and readiness checks.
- Add structured audit logging with correlation/request IDs.
- Implement idempotency middleware for mutating endpoints.
- Implement transactional outbox publisher for Kafka.
- Add migrations, metrics, tracing, and CI image scanning.
