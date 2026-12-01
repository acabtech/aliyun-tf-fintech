output "alb_id" { value = alicloud_alb_load_balancer.this.id }
output "dns_name" { value = alicloud_alb_load_balancer.this.dns_name }
output "server_group_id" { value = alicloud_alb_server_group.app.id }

output "security_group_attachment_id" {
  value = alicloud_alb_load_balancer_security_group_attachment.this.id
}
