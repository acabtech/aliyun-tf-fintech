variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "allowed_admin_cidrs" {
  type    = list(string)
  default = []
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "tags" {
  type    = map(string)
  default = {}
}
