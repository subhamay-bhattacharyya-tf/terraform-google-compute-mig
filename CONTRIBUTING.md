# Contributing

First off, thank you for considering contributing to this project! We're excited to have you on board.

## How Can I Help?

There are many ways you can help:

- Reporting bugs
- Suggesting features
- Writing documentation
- Submitting pull requests (PRs)

## Reporting Issues

If you find a bug or have an issue, please check the [open issues](https://github.com/subhamay-bhattacharyya-tf/terraform-google-compute-mig/issues) before creating a new one. If it's not there, feel free to open a new issue and provide as much information as possible.

## Submitting Changes

1. Fork the repo.
2. Create a branch for your feature (`git checkout -b feat/my-feature`).
3. Make your changes.
4. Run `terraform fmt -recursive`, `terraform validate`, and `pre-commit run --all-files`.
5. Commit your changes following [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`, etc.).
6. Push to your forked repo (`git push origin feat/my-feature`).
7. Open a pull request to `main` with a clear description of changes.

## Coding Standards

- All Terraform must pass `terraform fmt -check -recursive` before committing.
- All new resources must have corresponding outputs in `outputs.tf`.
- All new optional inputs must have validation blocks in `variables.tf`.
- Write or update Terratest tests under `test/` for any functional changes.
- Follow the single `mig_config` object pattern — do not add flat top-level variables.

## Running Tests Locally

```bash
# Format and validate root module
terraform fmt -check -recursive
terraform init -backend=false && terraform validate

# Validate the basic example
cd examples/compute_mig/basic
terraform init -backend=false && terraform validate

# Run integration tests (requires GCP auth and GOOGLE_CLOUD_PROJECT)
cd test
go test -v -timeout 30m -run TestComputeMigBasic ./compute_mig_basic_test.go ./helpers_test.go
```

---

Thanks for contributing! You're awesome.
