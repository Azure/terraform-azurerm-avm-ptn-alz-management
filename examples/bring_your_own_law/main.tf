locals {
  location = "eastus2"
}

resource "random_id" "id" {
  byte_length = 4
}

data "azapi_client_config" "current" {}

resource "azapi_resource" "resource_group" {
  location               = local.location
  name                   = "rg-terraform-${random_id.id.hex}"
  parent_id              = data.azapi_client_config.current.subscription_resource_id
  type                   = "Microsoft.Resources/resourceGroups@2025-04-01"
  body                   = {}
  response_export_values = []
}

resource "azapi_resource" "log_analytics_workspace" {
  location  = local.location
  name      = "law-terraform-${random_id.id.hex}"
  parent_id = azapi_resource.resource_group.id
  type      = "Microsoft.OperationalInsights/workspaces@2026-03-01"
  body = {
    properties = {
      retentionInDays = 30
      sku = {
        name = "PerGB2018"
      }
    }
  }
  response_export_values = []
}

module "management" {
  source = "../.."

  automation_account_name                  = "aa-terraform-${random_id.id.hex}"
  location                                 = local.location
  resource_group_name                      = azapi_resource.resource_group.name
  enable_telemetry                         = var.enable_telemetry
  log_analytics_workspace_creation_enabled = false
  log_analytics_workspace_id               = azapi_resource.log_analytics_workspace.id
  resource_group_creation_enabled          = false
}
