# Zero-Downtime Update MIG Example

Demonstrates a Managed Instance Group configured for zero-downtime rolling updates: `max_unavailable_fixed = 0` and `max_surge_fixed = 1` ensures new instances are added before old ones are removed.

## Usage

```bash
terraform init -backend=false
terraform validate
```
