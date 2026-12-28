# Versions 0.10.x and earlier managed these resources with the AzureRM provider. They are adopted in place.
moved {
  from = azurerm_resource_group.management
  to   = azapi_resource.resource_group
}

moved {
  from = azurerm_log_analytics_workspace.management
  to   = azapi_resource.log_analytics_workspace
}

moved {
  from = azurerm_automation_account.management
  to   = azapi_resource.automation_account
}

moved {
  from = azurerm_log_analytics_linked_service.management
  to   = azapi_resource.automation_account_link
}

moved {
  from = azurerm_log_analytics_solution.management
  to   = azapi_resource.log_analytics_solution
}

moved {
  from = azurerm_user_assigned_identity.management
  to   = azapi_resource.user_assigned_identity
}
