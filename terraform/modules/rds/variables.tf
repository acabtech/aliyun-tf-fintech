variable "name_prefix" {
  type = string
}
variable "vswitch_ids" {
  type = list(string)
}
variable "security_group_id" {
  type = string
}
variable "availability_zones" {
  type = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "HighAvailability RDS requires at least two availability zones."
  }
}
variable "instance_class" {
  type = string
}
variable "db_name" {
  type = string
}
variable "db_username" {
  type      = string
  sensitive = true
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_password_wo_version" {
  description = "Increment whenever db_password rotates so the write-only password is re-sent to RDS."
  type        = number
  default     = 1
}

variable "allowed_ingress_cidrs" {
  description = "CIDRs added to the RDS IP whitelist. Should be app subnet CIDRs, not 0.0.0.0/0."
  type        = list(string)
  default     = []
}
variable "kms_key_id" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}
