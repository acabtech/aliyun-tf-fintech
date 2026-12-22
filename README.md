# Aliyun Fintech Reference Architecture

[![CI](https://github.com/acabtech/aliyun-tf-fintech/actions/workflows/ci.yml/badge.svg)](https://github.com/acabtech/aliyun-tf-fintech/actions/workflows/ci.yml)
[![Docs](https://github.com/acabtech/aliyun-tf-fintech/actions/workflows/docs.yml/badge.svg)](https://github.com/acabtech/aliyun-tf-fintech/actions/workflows/docs.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-844FBA?logo=terraform)](terraform/)
[![Go](https://img.shields.io/badge/Go-1.22-00ADD8?logo=go)](app/)

Reference architecture and **Terraform IaC** for a **medium-throughput fintech** platform on **Alibaba Cloud (Aliyun)**, with a **Go** service skeleton.

> **Reference implementation:** validate region availability, quotas, compliance controls, and security requirements before production use. Do not commit secrets.

## Documentation

📚 **Full docs:** [acabtech.github.io/aliyun-tf-fintech](https://acabtech.github.io/aliyun-tf-fintech/)

- [Getting Started](docs/getting-started.md)
- [Architecture](docs/architecture.md)
- [Terraform](docs/terraform.md)
- [Deployment](docs/deployment.md)
- [Security](docs/security.md)
- [Operations](docs/operations.md)
- [Go App Skeleton](docs/app.md)
- [Validation Report](docs/validation-report.md)

## Architecture overview

```mermaid
flowchart LR
    C[Clients / Partners] --> WAF[WAF / DDoS
recommended]
    WAF --> ALB[Public ALB
HTTPS 443]

    subgraph VPC[VPC - Multi-AZ]
      subgraph Public[Public vSwitches]
        ALB
        NAT[NAT Gateway]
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
      subgraph Ops[Security & Ops]
        KMS[KMS]
        OSS[OSS SSE-KMS]
        LOG[Log Service / CloudMonitor]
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
```

## Selected profile

| Decision | Choice |
|---|---|
| Cloud | Alibaba Cloud (Aliyun) |
| Compute | ECS baseline behind ALB |
| Availability | Multi-AZ, production-ready |
| Database | ApsaraDB RDS for PostgreSQL (primary/standby) |
| Cache | Tair/Redis HA |
| Messaging | Aliyun Kafka (Message Queue for Apache Kafka) |
| Storage | OSS with SSE-KMS |
| Secrets/Encryption | KMS + RAM roles |
| IaC | Terraform |
| Backend | Go |

## Repository layout

```text
.
├── app/                     # Go service skeleton
│   ├── cmd/api/             # HTTP entrypoint
│   └── internal/            # config, handlers, store/messaging placeholders
├── docs/                    # MkDocs documentation + mermaid diagrams
│   └── adr/                 # Architecture Decision Records
├── scripts/                 # Validation helpers
├── terraform/
│   ├── envs/prod/           # Reference production environment
│   └── modules/             # network, security, alb, ecs, rds, redis, kafka, oss, kms, observability
├── .github/workflows/       # CI and GitHub Pages deployment
├── mkdocs.yml               # Docs site config
├── Makefile
└── README.md
```

## Quick start

### Validate locally

```bash
# Go
cd app
gofmt -l .
go vet ./...
go build ./...
go test ./...

# Terraform (dummy credentials for schema validation only)
cd ../terraform/envs/prod
export ALICLOUD_ACCESS_KEY=dummy_validate_key
export ALICLOUD_SECRET_KEY=dummy_validate_secret
terraform init -backend=false
terraform validate
terraform plan -var 'ecs_image_id=m-dummy' -var 'certificate_id=cas-dummy' -var 'db_username=dummy' -var 'db_password=dummy'
```

Or use:

```bash
./scripts/validate.sh
```

### Configure for a real environment

```bash
cd terraform/envs/prod
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with real values - DO NOT COMMIT
terraform init
terraform plan
```

## Validation status

`fmt`/`init`/`validate`/`plan` pass cleanly (**49 resources, 0 warnings**) against `aliyun/alicloud` v1.294.0 with dummy credentials. See the [Validation Report](docs/validation-report.md) for fixes, semantic checks, and apply-time risks.

## Security & compliance notes

- This is a **reference baseline**, not a complete compliance package.
- Add WAF, DDoS, secrets manager, alerting, and org-specific controls before production (ActionTrail delivery is now provisioned).
- Never commit credentials, tfvars, or state files.
- Review [SECURITY.md](SECURITY.md) for reporting guidance.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 acabtech
