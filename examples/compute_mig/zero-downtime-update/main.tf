module "compute_mig" {
  source = "../../../"

  mig_config = {
    project = var.project
    region  = var.region
    name    = var.name

    instance_template = {
      machine_type          = var.machine_type
      image                 = var.image
      network               = var.network
      service_account_email = var.service_account_email
      tags                  = ["allow-health-check"]
    }

    min_replicas = 2
    max_replicas = 10

    health_check = {
      type         = "http"
      port         = 8080
      request_path = "/healthz"
    }

    update_policy = {
      type                  = "PROACTIVE"
      minimal_action        = "REPLACE"
      max_surge_fixed       = 1
      max_unavailable_fixed = 0
    }
  }
}
