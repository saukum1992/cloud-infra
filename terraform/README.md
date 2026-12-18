# Adding a New Free-Tier Cloud Provider

`cloud-infra` is designed to support multiple cloud providers while keeping **free-tier-only** as the strict baseline.

To add a new provider (e.g., `gcp`, `aws`, `cloudflare`):

1. Create `providers/<provider>/modules/` with:
   - `billing/` — Free-tier budget & spend alert guardrail
   - `logging/` — Free-tier log group / sink
   - `monitoring/` — Free-tier alerts & health checks
   - `security/` — Free-tier IAM / KMS / secrets management
2. Document the provider's Always Free limits in `providers/<provider>/README.md`.
3. Ensure no paid resources are provisioned by default.
