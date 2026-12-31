# AzurePolicyAssignment

## Description

This resource configures an Azure Policy assignment of a management group, a subscription, a resource group or a resource.

**Please note:** The export contains the management groups and subscriptions that the account can read.

**Please note:** `PolicyDefinition` accepts the display name or the ID of a policy definition or a policy set definition. An ID is required when several of them have the same display name.

**Please note:** The service does not change the policy definition of an existing policy assignment.

**Please note:** `IdentityId` is only used when `IdentityType` is `UserAssigned`. `Location` needs the name of the region without spaces, such as `westeurope`.

**Please note:** `NonComplianceMessages`, `Overrides` and `ResourceSelectors` are replaced as a whole when they are configured.

**Please note:** The resource does not assign roles to the managed identity of the policy assignment.
