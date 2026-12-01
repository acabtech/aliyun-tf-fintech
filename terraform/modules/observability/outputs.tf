output "log_project_name" { value = alicloud_log_project.this.project_name }
output "app_logstore_name" { value = alicloud_log_store.app.logstore_name }
output "audit_logstore_name" { value = alicloud_log_store.audit.logstore_name }
