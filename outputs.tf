output "automation_account" {
  description = "A curated output of the Azure Automation Account."
  value = {
    dsc_server_endpoint = try(data.azapi_resource_action.automation_account_registration[0].output.endpoint, null)
    hybrid_service_url  = try(azapi_resource.automation_account[0].output.hybrid_service_url, null)
    id                  = try(azapi_resource.automation_account[0].id, null)
    name                = try(azapi_resource.automation_account[0].name, null)
    identity = {
      tenant_id    = try(azapi_resource.automation_account[0].identity[0].tenant_id, null)
      principal_id = try(azapi_resource.automation_account[0].identity[0].principal_id, null)
    }
  }
}

output "automation_account_dsc_keys" {
  description = "Sensitive values for the Azure Automation Account."
  sensitive   = true
  value = {
    primary   = try(data.azapi_resource_action.automation_account_registration[0].sensitive_output.keys.primary, null)
    secondary = try(data.azapi_resource_action.automation_account_registration[0].sensitive_output.keys.secondary, null)
  }
}

output "data_collection_rule_ids" {
  description = "Data Collection Rule Resource Ids."
  value = { for key, value in azapi_resource.data_collection_rule : key => {
    id = value.id
    }
  }
}

output "log_analytics_workspace" {
  description = "A curated output of the Log Analytics Workspace."
  value = {
    id           = try(azapi_resource.log_analytics_workspace[0].id, null)
    name         = try(azapi_resource.log_analytics_workspace[0].name, null)
    workspace_id = try(azapi_resource.log_analytics_workspace[0].output.customer_id, null)
  }
}

output "log_analytics_workspace_keys" {
  description = "Sensitive values for the Log Analytics Workspace."
  sensitive   = true
  value = {
    primary   = try(data.azapi_resource_action.log_analytics_workspace_shared_keys[0].sensitive_output.primarySharedKey, null)
    secondary = try(data.azapi_resource_action.log_analytics_workspace_shared_keys[0].sensitive_output.secondarySharedKey, null)
  }
}

output "resource_group" {
  description = "A curated output of the Azure Resource Group."
  value = {
    id   = local.resource_group_resource_id
    name = local.resource_group_name
  }
}

output "resource_id" {
  description = "The resource ID of the Log Analytics Workspace."
  value       = try(azapi_resource.log_analytics_workspace[0].id, null)
}

output "user_assigned_identity_ids" {
  description = "User assigned identity IDs."
  value = { for key, value in azapi_resource.user_assigned_identity : key => {
    id = value.id
    }
  }
}
