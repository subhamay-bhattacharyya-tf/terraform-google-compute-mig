# Terraform Template Specification

Generate these files in the `/` directory:

**instance_template.tf:** _(delegate to `tf-mod-main` skill)_

- `google_compute_instance_template` resource consuming `var.mig_config`
- Follow the GCP provider reference and core authoring patterns from the `tf-mod-main` skill

**health_check.tf:** _(delegate to `tf-mod-main` skill)_

- `google_compute_health_check` resource, conditional on `var.mig_config.enable_auto_healing`
- Follow the GCP provider reference and core authoring patterns from the `tf-mod-main` skill

**main.tf:** _(delegate to `tf-mod-main` skill)_

- `google_compute_region_instance_group_manager` — the regional MIG
- `google_compute_region_autoscaler` — conditional on `var.mig_config.enable_autoscaling`
- Follow the GCP provider reference and core authoring patterns from the `tf-mod-main` skill

**variables.tf:** _(delegate to `tf-mod-vars` skill)_

Use the `tf-mod-vars` skill to author this file. Apply the GCP provider reference and validation patterns. The module accepts a single variable:

| Variable | Type | Required | Notes |
| --- | --- | --- | --- |
| `mig_config` | `object` | Yes | See attribute table below |

`mig_config` top-level attributes:

| Attribute | Type | Required | Default | Validation |
| --- | --- | --- | --- | --- |
| `project` | `string` | Yes | — | Non-empty |
| `region` | `string` | Yes | — | Valid GCP region (e.g. `us-central1`) |
| `name` | `string` | Yes | — | Alphanumeric, dashes, max 40 chars |
| `enable_autoscaling` | `bool` | No | `true` | — |
| `enable_auto_healing` | `bool` | No | `true` | — |
| `min_replicas` | `number` | No | `1` | >= 1 |
| `max_replicas` | `number` | No | `3` | >= `min_replicas` |
| `instance_template` | `object` | Yes | — | See instance template attributes |
| `health_check` | `object` | No | `null` | See health check attributes |
| `autoscaler` | `object` | No | see defaults | See autoscaler attributes |
| `update_policy` | `object` | No | see defaults | See update policy attributes |
| `labels` | `map(string)` | No | `{}` | Key-value pairs for governance |

`mig_config.instance_template` attributes:

| Attribute | Type | Required | Default | Validation |
| --- | --- | --- | --- | --- |
| `machine_type` | `string` | Yes | — | One of: `e2-micro`, `e2-small`, `e2-medium`, `e2-standard-2`, `e2-standard-4`, `n1-standard-1`, `n1-standard-2`, `n2-standard-2`, etc. |
| `disk_size_gb` | `number` | No | `20` | >= 10 |
| `disk_type` | `string` | No | `"pd-balanced"` | One of: `pd-standard`, `pd-balanced`, `pd-ssd` |
| `image` | `string` | Yes | — | Format: `projects/<project>/global/images/<name>` or `<family>/<name>` |
| `network` | `string` | Yes | — | VPC network name or self-link |
| `subnetwork` | `string` | No | `null` | Subnet name or self-link |
| `service_account_email` | `string` | Yes | — | Format: `name@project.iam.gserviceaccount.com` |
| `scopes` | `list(string)` | No | `["cloud-platform"]` | OAuth scopes |
| `tags` | `list(string)` | No | `[]` | Network tags for firewall rules |
| `metadata` | `map(string)` | No | `{}` | Instance metadata key-value pairs |

`mig_config.health_check` attributes:

| Attribute | Type | Required | Default | Notes |
| --- | --- | --- | --- | --- |
| `type` | `string` | No | `"http"` | One of: `http`, `https`, `tcp` |
| `port` | `number` | No | `80` | Health check port |
| `request_path` | `string` | No | `"/"` | HTTP(S) path |
| `check_interval_sec` | `number` | No | `10` | — |
| `timeout_sec` | `number` | No | `5` | < check_interval_sec |
| `healthy_threshold` | `number` | No | `2` | — |
| `unhealthy_threshold` | `number` | No | `3` | — |

`mig_config.autoscaler` attributes:

| Attribute | Type | Required | Default | Validation |
| --- | --- | --- | --- | --- |
| `cpu_target` | `number` | No | `0.65` | 0.0 < value <= 1.0 |
| `cooldown_period` | `number` | No | `60` | >= 15 |

`mig_config.update_policy` attributes:

| Attribute | Type | Required | Default | Notes |
| --- | --- | --- | --- | --- |
| `type` | `string` | No | `"PROACTIVE"` | One of: `PROACTIVE`, `OPPORTUNISTIC` |
| `minimal_action` | `string` | No | `"REPLACE"` | One of: `REPLACE`, `RESTART`, `REFRESH`, `NONE` |
| `max_surge_fixed` | `number` | No | `1` | Zero-downtime: add new instances before removing old |
| `max_unavailable_fixed` | `number` | No | `0` | Zero-downtime: keep at 0 for rolling updates |

**outputs.tf:**

- Outputs for all standard MIG module attributes:
  - `mig_id` — full resource ID of the regional instance group manager
  - `mig_name` — name of the MIG
  - `instance_group` — the instance group URL (for backend service attachment)
  - `region` — region where the MIG is deployed
  - `project` — GCP project
  - `instance_template_id` — self-link of the active instance template
  - `autoscaler_id` — self-link of the autoscaler (null when autoscaling disabled)

**versions.tf:**

```hcl
terraform {
  required_version = ">= 1.3.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.23.0"
    }
  }
}

provider "google" {
  project = var.mig_config.project
  region  = var.mig_config.region
}
```

**examples/:** _(delegate to `tf-mod-examples` skill)_

Use the `tf-mod-examples` skill to scaffold the full example matrix. Each example must be a self-contained, independently validatable Terraform configuration under `examples/compute_mig/<name>/` with its own `main.tf`, `variables.tf`, `terraform.tfvars`, and `README.md`.

**test/:**

- `test/compute_mig_basic_test.go`: Terratest that creates a minimal MIG, asserts outputs (id, name, instance_group, region, project), then destroys.
- `test/helpers_test.go`: Shared test helpers (GCP auth setup, project ID from env, retry logic).

**CONTRIBUTING.md:**

Ensure in the CONTRIBUTING.md, Reporting Issues must always link to the current repository.

**README.md:** _(delegate to `tf-mod-readme` skill)_

Use the `tf-mod-readme` skill to generate this file. The skill will:

- Auto-resolve the repository name from the current git root
- Check and create the gist badge file if missing
- Populate all badge URLs pointing to the current repository
- Produce terraform-docs-compatible inputs/outputs tables
- Follow markdownlint rules (MD060 table column style)
