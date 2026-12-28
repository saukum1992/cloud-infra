variable "compartment_ocid" {
  type        = string
  description = "Compartment OCID for security and identity resources."
}

variable "tenancy_ocid" {
  type        = string
  default     = ""
  description = "Tenancy OCID (defaults to compartment_ocid if omitted)."
}

variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "enable_vault_secrets" {
  type        = bool
  default     = true
  description = "Whether to enable Dynamic Group & Vault IAM policies."
}

variable "create_vault" {
  type        = bool
  default     = false
  description = "Whether to create a new Always Free OCI Vault and KMS Master Key."
}

variable "vault_id" {
  type        = string
  default     = ""
  description = "Existing OCI Vault OCID (used when create_vault is false)."
}

variable "kms_key_id" {
  type        = string
  default     = ""
  description = "Existing OCI KMS Key OCID (used when create_vault is false)."
}

variable "dynamic_group_matching_rule" {
  type        = string
  default     = ""
  description = "Custom matching rule for the VM dynamic group. Defaults to all instances in compartment."
}

variable "vault_secrets" {
  type = map(object({
    description = string
  }))
  default     = {}
  description = "Map of secret key suffixes to metadata for placeholder OCI Vault secrets."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to all resources."
}

locals {
  matching_rule      = var.dynamic_group_matching_rule != "" ? var.dynamic_group_matching_rule : "ALL {instance.compartment.id = '${var.compartment_ocid}'}"
  effective_vault_id = var.create_vault ? oci_kms_vault.main[0].id : var.vault_id
  effective_key_id   = var.create_vault ? oci_kms_key.main[0].id : var.kms_key_id
}

resource "oci_kms_vault" "main" {
  count          = var.enable_vault_secrets && var.create_vault ? 1 : 0
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-vault"
  vault_type     = "DEFAULT"
  freeform_tags  = var.freeform_tags
}

resource "oci_kms_key" "main" {
  count               = var.enable_vault_secrets && var.create_vault ? 1 : 0
  compartment_id      = var.compartment_ocid
  display_name        = "${var.name_prefix}-master-key"
  management_endpoint = oci_kms_vault.main[0].management_endpoint
  protection_mode     = "SOFTWARE"
  key_shape {
    algorithm = "AES"
    length    = 32
  }
  freeform_tags = var.freeform_tags
}

resource "oci_identity_dynamic_group" "agent" {
  count          = var.enable_vault_secrets ? 1 : 0
  compartment_id = var.compartment_ocid
  name           = "${var.name_prefix}-vm-dg"
  description    = "Dynamic group for ${var.name_prefix} VM Instance Principal."
  matching_rule  = local.matching_rule
  freeform_tags  = var.freeform_tags
}

resource "oci_identity_policy" "agent_vault" {
  count          = var.enable_vault_secrets ? 1 : 0
  compartment_id = var.compartment_ocid
  name           = "${var.name_prefix}-vault-policy"
  description    = "Allow ${var.name_prefix} VM Instance Principal to read OCI Vault secrets."
  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.agent[0].name} to read secret-family in compartment id ${var.compartment_ocid}"
  ]
  freeform_tags = var.freeform_tags
}

resource "oci_vault_secret" "secrets" {
  for_each       = var.enable_vault_secrets ? var.vault_secrets : {}
  compartment_id = var.compartment_ocid
  vault_id       = local.effective_vault_id
  key_id         = local.effective_key_id
  secret_name    = "${var.name_prefix}-${each.key}"
  description    = each.value.description
  freeform_tags  = var.freeform_tags

  secret_content {
    content_type = "BASE64"
    content      = base64encode("REPLACE_VIA_SCRIPT")
  }

  lifecycle {
    ignore_changes = [secret_content]
  }
}

output "dynamic_group_name" {
  value       = var.enable_vault_secrets ? oci_identity_dynamic_group.agent[0].name : null
  description = "Name of the VM Instance Principal dynamic group."
}

output "vault_id" {
  value       = var.enable_vault_secrets ? local.effective_vault_id : null
  description = "OCID of the OCI Vault."
}

output "secret_ocids" {
  value       = { for k, v in oci_vault_secret.secrets : k => v.id }
  description = "Map of secret keys to their OCI Vault Secret OCIDs."
}
