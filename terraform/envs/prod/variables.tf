variable "project" {
  description = "Project name used for resource naming."
  type        = string
  default     = "fintech"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "region" {
  description = "Aliyun region."
  type        = string
  default     = "cn-hangzhou"
}

variable "availability_zones" {
  description = "Two availability zones for Multi-AZ deployment."
  type        = list(string)
  default     = ["cn-hangzhou-h", "cn-hangzhou-i"]

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Provide exactly two availability zones for the Multi-AZ reference."
  }
}

variable "vpc_cidr" {
  description = "VPC CIDR block."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_cidrs" {
  description = "Public subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]

  validation {
    condition     = length(var.public_cidrs) == length(var.availability_zones)
    error_message = "Provide one public subnet CIDR per availability zone."
  }
}

variable "app_cidrs" {
  description = "Application subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]

  validation {
    condition     = length(var.app_cidrs) == length(var.availability_zones)
    error_message = "Provide one application subnet CIDR per availability zone."
  }
}

variable "data_cidrs" {
  description = "Data subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.20.0/24", "10.20.21.0/24"]

  validation {
    condition     = length(var.data_cidrs) == length(var.availability_zones)
    error_message = "Provide one data subnet CIDR per availability zone."
  }
}

variable "ecs_instance_type" {
  description = "ECS instance type for Go services."
  type        = string
  default     = "ecs.g7.large"
}

variable "ecs_image_id" {
  description = "ECS image ID for application nodes. Replace with a hardened image."
  type        = string
}

variable "ecs_min_size" {
  description = "Minimum ECS instances in scaling group."
  type        = number
  default     = 2
}

variable "ecs_max_size" {
  description = "Maximum ECS instances in scaling group."
  type        = number
  default     = 6
}

variable "ecs_desired_capacity" {
  description = "Desired ECS instances in scaling group."
  type        = number
  default     = 2
}

variable "db_instance_class" {
  description = "RDS PostgreSQL instance class."
  type        = string
  default     = "pg.n4.2c.2m"
}

variable "db_name" {
  description = "Application database name."
  type        = string
  default     = "fintech"
}

variable "db_username" {
  description = "RDS master username. Provide via tfvars or secret injection."
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "RDS master password. Provide via secure secret injection, not VCS."
  type        = string
  sensitive   = true
}

variable "db_password_wo_version" {
  description = "Increment whenever db_password rotates so the write-only password is re-sent to RDS."
  type        = number
  default     = 1
}

variable "redis_password" {
  description = "Redis auth password. Provide via secure secret injection, not VCS."
  type        = string
  sensitive   = true
}

variable "redis_instance_class" {
  description = "Redis instance class."
  type        = string
  default     = "redis.master.mid.default"
}

variable "kafka_disk_size" {
  description = "Kafka disk size in GB."
  type        = number
  default     = 500
}

variable "certificate_id" {
  description = "ALB HTTPS certificate ID in Certificate Management Service."
  type        = string
}

variable "api_artifact_url" {
  description = "OSS URL of the fintech-api binary downloaded at instance bootstrap."
  type        = string
}

variable "api_artifact_sha256" {
  description = "SHA256 checksum of the fintech-api binary; bootstrap fails if verification fails."
  type        = string
}

variable "allowed_admin_cidrs" {
  description = "CIDRs allowed for administrative access (SSH/bastion). Keep tight."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
