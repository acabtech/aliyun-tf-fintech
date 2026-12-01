resource "alicloud_security_group" "alb" {
  security_group_name = "${var.name_prefix}-alb-sg"
  vpc_id              = var.vpc_id
  description         = "ALB ingress security group"
  tags                = var.tags
}

resource "alicloud_security_group" "app" {
  security_group_name = "${var.name_prefix}-app-sg"
  vpc_id              = var.vpc_id
  description         = "ECS application security group"
  tags                = var.tags
}

resource "alicloud_security_group" "data" {
  security_group_name = "${var.name_prefix}-data-sg"
  vpc_id              = var.vpc_id
  description         = "Data services security group"
  tags                = var.tags
}

# Public HTTPS ingress to ALB
resource "alicloud_security_group_rule" "alb_https_ingress" {
  type              = "ingress"
  ip_protocol       = "tcp"
  nic_type          = "intranet"
  policy            = "accept"
  port_range        = "443/443"
  priority          = 1
  security_group_id = alicloud_security_group.alb.id
  cidr_ip           = "0.0.0.0/0"
  description       = "HTTPS from internet"
}

# ALB to app
resource "alicloud_security_group_rule" "app_from_alb" {
  type                     = "ingress"
  ip_protocol              = "tcp"
  nic_type                 = "intranet"
  policy                   = "accept"
  port_range               = "${var.app_port}/${var.app_port}"
  priority                 = 1
  security_group_id        = alicloud_security_group.app.id
  source_security_group_id = alicloud_security_group.alb.id
  description              = "App traffic from ALB"
}

# Optional admin SSH - keep CIDRs tight or empty.
resource "alicloud_security_group_rule" "admin_ssh" {
  count             = length(var.allowed_admin_cidrs)
  type              = "ingress"
  ip_protocol       = "tcp"
  nic_type          = "intranet"
  policy            = "accept"
  port_range        = "22/22"
  priority          = 1
  security_group_id = alicloud_security_group.app.id
  cidr_ip           = var.allowed_admin_cidrs[count.index]
  description       = "Admin SSH"
}

# App to PostgreSQL
resource "alicloud_security_group_rule" "data_pg_from_app" {
  type                     = "ingress"
  ip_protocol              = "tcp"
  nic_type                 = "intranet"
  policy                   = "accept"
  port_range               = "5432/5432"
  priority                 = 1
  security_group_id        = alicloud_security_group.data.id
  source_security_group_id = alicloud_security_group.app.id
  description              = "PostgreSQL from app"
}

# App to Redis
resource "alicloud_security_group_rule" "data_redis_from_app" {
  type                     = "ingress"
  ip_protocol              = "tcp"
  nic_type                 = "intranet"
  policy                   = "accept"
  port_range               = "6379/6379"
  priority                 = 1
  security_group_id        = alicloud_security_group.data.id
  source_security_group_id = alicloud_security_group.app.id
  description              = "Redis from app"
}

# App to Kafka - verify actual ports for your Kafka deployment mode.
resource "alicloud_security_group_rule" "data_kafka_from_app" {
  type                     = "ingress"
  ip_protocol              = "tcp"
  nic_type                 = "intranet"
  policy                   = "accept"
  port_range               = "9092/9093"
  priority                 = 1
  security_group_id        = alicloud_security_group.data.id
  source_security_group_id = alicloud_security_group.app.id
  description              = "Kafka from app"
}
