locals {
  resource_group_name = var.resource_group_name
  # Built from the inputs, so that it is known during plan even when the resource group has changes pending.
  resource_group_expected_resource_id = "${data.azapi_client_config.current.subscription_resource_id}/resourceGroups/${var.resource_group_name}"
  resource_group_resource_id          = var.resource_group_creation_enabled ? azapi_resource.resource_group[0].id : local.resource_group_expected_resource_id
}

locals {
  log_analytics_workspace_id   = var.log_analytics_workspace_creation_enabled ? azapi_resource.log_analytics_workspace[0].id : var.log_analytics_workspace_id
  log_analytics_workspace_name = var.log_analytics_workspace_creation_enabled ? var.log_analytics_workspace_name : provider::azapi::parse_resource_id("Microsoft.OperationalInsights/workspaces", var.log_analytics_workspace_id).name
  log_analytics_workspace_properties = merge(
    {
      features = {
        disableLocalAuth                            = !var.log_analytics_workspace_local_authentication_enabled
        enableLogAccessUsingOnlyResourcePermissions = var.log_analytics_workspace_allow_resource_only_permissions
      }
      publicNetworkAccessForIngestion = var.log_analytics_workspace_internet_ingestion_enabled ? "Enabled" : "Disabled"
      publicNetworkAccessForQuery     = var.log_analytics_workspace_internet_query_enabled ? "Enabled" : "Disabled"
      retentionInDays                 = var.log_analytics_workspace_retention_in_days
      sku = merge(
        { name = var.log_analytics_workspace_sku },
        var.log_analytics_workspace_reservation_capacity_in_gb_per_day == null ? {} : { capacityReservationLevel = var.log_analytics_workspace_reservation_capacity_in_gb_per_day },
      )
      # Azure uses -1 for no quota.
      workspaceCapping = {
        dailyQuotaGb = coalesce(var.log_analytics_workspace_daily_quota_gb, -1)
      }
    },
    var.log_analytics_workspace_cmk_for_query_forced == null ? {} : { forceCmkForQuery = var.log_analytics_workspace_cmk_for_query_forced },
  )
}

locals {
  automation_account_encryption = merge(
    { keySource = var.automation_account_encryption == null ? "Microsoft.Automation" : "Microsoft.Keyvault" },
    var.automation_account_encryption == null ? {} : {
      keyVaultProperties = merge(
        {
          keyName     = local.automation_account_encryption_key[2]
          keyvaultUri = "https://${local.automation_account_encryption_key[0]}/"
        },
        length(local.automation_account_encryption_key) > 3 ? { keyVersion = local.automation_account_encryption_key[3] } : {},
      )
    },
    try(var.automation_account_encryption.user_assigned_identity_id, null) == null ? {} : {
      identity = { userAssignedIdentity = var.automation_account_encryption.user_assigned_identity_id }
    },
  )
  # `https://<vault>/keys/<name>/<version>` split into vault host, "keys", name and, when given, version.
  automation_account_encryption_key = var.automation_account_encryption == null ? [] : split("/", trimsuffix(trimprefix(var.automation_account_encryption.key_vault_key_id, "https://"), "/"))
}
