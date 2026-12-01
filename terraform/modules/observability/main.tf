# Reference observability placeholders.
# In production, wire CloudMonitor alarms, Log Service projects/logstores,
# ActionTrail, ALB access logs, RDS audit logs, and Kafka operational metrics.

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

resource "alicloud_log_store" "audit" {
  project_name          = alicloud_log_project.this.project_name
  logstore_name         = "audit"
  shard_count           = 2
  auto_split            = true
  max_split_shard_count = 16
  retention_period      = 365
}
