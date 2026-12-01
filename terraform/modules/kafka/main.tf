resource "alicloud_alikafka_instance" "this" {
  name            = "${var.name_prefix}-kafka"
  partition_num   = 50
  disk_type       = 1
  disk_size       = var.disk_size
  deploy_type     = 5 # VPC deployment; validate deploy_type for your region/product plan.
  io_max          = 20
  vswitch_id      = var.vswitch_id
  security_group  = var.security_group_id
  paid_type       = "PostPaid"
  spec_type       = "professional"
  service_version = "2.6.2"
  config = jsonencode({
    "enable.acl" = "true"
  })
  tags = var.tags

  # Validate spec_type/deploy_type/io_max/partition_num against current Aliyun Kafka offerings.
}

# Topic placeholders - split by domain and configure partitions/retention per throughput.
resource "alicloud_alikafka_topic" "payments_events" {
  instance_id   = alicloud_alikafka_instance.this.id
  topic         = "payments.events"
  remark        = "Payment domain events"
  partition_num = 12
  local_topic   = false
}

resource "alicloud_alikafka_topic" "ledger_commands" {
  instance_id   = alicloud_alikafka_instance.this.id
  topic         = "ledger.commands"
  remark        = "Ledger command stream"
  partition_num = 12
  local_topic   = false
}
