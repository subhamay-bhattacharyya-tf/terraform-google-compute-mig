# No-Autoscaling MIG Example

Demonstrates a fixed-size Managed Instance Group with autoscaling disabled. The replica count is pinned via `min_replicas = max_replicas`.

## Usage

```bash
terraform init -backend=false
terraform validate
```
