## Summary

<!-- Briefly describe what changed and why. -->

## Type of Change

- [ ] New Always Free module / resource
- [ ] Security, IAM, or Vault change
- [ ] Budget / billing / quota guardrail change
- [ ] Secret rotation / helper script change
- [ ] Documentation / CI / tooling update

## Free-Tier & Guardrail Checklist (Required)

- [ ] **Zero Paid Resources:** Confirmed every new/modified resource fits strictly within Always Free / zero-cost tiers (see [AGENTS.md](../AGENTS.md)).
- [ ] **Budget / Quota Guardrails:** Did not weaken or disable `billing` alerts or `quotas` limits.
- [ ] **Baseline vs. Workload Separation:** Only logging, monitoring, billing, quotas, and security live here (no workload compute/storage).
- [ ] **Centralized Secrets Only:** No plaintext secrets, `.env` files, `*.tfvars`, `backend.hcl`, or `*.tfstate` committed; new secrets use `module.security.vault_secrets` (`ignore_changes = [secret_content]`) + masked `scripts/update_<workload>_<secret>.py`.
- [ ] **Least Privilege:** IAM dynamic groups and policies are scoped to the minimum required permissions.

## Verification

- [ ] `terraform -chdir=terraform/oci fmt -check -recursive` passes
- [ ] `terraform -chdir=terraform/oci validate` passes
- [ ] Python helper scripts compile cleanly (`python -m py_compile scripts/*.py`)
- [ ] Included rollback notes below if applying this change could disrupt a workload

## Rollback / Notes

<!-- Optional: terraform plan summary (never paste secret values), rollout order, or rollback steps. -->
