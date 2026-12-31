# AzurePolicySetDefinition

## Description

This resource configures a custom Azure Policy set definition (initiative) of a management group or a subscription.
Built-in policy set definitions are not managed or exported.

**Please note:** The export contains the management groups and subscriptions that the account can read.

**Please note:** `PolicyDefinition` accepts the display name or the ID of a policy definition. An ID is required when several policy definitions have the same display name.

**Please note:** A policy definition group is replaced as a whole when `PolicyDefinitionGroups` is configured.

**Please note:** The service does not remove a policy set definition that a policy assignment uses.
