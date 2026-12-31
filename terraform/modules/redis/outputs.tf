output "instance_id" { value = alicloud_kvstore_instance.this.id }
output "connection_string" { value = alicloud_kvstore_instance.this.connection_domain }
# kvstore does not expose its port; Aliyun Redis serves the standard 6379.
output "port" { value = 6379 }
