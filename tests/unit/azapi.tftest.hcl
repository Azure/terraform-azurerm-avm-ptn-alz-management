mock_provider "azapi" {
  mock_data "azapi_client_config" {
    defaults = {
      subscription_id          = "00000000-0000-0000-0000-000000000000"
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
    }
  }

  mock_resource "azapi_resource" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/law-test"
      output = {
        customer_id        = "11111111-1111-1111-1111-111111111111"
        hybrid_service_url = "https://hybrid.example"
      }
    }
  }

  mock_data "azapi_resource_action" {
    defaults = {
      output = {
        endpoint = "https://dsc.example"
      }
      sensitive_output = {
        primarySharedKey   = "workspace-1"
        secondarySharedKey = "workspace-2"
        keys = {
          primary   = "dsc-1"
          secondary = "dsc-2"
        }
      }
    }
  }
}

variables {
  automation_account_name      = "aa-test"
  enable_telemetry             = false
  location                     = "swedencentral"
  log_analytics_workspace_name = "law-test"
  resource_group_name          = "rg-test"
}

run "workspace_defaults_match_azurerm" {
  command = apply

  assert {
    condition = azapi_resource.log_analytics_workspace[0].body == {
      properties = {
        features = {
          disableLocalAuth                            = false
          enableLogAccessUsingOnlyResourcePermissions = true
        }
        publicNetworkAccessForIngestion = "Enabled"
        publicNetworkAccessForQuery     = "Enabled"
        retentionInDays                 = 30
        sku                             = { name = "PerGB2018" }
        workspaceCapping                = { dailyQuotaGb = -1 }
      }
    }
    error_message = "The workspace must keep the settings the AzureRM provider sent by default."
  }

  assert {
    condition     = length(azapi_resource.automation_account) == 0 && length(azapi_resource.automation_account_link) == 0
    error_message = "The Automation Account must stay optional."
  }

  assert {
    condition     = output.log_analytics_workspace.workspace_id == "11111111-1111-1111-1111-111111111111" && output.log_analytics_workspace_keys.primary == "workspace-1" && output.log_analytics_workspace_keys.secondary == "workspace-2"
    error_message = "The workspace outputs must keep their values."
  }
}

run "solution_is_named_after_the_workspace" {
  command = apply

  assert {
    condition     = toset(keys(azapi_resource.log_analytics_solution)) == toset(["Microsoft/OMSGallery/ContainerInsights", "Microsoft/OMSGallery/VMInsights"])
    error_message = "The solution keys must not change, because the state move depends on them."
  }

  assert {
    condition     = azapi_resource.log_analytics_solution["Microsoft/OMSGallery/VMInsights"].name == "VMInsights(law-test)" && azapi_resource.log_analytics_solution["Microsoft/OMSGallery/VMInsights"].body.plan.name == "VMInsights(law-test)" && azapi_resource.log_analytics_solution["Microsoft/OMSGallery/VMInsights"].body.plan.product == "OMSGallery/VMInsights"
    error_message = "Azure requires `<solution>(<workspace>)` as the resource name and the plan name."
  }
}

run "workspace_settings_are_passed_on" {
  command = apply

  variables {
    log_analytics_workspace_allow_resource_only_permissions    = false
    log_analytics_workspace_cmk_for_query_forced               = true
    log_analytics_workspace_daily_quota_gb                     = 0.5
    log_analytics_workspace_internet_ingestion_enabled         = false
    log_analytics_workspace_internet_query_enabled             = false
    log_analytics_workspace_local_authentication_enabled       = false
    log_analytics_workspace_reservation_capacity_in_gb_per_day = 200
    log_analytics_workspace_retention_in_days                  = 50
    log_analytics_workspace_sku                                = "CapacityReservation"
  }

  assert {
    condition = azapi_resource.log_analytics_workspace[0].body == {
      properties = {
        features = {
          disableLocalAuth                            = true
          enableLogAccessUsingOnlyResourcePermissions = false
        }
        forceCmkForQuery                = true
        publicNetworkAccessForIngestion = "Disabled"
        publicNetworkAccessForQuery     = "Disabled"
        retentionInDays                 = 50
        sku                             = { name = "CapacityReservation", capacityReservationLevel = 200 }
        workspaceCapping                = { dailyQuotaGb = 0.5 }
      }
    }
    error_message = "Every workspace input must reach the request body."
  }
}

run "capacity_requires_the_capacity_sku" {
  command = plan

  variables {
    log_analytics_workspace_reservation_capacity_in_gb_per_day = 200
  }

  expect_failures = [azapi_resource.log_analytics_workspace]
}

run "automation_account_defaults" {
  command = apply

  variables {
    linked_automation_account_creation_enabled = true
  }

  assert {
    condition = azapi_resource.automation_account[0].body == {
      properties = {
        disableLocalAuth    = false
        encryption          = { keySource = "Microsoft.Automation" }
        publicNetworkAccess = true
        sku                 = { name = "Basic" }
      }
    }
    error_message = "The Automation Account must keep the settings the AzureRM provider sent by default."
  }

  assert {
    condition     = azapi_resource.automation_account_link[0].name == "Automation" && azapi_resource.automation_account_link[0].body.properties.resourceId == azapi_resource.automation_account[0].id
    error_message = "The workspace must be linked to the Automation Account."
  }

  assert {
    condition     = output.automation_account.dsc_server_endpoint == "https://dsc.example" && output.automation_account.hybrid_service_url == "https://hybrid.example" && output.automation_account_dsc_keys.primary == "dsc-1" && output.automation_account_dsc_keys.secondary == "dsc-2"
    error_message = "The Automation Account outputs must keep their values."
  }
}

run "automation_account_customer_managed_key" {
  command = apply

  variables {
    linked_automation_account_creation_enabled = true
    automation_account_encryption = {
      key_vault_key_id          = "https://kv-test.vault.azure.net/keys/automation/0123456789abcdef"
      user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-test"
    }
  }

  assert {
    condition = azapi_resource.automation_account[0].body.properties.encryption == {
      identity  = { userAssignedIdentity = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-test" }
      keySource = "Microsoft.Keyvault"
      keyVaultProperties = {
        keyName     = "automation"
        keyVersion  = "0123456789abcdef"
        keyvaultUri = "https://kv-test.vault.azure.net/"
      }
    }
    error_message = "The key ID must be split into vault, name and version."
  }
}

run "existing_workspace_is_used" {
  command = apply

  variables {
    log_analytics_workspace_creation_enabled = false
    log_analytics_workspace_id               = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-other/providers/Microsoft.OperationalInsights/workspaces/law-other"
    log_analytics_workspace_name             = null
    resource_group_creation_enabled          = false
  }

  assert {
    condition     = length(azapi_resource.log_analytics_workspace) == 0 && length(azapi_resource.resource_group) == 0 && output.log_analytics_workspace_keys.primary == null
    error_message = "No workspace or resource group may be created."
  }

  assert {
    condition     = azapi_resource.log_analytics_solution["Microsoft/OMSGallery/VMInsights"].name == "VMInsights(law-other)" && azapi_resource.user_assigned_identity["ama"].parent_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test"
    error_message = "The solutions must use the existing workspace, and the identity the existing resource group."
  }
}
