# Architecture

## Goal

Provide a pragmatic, production-oriented baseline for a **medium-throughput fintech** platform on Alibaba Cloud. The design prioritizes **correctness, auditability, security, and operability** over maximum elasticity.

## Selected decisions

| Decision | Choice | Rationale |
|---|---|---|
| Compute | ECS baseline | Simple, predictable VM boundaries; easier audit/ops for regulated workloads |
| Availability | Multi-AZ prod-ready | Zone resilience and controlled failover |
| Database | RDS PostgreSQL | Strong ACID semantics, mature ecosystem, good Go support |
| Cache | Tair/Redis HA | Hot lookups, idempotency/rate-limit state; not source of truth |
| Messaging | Aliyun Kafka | Durable event stream, consumer groups, replay for audit/event flows |
| Backend | Go | Efficient services, strong concurrency, simple deployment artifact |
| IaC | Terraform | Declarative, reviewable infrastructure changes |

## System context

```mermaid
C4Context
    title Fintech Platform - System Context

    Person(customer, "Customer / Partner", "Uses web/mobile/API clients")
    System(platform, "Fintech Platform", "Go services on Aliyun ECS baseline")
    System_Ext(payment, "External Payment Rails", "Banks / PSPs / gateways")
    System_Ext(kyc, "KYC/AML Providers", "Identity and compliance checks")
    System_Ext(obs, "Ops / Security", "Monitoring, audit, incident response")

    Rel(customer, platform, "HTTPS API requests")
    Rel(platform, payment, "Payment/settlement API calls")
    Rel(platform, kyc, "Verification requests")
    Rel(obs, platform, "Observes, audits, operates")
```

> If your Markdown renderer does not support C4 Mermaid, see the flowchart below.

## High-level component diagram

```mermaid
flowchart TB
    U[Clients / Partners] --> EDGE[WAF / Anti-DDoS
recommended]
    EDGE --> ALB[Public ALB
HTTPS :443
/healthz health checks]

    subgraph VPC[VPC 10.20.0.0/16]
      direction TB
      subgraph AZA[Availability Zone A]
        PUBA[Public vSwitch]
        APPA[App vSwitch]
        DATAA[Data vSwitch]
      end
      subgraph AZB[Availability Zone B]
        PUBB[Public vSwitch]
        APPB[App vSwitch]
        DATAB[Data vSwitch]
      end

      NAT[NAT Gateway + EIP]
      ALB --- PUBA
      ALB --- PUBB
      NAT --- PUBA

      subgraph APP[Private App Tier]
        ECS[ECS Auto Scaling Group
Go API nodes]
        WORKER[Go Worker nodes
same or separate ASG]
      end

      subgraph DATA[Private Data Tier]
        RDS[(RDS PostgreSQL
Primary / Standby)]
        REDIS[(Redis HA
Primary / Replica)]
        KAFKA[(Aliyun Kafka
VPC deployment)]
        OSS[(OSS Bucket
SSE-KMS)]
      end

      subgraph SEC[Security & Observability]
        KMS[KMS CMK]
        SLS[Log Service]
        RAM[RAM Role / Policy]
        CM[CloudMonitor]
      end
    end

    ALB --> ECS
    ECS --> RDS
    ECS --> REDIS
    ECS --> KAFKA
    ECS --> OSS
    WORKER --> KAFKA
    WORKER --> RDS
    WORKER --> OSS
    ECS --> KMS
    RDS --> KMS
    OSS --> KMS
    ECS --> RAM
    ECS --> NAT
    ECS --> SLS
    RDS --> SLS
    KAFKA --> SLS
    ECS --> CM
```

## Request flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant A as ALB
    participant G as Go API (ECS)
    participant R as Redis
    participant P as PostgreSQL
    participant K as Kafka

    C->>A: HTTPS request + Idempotency-Key
    A->>G: Forward to healthy target
    G->>R: Check idempotency/rate-limit key
    alt Duplicate request
        R-->>G: Existing result/token
        G-->>C: Return stored response
    else New request
        G->>P: BEGIN TX
        G->>P: Write business state + outbox row
        P-->>G: COMMIT
        G->>K: Async publisher drains outbox
        G-->>C: 200/201 response
    end
```

## Network zones

```mermaid
flowchart LR
    subgraph Public[Public Zone]
      ALB[ALB]
      NAT[NAT]
    end
    subgraph PrivateApp[Private App Zone]
      APP[ECS Go services]
    end
    subgraph PrivateData[Private Data Zone]
      DB[(RDS)]
      C[(Redis)]
      K[(Kafka)]
    end

    Internet((Internet)) --> ALB
    ALB -->|app port 8080| APP
    APP -->|5432| DB
    APP -->|6379 TLS| C
    APP -->|Kafka ports| K
    APP -->|egress via NAT| NAT --> Internet
    DB -. no public IP .- Internet
    C -. no public IP .- Internet
    K -. no public IP .- Internet
```

## Component design

### Network

- **VPC** with CIDR planned for growth (`10.20.0.0/16` default).
- **Three subnet tiers across two AZs**: public (ingress/NAT), app (ECS), data (RDS/Redis/Kafka).
- **Public ALB** only in public subnets; app and data resources have no public IPs.
- **NAT Gateway** for controlled outbound access.
- **Security groups** enforce least privilege: ALB -> app, app -> DB/cache/Kafka.

### Compute (ECS baseline)

- **Go API services** run on ECS instances in a scaling group across AZs, under a dedicated non-root `fintech` account.
- **Launch template** defines image, instance type, SGs, RAM role, user data, tags.
- **System disks** are encrypted at creation with the platform KMS CMK.
- **Scaling policy** based on CPU/memory/ALB metrics; medium-throughput baseline starts small.
- **Workers** can be a separate scaling group for async consumers and settlement jobs.

### Data

- **RDS PostgreSQL Primary/Standby** for transactional data (accounts, ledger entries, payments, idempotency keys).
- **Automated backups**, PITR, encryption at rest, restricted SG/CIDR whitelist.
- **Redis HA** for idempotency caches, sessions/rate-limit state, hot lookups; not source of truth. Daily automated snapshots at `03:00Z-04:00Z`, matching RDS.
- **OSS** for documents, exports, statements, backup artifacts; SSE-KMS.

### Messaging

- **Aliyun Kafka** for domain events, async processing, replay, and decoupling.
- Topics split by domain (e.g. `payments.events`, `ledger.events`).
- **Outbox pattern** for reliable publication.

### Security & compliance

- **RAM roles** for ECS instances; avoid long-lived keys on hosts.
- **KMS** for encryption keys; the CMK is used by OSS, RDS, Redis, and ECS system disks.
- **Secrets** injected at runtime; never committed to VCS.
- **Audit logging**: ActionTrail (delivered to SLS), RDS logs, ALB access logs, Kafka ops logs, app audit events.

## Advantages

- **Operational simplicity** - ECS is easier to operate than Kubernetes for a small/medium platform team.
- **Predictable cost** - steady baseline with controlled autoscaling.
- **Strong transactional core** - PostgreSQL fits ledger/payment consistency needs.
- **Clear security boundaries** - VM/SG/network segmentation is straightforward to audit.
- **Good fintech fit** - mature patterns for idempotency, outbox, audit logs, controlled changes.

## Tradeoffs

- **Less elastic than Kubernetes** - coarser scaling and more host lifecycle management.
- **More host management** - patching, image hygiene, bootstrap discipline.
- **Kafka overhead** - requires topic/schema/consumer governance.
- **Aliyun coupling** - managed services reduce portability; abstract interfaces where practical.
- **Not cheapest at tiny scale** - Multi-AZ HA components cost more than single-zone dev.

## Fintech-specific design notes

- **Idempotency**: accept idempotency keys on mutating APIs; persist with TTL policy.
- **Ledger model**: append-only ledger entries; avoid in-place balance mutation without trail.
- **Outbox pattern**: write business state + outbox in same DB transaction; publish asynchronously.
- **Reconciliation**: scheduled jobs compare ledger, provider records, and event outcomes.
- **DR**: define RPO/RTO, test backups/restores, document failover runbooks.
