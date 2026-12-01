output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "alb_dns_name" {
  description = "Public ALB DNS name."
  value       = module.alb.dns_name
}

output "rds_connection_string" {
  description = "RDS connection string."
  value       = module.rds.connection_string
  sensitive   = true
}

output "redis_connection_string" {
  description = "Redis connection string."
  value       = module.redis.connection_string
  sensitive   = true
}

output "kafka_bootstrap_servers" {
  description = "Kafka bootstrap servers."
  value       = module.kafka.bootstrap_servers
}

output "oss_bucket_name" {
  description = "OSS bucket for application artifacts/documents."
  value       = module.oss.bucket_name
}
