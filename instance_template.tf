# ============================================================================
# GCP Managed Instance Group Module - Instance Template
# ============================================================================

resource "google_compute_instance_template" "this" {
  name_prefix  = "${var.mig_config.name}-"
  project      = var.mig_config.project
  machine_type = var.mig_config.instance_template.machine_type
  tags         = var.mig_config.instance_template.tags
  labels       = var.mig_config.labels
  metadata     = var.mig_config.instance_template.metadata

  disk {
    source_image = var.mig_config.instance_template.image
    auto_delete  = true
    boot         = true
    disk_type    = var.mig_config.instance_template.disk_type
    disk_size_gb = var.mig_config.instance_template.disk_size_gb
  }

  network_interface {
    network    = var.mig_config.instance_template.network
    subnetwork = var.mig_config.instance_template.subnetwork
  }

  service_account {
    email  = var.mig_config.instance_template.service_account_email
    scopes = var.mig_config.instance_template.scopes
  }

  # name_prefix + lifecycle ensures zero-downtime template replacement
  lifecycle {
    create_before_destroy = true
  }
}
