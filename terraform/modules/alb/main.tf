resource "alicloud_alb_load_balancer" "this" {
  load_balancer_name     = "${var.name_prefix}-alb"
  load_balancer_edition  = "Standard"
  address_type           = "Internet"
  vpc_id                 = var.vpc_id
  address_allocated_mode = "Fixed"

  load_balancer_billing_config {
    pay_type = "PayAsYouGo"
  }

  modification_protection_config {
    status = "NonProtection"
  }

  dynamic "zone_mappings" {
    for_each = zipmap(var.availability_zones, var.public_vswitch_ids)
    content {
      zone_id    = zone_mappings.key
      vswitch_id = zone_mappings.value
    }
  }

  # Security group association is a separate attachment resource.
  tags = var.tags
}

resource "alicloud_alb_load_balancer_security_group_attachment" "this" {
  load_balancer_id  = alicloud_alb_load_balancer.this.id
  security_group_id = var.alb_security_group_id
}

resource "alicloud_alb_server_group" "app" {
  server_group_name = "${var.name_prefix}-app-sg"
  vpc_id            = var.vpc_id
  protocol          = "HTTP"
  scheduler         = "Wrr"

  health_check_config {
    health_check_enabled  = true
    health_check_protocol = "HTTP"
    # Readiness gate: /readyz returns 503 until DB/Kafka dependencies are
    # configured (app/internal/handler/health.go), so traffic only reaches
    # warmed-up instances. /healthz is the unconditional liveness endpoint.
    health_check_path     = "/readyz"
    health_check_codes    = ["http_2xx"]
    health_check_interval = 10
    health_check_timeout  = 5
    healthy_threshold     = 3
    unhealthy_threshold   = 3
  }

  sticky_session_config {
    sticky_session_enabled = false
  }

  tags = var.tags
}

# ALB enforces TLS versions/ciphers through a security policy (the ALB
# equivalent of SLB's tls_cipher_policy). Restrict public ingress to TLS 1.2+
# with forward-secret ECDHE cipher suites only.
resource "alicloud_alb_security_policy" "tls12" {
  security_policy_name = "${var.name_prefix}-tls12"
  tls_versions         = ["TLSv1.2", "TLSv1.3"]
  ciphers = [
    "ECDHE-ECDSA-AES128-GCM-SHA256",
    "ECDHE-ECDSA-AES256-GCM-SHA384",
    "ECDHE-RSA-AES128-GCM-SHA256",
    "ECDHE-RSA-AES256-GCM-SHA384",
    "ECDHE-ECDSA-AES128-SHA256",
    "ECDHE-ECDSA-AES256-SHA384",
    "ECDHE-RSA-AES128-SHA256",
    "ECDHE-RSA-AES256-SHA384",
    "TLS_AES_128_GCM_SHA256",
    "TLS_AES_256_GCM_SHA384",
    "TLS_CHACHA20_POLY1305_SHA256",
  ]
  tags = var.tags
}

resource "alicloud_alb_listener" "https" {
  listener_description = "HTTPS listener"
  load_balancer_id     = alicloud_alb_load_balancer.this.id
  listener_protocol    = "HTTPS"
  listener_port        = 443
  security_policy_id   = alicloud_alb_security_policy.tls12.id

  certificates {
    certificate_id = var.certificate_id
  }

  default_actions {
    type = "ForwardGroup"
    forward_group_config {
      server_group_tuples {
        server_group_id = alicloud_alb_server_group.app.id
      }
    }
  }

  # Add HTTP->HTTPS redirect listener and access logs.
}
