# ============================================================================
# GCP Managed Instance Group Module - Main
# Manages the regional MIG and conditional autoscaler.
# ============================================================================

resource "google_compute_region_instance_group_manager" "this" {
  name               = var.mig_config.name
  project            = var.mig_config.project
  region             = var.mig_config.region
  base_instance_name = var.mig_config.name

  version {
    instance_template = google_compute_instance_template.this.id
  }

  # Auto-healing — conditional on enable_auto_healing
  dynamic "auto_healing_policies" {
    for_each = var.mig_config.enable_auto_healing ? [1] : []
    content {
      health_check      = google_compute_health_check.this[0].id
      initial_delay_sec = 300
    }
  }

  update_policy {
    type                  = var.mig_config.update_policy.type
    minimal_action        = var.mig_config.update_policy.minimal_action
    max_surge_fixed       = var.mig_config.update_policy.max_surge_fixed
    max_unavailable_fixed = var.mig_config.update_policy.max_unavailable_fixed
  }
}

# Autoscaler — conditional on enable_autoscaling
resource "google_compute_region_autoscaler" "this" {
  count   = var.mig_config.enable_autoscaling ? 1 : 0
  name    = "${var.mig_config.name}-as"
  project = var.mig_config.project
  region  = var.mig_config.region
  target  = google_compute_region_instance_group_manager.this.id

  autoscaling_policy {
    min_replicas    = var.mig_config.min_replicas
    max_replicas    = var.mig_config.max_replicas
    cooldown_period = var.mig_config.autoscaler.cooldown_period

    cpu_utilization {
      target = var.mig_config.autoscaler.cpu_target
    }
  }
}
