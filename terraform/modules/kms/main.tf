resource "alicloud_kms_key" "this" {
  description            = "${var.name_prefix} fintech CMK"
  pending_window_in_days = 30
  status                 = "Enabled"
  # key_spec / protection_level / origin can be set per compliance requirements.
  tags = var.tags
}

resource "alicloud_kms_alias" "this" {
  alias_name = "alias/${var.name_prefix}-fintech"
  key_id     = alicloud_kms_key.this.id
}
