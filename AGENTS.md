# AGENTS.md — Cloud Infrastructure Agent Guidelines

## Primary Objective: FREE INFRASTRUCTURE ONLY

Your **#1 objective** when working in `cloud-infra` or any connected application repository is to **use 100% free-tier infrastructure** (Always Free / zero-cost tiers).

### Non-Negotiable Rules
1. **Zero Paid Resources:** Never add, enable, or recommend paid cloud resources, paid tiers, or resources that incur charges after a trial expires.
2. **Always Free Guardrails:** Every provider implementation must include a `billing` (budget/cost-guard) module set to a minimal threshold (e.g., \$1/month or ₹1/month) with alerts enabled.
3. **Baseline vs. Workload Separation:**
   - **Logging, Monitoring, Billing, and Security** belong in `cloud-infra/providers/<provider>/modules/` and are provisioned as the cloud baseline.
   - **Compute and Storage** (plus workload-specific networking/backups) belong in the respective application repositories. Application repos must **not** reference `cloud-infra` Terraform modules directly; they consume the permissions and baseline resources provisioned by `cloud-infra`.
4. **Multi-Cloud Ready:** Keep provider-specific Terraform code isolated under `providers/<provider>/`. Right now `oci` is active; future free-tier providers (e.g., `gcp`, `aws`, `cloudflare`) must follow the same `providers/<provider>/modules/{billing,logging,monitoring,security}` convention.
5. **Verify Free-Tier Limits:** Before adding any resource, verify it fits within the provider's Always Free limits (e.g., OCI: 2 AMD `VM.Standard.E2.1.Micro` VMs; Arm `VM.Standard.A1.Flex` up to 1,500 OCPU-hours & 9,000 GB-hours/month (~2 OCPUs / 12 GB RAM continuous across 1–2 VMs); 200 GB block/boot storage; 20 GB Object Storage; 10 GB/month Logging; 1M ONS notifications; standard Vault/KMS).
6. **Centralized Secret Management Pattern:**
   - Every workload secret (API keys, passwords, tokens, `.env` bundles) **must** be defined in `cloud-infra/terraform/oci/main.tf` under `module.security.vault_secrets` (with `ignore_changes = [secret_content]`).
   - Add a companion masked-prompt script in `cloud-infra/scripts/update_<workload>_<secret>.py` reusing `scripts/_oci_vault.py` (`getpass` — zero plaintext in `tfvars`, `tfstate`, repos, or shell history).
   - Application repos must **only** reference the resulting Vault Secret OCID (via `terraform.tfvars`, with an empty placeholder in `terraform.tfvars.example`) and fetch the secret into memory at runtime via Instance Principal. Never add OCI secret definitions or push scripts in app repos.
