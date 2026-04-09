---
name: tf-mod-readme
description: >
  Generates and standardizes README.md files for Terraform modules following
  a consistent structure: title, overview, usage block, requirements,
  inputs/outputs tables, resources, examples, notes/caveats, contributing,
  and license. Use this skill whenever a user asks to create, write, scaffold,
  update, or improve a README for a Terraform module — even if they phrase it
  as "document my module", "add docs to this tf module", "standardize our
  module READMEs", or "what should a Terraform README look like". Also trigger
  when the user shares a .tf file or module directory and asks for
  documentation. Produces terraform-docs-compatible tables and applies
  required/optional/conditional tagging to each section.
disable-model-invocation: true
---

> **Auto-resolve:** Before generating any output, derive `<repository-name>` by running `basename $(git rev-parse --show-toplevel)` in the current working directory. Use the result everywhere `<repository-name>` appears below. Do not prompt the user for it.

> **Gist badge setup:** Before writing the README, check whether the file `<repository-name>.json` exists in gist `476e6e7583432e960e6de16d5223e6a3` by running:
> ```bash
> gh gist view 476e6e7583432e960e6de16d5223e6a3 --files
> ```
> If `<repository-name>.json` is **not listed**, create it by writing a temporary file and adding it to the gist:
> ```bash
> printf '{\n  "schemaVersion": 1,\n  "label": "status",\n  "message": "in progress",\n  "color": "yellow",\n  "style": "flat"\n}' > /tmp/<repository-name>.json
> gh gist edit 476e6e7583432e960e6de16d5223e6a3 --add /tmp/<repository-name>.json
> ```
> Only then proceed to generate the README. The badge URL remains `https://img.shields.io/endpoint?url=https://gist.githubusercontent.com/bsubhamay/476e6e7583432e960e6de16d5223e6a3/raw/<repository-name>.json?` regardless.

# terraform-<provider>-<module-name>


![Release](https://github.com/subhamay-bhattacharyya-tf/<repository-name>/actions/workflows/ci.yaml/badge.svg)&nbsp;![GCP](https://img.shields.io/badge/GCP-4285F4?logo=googlecloud&logoColor=white)&nbsp;![Commit Activity](https://img.shields.io/github/commit-activity/t/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Last Commit](https://img.shields.io/github/last-commit/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Release Date](https://img.shields.io/github/release-date/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Repo Size](https://img.shields.io/github/repo-size/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![File Count](https://img.shields.io/github/directory-file-count/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Issues](https://img.shields.io/github/issues/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Top Language](https://img.shields.io/github/languages/top/subhamay-bhattacharyya-tf/<repository-name>)&nbsp;![Built with Claude Code](https://img.shields.io/badge/Built%20with-Claude%20Code-623CE4?logo=anthropic&logoColor=white)&nbsp;![Custom Endpoint](https://img.shields.io/endpoint?url=https://gist.githubusercontent.com/bsubhamay/476e6e7583432e960e6de16d5223e6a3/raw/<repository-name>.json?)&nbsp;![Terraform Version](https://img.shields.io/badge/terraform-%3E%3D1.3-blue)&nbsp;![Provider Version](https://img.shields.io/badge/google-%3E%3D7.23-blue)

One-line summary of what this module provisions.

---

## Overview

2–4 sentences describing the purpose of the module, the primary resources it
creates, and the problem it solves. Avoid repeating the title. Focus on the
"why" and what GCP resources are managed.

**Example:**
This module creates a production-ready GCP regional Managed Instance Group
including an instance template, health check, and autoscaler. It provisions
all tightly coupled compute resources required for auto-healing and
zero-downtime rolling updates across multiple zones.

---

## Usage

```hcl
module "compute_mig" {
  source  = "subhamay-bhattacharyya-tf/<repository-name>/google"
  version = "~> 1.0"

  mig_config = {
    project = "my-gcp-project"
    region  = "us-central1"
    name    = "app-mig"

    instance_template = {
      machine_type          = "e2-standard-2"
      image                 = "projects/debian-cloud/global/images/family/debian-12"
      network               = "default"
      service_account_email = "app-sa@my-gcp-project.iam.gserviceaccount.com"
      tags                  = ["allow-health-check"]
    }

    min_replicas = 2
    max_replicas = 10

    health_check = {
      type         = "http"
      port         = 8080
      request_path = "/healthz"
    }

    labels = { env = "prod", team = "platform" }
  }
}
```

---

## Requirements

| Name      | Version   |
|-----------|-----------|
| terraform | >= 1.3.0  |
| google    | >= 7.23.0 |

**Additional prerequisites:**
- GCP credentials with the following roles: `roles/compute.instanceAdmin.v1`, `roles/iam.serviceAccountUser`
- An existing VPC network and subnet (firewall rules managed separately in `terraform-google-vpc`)
- A service account for the MIG instances

---

## Inputs

<!-- AUTO-GENERATED by terraform-docs — do not edit manually -->

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| mig\_config | Full configuration object for the MIG and all tightly coupled resources | `object({...})` | n/a | **yes** |
| mig\_config.project | GCP project ID | `string` | n/a | **yes** |
| mig\_config.region | GCP region for the regional MIG | `string` | n/a | **yes** |
| mig\_config.name | Base name for all created resources | `string` | n/a | **yes** |
| mig\_config.enable\_autoscaling | Whether to create a regional autoscaler | `bool` | `true` | no |
| mig\_config.enable\_auto\_healing | Whether to create a health check and enable auto-healing | `bool` | `true` | no |
| mig\_config.min\_replicas | Minimum number of instances | `number` | `1` | no |
| mig\_config.max\_replicas | Maximum number of instances | `number` | `3` | no |
| mig\_config.instance\_template | VM configuration (machine type, disk, network, service account) | `object({...})` | n/a | **yes** |
| mig\_config.health\_check | Health check configuration for auto-healing | `object({...})` | `null` | no |
| mig\_config.autoscaler | Autoscaler policy (CPU target, cooldown) | `object({...})` | see defaults | no |
| mig\_config.update\_policy | Rolling update policy | `object({...})` | see defaults | no |
| mig\_config.labels | Labels applied to all created resources | `map(string)` | `{}` | no |

---

## Outputs

<!-- AUTO-GENERATED by terraform-docs — do not edit manually -->

| Name | Description |
|------|-------------|
| mig\_id | Full resource ID of the regional instance group manager |
| mig\_name | Name of the Managed Instance Group |
| instance\_group | The instance group URL (for backend service attachment) |
| region | GCP region where the MIG is deployed |
| project | GCP project ID |
| instance\_template\_id | Self-link of the active instance template |
| autoscaler\_id | Self-link of the autoscaler (null when autoscaling disabled) |

---

## Resources

| Name | Type |
|------|------|
| [google_compute_instance_template.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance_template) | resource |
| [google_compute_health_check.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_health_check) | resource |
| [google_compute_region_instance_group_manager.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_instance_group_manager) | resource |
| [google_compute_region_autoscaler.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_region_autoscaler) | resource |

---

## Examples

> Each example is a standalone, runnable Terraform configuration stored in
> `examples/compute_mig/<name>/` with its own `README.md` and terraform validation.

---

## Notes & Caveats

> **Destructive operation:** Destroying this module will delete the MIG,
> all managed instances, the instance template, health check, and autoscaler.
> Ensure no load balancer backend services reference this MIG before running
> `terraform destroy`.

- This module provisions a **regional MIG** only. Zonal MIGs are not supported
  — use a separate module if needed.
- Firewall rules are **out of scope** — manage them in `terraform-google-vpc`.
- Load balancer backend service attachment is **out of scope** — manage it in
  a dedicated load balancer module, referencing the `instance_group` output.
- Setting `update_policy.max_unavailable_fixed = 0` with `max_surge_fixed >= 1`
  ensures zero-downtime rolling updates.

---

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for full guidelines.

```bash
# Quick start
git clone git@github.com:subhamay-bhattacharyya-tf/<repository-name>.git
cd <repository-name>
terraform fmt -recursive
terraform validate
```

1. Fork the repository and create a feature branch (`git checkout -b feat/my-feature`)
2. Run `terraform fmt`, `terraform validate`, and `terraform-docs .`
3. Add or update tests under `test/` (Terratest)
4. Open a pull request against `main` with a clear description of changes

---

## CI / Workload Identity Federation Setup

The Terratest job authenticates to GCP via [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation) (service account impersonation). If the job fails with `Permission 'iam.serviceAccounts.getAccessToken' denied`, grant the WIF pool principal the required IAM binding:

```bash
gcloud iam service-accounts add-iam-policy-binding \
    "<service-account-email>" \
    --project="<gcp-project-id>" \
    --role="roles/iam.workloadIdentityUser" \
    --member="principalSet://iam.googleapis.com/projects/<project-number>/locations/global/workloadIdentityPools/<pool-name>/attribute.repository/<github-org>/<repository-name>"
```

The three repository variables required by the CI workflow are:

| Variable | Description |
| --- | --- |
| `GCP_PROJECT_ID` | GCP project ID passed as `GOOGLE_CLOUD_PROJECT` to Terratest |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | Full WIF provider resource name |
| `GCP_SERVICE_ACCOUNT` | Service account email to impersonate |

---

## License

MIT © 2026 Your Organization — see [LICENSE](../../../LICENSE) for full terms.
