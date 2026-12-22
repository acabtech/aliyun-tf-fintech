variable "name_prefix" {
  type = string
}
variable "vswitch_ids" {
  type = list(string)
}
variable "security_group_id" {
  type = string
}
variable "kms_key_id" {
  description = "KMS CMK used to encrypt the ECS system disk."
  type        = string
}
variable "alb_server_group_id" {
  type = string
}
variable "image_id" {
  type = string
}
variable "instance_type" {
  type = string
}
variable "min_size" {
  type = number
}
variable "max_size" {
  type = number
}
variable "desired_capacity" {
  type = number
}
variable "app_port" {
  type = number
}
variable "environment" {
  type    = map(string)
  default = {}
}
variable "artifact_url" {
  description = "OSS URL of the fintech-api binary fetched during instance bootstrap."
  type        = string
}
variable "artifact_sha256" {
  description = "SHA256 checksum of the fintech-api binary; bootstrap fails if verification fails."
  type        = string
}
variable "artifact_bucket" {
  description = "OSS bucket holding the fintech-api artifact; grants the instance role read access. Empty disables the grant."
  type        = string
  default     = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
