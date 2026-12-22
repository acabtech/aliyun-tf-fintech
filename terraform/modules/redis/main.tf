resource "alicloud_kvstore_instance" "this" {
  db_instance_name  = "${var.name_prefix}-redis"
  instance_class    = var.instance_class
  instance_type     = "Redis"
  engine_version    = "7.0"
  vswitch_id        = var.vswitch_id
  security_group_id = var.security_group_id
  zone_id           = var.primary_zone_id
  secondary_zone_id = var.secondary_zone_id # Multi-AZ HA replica placement.
  payment_type      = "PostPaid"
  password          = var.password # Provide via secret injection; required for authenticated access.
  backup_period     = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
  backup_time       = "03:00Z-04:00Z" # Match the RDS backup window for a consistent recovery point.
  ssl_enable        = "Enable"
  tde_status        = "Enabled"
  encryption_key    = var.kms_key_id
  security_ips      = var.allowed_ingress_cidrs # Empty whitelist defaults to loopback and would block app access.
  tags              = var.tags

  # Backups run daily at 03:00Z-04:00Z to match RDS. Whitelist via private
  # IP/security group and keep auth enabled for production.
  # encryption_key selects a custom KMS key id; if omitted, a KMS service key is generated. TDE cannot be disabled once enabled.
}
