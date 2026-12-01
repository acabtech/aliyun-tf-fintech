# Security Policy

## Reporting a vulnerability

This is a reference implementation. If you discover a security issue in the code, Terraform patterns, or documentation that could lead to insecure deployments:

1. **Do not** open a public GitHub issue with exploit details.
2. Report privately to the maintainers through GitHub Security Advisories for this repository, or contact the repository owner via the organization.

## Supported scope

- Terraform modules and environment examples in `terraform/`
- Go skeleton in `app/`
- CI/CD and documentation examples

## Deployment responsibilities

Users of this reference are responsible for:

- validating all configurations against their Aliyun account, region, and compliance requirements
- performing threat modeling and security review before production use
- configuring secrets management, remote state locking, audit logging, and monitoring
- applying organizational controls (PCI DSS, SOC 2, local regulations, etc.)
