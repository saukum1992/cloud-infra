# Contributing to `cloud-infra`

Thank you for contributing! This repository manages **100% Always Free / zero-cost** cloud baseline infrastructure (`logging`, `monitoring`, `billing`, `quotas`, and `security`). Read [AGENTS.md](AGENTS.md) before making any change.

## Branching & Pull Request Workflow

1. **Never push directly to `develop` (or `main`).** Create a short-lived branch from `develop`:
   - `feat/<short-description>` — new Always Free module, guardrail, or script
   - `fix/<short-description>` — bug fix or IAM/policy correction
   - `chore/<short-description>` — docs, formatting, CI, or dependency updates
2. Keep pull requests focused and small.
3. Fill out the PR checklist completely.
4. Wait for CI checks (**Terraform Format & Validate** and **Repository & Secret Hygiene**) to pass.
5. Obtain owner review from `@saukum1992` (enforced via `.github/CODEOWNERS`) and resolve all review comments before merging.
6. Use **Squash and merge** (or rebase) to keep history clean, and delete merged branches.

## Non-Negotiable Rules

- **Zero Paid Resources:** Never add paid tiers, trial-only resources, or non-Always-Free shapes.
- **Baseline vs. Workload Separation:** Only `logging`, `monitoring`, `billing`, `quotas`, and `security` belong here. Application compute and storage live in their respective workload repositories.
- **Centralized Secrets Only:**
  - Define every secret placeholder under `module.security.vault_secrets` in `terraform/oci/main.tf` (keeping `ignore_changes = [secret_content]`).
  - Add a masked-prompt companion script in `scripts/update_<workload>_<secret>.py` reusing `scripts/_oci_vault.py`.
  - Never commit plaintext secrets, `.env` files, `*.tfvars`, `backend.hcl`, or `*.tfstate`.
- **Keep Guardrails Strong:** Do not disable or raise billing alerts or quota limits without explicit owner approval.

## Local Checks Before Opening a PR

```bash
# Terraform formatting and validation
terraform -chdir=terraform/oci fmt -recursive
terraform -chdir=terraform/oci fmt -check -recursive
terraform -chdir=terraform/oci init -backend=false
terraform -chdir=terraform/oci validate

# Python helper script syntax check
python -m py_compile scripts/*.py
```

### Optional Pre-commit Hooks

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```
