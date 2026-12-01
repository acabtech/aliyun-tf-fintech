variable "name_prefix" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "public_vswitch_ids" {
  type = list(string)
}

variable "availability_zones" {
  description = "Availability zones matching public_vswitch_ids order."
  type        = list(string)
}
variable "alb_security_group_id" {
  type = string
}
variable "certificate_id" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}
