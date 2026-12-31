locals {
  name_prefix = "${var.project}-${var.environment}"
  common_tags = merge({
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    Stack       = "fintech-ecs-baseline"
  }, var.tags)
}

module "network" {
  source = "../../modules/network"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  public_cidrs       = var.public_cidrs
  app_cidrs          = var.app_cidrs
  data_cidrs         = var.data_cidrs
  tags               = local.common_tags
}

module "security" {
  source = "../../modules/security"

  name_prefix         = local.name_prefix
  vpc_id              = module.network.vpc_id
  allowed_admin_cidrs = var.allowed_admin_cidrs
  app_port            = 8080
  tags                = local.common_tags
}

module "kms" {
  source = "../../modules/kms"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}

module "oss" {
  source = "../../modules/oss"

  name_prefix = local.name_prefix
  kms_key_id  = module.kms.kms_key_id
  tags        = local.common_tags
}

module "rds" {
  source = "../../modules/rds"

  name_prefix            = local.name_prefix
  vswitch_ids            = module.network.data_vswitch_ids
  security_group_id      = module.security.data_security_group_id
  availability_zones     = var.availability_zones
  instance_class         = var.db_instance_class
  db_name                = var.db_name
  db_username            = var.db_username
  db_password            = var.db_password
  db_password_wo_version = var.db_password_wo_version
  allowed_ingress_cidrs  = var.app_cidrs
  kms_key_id             = module.kms.kms_key_id
  tags                   = local.common_tags
}

module "redis" {
  source = "../../modules/redis"

  name_prefix           = local.name_prefix
  vswitch_id            = module.network.data_vswitch_ids[0]
  security_group_id     = module.security.data_security_group_id
  instance_class        = var.redis_instance_class
  password              = var.redis_password
  primary_zone_id       = var.availability_zones[0]
  secondary_zone_id     = var.availability_zones[1]
  allowed_ingress_cidrs = var.app_cidrs
  kms_key_id            = module.kms.kms_key_id
  tags                  = local.common_tags
}

module "kafka" {
  source = "../../modules/kafka"

  name_prefix       = local.name_prefix
  vswitch_id        = module.network.data_vswitch_ids[0]
  security_group_id = module.security.data_security_group_id
  disk_size         = var.kafka_disk_size
  tags              = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  public_vswitch_ids    = module.network.public_vswitch_ids
  availability_zones    = var.availability_zones
  alb_security_group_id = module.security.alb_security_group_id
  certificate_id        = var.certificate_id
  tags                  = local.common_tags
}

module "ecs" {
  source = "../../modules/ecs"

  name_prefix         = local.name_prefix
  vswitch_ids         = module.network.app_vswitch_ids
  security_group_id   = module.security.app_security_group_id
  kms_key_id          = module.kms.kms_key_id
  alb_server_group_id = module.alb.server_group_id
  image_id            = var.ecs_image_id
  instance_type       = var.ecs_instance_type
  min_size            = var.ecs_min_size
  max_size            = var.ecs_max_size
  desired_capacity    = var.ecs_desired_capacity
  app_port            = 8080
  artifact_url        = var.api_artifact_url
  artifact_sha256     = var.api_artifact_sha256
  artifact_bucket     = module.oss.bucket_name
  environment = {
    APP_ENV       = var.environment
    DB_HOST       = "${module.rds.connection_string}:${module.rds.port}"
    DB_NAME       = var.db_name
    REDIS_ADDR    = "${module.redis.connection_string}:${module.redis.port}"
    KAFKA_BROKERS = module.kafka.bootstrap_servers
    OSS_BUCKET    = module.oss.bucket_name
  }
  tags = local.common_tags
}

module "observability" {
  source = "../../modules/observability"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}
