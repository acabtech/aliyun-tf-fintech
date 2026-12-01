# Contributing

Thanks for contributing to `aliyun-tf-fintech`.

## Scope

This repository is a **reference architecture and IaC baseline** for a medium-throughput fintech platform on Alibaba Cloud. Changes should prioritize:

- correctness and auditability
- security and least privilege
- clear documentation and diagrams
- reproducible Terraform and Go workflows

## Development workflow

1. Create a branch from `main`.
2. Make focused changes with tests/validation where applicable.
3. Run local checks:

```bash
make fmt test
cd terraform/envs/prod
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

4. Update documentation and Mermaid diagrams when architecture or behavior changes.
5. Open a pull request describing the change, risk, and validation performed.

## Pull request checklist

- [ ] Terraform formatted and validated
- [ ] Go formatted/tested (if `app/` changed)
- [ ] Docs updated
- [ ] Diagrams updated (if architecture changed)
- [ ] No secrets, credentials, or real account IDs committed

## Security

Do not open public issues for sensitive security vulnerabilities. See [SECURITY.md](SECURITY.md).
