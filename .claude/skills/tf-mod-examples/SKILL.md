---
name: tf-mod-examples
description: >
  Generates Terraform module example configurations covering all meaningful
  combinations of input variables. Use this skill when the user asks to
  generate examples, scaffold example directories, create tfvars combinations,
  or produce a complete examples/ folder for a Terraform module. Trigger when
  the user says "generate all examples", "scaffold examples", "create example
  combinations", or "fill in the examples directory". Also trigger when the
  user shares a variables.tf and asks for example usage across all options.
---

# Terraform Module Examples — Generator Skill

This skill generates a complete `examples/` directory tree for the GCP MIG
Terraform module by reading `variables.tf` and producing one standalone
example per meaningful feature combination.

---

## How to Use This Skill

1. Read `variables.tf` (and `versions.tf` if present) from the current module root.
2. Identify every optional field and enumerate its allowed values from `validation` blocks or type annotations.
3. Derive the example matrix using the rules below.
4. Write each example as a self-contained directory under `examples/compute_mig/` with its own `main.tf`, `variables.tf`, `terraform.tfvars`, and `README.md`.

---

## Step 1 — Enumerate Axes

For each optional field in `mig_config`, record:

| Axis | Values |
|---|---|
| `enable_autoscaling` | `true`, `false` |
| `enable_auto_healing` | `true`, `false` |
| `min_replicas` / `max_replicas` | small (1/3), medium (2/10), large (3/20) |
| `instance_template.machine_type` | `e2-micro`, `e2-standard-2`, `n2-standard-2` |
| `instance_template.disk_type` | `pd-standard`, `pd-balanced`, `pd-ssd` |
| `health_check.type` | `http`, `https`, `tcp` |
| `autoscaler.cpu_target` | `0.5`, `0.65`, `0.8` |
| `update_policy.max_unavailable_fixed` | `0` (zero-downtime), `1` (faster rollout) |
| `labels` | absent, present |

---

## Step 2 — Example Matrix

Do **not** generate the full cartesian product. Instead produce these named
examples, each exercising a distinct capability or realistic deployment pattern:

| Directory | Purpose | Key axes exercised |
|---|---|---|
| `basic/` | Minimal required fields only — autoscaling + auto-healing on | defaults everywhere |
| `no-autoscaling/` | Fixed-size MIG | `enable_autoscaling=false`, explicit replica count |
| `no-auto-healing/` | No health check or auto-healing | `enable_auto_healing=false` |
| `http-health-check/` | HTTP health check on custom port/path | `health_check.type=http`, port=8080 |
| `https-health-check/` | HTTPS health check | `health_check.type=https` |
| `tcp-health-check/` | TCP health check for non-HTTP workloads | `health_check.type=tcp` |
| `high-cpu-target/` | Autoscaler at 80% CPU | `autoscaler.cpu_target=0.8` |
| `low-cpu-target/` | Aggressive scale-out at 50% CPU | `autoscaler.cpu_target=0.5` |
| `zero-downtime-update/` | Rolling update with no disruption | `max_unavailable_fixed=0`, `max_surge_fixed=1` |
| `preemptible-vms/` | Cost-optimised with spot instances | `instance_template.metadata={scheduling=preemptible}` |
| `ssd-disk/` | High-performance SSD boot disk | `instance_template.disk_type=pd-ssd`, larger `disk_size_gb` |
| `with-labels/` | Full governance labelling | `labels` map with env/team/cost-centre |
| `complete/` | All features exercised | autoscaling, auto-healing, https HC, SSD, labels, zero-downtime update |

---

## Step 3 — File Structure per Example

Each example directory must contain exactly these four files:

```
examples/compute_mig/<name>/
├── main.tf            # module call block only — no provider block
├── variables.tf       # re-declare only the variables consumed in main.tf
├── terraform.tfvars   # concrete values for every variable in variables.tf
└── README.md          # one-paragraph description + usage snippet
```

### `main.tf` template

```hcl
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
      # ... only include fields relevant to this example
    }

    # ... only include optional blocks relevant to this example
  }
}
```

### `variables.tf` template

```hcl
variable "project"               { type = string }
variable "region"                { type = string  default = "us-central1" }
variable "name"                  { type = string }
variable "machine_type"          { type = string  default = "e2-standard-2" }
variable "image"                 { type = string  default = "projects/debian-cloud/global/images/family/debian-12" }
variable "network"               { type = string  default = "default" }
variable "service_account_email" { type = string }
```

### `terraform.tfvars` template

```hcl
project               = "my-gcp-project"
region                = "us-central1"
name                  = "<example-slug>-mig"
machine_type          = "e2-standard-2"
network               = "default"
service_account_email = "app-sa@my-gcp-project.iam.gserviceaccount.com"
```

### `README.md` template

```markdown
# <Example Title>

One sentence describing what this example demonstrates.

## Usage

\`\`\`bash
terraform init -backend=false
terraform validate
\`\`\`
```

---

## Step 4 — Validation Rules

After writing all files:

1. Run `terraform fmt -recursive examples/` to format all generated files.
2. Run `terraform init -backend=false && terraform validate` inside each example directory and report any errors.
3. Fix any errors before returning.

---

## Step 5 — Output Summary

After all files are written and validated, print a table:

| Example | Files written | Validated |
|---|---|---|
| `basic/` | 4 | ✓ |
| ... | ... | ... |
