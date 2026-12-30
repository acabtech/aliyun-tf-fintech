# IaC Validation Report

Validated with Terraform v1.17.2 + `aliyun/alicloud` v1.294.0.

## What was validated

- `terraform fmt -recursive`: clean.
- `terraform init`: provider downloaded, lock file generated.
- `terraform validate`: **Success!** with one advisory (Redis password has a write-only alternative).
- `terraform plan` (against a real account, no apply): **Plan: 53 to add, 0 to change, 0 to destroy**, same one advisory.
  - All 10 modules wired: network, security, kms, oss, rds, redis, kafka, alb, ecs, observability.
- Go skeleton: `go vet`, `go build`, `gofmt` all clean.

## Security hardening added after the initial validation

- KMS CMK uses `automatic_rotation = "Enabled"` with `rotation_interval = "365d"`.
- ECS scaling configuration encrypts system disks with the CMK (`system_disk_encrypted`, `system_disk_kms_key_id`).
- The Go API runs under a dedicated non-root `fintech` systemd account.
- ALB HTTPS listener uses an `alicloud_alb_security_policy` restricted to TLS 1.2/1.3 with forward-secret ECDHE suites.
- ActionTrail delivers management events to the platform SLS project.
- Redis runs a daily backup policy at `03:00Z-04:00Z`.

## Issues found and fixed during validation

| # | Issue | Fix |
|---|---|---|
| 1 | Invalid single-line/multi-argument variable block syntax across modules (parser errors) | Rewrote variable blocks in expanded form |
| 2 | ALB: `load_balancer_billing_config` block required; `security_group_ids` not a valid argument | Added `load_balancer_billing_config { pay_type = "PayAsYouGo" }` + `modification_protection_config`; moved SG association to `alicloud_alb_load_balancer_security_group_attachment` |
| 3 | ALB `zone_mappings.zone_id` is required; passing null invalid | Pass explicit AZs matching vSwitch order |
| 4 | Kafka `config` must be a JSON string, not object | `config = jsonencode({ ... })` |
| 5 | Kafka `service_version = "3.3.1"` invalid for `alikafka` instance type (3.3.1 is serverless-only) | Changed to `2.6.2` |
| 6 | RDS backup policy `preferred_backup_period` needs a set of strings | Converted comma string to list of days |
| 7 | RAM role `document`/`name` deprecated since provider 1.252.0 | Migrated to `assume_role_policy_document`/`role_name` |
| 8 | RDS `db_database.name` deprecated since 1.267.0 | Migrated to `data_base_name` |
| 9 | RDS account `account_password` warning: write-only alternative available | Switched to `account_password_wo` + `account_password_wo_version` (never stored in state/plan) |
| 10 | **RDS/Redis IP whitelist defaults to loopback** — empty `security_ips` would make DBs unreachable from app subnets | Whitelists now wired to app subnet CIDRs |
| 11 | Redis `zone_id = null` + orphaned `kms_encryption_context` (only valid with `kms_encrypted_password`) | Explicit primary/secondary zone IDs for multi-AZ HA; removed orphaned arg |
| 12 | ESS user_data must be Base64-encoded (per `CreateScalingConfiguration` API: "data must be encoded in Base64") | `base64encode(templatefile(...))` confirmed correct |

## Verified-against-documentation semantics (not just schema)

- NAT Gateway: Enhanced type + `PayByLcu`, EIP `PayByTraffic` bandwidth ≤ 100 — consistent.
- RDS multi-AZ: `zone_id` (primary AZ) + `zone_id_slave_a` (secondary AZ) with vSwitch list **in matching order** (data vSwitches ordered per AZ) — correct per `CreateDBInstance` semantics.
- RDS TDE: `tde_status` + `encryption_key` (KMS key, not ServiceKey) valid for PostgreSQL; `deletion_protection` supported for PostgreSQL + Postpaid.
- Kafka: `io_max = 20` → disk_size 500 within documented constraint table (500-6100); partition_num 50 within topic quota range; `deploy_type = 5` (VPC); `spec_type = professional` valid for `alikafka`; `end_point` is a real exported attribute (bootstrap servers output).
- ALB server group: all `health_check_config` argument names verified (health_check_enabled Required ✔, protocol, path, codes, interval, timeout, thresholds).
- ALB listener: `certificates`/`default_actions`/`forward_group_config`/`server_group_tuples` shapes verified.
- ESS scaling group: `multi_az_policy = "BALANCE"`, `removal_policies = ["NewestInstance"]`, `health_check_type = "ECS"` all valid values; `desired_capacity` within [min,max]. ECS health checks replace instances that fail checks; ALB server group health checks gate traffic on `/readyz`.
- ESS scaling configuration: `instance_types` (list) valid since v1.46; `role_name` valid; `user_data` base64 required ✔.
- `alicloud_ess_alb_server_group_attachment`: argument names verified (scaling_group_id, alb_server_group_id, port, weight, force_attach).
- Route tables: `associate_type = "VSwitch"` + `route_table_attachment` verified.

## Cannot be validated without a real account (apply-time risks)

These are value-level/runtime checks that require real Aliyun credentials and region availability:

1. `engine_version = "16.0"` — plan passes; confirm with `data "alicloud_db_instance_engines"` for your region (provider docs list PG up to 15.0 but lag real availability).
2. `instance_class`/`instance_type` values (`pg.n4.2c.2m`, `redis.master.mid.default`, `ecs.g7.large`, `alikafka.hw.2xlarge`) — verify availability in the target region/AZs.
3. AZ IDs (`cn-hangzhou-h` / `cn-hangzhou-i`) and CIDR availability.
4. Certificate ID and ALB edition quota; SSL on Redis requires certificate upload.
5. Kafka `partition_num`/disk combos sell differently per region; instance creation can take 30-60 min.
6. Actual TCP ports for Aliyun Kafka (9092/9093 placeholder SG rule) and SASL/ACL setup.
7. Quota/limits: number of EIPs, NAT gateways, log stores; `retention_period` for log stores must be ≤3650 (180/365 set ✔).
8. KMS rotation: default (non-KMS-instance) keys only accept the fixed 365-day interval.
9. ALB TLS: ALB uses `security_policy_id` (via `alicloud_alb_security_policy`), not SLB's `tls_cipher_policy`.
10. ActionTrail: `alicloud_actiontrail_trail` creates and owns the `actiontrail_<trail_name>` logstore in the target project.
11. Redis backups: `backup_period`/`backup_time` are set on the instance because `alicloud_kvstore_backup_policy` is deprecated.

## Recommended next steps before apply

- Bootstrap remote state: uncomment the `oss` backend block, create the state bucket + Tablestore lock table.
- Replace dummy credentials with STS/OIDC or environment-injected keys; never commit tfvars.
- Add `data "alicloud_db_instance_engines"` / `alicloud_kvstore_instance_classes` guards (precondition checks) to fail fast on region availability.
- Add WAF/DDoS and alarm rules before production traffic (ActionTrail delivery is now configured).
- Consider splitting state by blast radius (network / data / app).
