variable "compartment_ocid" {
  type        = string
  description = "OCI Compartment OCID (or Tenancy OCID for root)."
}

variable "tenancy_ocid" {
  type        = string
  default     = ""
  description = "OCI Tenancy OCID (defaults to compartment_ocid if omitted)."
}

variable "name_prefix" {
  type        = string
  default     = "free-infra"
  description = "Prefix for all baseline OCI resources."
}

variable "alert_email" {
  type        = string
  default     = ""
  description = "Email address for Always Free budget and monitoring alerts."
}

variable "monthly_budget_amount" {
  type        = number
  default     = 1
  description = "Monthly budget guardrail amount (default 1 = $1/₹1 Always Free boundary)."
}

variable "create_vault" {
  type        = bool
  default     = true
  description = "Whether to provision a baseline Always Free OCI Vault and KMS Master Key."
}

variable "freeform_tags" {
  type = map(string)
  default = {
    managed_by = "cloud-infra"
    tier       = "always-free"
  }
  description = "Freeform tags applied to all baseline resources."
}
