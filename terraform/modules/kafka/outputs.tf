output "instance_id" { value = alicloud_alikafka_instance.this.id }
output "bootstrap_servers" {
  # Aliyun Kafka exposes endpoints via instance attributes; verify attribute name for provider version.
  value = alicloud_alikafka_instance.this.end_point
}
