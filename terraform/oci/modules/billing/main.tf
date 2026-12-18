variable "compartment_ocid" {
  type        = string
  description = "Compartment OCID where the budget is scoped."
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

variable "enable_budget_alert" {
  type        = bool
  default     = true
  description = "Whether to create the Always Free budget guardrail."
}

variable "monthly_budget_amount" {
  type        = number
  default     = 1
  description = "Monthly budget threshold (default 1 = $1/₹1 Always Free guardrail)."
}

variable "alert_email" {
  type        = string
  default     = ""
  description = "Email address for budget spend alerts."
}

variable "threshold_percentage" {
  type        = number
  default     = 50
  description = "Percentage of monthly budget at which to trigger an actual-spend alert."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to all resources."
}

locals {
  target_compartment = var.tenancy_ocid != "" ? var.tenancy_ocid : var.compartment_ocid
  enabled            = var.enable_budget_alert && trimspace(var.alert_email) != ""
}

resource "oci_budget_budget" "cost_guard" {
  count          = local.enabled ? 1 : 0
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
  count          = local.enabled ? 1 : 0
  budget_id      = oci_budget_budget.cost_guard[0].id
  threshold      = var.threshold_percentage
  threshold_type = "PERCENTAGE"
  type           = "ACTUAL"
  recipients     = trimspace(var.alert_email)
  display_name   = "${var.name_prefix}-actual-spend-${var.threshold_percentage}pct"
  freeform_tags  = var.freeform_tags
}

output "budget_id" {
  value       = local.enabled ? oci_budget_budget.cost_guard[0].id : null
  description = "OCID of the Always Free budget guardrail, if enabled."
}
