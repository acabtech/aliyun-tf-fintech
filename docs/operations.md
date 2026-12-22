# Operations

## Operational model

```mermaid
flowchart LR
    DEPLOY[Deploy/Change] --> OBS[Observe]
    OBS --> ALERT[Alert]
    ALERT --> TRIAGE[Triage]
    TRIAGE --> REMEDIATE[Remediate/Rollback]
    REMEDIATE --> POST[Postmortem & hardening]
    POST --> DEPLOY
```

## Health checks

| Endpoint | Purpose | Expected |
|---|---|---|
| `GET /healthz` | Liveness | `200 {"status":"ok"}` |
| `GET /readyz` | Basic dependency config readiness | `200` when DB/Kafka configured; `503 degraded` otherwise |

ALB should use `/readyz` for target health. Readiness should be extended with real DB/Redis/Kafka checks.

## Monitoring checklist

- ALB: 5xx rate, latency p95/p99, healthy target count
- ECS/host: CPU, memory, disk, restart count
- RDS: CPU, connections, replication lag, storage, slow queries
- Redis: memory, evictions, latency, connection count
- Kafka: consumer lag, partition health, disk usage, broker health
- App: request rate/errors, idempotency conflicts, outbox backlog, reconciliation drift
- Audit: ActionTrail control-plane events in SLS, denied/unauthorized API calls

## Backup and restore

```mermaid
flowchart TD
    RDS[RDS automated backup/PITR] --> TEST[Periodic restore test]
    REDIS[Redis daily snapshots] --> TEST
    OSS[OSS versioned objects] --> REP[Replication/lifecycle policy]
    TF[Terraform state in OSS] --> LOCK[Lock table + versioning]
    TEST --> RUNBOOK[DR runbook update]
```

- Define RPO/RTO per service.
- Test PostgreSQL and Redis restore regularly (both use the `03:00Z-04:00Z` window).
- Keep Terraform state versioned and access-controlled.
- Document failover and rollback procedures.

## Runbooks (starter)

### ALB 5xx spike

1. Check ALB target health and recent deployments.
2. Inspect app logs for error class and correlation IDs.
3. Check RDS/Redis/Kafka saturation or connectivity.
4. Roll back to last healthy image/launch template if caused by deploy.

### Kafka consumer lag

1. Identify affected consumer group/topic/partition.
2. Check worker health, processing time, and downstream DB latency.
3. Scale workers cautiously; avoid duplicate side effects.
4. Verify idempotency and replay safety before reprocessing.

### Database failover / degradation

1. Confirm RDS primary/standby status and replication.
2. Reduce write pressure if needed; protect ledger integrity.
3. Validate app reconnect behavior and connection pool limits.
4. After recovery, reconcile transactions/events.

## Change management

- All infra changes through Terraform PRs with plan review.
- Separate state by blast radius for large deployments (network/data/app).
- Use maintenance windows for risky data changes.
- Keep runbooks close to code and update after incidents.
