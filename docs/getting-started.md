# Getting Started

## Prerequisites

| Tool | Purpose | Notes |
|---|---|---|
| Terraform >= 1.6 | IaC plan/apply | Validated with Terraform 1.17.2 |
| Go >= 1.22 | App skeleton | `app/go.mod` declares Go 1.22 |
| Aliyun credentials | Terraform provider auth | Use env vars, shared config, or CI OIDC/RAM role |
| Alibaba Cloud account | Real plan/apply | Local `validate` is offline; `plan` and `apply` need real credentials |

## Clone and inspect

```bash
git clone https://github.com/acabtech/aliyun-tf-fintech.git
cd aliyun-tf-fintech
```

## Local validation (no real cloud apply)

The repository can be validated locally without applying to Aliyun:

```bash
# Go checks
cd app
gofmt -l .
go vet ./...
go build ./...
go test ./...

# Terraform checks (fmt/validate are offline)
cd ../terraform/envs/prod
terraform init -backend=false
terraform fmt -recursive -check
terraform validate
```

Or run the helper:

```bash
./scripts/validate.sh
```

## Configure a real environment

```bash
cd terraform/envs/prod
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with real values:

- `region` and `availability_zones`
- `ecs_image_id` - hardened image with your Go service/bootstrap
- `certificate_id` - ACM certificate for the HTTPS ALB listener
- `db_username` / `db_password` - inject securely, do not commit
- `redis_password` - inject securely, do not commit
- `api_artifact_url` / `api_artifact_sha256` - fintech-api artifact bootstrapped onto instances
- `allowed_admin_cidrs` - keep tight or empty

## Plan

```bash
cd terraform/envs/prod
terraform init
terraform plan
```

!!! warning "Before apply"
    A real-account plan currently reports **53 resources to add**. Real apply still requires region-specific instance classes, AZ IDs, certificate, quotas, Kafka connectivity settings, and remote state bootstrapping.

## Run the Go skeleton

```bash
cd app
cp .env.example .env
go run ./cmd/api
```

Endpoints:

- `GET /healthz` - liveness
- `GET /readyz` - basic config readiness (DB/Kafka configured)

## Documentation site

The docs are built with MkDocs Material and deployed by GitHub Actions to GitHub Pages.

```bash
pip install mkdocs-material
mkdocs serve
```
