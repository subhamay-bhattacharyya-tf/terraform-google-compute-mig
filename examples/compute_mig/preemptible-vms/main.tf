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
      metadata = {
        "scheduling" = "preemptible"
      }
    }

    min_replicas = 1
    max_replicas = 10
  }
}
