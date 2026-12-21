resource "alicloud_db_instance" "this" {
  engine                   = "PostgreSQL"
  engine_version           = "16.0" # Validate against data "alicloud_db_instance_engines" for your region.
  instance_type            = var.instance_class
  instance_storage         = 100
  instance_charge_type     = "Postpaid"
  instance_name            = "${var.name_prefix}-pg"
  vswitch_id               = join(",", var.vswitch_ids)
  security_group_ids       = [var.security_group_id]
  zone_id                  = var.availability_zones[0]
  zone_id_slave_a          = var.availability_zones[1]
  category                 = "HighAvailability"
  db_instance_storage_type = "cloud_essd"
  storage_auto_scale       = "Enable"
  storage_threshold        = 30
  storage_upper_bound      = 500
  security_ips             = var.allowed_ingress_cidrs
  ssl_action               = "Open"
  tde_status               = "Enabled"
  encryption_key           = var.kms_key_id
  deletion_protection      = true
  maintain_time            = "02:00Z-03:00Z"
  tags                     = var.tags

  # Verify engine_version, category, and TDE/encryption arguments for your region/provider version.
}

resource "alicloud_db_database" "app" {
  instance_id    = alicloud_db_instance.this.id
  data_base_name = var.db_name
  character_set  = "UTF8"
  description    = "Fintech application database"
}

resource "alicloud_rds_account" "app" {
  db_instance_id              = alicloud_db_instance.this.id
  account_name                = var.db_username
  account_password_wo         = var.db_password
  account_password_wo_version = var.db_password_wo_version
  account_type                = "Normal" # DBOwner grant below scopes the account to the app database.
}

resource "alicloud_db_account_privilege" "app" {
  instance_id  = alicloud_db_instance.this.id
  account_name = alicloud_rds_account.app.account_name
  privilege    = "DBOwner"
  db_names     = [alicloud_db_database.app.data_base_name]
}

resource "alicloud_db_backup_policy" "this" {
  instance_id                 = alicloud_db_instance.this.id
  backup_retention_period     = 30
  preferred_backup_time       = "03:00Z-04:00Z"
  preferred_backup_period     = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
  enable_backup_log           = true
  log_backup_retention_period = 30
}
