resource "azapi_resource" "resource_group" {
  count = var.resource_group_creation_enabled ? 1 : 0

  location               = var.location
  name                   = var.resource_group_name
  parent_id              = data.azapi_client_config.current.subscription_resource_id
  type                   = var.resource_types.resources_resource_groups
  body                   = {}
  ignore_body_changes    = length(var.ignore_body_changes.resources_resource_groups) > 0 ? var.ignore_body_changes.resources_resource_groups : null
  response_export_values = []
  retry                  = var.retry
  tags                   = var.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

resource "azapi_resource" "log_analytics_workspace" {
  count = var.log_analytics_workspace_creation_enabled ? 1 : 0

  location  = var.location
  name      = var.log_analytics_workspace_name
  parent_id = local.resource_group_resource_id
  type      = var.resource_types.operationalinsights_workspaces
  body = {
    properties = local.log_analytics_workspace_properties
  }
  ignore_body_changes = length(var.ignore_body_changes.operationalinsights_workspaces) > 0 ? var.ignore_body_changes.operationalinsights_workspaces : null
  response_export_values = {
    customer_id = "properties.customerId"
  }
  retry = var.retry
  tags  = var.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }

  lifecycle {
    precondition {
      condition     = (var.log_analytics_workspace_reservation_capacity_in_gb_per_day != null) == (lower(var.log_analytics_workspace_sku) == "capacityreservation")
      error_message = "`log_analytics_workspace_reservation_capacity_in_gb_per_day` must be set when, and only when, `log_analytics_workspace_sku` is `CapacityReservation`."
    }
  }
}

resource "azapi_resource" "automation_account" {
  count = var.linked_automation_account_creation_enabled ? 1 : 0

  location  = coalesce(var.automation_account_location, var.location)
  name      = var.automation_account_name
  parent_id = local.resource_group_resource_id
  type      = var.resource_types.automation_automation_accounts
  body = {
    properties = {
      disableLocalAuth    = !var.automation_account_local_authentication_enabled
      encryption          = local.automation_account_encryption
      publicNetworkAccess = var.automation_account_public_network_access_enabled
      sku = {
        name = var.automation_account_sku_name
      }
    }
  }
  ignore_body_changes = length(var.ignore_body_changes.automation_automation_accounts) > 0 ? var.ignore_body_changes.automation_automation_accounts : null
  response_export_values = {
    hybrid_service_url = "properties.automationHybridServiceUrl"
  }
  retry = var.retry
  tags  = var.tags

  dynamic "identity" {
    for_each = var.automation_account_identity == null ? [] : [var.automation_account_identity]

    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids == null ? [] : tolist(identity.value.identity_ids)
    }
  }

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

resource "azapi_resource" "automation_account_link" {
  count = var.linked_automation_account_creation_enabled ? 1 : 0

  name      = "Automation"
  parent_id = local.log_analytics_workspace_id
  type      = var.resource_types.operationalinsights_workspaces_linked_services
  body = {
    properties = {
      resourceId = azapi_resource.automation_account[0].id
    }
  }
  ignore_body_changes    = length(var.ignore_body_changes.operationalinsights_workspaces_linked_services) > 0 ? var.ignore_body_changes.operationalinsights_workspaces_linked_services : null
  response_export_values = []
  retry                  = var.retry
  tags                   = var.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

resource "azapi_resource" "log_analytics_solution" {
  for_each = { for plan in toset(var.log_analytics_solution_plans) : "${plan.publisher}/${plan.product}" => plan }

  location = var.location
  # Azure requires the resource name and the plan name to be `<solution>(<workspace>)`.
  name      = "${basename(each.value.product)}(${local.log_analytics_workspace_name})"
  parent_id = local.resource_group_resource_id
  type      = var.resource_types.operationsmanagement_solutions
  body = {
    plan = {
      name          = "${basename(each.value.product)}(${local.log_analytics_workspace_name})"
      product       = each.value.product
      promotionCode = ""
      publisher     = each.value.publisher
    }
    properties = {
      workspaceResourceId = local.log_analytics_workspace_id
    }
  }
  ignore_body_changes    = length(var.ignore_body_changes.operationsmanagement_solutions) > 0 ? var.ignore_body_changes.operationsmanagement_solutions : null
  response_export_values = []
  retry                  = var.retry
  tags                   = var.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }

  depends_on = [
    azapi_resource.automation_account_link,
  ]
}

resource "azapi_resource" "sentinel_onboarding" {
  count = var.sentinel_onboarding != null ? 1 : 0

  name      = var.sentinel_onboarding.name
  parent_id = local.log_analytics_workspace_id
  type      = var.resource_types.securityinsights_onboarding_states
  body = {
    properties = {
      customerManagedKey = var.sentinel_onboarding.customer_managed_key_enabled
    }
  }
  ignore_body_changes    = length(var.ignore_body_changes.securityinsights_onboarding_states) > 0 ? var.ignore_body_changes.securityinsights_onboarding_states : null
  response_export_values = []
  retry                  = var.retry

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

resource "azapi_resource" "user_assigned_identity" {
  for_each = local.user_assigned_managed_identities

  location               = each.value.location
  name                   = each.value.name
  parent_id              = local.resource_group_resource_id
  type                   = var.resource_types.managedidentity_user_assigned_identities
  body                   = {}
  ignore_body_changes    = length(var.ignore_body_changes.managedidentity_user_assigned_identities) > 0 ? var.ignore_body_changes.managedidentity_user_assigned_identities : null
  response_export_values = []
  retry                  = var.retry
  tags                   = each.value.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

resource "azapi_resource" "data_collection_rule" {
  for_each = local.data_collection_rules

  location                  = each.value.location
  name                      = each.value.name
  parent_id                 = local.resource_group_resource_id
  type                      = var.resource_types.insights_data_collection_rules
  body                      = each.value.body
  ignore_body_changes       = length(var.ignore_body_changes.insights_data_collection_rules) > 0 ? var.ignore_body_changes.insights_data_collection_rules : null
  response_export_values    = []
  retry                     = var.retry
  schema_validation_enabled = each.value.schema_validation_enabled
  tags                      = each.value.tags

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}
