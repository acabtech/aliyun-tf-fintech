variable "name_prefix" {
  type = string
}
variable "vpc_cidr" {
  type = string
}
variable "availability_zones" {
  type = list(string)
}
variable "public_cidrs" {
  type = list(string)
}
variable "app_cidrs" {
  type = list(string)
}
variable "data_cidrs" {
  type = list(string)
}
variable "tags" {
  type    = map(string)
  default = {}
}
