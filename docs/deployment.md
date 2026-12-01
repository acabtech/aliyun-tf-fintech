# Deployment

## Deployment flow

```mermaid
flowchart TD
    A[Bootstrap remote state
OSS + lock table] --> B[Configure tfvars / secrets]
    B --> C[terraform init/plan]
    C --> D[Review plan in PR/CI]
    D --> E[Apply foundation
network/security/kms]
    E --> F[Apply data
RDS/Redis/Kafka/OSS]
    F --> G[Apply edge/compute
ALB/ECS/observability]
    G --> H[Build & publish Go image/artifact]
    H --> I[Roll ECS instances / refresh ASG]
    I --> J[Smoke tests
/healthz /readyz]
    J --> K[Enable monitoring/alerts/runbooks]
```

## CI/CD

The repository includes GitHub Actions:

- **CI** (`.github/workflows/ci.yml`) - Go fmt/vet/build/test and Terraform fmt/init/validate.
- **Docs** (`.github/workflows/docs.yml`) - builds MkDocs and deploys to GitHub Pages.

```mermaid
flowchart LR
    PR[Pull Request] --> CI[CI Workflow]
    CI --> GO[Go checks]
    CI --> TF[Terraform fmt/init/validate]
    GO --> REVIEW[Review]
    TF --> REVIEW
    REVIEW --> MERGE[Merge to main]
    MERGE --> DOCS[Docs Workflow]
    DOCS --> PAGES[GitHub Pages]
```

## GitHub Pages

The documentation site is built from `docs/` using MkDocs Material.

- Source config: `mkdocs.yml`
- Workflow: `.github/workflows/docs.yml`
- Expected URL: `https://acabtech.github.io/aliyun-tf-fintech/`

After first push, set repository Pages source to **GitHub Actions** (the workflow deploys via `deploy-pages`).

## Application deployment model

The Go skeleton is packaged as a container (`app/Dockerfile`) and can be bootstrapped onto ECS via image/user-data. For production:

1. Build immutable image/artifact in CI.
2. Scan image/dependencies.
3. Publish to ACR or artifact store.
4. Update launch template/image and roll instances.
5. Use health checks (`/healthz`) and ALB target health for safe rollout.

## Environment promotion

```mermaid
flowchart LR
    DEV[Dev
single-AZ optional] --> STG[Staging
prod-like]
    STG --> PROD[Prod
Multi-AZ HA]
    PROD --> DR[DR/Restore drills]
```

Use separate state, credentials, KMS keys, and budgets per environment.
