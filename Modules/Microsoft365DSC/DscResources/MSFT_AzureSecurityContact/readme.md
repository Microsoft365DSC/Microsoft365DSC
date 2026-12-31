# AzureSecurityContact

## Description

This resource configures the security contact of Microsoft Defender for Cloud for an Azure subscription. Each subscription has one security contact.

**Please note:** The export contains the subscriptions that the account can read.

**Please note:** The service requires `NotificationsByRole`, at least one entry in `NotificationsSources`, and either an email address or a role with the state `On`.

**Please note:** The service removes the roles when the state of `NotificationsByRole` is `Off`, and sets the role `Owner` when the state is `On` without roles. It does not remove a phone number.
