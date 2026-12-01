resource "alicloud_oss_bucket" "app" {
  bucket = "${var.name_prefix}-app-data"

  server_side_encryption_rule {
    sse_algorithm     = "KMS"
    kms_master_key_id = var.kms_key_id
  }

  versioning {
    status = "Enabled"
  }

  tags = var.tags
}

resource "alicloud_oss_bucket_public_access_block" "app" {
  bucket              = alicloud_oss_bucket.app.bucket
  block_public_access = true
}

# Add lifecycle rules, access logging, and bucket policy per compliance needs.
