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
  password          = null # Prefer secret injection patterns; set if required by your policy.
  ssl_enable        = "Enable"
  encryption_type   = "PrivateServiceKMS"
  kms_key_id        = var.kms_key_id
  security_ips      = var.allowed_ingress_cidrs # Empty whitelist defaults to loopback and would block app access.
  tags              = var.tags

  # For production, configure backup policy, whitelist via private IP/security group, and auth.
  # Verify encryption_type/kms_key_id arguments for your region/provider version; enabling TDE is a one-way operation.
}
