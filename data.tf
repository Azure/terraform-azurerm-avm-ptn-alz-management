data "azapi_client_config" "current" {}

# The AzureRM provider returned the shared keys and the registration details with the resources themselves.
# With AzAPI they are separate operations.
data "azapi_resource_action" "log_analytics_workspace_shared_keys" {
  count = var.log_analytics_workspace_creation_enabled ? 1 : 0

  action                           = "sharedKeys"
  method                           = "POST"
  resource_id                      = azapi_resource.log_analytics_workspace[0].id
  type                             = var.resource_types.operationalinsights_workspaces
  response_export_values           = []
  retry                            = var.retry
  sensitive_response_export_values = ["primarySharedKey", "secondarySharedKey"]
}

data "azapi_resource_action" "automation_account_registration" {
  count = var.linked_automation_account_creation_enabled ? 1 : 0

  action                           = "agentRegistrationInformation"
  method                           = "GET"
  resource_id                      = azapi_resource.automation_account[0].id
  type                             = var.resource_types.automation_automation_accounts
  response_export_values           = ["endpoint"]
  retry                            = var.retry
  sensitive_response_export_values = ["keys"]
}
