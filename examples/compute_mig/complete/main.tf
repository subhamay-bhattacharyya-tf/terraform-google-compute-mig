module "compute_mig" {
  source = "../../../"

  mig_config = {
    project             = var.project
    region              = var.region
    name                = var.name
    enable_autoscaling  = true
    enable_auto_healing = true
    min_replicas        = 2
    max_replicas        = 20

    instance_template = {
      machine_type          = var.machine_type
      image                 = var.image
      network               = var.network
      service_account_email = var.service_account_email
      disk_type             = "pd-ssd"
      disk_size_gb          = 50
      tags                  = ["allow-health-check", "allow-internal"]
      metadata = {
        serial-port-enable = "false"
      }
    }

    health_check = {
      type                = "https"
      port                = 443
      request_path        = "/healthz"
      check_interval_sec  = 10
      timeout_sec         = 5
      healthy_threshold   = 2
      unhealthy_threshold = 3
    }

    autoscaler = {
      cpu_target      = 0.65
      cooldown_period = 60
    }

    update_policy = {
      type                  = "PROACTIVE"
      minimal_action        = "REPLACE"
      max_surge_fixed       = 1
      max_unavailable_fixed = 0
    }

    labels = {
      env         = "prod"
      team        = "platform"
      cost-centre = "cc-1234"
      managed-by  = "terraform"
    }
  }
}
