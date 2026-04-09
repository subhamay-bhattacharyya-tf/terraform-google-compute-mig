module "compute_mig" {
  source = "../../../"

  mig_config = {
    project            = var.project
    region             = var.region
    name               = var.name
    enable_autoscaling = false
    min_replicas       = var.replica_count
    max_replicas       = var.replica_count

    instance_template = {
      machine_type          = var.machine_type
      image                 = var.image
      network               = var.network
      service_account_email = var.service_account_email
    }
  }
}
