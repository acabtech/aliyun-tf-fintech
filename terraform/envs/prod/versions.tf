terraform {
  required_version = ">= 1.6.0"

  required_providers {
    alicloud = {
      source  = "aliyun/alicloud"
      version = "~> 1.230"
    }
  }

  # Configure remote state before team/production use.
  # backend "oss" {
  #   bucket              = "your-tf-state-bucket"
  #   prefix              = "fintech/prod"
  #   key                 = "terraform.tfstate"
  #   region              = "cn-hangzhou"
  #   tablestore_endpoint = "https://tf-lock.cn-hangzhou.ots.aliyuncs.com"
  #   tablestore_table    = "terraform_state_lock"
  # }
}

provider "alicloud" {
  region = var.region

  default_tags {
    tags = local.common_tags
  }
}
