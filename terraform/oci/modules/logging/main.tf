variable "compartment_ocid" {
  type        = string
  description = "Compartment OCID for OCI Logging resources."
}

variable "name_prefix" {
  type        = string
  description = "Resource name prefix."
}

variable "enable_logging" {
  type        = bool
  default     = true
  description = "Whether to provision an Always Free OCI Log Group."
}

variable "retention_duration_days" {
  type        = number
  default     = 30
  description = "Log retention in days (30 days is within OCI Always Free 10 GB/month tier)."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to all resources."
}

resource "oci_logging_log_group" "main" {
  count          = var.enable_logging ? 1 : 0
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-logs"
  description    = "Always Free centralized log group for ${var.name_prefix}."
  freeform_tags  = var.freeform_tags
}

resource "oci_logging_log" "custom_app" {
  count              = var.enable_logging ? 1 : 0
  display_name       = "${var.name_prefix}-app-log"
  log_group_id       = oci_logging_log_group.main[0].id
  log_type           = "CUSTOM"
  is_enabled         = true
  retention_duration = var.retention_duration_days
  freeform_tags      = var.freeform_tags
}

output "log_group_id" {
  value       = var.enable_logging ? oci_logging_log_group.main[0].id : null
  description = "OCID of the centralized OCI Log Group."
}

output "custom_log_id" {
  value       = var.enable_logging ? oci_logging_log.custom_app[0].id : null
  description = "OCID of the custom application log."
}
