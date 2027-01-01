# AADCrossTenantAccessPolicyConfigurationPartner

## Description

This resource manages Azure AD Cross Tenant Access Policies Configuration Partner.

## Microsoft 365 capabilities

- `M365Capabilities` is the complete list. Capabilities that are not in the list are removed and an empty list removes all of them. Without the property, the capabilities stay unchanged.
- The `anonymous...` capabilities are only valid in the default configuration.
- A change needs the permission `Policy.ReadWrite.CrossTenantCapability`.
- The application also needs the role Global Administrator, or Exchange Administrator for the capabilities of MailTips, calendar sharing and calendar availability. Without the role, the service returns an empty list.
- The capabilities have no effect as long as `M365CollaborationInbound` blocks the users of the other organization.
