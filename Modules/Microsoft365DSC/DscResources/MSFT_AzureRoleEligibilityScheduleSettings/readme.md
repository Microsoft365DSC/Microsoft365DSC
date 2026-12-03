# AzureRoleEligibilityScheduleSettings

## Description

Configures Azure PIM (Privileged Identity Management) role policy settings including activation duration, activation requirements (MFA, justification, ticketing), approval workflows,
email notification settings for eligible/active assignments and activations, expiration settings for eligible and active assignments, and enablement requirements
for Azure roles at Management Group, Subscription, and Resource Group scopes.

## Required Permissions

To manage Azure PIM role eligibility schedule settings, you need one of the following:

- **Privileged Role Administrator** role in Azure AD
- **Owner** or **User Access Administrator** role at the appropriate Azure scope
- Custom role with permissions:
  - `Microsoft.Authorization/roleEligibilityScheduleRequests/write`
  - `Microsoft.Authorization/roleEligibilitySchedules/read`
  - `Microsoft.Authorization/roleDefinitions/read`

## Export Filter

The export reads every role at every management group, subscription and resource group scope.
Pass a filter through `Export-M365DSCConfiguration -Filters` to limit the output.

- `ModifiedOnly` exports only the policies that were changed from the Azure defaults.
- Any other value is a role definition filter that Azure evaluates. Only the policies of the
  matching roles are read. Azure supports `roleName eq '<name>'` and
  `type eq 'BuiltInRole'` or `type eq 'CustomRole'`.

Pass a list to export several roles. Each entry runs as a separate export.

```powershell
$Filters = @{
    AzureRoleEligibilityScheduleSettings = @(
        "roleName eq 'User Access Administrator'"
        "type eq 'CustomRole'"
    )
}
```
