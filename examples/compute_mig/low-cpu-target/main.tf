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
    }

    min_replicas = 2
    max_replicas = 20

    autoscaler = {
      cpu_target      = 0.5
      cooldown_period = 60
    }
  }
}
