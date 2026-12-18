output "budget_id" {
  value       = module.billing.budget_id
  description = "OCID of the Always Free budget guardrail."
}

output "log_group_id" {
  value       = module.logging.log_group_id
  description = "OCID of the centralized OCI Log Group."
}

output "custom_log_id" {
  value       = module.logging.custom_log_id
  description = "OCID of the centralized custom application log."
}

output "notification_topic_id" {
  value       = module.monitoring.notification_topic_id
  description = "OCID of the centralized ONS notification topic."
}

output "dynamic_group_name" {
  value       = module.security.dynamic_group_name
  description = "Name of the baseline VM Instance Principal dynamic group."
}

output "vault_id" {
  value       = module.security.vault_id
  description = "OCID of the baseline OCI Vault."
}

output "secret_ocids" {
  value       = module.security.secret_ocids
  description = "Map of baseline Vault secret keys to their OCIDs."
}

output "quota_id" {
  value       = module.quotas.quota_id
  description = "OCID of the Always Free hard-boundary quota."
}
