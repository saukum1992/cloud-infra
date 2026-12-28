# Security Policy

## Reporting a Vulnerability or Secret Exposure

Do **not** open a public GitHub issue for security vulnerabilities, IAM misconfigurations, or leaked credentials.

1. Report privately via [GitHub Security Advisories](https://github.com/saukum1992/cloud-infra/security/advisories/new).
2. Include the affected module/script, impact, and reproduction steps (redact all secret values).

## If a Secret Is Accidentally Committed

1. **Assume it is compromised immediately** — deleting it in a follow-up commit is not enough.
2. Rotate the credential at the source provider (OCI, Zerodha, Telegram, Tailscale, GitHub, etc.).
3. Push the rotated value to OCI Vault using the corresponding masked-prompt helper script in `scripts/update_<workload>_<secret>.py`.
4. Notify `@saukum1992` to purge the secret from git history if required.

## Baseline Security Rules

- Never commit `*.tfvars`, `backend.hcl`, `*.tfstate*`, `.env*`, private keys (`*.pem`, `*.key`, `id_rsa*`), or plaintext tokens.
- Keep `ignore_changes = [secret_content]` on all Vault secret resources.
- Scope IAM dynamic groups and policies to least privilege.
