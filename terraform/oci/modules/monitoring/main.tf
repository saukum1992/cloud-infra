variable "compartment_ocid" {
  type        = string
  description = "Compartment OCID for monitoring resources."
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

variable "enable_monitoring_alerts" {
  type        = bool
  default     = true
  description = "Whether to create Always Free ONS topic and compute alarms."
}

variable "alert_email" {
  type        = string
  default     = ""
  description = "Email address for monitoring and budget alerts."
}

variable "enable_budget_alert" {
  type        = bool
  default     = true
  description = "Whether to also create the Always Free budget guardrail."
}

variable "monthly_budget_amount" {
  type        = number
  default     = 1
  description = "Monthly budget threshold (default 1 = $1/₹1 Always Free guardrail)."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to all resources."
}

locals {
  has_email          = trimspace(var.alert_email) != ""
  alerts_enabled     = var.enable_monitoring_alerts && local.has_email
  target_compartment = var.tenancy_ocid != "" ? var.tenancy_ocid : var.compartment_ocid
}

resource "oci_ons_notification_topic" "alerts" {
  count          = local.alerts_enabled ? 1 : 0
  compartment_id = var.compartment_ocid
  name           = "${var.name_prefix}-alerts"
  description    = "Always Free operational alerts for ${var.name_prefix}."
  freeform_tags  = var.freeform_tags
}

resource "oci_ons_subscription" "email" {
  count          = local.alerts_enabled ? 1 : 0
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts[0].id
  protocol       = "EMAIL"
  endpoint       = trimspace(var.alert_email)
  freeform_tags  = var.freeform_tags
}

resource "oci_monitoring_alarm" "high_cpu" {
  count                 = local.alerts_enabled ? 1 : 0
  compartment_id        = var.compartment_ocid
  display_name          = "${var.name_prefix}-high-cpu"
  destinations          = [oci_ons_notification_topic.alerts[0].id]
  is_enabled            = true
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_computeagent"
  query                 = "CpuUtilization[5m].mean() > 90"
  severity              = "WARNING"
  pending_duration      = "PT10M"
  freeform_tags         = var.freeform_tags
}

resource "oci_budget_budget" "cost_guard" {
  count          = var.enable_budget_alert && local.has_email ? 1 : 0
  compartment_id = local.target_compartment
  amount         = var.monthly_budget_amount
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [var.compartment_ocid]
  display_name   = "${var.name_prefix}-always-free-guard"
  description    = "Always Free guardrail budget (${var.monthly_budget_amount}/month)."
  freeform_tags  = var.freeform_tags
}

resource "oci_budget_alert_rule" "actual_spend" {
  count          = var.enable_budget_alert && local.has_email ? 1 : 0
  budget_id      = oci_budget_budget.cost_guard[0].id
  threshold      = 50
  threshold_type = "PERCENTAGE"
  type           = "ACTUAL"
  recipients     = trimspace(var.alert_email)
  display_name   = "${var.name_prefix}-actual-spend-50pct"
  freeform_tags  = var.freeform_tags
}

output "notification_topic_id" {
  value       = local.alerts_enabled ? oci_ons_notification_topic.alerts[0].id : null
  description = "OCID of the ONS notification topic, if enabled."
}
