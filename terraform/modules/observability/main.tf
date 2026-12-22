# Reference observability baseline.
# ActionTrail delivers control-plane events into the log project below.
# In production, also wire CloudMonitor alarms, ALB access logs, RDS audit
# logs, and Kafka operational metrics.

data "alicloud_account" "current" {}

data "alicloud_regions" "current" {
  current = true
}

locals {
  actiontrail_trail_name = "${var.name_prefix}-trail"
  # ActionTrail owns this logstore and creates it on first delivery.
  actiontrail_logstore = "actiontrail_${local.actiontrail_trail_name}"
  sls_project_arn      = "acs:log:${data.alicloud_regions.current.regions[0].id}:${data.alicloud_account.current.id}:project/${alicloud_log_project.this.project_name}"
}

resource "alicloud_log_project" "this" {
  project_name = replace("${var.name_prefix}-logs", "_", "-")
  description  = "Fintech platform logs"
  tags         = var.tags
}

resource "alicloud_log_store" "app" {
  project_name          = alicloud_log_project.this.project_name
  logstore_name         = "app"
  shard_count           = 2
  auto_split            = true
  max_split_shard_count = 16
  retention_period      = 180
}

# Application/business audit events. ActionTrail control-plane events are
# delivered to its own actiontrail_<trail_name> logstore in the same project.
resource "alicloud_log_store" "audit" {
  project_name          = alicloud_log_project.this.project_name
  logstore_name         = "audit"
  shard_count           = 2
  auto_split            = true
  max_split_shard_count = 16
  retention_period      = 365
}

# Deliver account control-plane events (RAM/SG/KMS/RDS changes) to SLS so the
# fintech account is auditable beyond ActionTrail's 90-day default retention.
# Leaving sls_write_role_arn unset lets ActionTrail use its service-linked role.
resource "alicloud_actiontrail_trail" "audit" {
  trail_name      = local.actiontrail_trail_name
  sls_project_arn = local.sls_project_arn
  event_rw        = "All"
  status          = "Enable"
}
