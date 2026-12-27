# PlacesTenantSettings

## Description

This resource configures the tenant settings of Microsoft Places.

It requires PowerShell 7.4 or later. Changes take up to 12 hours to reach all users.

Updating the settings requires `Credential`. A service principal with a certificate can only
read them, which covers `Export` and drift detection.
