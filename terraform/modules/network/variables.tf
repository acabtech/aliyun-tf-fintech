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

  validation {
    condition     = length(var.public_cidrs) == length(var.availability_zones)
    error_message = "Provide one public subnet CIDR per availability zone."
  }
}
variable "app_cidrs" {
  type = list(string)

  validation {
    condition     = length(var.app_cidrs) == length(var.availability_zones)
    error_message = "Provide one application subnet CIDR per availability zone."
  }
}
variable "data_cidrs" {
  type = list(string)

  validation {
    condition     = length(var.data_cidrs) == length(var.availability_zones)
    error_message = "Provide one data subnet CIDR per availability zone."
  }
}
variable "tags" {
  type    = map(string)
  default = {}
}
