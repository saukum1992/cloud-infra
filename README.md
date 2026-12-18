# cloud-infra

Centralized **Always Free / Zero-Cost** cloud infrastructure modules for **logging**, **monitoring**, **billing**, and **security**.

> **Main Objective:** **Use FREE infrastructure only.** Every module in this repository is designed to operate strictly within cloud provider Always Free / zero-cost tiers. Paid resources, non-free instance shapes, or unbounded storage/egress must never be provisioned here.

## Architecture & Separation of Concerns

- **`cloud-infra` (this repo):** Centralized shared platform modules:
  - `logging` — Log groups & application logs (within free ingestion/retention limits)
  - `monitoring` — Operational alerts, notifications, and compute alarms
  - `billing` — Hard budget guardrails (e.g., \$1/₹1 monthly alert thresholds)
  - `security` — IAM dynamic groups, least-privilege policies, and Vault/KMS secret management
- **Application repos (`n8n-oci`, `openclaw-oci`, `telegram-watch-agent`, `zerodha-trading-agent`):** Keep only **compute**, **network**, and **storage/backup** modules specific to each workload. They **do not** reference `cloud-infra` modules directly; instead, `cloud-infra` provisions the baseline (IAM permissions, Vault, logging, monitoring, billing) first, and application repos consume those provisioned resources/permissions.

## Repository Layout

```text
cloud-infra/
├── AGENTS.md                  # AI agent rules & free-infra-only guardrails
├── README.md                  # Setup & architecture guide
└── providers/
    ├── README.md              # How to add new free-tier cloud providers
    └── oci/
        ├── README.md          # OCI Always Free limits & module usage
        └── modules/
            ├── billing/       # Always Free budget & spend alerts
            ├── logging/       # Always Free OCI Logging (10 GB/mo)
            ├── monitoring/    # Always Free ONS + compute alarms + budget
            └── security/      # Always Free Vault, KMS, Dynamic Groups & IAM
```

## Setup & Usage

1. Provision the baseline from `cloud-infra/providers/<provider>/` first so IAM permissions, Vault, logging, monitoring, and billing guardrails are in place.
2. Deploy application repositories (`n8n-oci`, `openclaw-oci`, `telegram-watch-agent`, `zerodha-trading-agent`) independently—they only manage compute, network, and storage/backup, and use the permissions/resources provisioned by `cloud-infra`.
