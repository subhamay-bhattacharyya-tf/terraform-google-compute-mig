# ============================================================================
# GCP Managed Instance Group Module - Health Check
# ============================================================================

locals {
  # Use provided health_check config or fall back to sensible defaults when
  # enable_auto_healing is true but health_check block was omitted.
  hc = var.mig_config.health_check != null ? var.mig_config.health_check : {
    type                = "http"
    port                = 80
    request_path        = "/"
    check_interval_sec  = 10
    timeout_sec         = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "google_compute_health_check" "this" {
  count   = var.mig_config.enable_auto_healing ? 1 : 0
  name    = "${var.mig_config.name}-hc"
  project = var.mig_config.project

  check_interval_sec  = local.hc.check_interval_sec
  timeout_sec         = local.hc.timeout_sec
  healthy_threshold   = local.hc.healthy_threshold
  unhealthy_threshold = local.hc.unhealthy_threshold

  dynamic "http_health_check" {
    for_each = local.hc.type == "http" ? [1] : []
    content {
      port         = local.hc.port
      request_path = local.hc.request_path
    }
  }

  dynamic "https_health_check" {
    for_each = local.hc.type == "https" ? [1] : []
    content {
      port         = local.hc.port
      request_path = local.hc.request_path
    }
  }

  dynamic "tcp_health_check" {
    for_each = local.hc.type == "tcp" ? [1] : []
    content {
      port = local.hc.port
    }
  }
}
