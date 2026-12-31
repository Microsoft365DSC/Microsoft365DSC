# AzurePolicyExemption

## Description

This resource configures an Azure Policy exemption of a management group, a subscription, a resource group or a resource.

**Please note:** The export contains the management groups and subscriptions that the account can read.

**Please note:** `PolicyAssignment` accepts the display name or the ID of a policy assignment. An ID is required when several policy assignments have the same display name or when the policy assignment has a different scope that does not contain the scope of the exemption.

**Please note:** The service does not change the policy assignment of an existing policy exemption.
