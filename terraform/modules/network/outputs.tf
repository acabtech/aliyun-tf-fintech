output "vpc_id" {
  value = alicloud_vpc.this.id
}

output "public_vswitch_ids" {
  value = alicloud_vswitch.public[*].id
}

output "app_vswitch_ids" {
  value = alicloud_vswitch.app[*].id
}

output "data_vswitch_ids" {
  value = alicloud_vswitch.data[*].id
}
