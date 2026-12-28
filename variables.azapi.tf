variable "ignore_body_changes" {
  type = object({
    automation_automation_accounts                 = optional(list(string), [])
    insights_data_collection_rules                 = optional(list(string), [])
    managedidentity_user_assigned_identities       = optional(list(string), [])
    operationalinsights_workspaces                 = optional(list(string), [])
    operationalinsights_workspaces_linked_services = optional(list(string), [])
    operationsmanagement_solutions                 = optional(list(string), [])
    resources_resource_groups                      = optional(list(string), [])
    securityinsights_onboarding_states             = optional(list(string), [])
  })
  default     = {}
  description = <<DESCRIPTION
Body-relative dot paths to ignore on the AzAPI resources. Changes take effect only after apply.
Ignored configuration is not sent to Azure until its path is removed.

- `automation_automation_accounts` - The Automation Account.
- `insights_data_collection_rules` - The data collection rules.
- `managedidentity_user_assigned_identities` - The user assigned managed identities.
- `operationalinsights_workspaces` - The Log Analytics Workspace.
- `operationalinsights_workspaces_linked_services` - The link from the workspace to the Automation Account.
- `operationsmanagement_solutions` - The Log Analytics solutions.
- `resources_resource_groups` - The resource group.
- `securityinsights_onboarding_states` - The Sentinel onboarding.
DESCRIPTION
  nullable    = false
}

variable "resource_types" {
  type = object({
    automation_automation_accounts                 = optional(string, "Microsoft.Automation/automationAccounts@2024-10-23")
    insights_data_collection_rules                 = optional(string, "Microsoft.Insights/dataCollectionRules@2021-04-01")
    managedidentity_user_assigned_identities       = optional(string, "Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30")
    operationalinsights_workspaces                 = optional(string, "Microsoft.OperationalInsights/workspaces@2026-03-01")
    operationalinsights_workspaces_linked_services = optional(string, "Microsoft.OperationalInsights/workspaces/linkedServices@2026-03-01")
    operationsmanagement_solutions                 = optional(string, "Microsoft.OperationsManagement/solutions@2015-11-01-preview")
    resources_resource_groups                      = optional(string, "Microsoft.Resources/resourceGroups@2025-04-01")
    securityinsights_onboarding_states             = optional(string, "Microsoft.SecurityInsights/onboardingStates@2025-09-01")
  })
  default     = {}
  description = <<DESCRIPTION
AzAPI resource types and API versions, in `<provider>/<resource>@<api-version>` form. Supply only the keys you want to override.

- `automation_automation_accounts` - The Automation Account.
- `insights_data_collection_rules` - The data collection rules. Later versions reject the Defender for SQL rule until its tables exist in the workspace.
- `managedidentity_user_assigned_identities` - The user assigned managed identities.
- `operationalinsights_workspaces` - The Log Analytics Workspace, and reading its shared keys.
- `operationalinsights_workspaces_linked_services` - The link from the workspace to the Automation Account.
- `operationsmanagement_solutions` - The Log Analytics solutions. Azure has no stable version of this resource type.
- `resources_resource_groups` - The resource group.
- `securityinsights_onboarding_states` - The Sentinel onboarding.
DESCRIPTION
  nullable    = false
}

variable "retry" {
  type = object({
    error_message_regex  = optional(list(string))
    interval_seconds     = optional(number)
    max_interval_seconds = optional(number)
  })
  default     = null
  description = <<DESCRIPTION
Retry configuration applied to every AzAPI resource in this module. Defaults to `null` (no custom retry).

- `error_message_regex` - Error-message patterns that trigger a retry.
- `interval_seconds` - Initial interval between retries in seconds.
- `max_interval_seconds` - Maximum interval between retries in seconds.
DESCRIPTION
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default     = null
  description = <<DESCRIPTION
Timeouts applied to every AzAPI resource in this module. Defaults to `null` (provider defaults). Each value is a Go duration string, for example `30m`.

- `create` - (Optional) Timeout for create operations.
- `read` - (Optional) Timeout for read operations.
- `update` - (Optional) Timeout for update operations.
- `delete` - (Optional) Timeout for delete operations.
DESCRIPTION
}
