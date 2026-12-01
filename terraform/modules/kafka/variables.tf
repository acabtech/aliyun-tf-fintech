variable "name_prefix" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "vswitch_id" {
  type = string
}
variable "security_group_id" {
  type = string
}
variable "instance_type" {
  type = string
}
variable "disk_size" {
  type = number
}
variable "tags" {
  type    = map(string)
  default = {}
}
