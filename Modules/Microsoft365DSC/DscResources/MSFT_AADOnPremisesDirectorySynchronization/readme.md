# AADOnPremisesDirectorySynchronization

## Description

This resource configures the Entra ID On-Premises Directory Synchronization, which is the tenant side of Microsoft Entra Connect.

The features `QuarantineUponProxyAddressesConflictEnabled`, `QuarantineUponUpnConflictEnabled`, `SoftMatchOnUpnEnabled` and `SynchronizeUpnForManagedUsersEnabled` cannot be disabled after they are enabled.

**Please note:** This resource only supports delegated authentication using the `Credentials` authentication method. The account needs the role Global Administrator.
