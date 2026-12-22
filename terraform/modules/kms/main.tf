resource "alicloud_kms_key" "this" {
  description            = "${var.name_prefix} fintech CMK"
  pending_window_in_days = 30
  status                 = "Enabled"
  # Rotate key material annually. Default (non-KMS-instance) keys only support
  # the fixed 365-day rotation interval.
  automatic_rotation = "Enabled"
  rotation_interval  = "365d"
  # key_spec / protection_level / origin can be set per compliance requirements.
  tags = var.tags
}

resource "alicloud_kms_alias" "this" {
  alias_name = "alias/${var.name_prefix}-fintech"
  key_id     = alicloud_kms_key.this.id
}
