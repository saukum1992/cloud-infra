locals {
  tenancy_ocid = var.tenancy_ocid != "" ? var.tenancy_ocid : var.compartment_ocid
}

# 1. Billing & Cost Guardrail (Always Free $1/₹1 Monthly Budget)
module "billing" {
  source = "./modules/billing"

  compartment_ocid      = var.compartment_ocid
  tenancy_ocid          = local.tenancy_ocid
  name_prefix           = var.name_prefix
  enable_budget_alert   = true
  monthly_budget_amount = var.monthly_budget_amount
  alert_email           = var.alert_email
  freeform_tags         = var.freeform_tags
}

# 2. Centralized Logging (Always Free 10 GB/month, 30-day retention)
module "logging" {
  source = "./modules/logging"

  compartment_ocid        = var.compartment_ocid
  name_prefix             = var.name_prefix
  enable_logging          = true
  retention_duration_days = 30
  freeform_tags           = var.freeform_tags
}

# 3. Centralized Monitoring (Always Free ONS Notifications & Compute Alarms)
module "monitoring" {
  source = "./modules/monitoring"

  compartment_ocid         = var.compartment_ocid
  tenancy_ocid             = local.tenancy_ocid
  name_prefix              = var.name_prefix
  enable_monitoring_alerts = true
  alert_email              = var.alert_email
  enable_budget_alert      = false # Handled by module.billing
  freeform_tags            = var.freeform_tags
}

# 4. Centralized Security & IAM (Always Free Vault, KMS Key, Dynamic Group & Policies)
module "security" {
  source = "./modules/security"

  compartment_ocid     = var.compartment_ocid
  tenancy_ocid         = local.tenancy_ocid
  name_prefix          = var.name_prefix
  enable_vault_secrets = true
  create_vault         = var.create_vault
  vault_secrets = {
    git-token = {
      description = "Shared GitHub token for repo cloning."
    }
    free-zerodha-tailscale-auth-key = {
      description = "Tailscale auth key for Zerodha trading VM."
    }
    free-zerodha-env = {
      description = "Application .env secrets for Zerodha trading VM."
    }
    free-zerodha-kite-password = {
      description = "Zerodha Kite password for kite-cli Telegram /login_cli authentication."
    }
    free-n8n-scraper-api-key = {
      description = "ScraperAPI key for n8n."
    }
    free-n8n-tailscale-auth-key = {
      description = "Tailscale auth key for n8n."
    }
    free-n8n-serpapi-key = {
      description = "SerpAPI key for n8n."
    }
    free-watch-agent-tailscale-auth-key = {
      description = "Tailscale auth key for telegram-watch-agent."
    }
    free-watch-agent-env = {
      description = "Application .env secrets for telegram-watch-agent."
    }
    free-openclaw-llm-api-key = {
      description = "LLM API key for openclaw."
    }
    free-openclaw-tailscale-auth-key = {
      description = "Tailscale auth key for openclaw."
    }
    free-openclaw-telegram-bot-token = {
      description = "Telegram bot token for openclaw."
    }
    free-ollama-tailscale-auth-key = {
      description = "Tailscale auth key for ollama."
    }
  }
  freeform_tags = var.freeform_tags
}

# 5. Hard Free-Tier Boundary (OCI Quotas blocking paid compute, DBs, OKE, Load Balancers)
module "quotas" {
  source = "./modules/quotas"

  tenancy_ocid            = local.tenancy_ocid
  name_prefix             = var.name_prefix
  enable_free_tier_quotas = true
  freeform_tags           = var.freeform_tags
}
