resource "random_id" "id" {
  byte_length = 4
}

data "azapi_client_config" "current" {}

resource "azapi_resource" "resource_group" {
  location               = "westeurope"
  name                   = "rg-terraform-${random_id.id.hex}"
  parent_id              = data.azapi_client_config.current.subscription_resource_id
  type                   = "Microsoft.Resources/resourceGroups@2025-04-01"
  body                   = {}
  response_export_values = []
}

resource "azapi_resource" "user_assigned_identity" {
  location               = azapi_resource.resource_group.location
  name                   = "id-terraform-${random_id.id.hex}"
  parent_id              = azapi_resource.resource_group.id
  type                   = "Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30"
  body                   = {}
  response_export_values = []
}

module "management" {
  source = "../.."

  automation_account_name = "aa-terraform-azure"
  location                = "westeurope"
  resource_group_name     = azapi_resource.resource_group.name
  automation_account_identity = {
    type         = "SystemAssigned, UserAssigned"
    identity_ids = [azapi_resource.user_assigned_identity.id]
  }
  automation_account_local_authentication_enabled  = true
  automation_account_public_network_access_enabled = true
  automation_account_sku_name                      = "Basic"
  data_collection_rules = {
    change_tracking = {
      name     = "dcr-change-tracking-${random_id.id.hex}"
      location = azapi_resource.resource_group.location
      tags = {
        testing = "123"
      }
    }
    vm_insights = {
      name = "dcr-vm-insights-${random_id.id.hex}"
    }
    defender_sql = {
      name = "dcr-defender-sql-${random_id.id.hex}"
    }
  }
  enable_telemetry                           = var.enable_telemetry
  linked_automation_account_creation_enabled = true
  log_analytics_solution_plans = [
    {
      product   = "OMSGallery/AgentHealthAssessment"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/AntiMalware"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/ChangeTracking"
      publisher = "Microsoft"
    },
    {
      product   = "OMSGallery/ContainerInsights"
      publisher = "Microsoft"
    },
  ]
  log_analytics_workspace_allow_resource_only_permissions    = true
  log_analytics_workspace_cmk_for_query_forced               = true
  log_analytics_workspace_daily_quota_gb                     = 1
  log_analytics_workspace_internet_ingestion_enabled         = true
  log_analytics_workspace_internet_query_enabled             = true
  log_analytics_workspace_name                               = "law-terraform-azure"
  log_analytics_workspace_reservation_capacity_in_gb_per_day = 200
  log_analytics_workspace_retention_in_days                  = 50
  log_analytics_workspace_sku                                = "CapacityReservation"
  resource_group_creation_enabled                            = false
  sentinel_onboarding                                        = {}
  tags = {
    environment = "dev"
  }
  user_assigned_managed_identities = {
    ama = {
      name = "uami-ama-${random_id.id.hex}"
    }
  }
}
