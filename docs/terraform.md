# Terraform

## Layout

```text
terraform/
├── envs/
│   └── prod/                # Reference production environment
│       ├── main.tf          # Module wiring
│       ├── variables.tf     # Environment inputs
│       ├── outputs.tf       # Environment outputs
│       ├── versions.tf      # Provider/backend config
│       └── terraform.tfvars.example
└── modules/
    ├── network/             # VPC, vSwitches, NAT, route tables
    ├── security/            # Security groups and baseline rules
    ├── alb/                 # ALB, TLS security policy, listener, server group, SG attachment
    ├── ecs/                 # ESS scaling group/config, encrypted disks, non-root app service
    ├── rds/                 # PostgreSQL, account/DB, backup policy
    ├── redis/               # Redis HA instance with daily backups
    ├── kafka/               # Aliyun Kafka instance and topics
    ├── oss/                 # Encrypted OSS bucket
    ├── kms/                 # KMS key/alias with annual rotation
    └── observability/       # Log project/stores + ActionTrail trail
```

## Module dependency graph

```mermaid
flowchart TD
    V[variables.tf] --> N[network]
    V --> S[security]
    V --> KMS[kms]
    N --> S
    N --> ALB[alb]
    N --> ECS[ecs]
    N --> RDS[rds]
    N --> REDIS[redis]
    N --> KAFKA[kafka]
    S --> ALB
    S --> ECS
    S --> RDS
    S --> REDIS
    S --> KAFKA
    KMS --> OSS[oss]
    KMS --> RDS
    KMS --> REDIS
    ALB --> ECS
    RDS --> ECS
    REDIS --> ECS
    KAFKA --> ECS
    OSS --> ECS
    V --> OBS[observability]
```

## Environment: `envs/prod`

The prod environment wires modules into a Multi-AZ baseline. Key inputs are defined in `variables.tf` and exemplified in `terraform.tfvars.example`.

### Important inputs

| Variable | Purpose | Notes |
|---|---|---|
| `region` | Aliyun region | Default `cn-hangzhou` |
| `availability_zones` | Two AZs | Must be length 2; used for subnets, RDS standby, Redis HA, ALB zones |
| `vpc_cidr` / `*_cidrs` | Network plan | Defaults to `10.20.0.0/16` with /24 tiers |
| `ecs_image_id` | App node image | Replace with hardened image |
| `certificate_id` | ALB HTTPS cert | ACM certificate ID |
| `db_username` / `db_password` | RDS credentials | Sensitive; inject securely |
| `redis_password` | Redis auth | Sensitive; inject securely |
| `api_artifact_url` / `api_artifact_sha256` | API bootstrap artifact | Downloaded and checksum-verified on instance start |
| `allowed_admin_cidrs` | Admin ingress | Keep empty or tightly restricted |

### Outputs

| Output | Description |
|---|---|
| `vpc_id` | VPC ID |
| `alb_dns_name` | Public ALB DNS |
| `rds_connection_string` | RDS connection string (sensitive) |
| `redis_connection_string` | Redis connection string (sensitive) |
| `kafka_bootstrap_servers` | Kafka endpoint |
| `oss_bucket_name` | OSS bucket name |

## Remote state

`versions.tf` includes a commented OSS backend example. Before team use:

1. Create an OSS bucket for state.
2. Create a Tablestore lock table (or your org's approved locking mechanism).
3. Enable encryption, versioning, and restricted access.
4. Uncomment/configure backend and run `terraform init -migrate-state`.

!!! danger "Do not use local state for team production"
    Local state causes drift, lock contention, and secret exposure risk.

## Validation

`fmt`/`init`/`validate` run offline; `plan` needs real credentials:

```bash
terraform fmt -recursive -check
terraform init -backend=false
terraform validate

# with real credentials and terraform.tfvars
terraform plan
```

Latest plan after the security hardening changes: **53 to add, 0 to change, 0 to destroy** (one write-only password advisory warning remains). See [Validation Report](validation-report.md).

## Apply-time checks

These require a real Aliyun account/region:

- RDS engine version availability (`16.0` may vary by region)
- ECS/RDS/Redis/Kafka instance class availability and quotas
- Certificate ID validity and ALB quota
- Kafka listener/SASL/port configuration for your client setup
- Redis SSL/cert requirements per client
- Security hardening: WAF, DDoS, alarms, private endpoints (ActionTrail is provisioned)
