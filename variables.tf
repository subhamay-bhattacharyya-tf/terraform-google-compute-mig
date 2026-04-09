# ============================================================================
# GCP Managed Instance Group Module - Variables
# ============================================================================

variable "mig_config" {
  description = "Full configuration object for the GCP regional Managed Instance Group and all tightly coupled resources."
  type = object({
    project             = string
    region              = string
    name                = string
    enable_autoscaling  = optional(bool, true)
    enable_auto_healing = optional(bool, true)
    min_replicas        = optional(number, 1)
    max_replicas        = optional(number, 3)
    labels              = optional(map(string), {})

    instance_template = object({
      machine_type          = string
      image                 = string
      network               = string
      subnetwork            = optional(string, null)
      service_account_email = string
      disk_size_gb          = optional(number, 20)
      disk_type             = optional(string, "pd-balanced")
      scopes                = optional(list(string), ["cloud-platform"])
      tags                  = optional(list(string), [])
      metadata              = optional(map(string), {})
    })

    health_check = optional(object({
      type                = optional(string, "http")
      port                = optional(number, 80)
      request_path        = optional(string, "/")
      check_interval_sec  = optional(number, 10)
      timeout_sec         = optional(number, 5)
      healthy_threshold   = optional(number, 2)
      unhealthy_threshold = optional(number, 3)
    }), null)

    autoscaler = optional(object({
      cpu_target      = optional(number, 0.65)
      cooldown_period = optional(number, 60)
    }), { cpu_target = 0.65, cooldown_period = 60 })

    update_policy = optional(object({
      type                  = optional(string, "PROACTIVE")
      minimal_action        = optional(string, "REPLACE")
      max_surge_fixed       = optional(number, 1)
      max_unavailable_fixed = optional(number, 0)
    }), { type = "PROACTIVE", minimal_action = "REPLACE", max_surge_fixed = 1, max_unavailable_fixed = 0 })
  })

  validation {
    condition     = length(var.mig_config.project) > 0
    error_message = "mig_config.project must not be empty."
  }

  validation {
    condition = contains([
      "us-central1", "us-east1", "us-east4", "us-east5", "us-south1",
      "us-west1", "us-west2", "us-west3", "us-west4",
      "northamerica-northeast1", "northamerica-northeast2",
      "southamerica-east1", "southamerica-west1",
      "europe-central2", "europe-north1", "europe-southwest1",
      "europe-west1", "europe-west2", "europe-west3", "europe-west4",
      "europe-west6", "europe-west8", "europe-west9", "europe-west10", "europe-west12",
      "asia-east1", "asia-east2", "asia-northeast1", "asia-northeast2", "asia-northeast3",
      "asia-south1", "asia-south2", "asia-southeast1", "asia-southeast2",
      "australia-southeast1", "australia-southeast2",
      "me-central1", "me-central2", "me-west1",
      "africa-south1"
    ], var.mig_config.region)
    error_message = "mig_config.region must be a valid GCP region (e.g. us-central1)."
  }

  validation {
    condition     = length(var.mig_config.name) > 0 && length(var.mig_config.name) <= 40 && can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.mig_config.name))
    error_message = "mig_config.name must be non-empty, at most 40 characters, and contain only lowercase alphanumeric characters and dashes."
  }

  validation {
    condition = contains([
      "e2-micro", "e2-small", "e2-medium",
      "e2-standard-2", "e2-standard-4", "e2-standard-8",
      "e2-standard-16", "e2-standard-32",
      "e2-highmem-2", "e2-highmem-4", "e2-highmem-8", "e2-highmem-16",
      "e2-highcpu-2", "e2-highcpu-4", "e2-highcpu-8", "e2-highcpu-16", "e2-highcpu-32",
      "n1-standard-1", "n1-standard-2", "n1-standard-4", "n1-standard-8",
      "n1-standard-16", "n1-standard-32", "n1-standard-64", "n1-standard-96",
      "n2-standard-2", "n2-standard-4", "n2-standard-8", "n2-standard-16",
      "n2-standard-32", "n2-standard-48", "n2-standard-64", "n2-standard-80",
      "n2-highmem-2", "n2-highmem-4", "n2-highmem-8", "n2-highmem-16",
      "n2-highcpu-2", "n2-highcpu-4", "n2-highcpu-8", "n2-highcpu-16",
      "c2-standard-4", "c2-standard-8", "c2-standard-16", "c2-standard-30", "c2-standard-60"
    ], var.mig_config.instance_template.machine_type)
    error_message = "instance_template.machine_type must be a valid GCP machine type (e.g. e2-micro, e2-standard-2, n2-standard-4)."
  }

  validation {
    condition     = var.mig_config.instance_template.disk_size_gb >= 10
    error_message = "instance_template.disk_size_gb must be >= 10."
  }

  validation {
    condition     = contains(["pd-standard", "pd-balanced", "pd-ssd"], var.mig_config.instance_template.disk_type)
    error_message = "instance_template.disk_type must be one of: pd-standard, pd-balanced, pd-ssd."
  }

  validation {
    condition     = length(var.mig_config.instance_template.network) > 0
    error_message = "instance_template.network must not be empty."
  }

  validation {
    condition     = can(regex("^[^@]+@[^@]+\\.iam\\.gserviceaccount\\.com$", var.mig_config.instance_template.service_account_email))
    error_message = "instance_template.service_account_email must be in the format name@project.iam.gserviceaccount.com."
  }

  validation {
    condition     = var.mig_config.min_replicas >= 1
    error_message = "mig_config.min_replicas must be >= 1."
  }

  validation {
    condition     = var.mig_config.max_replicas >= var.mig_config.min_replicas
    error_message = "mig_config.max_replicas must be >= min_replicas."
  }

  validation {
    condition     = var.mig_config.autoscaler.cpu_target > 0 && var.mig_config.autoscaler.cpu_target <= 1.0
    error_message = "autoscaler.cpu_target must be between 0 (exclusive) and 1.0 (inclusive)."
  }

  validation {
    condition     = var.mig_config.autoscaler.cooldown_period >= 15
    error_message = "autoscaler.cooldown_period must be >= 15 seconds."
  }

  validation {
    condition     = contains(["PROACTIVE", "OPPORTUNISTIC"], var.mig_config.update_policy.type)
    error_message = "update_policy.type must be one of: PROACTIVE, OPPORTUNISTIC."
  }

  validation {
    condition     = contains(["REPLACE", "RESTART", "REFRESH", "NONE"], var.mig_config.update_policy.minimal_action)
    error_message = "update_policy.minimal_action must be one of: REPLACE, RESTART, REFRESH, NONE."
  }
}
