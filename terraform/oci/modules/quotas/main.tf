variable "tenancy_ocid" {
  type        = string
  description = "Tenancy OCID where Always Free compartment quotas are enforced."
}

variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "enable_free_tier_quotas" {
  type        = bool
  default     = true
  description = "Whether to enforce OCI Quotas blocking paid compute, GPU, DB, OKE, and paid networking."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to all resources."
}

resource "oci_limits_quota" "always_free_boundary" {
  count          = var.enable_free_tier_quotas ? 1 : 0
  compartment_id = var.tenancy_ocid
  name           = "${var.name_prefix}-always-free-boundary"
  description    = "Hard Always Free boundary: blocks paid compute, GPUs, DBs, OKE, and paid load balancers."
  freeform_tags  = var.freeform_tags

  statements = [
    # Block all paid compute shapes (allow only Always Free E2.1.Micro and A1.Flex)
    "zero compute-core quotas in tenancy",
    "set compute-core quota 'standard-e2-micro-core-count' to 2 in tenancy",
    "set compute-core quota 'standard-a1-core-count' to 2 in tenancy",
    "set compute-core quota 'standard-a1-core-regional-count' to 2 in tenancy",

    # Cap block storage and object storage to Always Free limits (200 GB / 20 GB)
    "set block-storage quota total-storage-gb to 200 in tenancy",
    "set object-storage quota storage-bytes to 20000000000 in tenancy",

    # Block paid HSM-backed vaults while allowing Always Free standard virtual vaults
    "set kms quota virtual-private-vault-count to 0 in tenancy",

    # Block paid networking, storage, messaging, and managed services
    "zero load-balancer quotas in tenancy",
    "zero database quotas in tenancy",
    "zero container-engine quotas in tenancy",
    "zero filesystem quotas in tenancy",
    "zero streaming quotas in tenancy",
    "zero nosql quotas in tenancy",
    "zero email-delivery quotas in tenancy",
  ]
}

output "quota_id" {
  value       = var.enable_free_tier_quotas ? oci_limits_quota.always_free_boundary[0].id : null
  description = "OCID of the Always Free hard-boundary quota."
}
