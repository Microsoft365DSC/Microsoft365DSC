# AADCrossTenantAccessPolicyConfigurationDefault

## Description

This resource manages Azure AD Cross Tenant Access Policies Configuration Default.

## Microsoft 365 capabilities

- `M365Capabilities` is the complete list. Without the property, the capabilities stay unchanged.
- The service can't remove a capability from the default configuration. If one is missing in the list, the update stops with an error. Add it with `IsAllowed` set to `$false`.
- The capability `crossTenantMigration` is only valid in a partner configuration.
- A change needs the permission `Policy.ReadWrite.CrossTenantCapability`.
- The application also needs the role Global Administrator, or Exchange Administrator for the capabilities of MailTips, calendar sharing and calendar availability. Without the role, the service returns an empty list.
- The capabilities have no effect as long as `M365CollaborationInbound` blocks the users of the other organization.
