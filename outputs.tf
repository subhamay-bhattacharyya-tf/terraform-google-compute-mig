# ============================================================================
# GCP Managed Instance Group Module - Outputs
# ============================================================================

output "mig_id" {
  description = "Full resource ID of the regional instance group manager."
  value       = google_compute_region_instance_group_manager.this.id
}

output "mig_name" {
  description = "Name of the Managed Instance Group."
  value       = google_compute_region_instance_group_manager.this.name
}

output "instance_group" {
  description = "The instance group URL, used to attach to a load balancer backend service."
  value       = google_compute_region_instance_group_manager.this.instance_group
}

output "region" {
  description = "GCP region where the MIG is deployed."
  value       = google_compute_region_instance_group_manager.this.region
}

output "project" {
  description = "GCP project ID where the MIG is deployed."
  value       = google_compute_region_instance_group_manager.this.project
}

output "instance_template_id" {
  description = "Self-link of the active instance template."
  value       = google_compute_instance_template.this.id
}

output "autoscaler_id" {
  description = "Self-link of the regional autoscaler. Null when autoscaling is disabled."
  value       = var.mig_config.enable_autoscaling ? google_compute_region_autoscaler.this[0].id : null
}
