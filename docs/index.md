# Aliyun Fintech Reference Architecture

A production-oriented reference architecture and **Terraform** implementation for a **medium-throughput fintech** platform on **Alibaba Cloud (Aliyun)**, with a **Go** backend skeleton.

> **Status:** Reference implementation. Validate region availability, quotas, compliance controls, and security requirements before production use.

## What this repository provides

| Area | Contents |
|---|---|
| Architecture | Multi-AZ ECS baseline, RDS PostgreSQL, Redis, Kafka, OSS, KMS, ALB, observability |
| IaC | Terraform modules and a `prod` environment example (49 planned resources) |
| App skeleton | Minimal Go HTTP service with health/readiness endpoints and config wiring points |
| Docs | Architecture decisions, deployment flow, security controls, operations, validation report |
| CI/Pages | GitHub Actions for Go/Terraform checks and MkDocs GitHub Pages |

## High-level architecture

```mermaid
flowchart LR
    subgraph Internet
      C[Clients / Partners]
    end

    WAF[WAF / DDoS
recommended] --> ALB[Public ALB
HTTPS 443]

    C --> WAF

    subgraph VPC[VPC 10.20.0.0/16 - Multi-AZ]
      subgraph Public[Public vSwitches]
        ALB
        NAT[NAT Gateway + EIP]
      end

      subgraph App[Private App vSwitches]
        ECS[ECS Scaling Group
Go API / Workers]
      end

      subgraph Data[Private Data vSwitches]
        RDS[(RDS PostgreSQL
Primary/Standby)]
        REDIS[(Redis HA)]
        KAFKA[(Aliyun Kafka)]
      end

      subgraph Shared[Security & Ops]
        KMS[KMS CMK]
        OSS[OSS Encrypted Bucket]
        LOG[Log Service / CloudMonitor]
        RAM[RAM Roles/Policies]
      end
    end

    ALB --> ECS
    ECS --> RDS
    ECS --> REDIS
    ECS --> KAFKA
    ECS --> OSS
    ECS --> KMS
    ECS --> NAT
    ECS --> LOG
    RDS --> LOG
    KAFKA --> LOG
```

## Design goals

- **Correctness first** - ACID transactional core, idempotency, auditability.
- **Security by default** - private data plane, least-privilege SGs, KMS encryption, no plaintext secrets in VCS.
- **Operational clarity** - simple ECS baseline, explicit module boundaries, Terraform plan review.
- **Fintech readiness** - outbox/event patterns, reconciliation hooks, logging, backup/restore posture.

## Repository map

```text
.
├── app/                     # Go service skeleton
├── docs/                    # MkDocs documentation
├── scripts/                 # Validation helpers
├── terraform/
│   ├── envs/prod/           # Production reference environment
│   └── modules/             # Reusable Aliyun modules
├── .github/workflows/       # CI and GitHub Pages
├── Makefile
└── mkdocs.yml
```

## Quick links

- [Getting Started](getting-started.md)
- [Architecture](architecture.md)
- [Terraform Reference](terraform.md)
- [Deployment](deployment.md)
- [Security Controls](security.md)
- [Operations](operations.md)
- [Validation Report](validation-report.md)
