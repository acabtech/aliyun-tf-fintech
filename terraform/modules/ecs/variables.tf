variable "name_prefix" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "vswitch_ids" {
  type = list(string)
}
variable "security_group_id" {
  type = string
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
variable "tags" {
  type    = map(string)
  default = {}
}
