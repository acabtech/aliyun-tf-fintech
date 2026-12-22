output "log_project_name" { value = alicloud_log_project.this.project_name }
output "app_logstore_name" { value = alicloud_log_store.app.logstore_name }
output "audit_logstore_name" { value = alicloud_log_store.audit.logstore_name }
output "actiontrail_trail_name" { value = alicloud_actiontrail_trail.audit.trail_name }
output "actiontrail_logstore_name" { value = local.actiontrail_logstore }
