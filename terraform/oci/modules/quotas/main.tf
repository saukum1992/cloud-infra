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
    # Block all paid/non-free compute shapes (allow only Always Free A1.Flex & E2.1.Micro)
    "zero compute-core quotas in tenancy",
    "set compute-core quota vm-standard-a1-core-count to 4 in tenancy",
    "set compute-core quota vm-standard-a1-memory-count to 24 in tenancy",
    "set compute-core quota vm-standard-e2-1-micro-count to 2 in tenancy",

    # Cap block storage to Always Free 200 GB
    "set block-storage quota total-storage-gb to 200 in tenancy",

    # Block paid networking & managed services
    "zero load-balancer quotas in tenancy",
    "zero database quotas in tenancy",
    "zero container-engine quotas in tenancy",
  ]
}

output "quota_id" {
  value       = var.enable_free_tier_quotas ? oci_limits_quota.always_free_boundary[0].id : null
  description = "OCID of the Always Free hard-boundary quota."
}
