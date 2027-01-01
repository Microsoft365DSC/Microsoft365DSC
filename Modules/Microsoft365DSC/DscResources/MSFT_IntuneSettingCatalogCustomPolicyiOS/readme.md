# IntuneSettingCatalogCustomPolicyiOS

## Description

Configures the settings catalog policies for iOS and iPadOS devices in Intune.

## Secrets

Intune does not return the plain text of passwords and other secret values. It returns a token and creates a new token each time the secret is set. Only a few settings have a secret value, for example passwords for AirPlay, a proxy or a calendar account. A secret in `Settings` can be specified in two ways:

- As plain text, with the `ValueState` `notEncrypted`. `Set()` sends the secret, but `Test()` does not compare it. If only the secret changes in the configuration or in Intune, no drift is reported.
- As a token from an export, with the `ValueState` `encryptedValueToken`. `Test()` compares the token and reports a drift if the secret was changed in Intune. The token is only valid for the policy from which it was exported.
