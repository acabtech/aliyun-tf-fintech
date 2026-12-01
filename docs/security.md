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
    E --> E2[RDS/OSS encryption]
    E --> E3[Redis SSL enabled]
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
| Encryption key | KMS key + alias | Used by OSS/RDS where wired |
| RDS encryption | `tde_status=Enabled`, `encryption_key` | Confirm region/edition support |
| OSS encryption | SSE-KMS, public access blocked, versioning | Bucket policy can be tightened further |
| Redis TLS | `ssl_enable = Enable` | Verify client cert/runtime requirements |
| RAM role | ESS/ECS instance role | Extend with least-privilege policies |
| Audit/log placeholders | Log project/store module | Add ActionTrail, alarms, retention policies |

## Secrets handling

- Do **not** commit `terraform.tfvars`, `.env`, keys, or certs.
- Use CI OIDC/RAM roles or environment-injected credentials.
- Prefer write-only/passwordless patterns where provider supports them; RDS account uses `account_password_wo`.
- Store app secrets in a secret manager and inject at runtime.

## Fintech hardening checklist

- [ ] Enable WAF and Anti-DDoS on public endpoints
- [ ] Enable ActionTrail and centralize immutable audit logs
- [ ] Configure CloudMonitor alarms (5xx, latency, CPU, DB connections, Kafka lag)
- [ ] Add RDS PITR restore drills and backup verification
- [ ] Add mTLS/service auth for internal service calls where needed
- [ ] Enforce TLS policies/cipher suites on ALB
- [ ] Restrict egress with NAT + allowlists/proxy where required
- [ ] Implement idempotency keys, outbox, reconciliation, and ledger immutability
- [ ] Perform threat model and compliance mapping (PCI DSS/SOC2/local regs)

## Known reference gaps

- Kafka SG currently allows 9092-9093 from app SG broadly; tighten to actual SASL/TLS ports and ACL model.
- No WAF/DDoS/ActionTrail resources provisioned by default.
- Observability module is a placeholder baseline, not a full alerting stack.
- No secrets manager module included; integrate with your org standard.
