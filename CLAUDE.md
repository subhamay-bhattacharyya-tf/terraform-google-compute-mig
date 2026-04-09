# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this module does

This is a **Terraform module** that creates and manages a GCP Managed Instance Group (MIG) and all tightly coupled resources required to make it production-ready:

- `google_compute_instance_template` — defines the VM configuration (machine type, disk, network, service account)
- `google_compute_health_check` — drives auto-healing; replaces unhealthy instances automatically
- `google_compute_region_instance_group_manager` — the MIG itself, regional for multi-zone availability
- `google_compute_region_autoscaler` — scales the MIG up/down based on CPU or load balancer utilization

The entire public interface is one input variable (`mig_config`) and the relevant outputs (id, name, instance_group, region, project, instance_template_id, autoscaler_id). This will be used as a GitHub Repository Template. The actual modules will be implemented separately.

> **Out of scope for this module:** Firewall rules (managed in `terraform-google-vpc`) and load balancer backend services (managed in a dedicated load balancer module).

## Common commands

```bash
# Format check (must pass before commit)
terraform fmt -check -recursive

# Validate root module
terraform init -backend=false && terraform validate

# Validate the example
cd examples/compute_mig/basic && terraform init -backend=false && terraform validate

# Run Terratest integration test (requires GCP auth + GOOGLE_CLOUD_PROJECT env var)
cd test && go test -v -timeout 30m -run TestComputeMigBasic ./compute_mig_basic_test.go ./helpers_test.go

# Install local dev tools (Linux/devcontainer only)
bash install-tools.sh
bash install-tools.sh --tools=terraform,tflint,trivy  # install subset
bash install-tools.sh --dry-run                        # preview only

# Run pre-commit hooks
pre-commit run --all-files
```

## Architecture

```text
.                             # Root module — the publishable Terraform module
├── main.tf                   # MIG + autoscaler resources
├── instance_template.tf      # google_compute_instance_template resource
├── health_check.tf           # google_compute_health_check resource
├── variables.tf              # mig_config object variable with all validations
├── outputs.tf                # MIG, instance template, and autoscaler outputs
├── versions.tf               # Terraform >= 1.3.0, google provider >= 7.23.0
├── examples/
│   └── compute_mig/basic/    # Reference usage; CI validates this separately
└── test/
    ├── compute_mig_basic_test.go   # Terratest: creates real MIG, asserts outputs, destroys
    └── helpers_test.go             # Shared test helpers
```

## Key Conventions

- Terraform files use `/` directory with standard layout (main.tf, variables.tf, outputs.tf)
- GitHub Actions uses OIDC — no stored access keys
- All infrastructure changes go through Terraform — never modify GCP resources manually
- Site content changes deploy automatically via GitHub Actions on push to main
- This Terraform module only accepts one input of object type

The module uses a single structured `mig_config` object rather than flat variables. All validation (machine type, image format, replica bounds, CPU target range, network configuration) lives in `variables.tf`.

### Key variable toggles

| Variable path | Purpose | Default |
| --- | --- | --- |
| `mig_config.enable_autoscaling` | Toggle autoscaler on/off | `true` |
| `mig_config.enable_auto_healing` | Toggle auto-healing on/off | `true` |
| `mig_config.update_policy.max_unavailable_fixed` | Zero-downtime rolling updates | `0` |
| `mig_config.autoscaler.cpu_target` | Autoscaler CPU threshold | `0.65` |

### Regional vs Zonal

This module provisions a **regional MIG** (`google_compute_region_instance_group_manager`) by default for multi-zone availability. Zonal MIGs (`google_compute_instance_group_manager`) are not supported — use a separate module if needed.

## CI pipeline (`.github/workflows/ci.yaml`)

Runs on pushes/PRs to `main`, `feature/**`, `bug/**` when `.tf`, `examples/**`, or `test/**` files change:

1. **terraform-validate** — `fmt -check`, `init`, `validate` on the root module
2. **examples-validate** — `init` + `validate` on `examples/compute_mig/basic` (needs step 1)
3. **terratest** — real GCP integration test via Workload Identity Federation (needs step 2); requires `GCP_PROJECT_ID`, `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT` repo vars
4. **generate-changelog** — runs `git-cliff` on non-main branches (needs step 2)
5. **semantic-release** — runs only on `main` after steps 2 and 3; uses Conventional Commits to auto-version

## Commit message convention

Follows **Conventional Commits** — semantic-release uses this to determine the next version:

- `feat:` → minor bump
- `fix:` → patch bump
- `chore:`, `docs:`, `refactor:`, etc. → no release
- Breaking changes via `BREAKING CHANGE:` footer → major bump
