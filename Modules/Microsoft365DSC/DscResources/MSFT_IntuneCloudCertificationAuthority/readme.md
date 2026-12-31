# IntuneCloudCertificationAuthority

## Description

Configures the root and issuing certification authorities of Microsoft Cloud PKI in Intune.

**Please note:** Microsoft Graph doesn't allow changes with an application. Use the `Credential` property or the access token of a user to create, change or remove an authority. An application can read and export the authorities.

`Ensure = "Absent"` pauses, revokes and deletes an issuing authority. A revocation cannot be undone. Intune deletes a root authority only when it has no issuing authority.

An issuing authority with an external root has to be created in the Intune admin center.
