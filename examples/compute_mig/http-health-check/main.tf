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

    health_check = {
      type         = "http"
      port         = 8080
      request_path = "/healthz"
    }
  }
}
