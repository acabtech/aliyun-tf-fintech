variable "name_prefix" {
  type = string
}

variable "vswitch_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "instance_class" {
  type = string
}

variable "kms_key_id" {
  type = string
}

variable "primary_zone_id" {
  description = "Primary zone for the Redis instance."
  type        = string
}

variable "secondary_zone_id" {
  description = "Secondary zone for the Redis HA replica."
  type        = string
}

variable "allowed_ingress_cidrs" {
  description = "CIDRs for the Redis whitelist. Should be app subnet CIDRs, not 0.0.0.0/0."
  type        = list(string)
  default     = []
}

variable "password" {
  description = "Redis auth password. Provide via secure secret injection, not VCS."
  type        = string
  sensitive   = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
