# No-Auto-Healing MIG Example

Demonstrates a Managed Instance Group with auto-healing disabled. No health check is created and unhealthy instances are not automatically replaced.

## Usage

```bash
terraform init -backend=false
terraform validate
```
