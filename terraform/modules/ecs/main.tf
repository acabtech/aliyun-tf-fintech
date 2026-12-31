locals {
  env_exports = join("\n", [for k, v in var.environment : "Environment=\"${k}=${v}\""])
}

resource "alicloud_ram_role" "ecs" {
  role_name                   = replace("${var.name_prefix}-ecs-role", "-", "_")
  assume_role_policy_document = <<-JSON
    {
      "Statement": [
        {
          "Action": "sts:AssumeRole",
          "Effect": "Allow",
          "Principal": {
            "Service": ["ecs.aliyuncs.com"]
          }
        }
      ],
      "Version": "1"
    }
  JSON
  description                 = "ECS instance role for fintech app"
}

# Attach least-privilege policies for OSS/KMS/Logs/Kafka as needed.
resource "alicloud_ram_role_policy_attachment" "logs" {
  role_name   = alicloud_ram_role.ecs.role_name
  policy_name = "AliyunLogReadOnlyAccess"
  policy_type = "System"
}

# Bootstrap reads the fintech-api artifact from OSS via the instance RAM role.
resource "alicloud_ram_policy" "artifact_read" {
  count = var.artifact_bucket == "" ? 0 : 1

  policy_name     = replace("${var.name_prefix}-oss-artifact-read", "-", "_")
  policy_document = <<-JSON
    {
      "Statement": [
        {
          "Action": ["oss:GetObject"],
          "Effect": "Allow",
          "Resource": [
            "acs:oss:*:*:${var.artifact_bucket}",
            "acs:oss:*:*:${var.artifact_bucket}/*"
          ]
        }
      ],
      "Version": "1"
    }
  JSON
  description     = "Read-only access to the fintech-api artifact in OSS."
}

resource "alicloud_ram_role_policy_attachment" "artifact_read" {
  count = var.artifact_bucket == "" ? 0 : 1

  role_name   = alicloud_ram_role.ecs.role_name
  policy_name = alicloud_ram_policy.artifact_read[0].policy_name
  policy_type = "Custom"
}

resource "alicloud_ess_scaling_group" "app" {
  scaling_group_name = "${var.name_prefix}-app-asg"
  min_size           = var.min_size
  max_size           = var.max_size
  desired_capacity   = var.desired_capacity
  vswitch_ids        = var.vswitch_ids
  removal_policies   = ["NewestInstance"]
  default_cooldown   = 300
  multi_az_policy    = "BALANCE"
  # ECS health checks replace instances that fail checks; ALB server group
  # health checks gate traffic on /readyz.
  health_check_type = "ECS"

  # For ALB attachment, use alicloud_ess_alb_server_group_attachment below.
  tags = var.tags
}

resource "alicloud_ess_scaling_configuration" "app" {
  scaling_group_id  = alicloud_ess_scaling_group.app.id
  image_id          = var.image_id
  instance_types    = [var.instance_type]
  security_group_id = var.security_group_id
  force_delete      = true
  active            = true
  enable            = true

  instance_name = "${var.name_prefix}-app"
  role_name     = alicloud_ram_role.ecs.role_name

  system_disk_category   = "cloud_essd"
  system_disk_size       = 40
  system_disk_encrypted  = true
  system_disk_kms_key_id = var.kms_key_id

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    app_port        = var.app_port
    env_exports     = local.env_exports
    artifact_url    = var.artifact_url
    artifact_sha256 = var.artifact_sha256
  }))

  tags = var.tags

  # Instances only launch once the OSS-read policy is attached to the
  # instance role, so bootstrap can fetch the signed artifact.
  depends_on = [alicloud_ram_role_policy_attachment.artifact_read]

  lifecycle {
    create_before_destroy = true
  }
}

resource "alicloud_ess_alb_server_group_attachment" "app" {
  scaling_group_id    = alicloud_ess_scaling_group.app.id
  alb_server_group_id = var.alb_server_group_id
  port                = var.app_port
  weight              = 100
  force_attach        = true
}
