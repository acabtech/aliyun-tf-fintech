# ADR 001: ECS Baseline for Medium-Throughput Fintech

- **Status:** Accepted
- **Date:** 2026-12-01

## Context

We need a reference architecture for a medium-throughput fintech platform on Alibaba Cloud. The platform requires strong security boundaries, auditability, predictable operations, and a clear path to production hardening. The team wants Terraform IaC and a Go backend.

## Options considered

```mermaid
flowchart TD
    A[Compute options] --> B[ECS baseline]
    A --> C[ACK / Kubernetes]
    A --> D[SAE / managed PaaS]
```

| Option | Advantages | Tradeoffs |
|---|---|---|
| ECS baseline | Simple ops, clear VM/SG boundaries, predictable cost, easy audit | Coarser scaling, more host lifecycle management |
| ACK Kubernetes | Strong deployment platform, portability patterns, rich ecosystem | Higher operational complexity, cluster/security overhead |
| SAE managed PaaS | Lower infra management, fast developer onboarding | Less control, platform constraints, harder deep customization |

## Decision

Choose **ECS baseline** on Multi-AZ, with RDS PostgreSQL, Redis HA, Aliyun Kafka, OSS, KMS, and ALB.

## Consequences

### Positive

- Clear, auditable infrastructure boundaries for regulated workloads.
- Lower operational cognitive load than Kubernetes for a small/medium team.
- Straightforward Terraform module composition.

### Negative / risks

- Host image/patch/bootstrap discipline is required.
- Scaling and deployment orchestration are less sophisticated than Kubernetes.
- Some managed-service details (Kafka ports, engine versions, classes) require apply-time validation per region.

## Follow-up

- Re-evaluate ACK when workload complexity, team size, or deployment velocity justifies cluster operations.
- Add WAF, ActionTrail, secrets manager, and full observability stack before production.
