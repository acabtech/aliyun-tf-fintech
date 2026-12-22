# Security

## Security baseline

This reference implements baseline controls suitable for a fintech starting point. It is **not** a complete compliance package.

```mermaid
flowchart TB
    subgraph Controls
      N[Network Isolation]
      I[Identity & Access]
      E[Encryption]
      A[Audit & Logging]
      C[Change Control]
    end
    N --> N1[Private app/data subnets]
    N --> N2[SG least privilege]
    N --> N3[No public DB endpoints]
    I --> I1[RAM roles for ECS]
    I --> I2[No long-lived keys on hosts]
    E --> E1[KMS CMK]
    E --> E2[RDS/OSS/Redis/ECS disk encryption]
    E --> E3[ALB TLS 1.2+ / Redis SSL]
    A --> A1[ActionTrail/CloudMonitor/SLS]
    A --> A2[ALB/RDS/Kafka/app logs]
    C --> C1[Terraform plan review]
    C --> C2[CI checks]
```

## Implemented in Terraform/reference

| Control | Implementation | Notes |
|---|---|---|
| Network segmentation | VPC, public/app/data subnets, NAT | Private data plane |
| Least privilege SGs | ALB->app, app->RDS/Redis/Kafka rules | Kafka ports need deploy-time review |
| Encryption key | KMS key + alias, annual rotation | Used by OSS/RDS/Redis; ECS system disks encrypted with the CMK |
| RDS encryption | `tde_status=Enabled`, `encryption_key` | Confirm region/edition support |
| OSS encryption | SSE-KMS, public access blocked, versioning | Bucket policy can be tightened further |
| Redis encryption | `tde_status=Enabled`, `encryption_key` | TDE cannot be disabled after creation |
| ECS disk encryption | `system_disk_encrypted` + CMK | Applied at instance creation; replace existing instances |
| Non-root service | `fintech` systemd account | Unit runs with `User`/`Group=fintech` |
| ALB TLS | TLS 1.2+ security policy attached to HTTPS listener | Forward-secret ECDHE suites only |
| Redis backups | Daily `backup_period`/`backup_time` | Matches the RDS 03:00Z-04:00Z window |
| RAM role | ESS/ECS instance role | Extend with least-privilege policies |
| Audit logging | Log project/stores + ActionTrail trail | ActionTrail owns `actiontrail_<trail>`; add alarms |

## Secrets handling

- Do **not** commit `terraform.tfvars`, `.env`, keys, or certs.
- Use CI OIDC/RAM roles or environment-injected credentials.
- Prefer write-only/passwordless patterns where provider supports them; RDS account uses `account_password_wo`.
- Store app secrets in a secret manager and inject at runtime.

## Fintech hardening checklist

- [ ] Enable WAF and Anti-DDoS on public endpoints
- [x] Enable ActionTrail and centralize audit logs in Log Service
- [ ] Configure CloudMonitor alarms (5xx, latency, CPU, DB connections, Kafka lag)
- [x] Encrypt data at rest (RDS/OSS/Redis/ECS system disks)
- [x] Run the API service as a non-root account
- [ ] Add RDS/Redis PITR restore drills and backup verification
- [ ] Add mTLS/service auth for internal service calls where needed
- [x] Enforce TLS policies/cipher suites on ALB (TLS 1.2+)
- [ ] Restrict egress with NAT + allowlists/proxy where required
- [ ] Implement idempotency keys, outbox, reconciliation, and ledger immutability
- [ ] Perform threat model and compliance mapping (PCI DSS/SOC2/local regs)

## Known reference gaps

- Kafka SG currently allows 9092-9093 from app SG broadly; tighten to actual SASL/TLS ports and ACL model.
- No WAF/DDoS resources provisioned by default (ActionTrail is configured).
- Observability module provides logs + ActionTrail, but no full alerting stack.
- No secrets manager module included; integrate with your org standard.
